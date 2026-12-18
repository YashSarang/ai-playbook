#!/usr/bin/env python3
"""Merge saved Claude Code settings into ~/.claude/settings.json.

Usage: merge-settings.py [SAVED] [TARGET]
  SAVED  defaults to claude/captured/settings.json in this repo
  TARGET defaults to ~/.claude/settings.json

Only adds what's missing: existing settings are never changed. Skips hooks
(rtk and codebase-memory-mcp re-create their own), anything <redacted>, and
plugins (install.sh installs them). A backup is written to settings.json.bak.
"""
import json
import os
import shutil
import sys

SKIP = {"hooks", "enabledPlugins", "extraKnownMarketplaces"}
R = "<redacted>"


def has_redacted(v):
    if isinstance(v, dict):
        return any(has_redacted(x) for x in v.values())
    if isinstance(v, list):
        return any(has_redacted(x) for x in v)
    return v == R


def merge(dst, src, path, added):
    for k, v in src.items():
        if not path and k in SKIP:
            continue
        p = path + [k]
        if k not in dst:
            if has_redacted(v):
                print("  skipped (redacted): " + ".".join(p))
                continue
            dst[k] = v
            added.append(".".join(p))
        elif isinstance(dst[k], dict) and isinstance(v, dict):
            merge(dst[k], v, p, added)


def main():
    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    saved = sys.argv[1] if len(sys.argv) > 1 else os.path.join(repo, "claude", "captured", "settings.json")
    target = sys.argv[2] if len(sys.argv) > 2 else os.path.expanduser("~/.claude/settings.json")
    if not os.path.exists(saved):
        print("No saved settings at " + saved + "; run scripts/capture.sh on your old machine first.")
        return 0
    with open(saved, encoding="utf-8") as f:
        src = json.load(f)
    dst = {}
    if os.path.exists(target):
        shutil.copy2(target, target + ".bak")
        with open(target, encoding="utf-8") as f:
            dst = json.load(f)
    else:
        os.makedirs(os.path.dirname(target), exist_ok=True)
    added = []
    merge(dst, src, [], added)
    with open(target, "w", encoding="utf-8") as f:
        json.dump(dst, f, indent=2)
        f.write("\n")
    print("  added: " + (", ".join(added) if added else "nothing (already up to date)"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
