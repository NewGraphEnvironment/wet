## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), with "One fact derived twice", "A guard's scope, escape hatches, and remedies" and "The probe is broken before the world is" read closely; of the rules that stand alone, "Documentation Staleness". The other stand-alone headings and the Security and Spreadsheets sections were not read (no shape this diff uses).
- code-check-shell.md: no heading read (the diff is prose; it adds no shell); 0 headings name a shape in the diff.
- code-check-r.md: no heading read (no R in the diff).
- code-check-spatial.md: no heading read (no spatial code in the diff).

## What was checked, and against what

- Parser (`backlog_moves.sh`, the published copy): `list` reads move 43 as `open`, #313, batches `49: ...`, lane `R`, waits on `—`, model `sonnet`; `next` prints `/planning-init #242`; `free` prints #242 (lane B) and #313 (lane R); `lanes` prints `FREE` for 43 against all eleven open moves, no `UNKNOWN`, 26 `CLASH` lines; move 26 is `FREE` against every open move, as the top three says. `unplaced` over #242, #309, #311, #312 and #313 prints #311 (exempt) and #312 (filed after the report, left for the next pass as stated). The `## Order` row's `likely` matches the three other rows that use it. Every path on batch 49's Touches line exists.
- Batch 49's prose and the umbrella (#313) against #309's body (no comments on #309): the four section names, the reader files, the coverage and day-boundary reports and whether either reruns, "Not yet done" pointed at issues, superseded text cut, the duckdb note left to #113 and the logger rows to #215, and "filed by the pass of 2026-12-07" all match #309's own text. The four section names match the research file's headings.
- #242: no labels now; the release comment (2026-12-14T02:44Z) is in place; PR #250 is the only PR from the claimed branch, merged 2026-11-28; tip 14b698e1 is an ancestor of `origin/main`. Nothing new on `origin/main` since the branch point.
- `progress.md` and `task_plan.md` against the branch: commit 15599be2 carries `planning/backlog.md`, and the baseline 364b5db9 the four plan files; commit times convert to the UTC dates `progress.md` gives for the resume (2026-12-14).
- The top three's waits against `list`: moves 33, 37, 40 and 41 wait on 34 and 38 on 37, as written.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:74 — the ranked top three says "move 42 and the singles #249, #283, #263 and #44 wait on the catchment and air trees' uploads". That is false for #263 and #44: `planning/backlog.md`'s Singles section says they wait on the owner's upload of the blended publish BUILD (move 28's, the same upload move 34 waits on), not on the catchment or air tree uploads. The approved report misstates which upload closes two issues. A reader acting from the report could expect #263 and #44 to close with the tree uploads. The backlog file itself is right, so the parser reads nothing wrong. Fix: move "#263 and #44" into the preceding clause beside move 34 (the repo convention allows a false claim in a plan file to be corrected).
  - **Rule:** none

## Notes, not findings

- task_plan.md:156 ticks "commit `planning/backlog.md` alone", but 15599be2 also carries `progress.md` and `task_plan.md`. That is the atomic-commit convention (checkbox flips ride with the change), so no repo file outside planning rode along, and the tick stands in substance.
- review-plan.md:26 names an internal tool's file and line numbers, and task_plan.md, findings.md and progress.md name internal helper commands. This is the same class #301 and #307 already hold (`backlog_moves.sh` and `members_check.sh` already appear in archived planning text on `origin/main`). No host, path, port or private repository name appears in the added text.

index, diff and changed files read from file
