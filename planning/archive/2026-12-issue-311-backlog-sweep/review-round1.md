## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (tables skipped), with "A guard's scope, escape hatches, and remedies", "One fact derived twice" and "Written data outlives the fix" read closely; of the rules that stand alone, "Documentation Staleness". The other 15 stand-alone headings and the Security and Spreadsheets sections were not read (no shape this diff uses).
- code-check-shell.md: no heading read in full (the diff is prose; no shell is added); 0 of its headings name a shape in the diff.
- code-check-r.md: no heading read (no R in the diff).
- code-check-spatial.md: no heading read (no spatial code in the diff).
- Index, diff and changed files read from file.

## What was checked, and against what

- Parser grammar (`backlog_moves.sh` at the published copy): `list` reads move 43 as `open`, umbrella #313, batches `49: ...`, lane `R`, waits on `—`, model `sonnet` (seven cells, as the header). `next` prints `/planning-init #242`; `free` prints #242 (lane B) and #313 (lane R). `lanes` prints `FREE` for 43 against all eleven open moves (23, 24, 25, 26, 33, 34, 37, 38, 40, 41, 42), no `UNKNOWN`, and the same 26 `CLASH` lines as `origin/main`'s file (sorted lists identical). `tick 313` on a temp copy prints `TICKED move 43 (#313): batches 49` and ticks batch 49's carry line, the section's first checkbox. The `## Order` row has seven cells matching its header (`#`, tracking, batch, issues, gate, headless, why here).
- Coverage: `unplaced` over the 52 issues open now prints #311 (this sweep, exempt) and #312 (filed 2026-12-14T00:12Z, after the report; left for the next pass as stated). The frozen set in `findings.md` equals today's open list minus #312 and #313. The placed split holds: 18 members, 11 frozen-set umbrellas, 20 singles (#44 is in the "#263 and #44" bullet), 49, plus #311.
- #313 against the umbrella body in `task_plan.md`: title and body identical (a trailing newline aside).
- #242: the `in-flight` label is gone and the release comment (2026-12-14T02:44Z) is in place; PR #250's head is `242-backlog-move-26-a-newer-provincial-pin-h`, merged 2026-11-28T01:46Z, the only PR from that branch.
- Dates the `**Verified:**` paragraph and batch 49 state: `R/wet_temp_daily.R` last changed 81c639c0 (2026-12-04); `data/checks/temp_coverage_report.txt` 488c62a9 and `temp_day_boundary_report.txt` 72daec00 (both 2026-10-06); the research file's header dates its first sections 2026-10-06 and its section names match the four quoted. PR #310 is the only merge since the last pass's go (PRs #304 and #306 were absorbed by that pass's review, per its own `**Verified:**` line). PR #290 is open. The archive's repository (public) has four open issues, the two bearing ones as described, and one open PR.
- "Open moves edit the first two": batches 38, 40, 41 and 44 to 48 (unticked) touch `CLAUDE.md`; 39, 44, 45 and 46 touch `research/README.md`. Every batch that touches `research/station_water_temperature.md` other than 49 (21, 22, 35) is ticked, and no batch touches the two scripts or their reports.
- Private facts: no host, tunnel, port, username or private repository in the added text of the tree.

## Clean

No issues found.

Note, not a finding: the baseline commit 364b5db9, already on origin, carries a home-relative local checkout path in its `progress.md` resume block; HEAD cut it (as `progress.md` says), but the branch history keeps it and a merge commit preserves that history. The same path already appears in about 50 tracked files on `origin/main`'s `planning/archive/`, the class #301 and #307 hold, so it publishes nothing new.
