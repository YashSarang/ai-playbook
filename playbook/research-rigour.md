# Rigour in research and data work

These rules came from a replication project in quantitative finance that I ran with many agents, and they hold for any work where a number will be quoted.

## 1. Fix the tests before the run, and be able to prove it

- **Write the claim, the published number and the pass rule before any run on real data.**
- **Commit the test file alone, before the run.** My agents were forbidden every git action, so the tests and the results first appeared together in one later commit, and nobody could show which came first.
- **Let the job print the proof.** Before it reads any data, the job prints the hash of that commit and the checksum of the test file. The result page cites the hash.
- **If a run was not blind, say so on the page.** Knowing the results of an earlier run counts as not blind.
- **When a result fails, record it.** No tuning to make a number match.

In order:

1. Write the test file: claim, published number, pass rule.
2. Commit that file and nothing else.
3. Start the job. It prints the commit hash and the checksum, then reads the data.
4. Write the result page, citing the hash, whether the result passed or failed.

## 2. Simulate the planned statistics before any result exists

- **Run the planned tests on simulated data first.** My written plan looked sound, yet its tests found effects in up to 24% of markets that had none, against a stated 4.5%.
- **Have a second agent repeat the simulation with its own code.** It confirmed the fault, and also found that the first repair was too weak.

How I brief an independent reader is in [orchestration.md](orchestration.md).

## 3. Examine the data before the first run

Two faults in a free price file were found only after results existed:

| Fault | What it did |
|---|---|
| No company in the file had died before 2014 | It was a survivor file, and nobody had checked |
| 15 companies were listed twice, under an old and a new ticker | Copies always rank as the "closest pair": they took 82 per cent of the top-5 places in one run |

- **Write the data check before the first run.** It covers:
  - coverage by year;
  - when each series starts and ends;
  - faulty rows;
  - duplicated series.
- **Make the job refuse to start** if the check finds copies and no removal list is given.
- **Use two duplicate rules, one strict and one wider.** The simple rule (returns equal on 99 per cent of days) missed 7 of 13 copies. Near-copies need the wider one.
- **Write a stopping rule for the data check, commit it, then look.** One study was closed by its own rule, without a result.
- **Do not swap the deciding test after the check has been seen.**

## 4. Held-out data needs a written rule and a log

"Do not look at the later years" is not enough, because it does not say what counts as looking. I write down both sides:

| Allowed on held-out data | Not allowed |
|---|---|
| File and checksum tests | Any return, mean or volatility |
| Counts | Any chart or ranking value |
| Pass or fail of a row | A list of large moves |

- **Log every contact with held-out data, breaches included, and never remove a line.** Reviewers found three breaches. None had led to a decision, and that could be shown only because the log existed.
- **Freeze rules and thresholds on the open years first,** then apply them to the held-out data.
- **Where the idea comes from:** clinical trials and particle physics. Cleaning rules may be settled while the outcome is hidden, if they are logged and frozen before opening. The finance literature read for this project did not answer the question.

## 5. When the specification is edited to follow the code

This is efficient and dangerous: a fault in the code becomes the rule.

- **Have a reviewer read the specification as it stood before the edits,** and judge each change on its merits. In one day 22 places were changed to match the code, and an independent review found that one of them had written a numerical fault in as a rule.
- **A numerical fault must raise an error.** A value that is not finite, or "not a number", is never stored under an ordinary reason code.

## 6. Controls and limits

- **Put a plain control beside every clever signal.** Random peers and last week's return alone earned most of what two published papers credit to peers or networks.
- **A test can also be too strict.** One limit counted chance twice, so "not found" would have misled.
- **Print the simulation error beside a simulated limit, and fix an "undecided" band beforehand.** A result close to the limit is then reported as undecided.
- **Ask what the simulation leaves out.** One bound on survivor bias came from simulations in which no company failed.

## 7. Decisions

- **Keep one numbered decision log per track,** with who decided and the status.
- **Mark a changed decision "revised by ..." and leave it in place.** Two of the orchestrator's own decisions were wrong and were revised the same day after review. The log shows both versions.
- **Keep a short work queue file per track:** running, next in order, waiting for me. Results never go there.

## 8. Documents and results

- **Keep corrections in the open.** A corrected result page keeps its first, wrong table, marked "first run", with a dated correction on top. Nothing is deleted.
- **Correct your own summary in the open too.** The orchestrator told me one conclusion during the night, then withdrew it by name as soon as the independent reading was in.
- **One folder per self-contained piece of work,** with its own README: how to run it, how to bring better data, how to change an assumption. No imports across these folders.
- **Label exploratory runs as exploratory in every output file,** and never quote them as results.
- **A script that writes a page will erase corrections made by hand.** Point it at another file name as soon as a reader has edited the page.
