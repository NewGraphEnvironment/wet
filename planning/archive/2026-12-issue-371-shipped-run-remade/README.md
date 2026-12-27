## Outcome

Backlog move 48. The province run behind the published discharge, `042b51cc4a`, and its fit were lost when the worktree that held them was deleted. They were made again from their inputs and are identical to what is published from them (#370), so a flow rebuild can start from the shipped run. The run is in the main checkout's `data/wb/` on the machine that holds the full runs' inputs; the older run, `768876badf`, is kept beside it under `_pre266/`, and a script tied to it can be pointed there from a worktree with no edit. The discharge build no longer stops on 41 changed files that no segment table reads, and a test traces the code the tables, the run and the fit are built from and fails if it reaches a file listed as unread (#368). The remade fit has no segment tables: a flow rebuild makes those first.

What was learned: a run whose code and inputs are fixed came back to the last bit, so what is worth keeping is the inputs and a published copy to compare with. A guard that lists the ways code can use a file lets every other way through in silence: five review rounds found gaps in the trace, and it held once it counted any path written whole, whatever is done with it, and named in its comment what it cannot see. And a worktree's `data/` is deleted with it, so `CLAUDE.md` now says to look for province runs and built trees before removing one.

## Measurement

- **The run against the published build:** 246 watershed groups' samples, `fits.rds` and 41,904,356 published rows in 24 basins, all identical (largest relative difference 0); the four other copies kept from the lost fit have the same md5s; 271 published files matched the manifest before and after (`data/checks/wb_run_published_20260717.txt`).
- **The chain:** 17 tracked reports written, 16 byte-identical to their committed copies, the other differing in its code commit alone.
- **Time:** the province run 25 minutes with 4 workers, the scoring chain 11 minutes with its variants run five at a time.
- **The build's stop list:** 41 files changed since the tables' code commit before, 0 after.
- **The trace:** 189 combinations of how a path is written and how the file is used, and 70 forms of calling a function, each seen, stopped or named in its comment. None of the 75 listed files is reached beyond six named exceptions.
- **Wrong turns kept:** the plan named one listed file as reached that is not; the scoring chain was first started before the run had finished, because the wait tested an exit status and not the text, and refused by itself.

The method and the software versions are in `research/water_balance_method.md`, the #76 bullet of section 0.

## Evidence

Run logs: `data/logs/371/` in the main checkout on the machine that holds the runs (`province_run.log`, `chain.log`, `validate_*`, `run_published.log`). Reviews: `review-round*.md` and `review-verdict.md` here.

Closed by: the pull request for branch 371-backlog-move-48-the-shipped-province-run
