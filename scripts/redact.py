#!/usr/bin/env python3
"""Copy config files with secrets removed, and scan the repo for leftovers.

Usage:
  redact.py json SRC DST [--mcp-only|--desktop]
                                        copy a JSON file, secrets replaced by <redacted>
                                        (--desktop keeps only Claude desktop's Cowork/Code settings)
  redact.py text SRC DST                copy a text/TOML/shell file, secrets replaced
  redact.py scan DIR                    list likely secrets or personal data left in DIR (exit 1 if any)

Every copy also replaces your home folder with ~ and personal email addresses with <email>,
because this repository is public.

Only the Python standard library is used.
"""
import json
import os
import re
import sys

R = "<redacted>"

# Keys whose values are secrets.
SECRET_KEY = re.compile(
    r"(token|secret|passw|api[_-]?key|apikey|auth|bearer|credential|cookie|"
    r"session[_-]?id|private[_-]?key|access[_-]?key|signing|license[_-]?key)",
    re.I,
)
# Keys whose children are all secret (environment blocks and HTTP headers).
SECRET_BLOCK = re.compile(r"^(env|headers|environment)$", re.I)
# Values that look like secrets whatever their key.
SECRET_VAL = re.compile(
    r"(sk-ant-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|"
    r"github_pat_[A-Za-z0-9_]{20,}|xox[abprs]-[A-Za-z0-9-]{10,}|AIza[0-9A-Za-z_-]{30,}|"
    r"AKIA[0-9A-Z]{16}|ya29\.[0-9A-Za-z_-]{20,}|ntn_[A-Za-z0-9]{20,}|"
    r"eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|"
    r"Bearer\s+[A-Za-z0-9._~+/=-]{16,}|-----BEGIN [A-Z ]*PRIVATE KEY-----)"
)
# Shell/TOML/INI assignment: NAME=value, NAME = "value", export NAME=value
ASSIGN = re.compile(r"^(\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_.-]*)\s*[=:]\s*)(.+)$")


# Secrets in URL query strings: ?token=..., &api_key=...
URL_PARAM = re.compile(r"([?&](?:[A-Za-z_]*(?:token|key|secret|auth|password|sig)[A-Za-z_]*)=)[^&#\s\"']+", re.I)
# Keys hidden in a URL path, e.g. https://mcp.example.com/f13614777ab02fe7bf9d7d1eb9aef6f5
URL_PATH_KEY = re.compile(r"(https?://([^/\s\"'<>]+)[^\s\"'<>]*?/)([A-Fa-f0-9]{24,}|[A-Za-z0-9_-]{32,})(?=[/?#\s\"'<>)]|$)")
# Hosts whose long path segments are document or commit IDs, not keys
ID_HOSTS = ("notion.so", "notion.com", "notion.site", "google.com", "github.com",
            "githubusercontent.com", "claude.ai", "claude.com", "anthropic.com", "figma.com")


HOME = os.path.expanduser("~")
# Email addresses, except GitHub/Anthropic no-reply ones used in commit trailers
EMAIL = re.compile(r"\b(?![A-Za-z0-9._%+-]*noreply)[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")
EMAIL_OK = ("example.com",)


def _email(m):
    return m.group(0) if m.group(0).split("@")[1].lower() in EMAIL_OK else "<email>"


def _url_key(m):
    host = m.group(2).lower().split(":")[0]
    if any(host == h or host.endswith("." + h) for h in ID_HOSTS):
        return m.group(0)
    return m.group(1) + R


def url_has_key(line):
    return any(_url_key(m) != m.group(0) for m in URL_PATH_KEY.finditer(line))


def scrub_str(s):
    s = SECRET_VAL.sub(R, s)
    s = URL_PARAM.sub(r"\1" + R, s)
    s = URL_PATH_KEY.sub(_url_key, s)
    if len(HOME) > 1:
        s = s.replace(HOME, "~")
    return EMAIL.sub(_email, s)


def scrub_args(items, force):
    """Lists such as MCP args: redact the value after a flag like --api-key."""
    out, hide_next = [], False
    for x in items:
        if isinstance(x, str):
            if hide_next or force:
                out.append(R if x else x)
            elif "=" in x and x.startswith("-") and SECRET_KEY.search(x.split("=", 1)[0]):
                out.append(x.split("=", 1)[0] + "=" + R)
            else:
                out.append(scrub_str(x))
            hide_next = x.startswith("-") and "=" not in x and bool(SECRET_KEY.search(x))
        else:
            out.append(scrub(x, force))
            hide_next = False
    return out


def scrub(obj, force=False):
    if isinstance(obj, dict):
        out = {}
        for k, v in obj.items():
            key_secret = bool(SECRET_KEY.search(str(k)))
            block = bool(SECRET_BLOCK.match(str(k)))
            if isinstance(v, str):
                out[k] = R if (force or key_secret) and v else scrub_str(v)
            else:
                out[k] = scrub(v, force or block or (key_secret and isinstance(v, (dict, list))))
        return out
    if isinstance(obj, list):
        return scrub_args(obj, force)
    if isinstance(obj, str):
        return R if force and obj else scrub_str(obj)
    return obj


def mcp_only(d):
    out = {"mcpServers": d.get("mcpServers", {})}
    projects = {}
    for path, p in (d.get("projects") or {}).items():
        if isinstance(p, dict) and p.get("mcpServers"):
            projects[path] = {"mcpServers": p["mcpServers"]}
    if projects:
        out["projects"] = projects
    return out


def desktop_only(d):
    """Claude desktop's config is mostly account IDs and cache tags: keep the real settings."""
    keep = ("cowork", "ccd", "sidebarMode")
    prefs = {k: v for k, v in (d.get("preferences") or {}).items()
             if k.startswith(keep) and not any(x in k for x in ("Latched", "ByAccount", "Pruned"))}
    out = {k: v for k, v in d.items() if k.startswith(keep)}
    out["preferences"] = prefs
    if d.get("mcpServers"):
        out["mcpServers"] = d["mcpServers"]
    return out


def do_json(src, dst, mode):
    with open(src, encoding="utf-8") as f:
        data = json.load(f)
    if mode == "--mcp-only":
        data = mcp_only(data)
    elif mode == "--desktop":
        data = desktop_only(data)
    with open(dst, "w", encoding="utf-8") as f:
        json.dump(scrub(data), f, indent=2, ensure_ascii=False)
        f.write("\n")


def do_text(src, dst):
    lines = []
    with open(src, encoding="utf-8", errors="replace") as f:
        for line in f:
            m = ASSIGN.match(line.rstrip("\n"))
            if m and SECRET_KEY.search(m.group(2)):
                line = m.group(1) + R + "\n"
            lines.append(scrub_str(line))
    with open(dst, "w", encoding="utf-8") as f:
        f.writelines(lines)


def do_scan(root):
    hits = 0
    for d, dirs, files in os.walk(root):
        dirs[:] = [x for x in dirs if x not in (".git", "synced", "node_modules")]
        for name in files:
            p = os.path.join(d, name)
            if name == "redact.py":
                continue
            try:
                with open(p, encoding="utf-8") as f:
                    for n, line in enumerate(f, 1):
                        if SECRET_VAL.search(line) or url_has_key(line):
                            print(f"POSSIBLE SECRET: {os.path.relpath(p, root)}:{n}")
                            hits += 1
                        elif (len(HOME) > 1 and HOME in line) or any(
                                _email(m) != m.group(0) for m in EMAIL.finditer(line)):
                            print(f"PERSONAL DATA (home path or email): {os.path.relpath(p, root)}:{n}")
                            hits += 1
            except (UnicodeDecodeError, OSError):
                continue
    return 1 if hits else 0


def main(argv):
    if len(argv) >= 3 and argv[1] == "scan":
        return do_scan(argv[2])
    if len(argv) >= 4 and argv[1] == "json":
        mode = next((a for a in argv[4:] if a in ("--mcp-only", "--desktop")), None)
        do_json(argv[2], argv[3], mode)
        return 0
    if len(argv) >= 4 and argv[1] == "text":
        do_text(argv[2], argv[3])
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
