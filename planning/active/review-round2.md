## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen, table rows skipped). No heading under `## Rules that stand alone` names a tool or shape this diff uses (Markdown only, no writer, no URL built); none read.
- code-check-shell.md: "A verification command can be shadowed by a shell function or alias", read because this review compared files with `diff` (here a shell function, so every comparison below was re-run with `/usr/bin/diff`). Every other heading skipped.
- code-check-r.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses; none read, every heading skipped.

Verified against the tree and GitHub (2026-12-14, about 18:20Z):

- Round 1's three fixes hold. Batch 40's section (`planning/backlog.md` line 895-896) and #291's live Batch 40 "Why here" now give the shared PCIC research files as the only reason moves 24 and 25 wait on move 34. #241's live Batch 27 "Why here" no longer says "under PCIC's answer", and it matches row 27 of `## Order`. The Verified block's claims clause names PR #318 as open (it is, head `313-backlog-move-43-...`) and move 26 as under way (branch tip d09d7c72, past the parked plan's 9db3764d). Both umbrellas still carry `in-flight`.
- No copy of the PCIC wait is left that this pass owns. A grep of `planning/backlog.md` for "mid-December", "PCIC's answer", "bulk reads", "wait on PCIC" and "until PCIC" hits only the new Verified clause (line 152) and batch 26's settled-at-planning sentence (line 648). Of the open issues, only #4, #205, #240, #241 and #315 match. #240 and #241 now read as cleared. #4 ("from about mid-December unless PCIC prefers otherwise ... or from then") and #205 ("or from about mid-December if it does not") are members, left alone on purpose, and neither contradicts the clearing.
- The live bodies of #294, #240, #241 and #291 equal the bundle's "NOW" texts, except for trailing blank lines (checked with `/usr/bin/diff`).
- Parser: `list` reads moves 24 and 25 as `open` (waits on `34` and `24, 34, 40`), and move 37 as `open` with batches `44, 50` and waits on `34, 36, 39, 43`. `next` names #242. `free` names #242 and #313. `lanes` is byte-identical to `origin/main`'s (26 CLASH lines, `FREE 37 43`). Row 50 of `## Order` has the header's seven cells. On a scratch copy, `tick` of #294 ticks batches 44 and 50 and `tick` of #313 ticks batch 49. `unplaced` over the 54 open issues gives #315 (named only in provenance, as earlier passes did) and the two accepted GO-NEW issues, #316 and #317. #312 is placed once, in batch 50.
- Claims: there are 54 open issues, with #316 (17:44Z) and #317 (18:03Z) filed after the report. #312 was filed at 00:12Z and #313 at 02:43Z. PR #314 is the only merge since the last pass. PR #290 is still open. PR #318 touches neither `CLAUDE.md` nor `research/README.md`. Its body names the 306-station sentence and the index row as stale and leaves them to #312, which is what batch 50 says. Moves 36 and 39 are ticked, as #294's new Order sentence says. Moves 38 and 40 wait on move 37 and clash with it on `research/README.md`.
- Public text: no host, home path or private repo name in the diff, the four live bodies or the plan files at the tip.

## Clean

No issues found.

## Notes (not findings)

- Branch history (already pushed): the baseline commit 96b8c2a6 added a resume block to `planning/active/progress.md` that named a home-relative checkout path (two lines). A later commit on this branch cut it, so the tip is clean, but the merge commit will carry 96b8c2a6 into `main`'s history. `main` already holds the same kind of line from earlier passes' baselines (#296, #305, #311). Removing it would need a history rewrite and a force push, which is not this review's call.
- While checking `lanes`, this review briefly wrote a scratch copy of `origin/main`'s backlog into the worktree's `planning/` folder and deleted it at once. `git status` read clean before and after the findings file was written. No tracked file was touched.

index, diff and changed files read from file
