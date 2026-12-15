# Plan review of #296 (move 39, batch 41: #283), 2026-12-06

Blockers raised: 2
Owner forks: 0

A Plan agent read the plan against #296, #283, `planning/backlog.md`'s batch 41 and the code it names, run synchronously before the baseline. 23 findings; each probed where it turned on the code, and folded unless marked otherwise.

## Blocker
1. The compare script, written between the set-aside and the BUILD, would leave an untracked file under `scripts/`, which the BUILD's dirty-tree guard refuses (`scripts/air_publish.R:48-50`). Folded: the compare script, its lib and test land in Phase 1, committed before any BUILD; its function in `scripts/air_point_compare_lib.R`, outside `air_code_files`.
2. The owed upload "from a checkout at this build's commit" would refuse: PUBLISH needs the committed report naming the build (`scripts/air_publish.R:78-82`), committed after it. Folded: the upload runs from the default branch after the merge, with the `air_code_files` diff checked empty before the merge.

## Ordering
3. The point check's fetch must sit before `DBI::dbDisconnect(conn)` (line 244) and sample `lookup`, since `back` is removed at line 233. Probed: both line numbers hold. Folded into the Phase 1 checkbox.
4. The build commit must hold origin/main's `air_code_files` (`R/wet_catalog.R`, `R/wet_db_load.R`), or the merge stales the tree. Folded: merge origin/main right before the BUILD; the diff checked before the merge.
5. Review must converge before the BUILD; any later edit to an `air_code_files` file means a rerun. Folded as a decision and into Phase 1's last checkbox; Phase 3 touches none of those files.
6. A refused BUILD has already removed the manifest, receipt and parts and may have rewritten the report. Folded: `git restore` the report before a rerun; the set-aside copy verified through its manifest before the run.

## Gap
7. The parse test, as a grep, would read comments. Folded: `getParseData()` `STR_CONST` tokens, plus the `trait_point_pipeline` symbol.
8. `air_check_points(ref, mid)` cannot count missing rows. Folded: data.frames with ids; missing and NA count as differing; no sf or `trait_*` in the lib.
9. The sample's seed and size unnamed. Folded: `air_point_n`, `air_point_seed` in the air lib.
10. The script header's Needs line lacks sf and the sourced file. Folded.
11. `research/catchment_traits_segments.md:28` says the air points are unpinned. Probed: it does. Folded into Phase 3; the air research file's Status and "second build" lines scoped to b2de756e, its Produced by gains the compare script.
12. NEWS has no development heading. Probed: it opens `# wet 0.11.0`. Decided: a development heading, one bullet, `Bump: patch`.
13. The coupling (an edit to `scripts/segment_traits_lib.R` stales both trees) cannot be written in that file without staling the catchment tree. Folded: CLAUDE.md says it now; a follow-up issue adds the comment after the catchment upload.
14. The station-check rerun can mix archive growth with point moves. Folded: read and attribute its diff.
15. The ad hoc "old points through the check" run needs the database and adds nothing the unit test does not. Folded: dropped; the compare report counts points moved over 1e-7 degrees, the set the check would fail at.

## Assumption
16. The draft changed the receipt's `settings$point`; the catchment receipt keeps `"midpoint"` (`scripts/segment_traits.R:291`, probed) and only its manifest and report carry `trait_point`. The reviewer called this an owner fork. Decided as precedent, not a fork: follow the catchment tree, receipt `"midpoint"`, manifest and report `trait_point`, so the two trees' receipts agree and no stored field is newly chosen.
17. No reproducibility rerun. Decided: no second BUILD; the research claim of byte-identical parts is scoped to b2de756e.
18. The point check shares the constant and geometry with the build. Folded: the research file says what it does not test.

## Acceptance
19. The "catchment untouched" check used an R object as a shell variable, against the wrong base. Folded: the list read with `Rscript`, diffed from 930a3e36.
20. The compare report should identify both inputs and verify the set-aside. Folded: it takes the set-aside manifest, verifies its parts, holds its digest to the committed report's, prints both digests, metres by a named geodesic function rounded to 0.01 m.
21. The count lives in its own report, not the BUILD's; the PR body names the substitution. Folded into the decision.

## Scope
22. CLAUDE.md gets the coupling line with the compare script. Folded.
23. A direct two-tree point comparison is impossible here (the catchment tree is on the other machine). Left to the follow-up issue, after both uploads.

## Owner decisions the reviewer named, and why none stays open
- The receipt's point (16): decided by the catchment tree's precedent, above.
- The two gate questions in `planning/backlog.md` (where the constant lives; before or after the upload): decided as mechanism in the plan, each with its reason. Neither changes a published byte (the air tree is not uploaded, and its upload stays the owner's, unchanged), and the first leaves the catchment tree's upload unblocked.
- NEWS and the bump (12): decided, a patch.
- The follow-up issue (13, 23): filed in Phase 3, placed by the next sweep, as #296's own rule says.

## Files the plan names
scripts/air_publish.R
scripts/air_publish_lib.R
scripts/segment_traits_lib.R
scripts/segment_traits.R
scripts/air_station_check.R
scripts/air_point_compare.R
scripts/air_point_compare_lib.R
tests/testthat/test-air_publish_lib.R
tests/testthat/test-air_point_compare_lib.R
data-raw/air_example_data.R
inst/air/
research/air_temperature_segments.md
research/catchment_traits_segments.md
CLAUDE.md
NEWS.md
data/checks/air_publish_2025.txt
data/checks/air_station_check_2025.txt
R/wet_catalog.R
R/wet_db_load.R
