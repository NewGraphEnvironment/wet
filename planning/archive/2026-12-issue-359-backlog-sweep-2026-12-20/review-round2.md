## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped); the headings outside Mechanisms not read (the diff holds no code, shell, CI or data path).
- code-check-shell.md: no heading read (the diff adds no shell; progress.md's resume block is the generated park block); all headings not read.
- code-check-r.md: no heading read (no R in the diff); all headings not read.
- code-check-spatial.md: no heading read (no spatial code in the diff); all headings not read.

Index, diff and changed files read from file.

## What was checked against its source (round 2)

- Branch tip 996975d3 ("Order row 27: name the pair that reads PCIC, and #355's rerun"); tree clean; `origin/241-backlog-move-25-the-registered-scenario` at 9be20719 after a fresh fetch.
- Order row 27 (planning/backlog.md:331), the reworded "why here" cell, against its sources:
  - "#4 and #205 both read paths PCIC's robots.txt disallows": true. #4's rules read `/hydromosaic` listings (rule 4) and `/data/` CMIP5 files (rule 5) per move 25's `task_plan.md` Phase 1 to 3; #205's body says its four remaining claims "are read only under `/data/`, which `services.pacificclimate.org/robots.txt` disallows", and move 25's plan reads #205's grid with `polite_request()` on `wet_pcic_url("RUNOFF")` `.dds`, logged to `logs/241/`. "one logged session serves both" matches that plan.
  - "#355 rides on the coverage report's rerun": true. Move 25's Phase 4 reruns `scripts/pcic_coverage.R` after rules 4 and 5 (decision 3: "Rerun it with the stale line fixed; the pull request also closes #355"); the branch's only change to that script is the header comment and line 258.
  - "which reads PCIC's cache and sends no request": see the finding below.
- Pipe counts: rows 330, 331, 332 of `## Order` and Moves rows 275, 276 each split into 9 fields, the same as their neighbours and the header.
- Other copies of the changed facts in planning/backlog.md: batch 27's member count appears only in Moves row 25 ("(3 issues)") and Order row 27 (`#4, #205, #355`, 3); the batch 27 section (lines 742 to 761) says "Waits on move 24, so one session reads from PCIC at a time", which still holds for #4 and #205 and makes no claim about #355. Lines 34 to 43 and 497 name #4 and #205 in dated, earlier passes (batch 10, move 7), not restatements to re-point.
- #355 still open (move 25's pull request closes it, accepted by design).
- Public scan of the reworded cell: no host, port, tunnel, private repo or client name.

## Findings

- **[severity: fragile]** planning/backlog.md:331 — the earlier round's rewording of Order row 27's "why here" cell says the coverage report's rerun "reads PCIC's cache and sends no request". `scripts/pcic_coverage.R` does send requests: its header (lines 11 to 15) lists "the live build's segment_monthly parts (wet_catalog(), duckdb over httpfs)", and line 63 runs `INSTALL httpfs; LOAD httpfs;` before reading those parts, plus the manifest through `wet_catalog()`. The "no request" in the script (lines 19 to 21, 220) and in CLAUDE.md's `scripts/pcic_coverage.R` bullet ("one cached PNWNAmet day; no request") applies only to PCIC's gridded run, read from wet's own cache under `<data root>/pcic/`. The cell drops that scope. In context the subject is PCIC, so the likely reading ("no request to PCIC") is true. Read alone, the claim is false, and a plan session could take the rerun as runnable offline or with no network. Writing "reads its cached PCIC day and sends PCIC no request" would make it exact. The same phrase also calls the cache "PCIC's cache", but it is wet's cache of PCIC's data. Nothing machine-read breaks: the lanes and tick tools do not parse this cell.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other finding. Every other sentence the diff adds or changes in planning/backlog.md checked out in round 1. Its verified facts are unchanged at this tip.
