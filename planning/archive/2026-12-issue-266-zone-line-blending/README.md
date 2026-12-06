# Backlog move 28: ship zone-line blending, the refit and republish (#266)

## Outcome

The water balance's zone adjustment is blended across hydrologic zone lines: each zone's weight falls off linearly from 1 at its edge to 0 at 10 km beyond it, and a cell's share of each zone is that weight over the sum of weights, the candidate move 16 scored and named at a 20 km band (#263, #44). Move 16's two helpers moved into the package as internal `wet_zone_dist()` and `wet_zone_soft()` with their bodies unchanged, and move 16's record stays reproducible at tag `zone-candidates-record`. A new province run (`042b51cc4a`) wrote the blended shares and one distance raster (`zone_dist.tif`, stamped with the band, cap and share code in `zone_dist.txt`). Every AET variant was rescored and the fit refitted on HYDAT 2026-07-17. A new script and a rule registered alone before the run (`scripts/wb_refit_accept.R`, `scripts/wb_refit_accept_rule.R`) accepted it: the fit as built is the candidate move 16 judged, and the decisions came out as before under their own rules. The outputs, the map, both segment tables and a publish BUILD followed, with nothing uploaded. Section 0 of `research/water_balance_method.md` was re-read figure by figure (`claims-wbm.md`). `research/discharge_publish.md` holds the build as built, not yet live. Two split issues carry what waits: #284 (the articles, site reports and group rebuilds that read the live build, after the upload) and #285 (the diagnostics that read the fit before blending, and three comments in hashed files that call the share linear).

What was learned: a refit on the release already shipped needed an acceptance rule of its own, since `scripts/wb_fit_accept.R` takes only a later release. A share and a weight are easy to conflate in prose: three review rounds found the same fact restated wrongly one copy at a time, in documents, the published description and issue bodies. That review ended on an enumeration of every copy, not a quiet round.

## Measurement

- **Run parity** (`scripts/wb_refit_accept.R --run`): 246 groups; the new shares equal move 16's cached 20 km shares in its 236 groups (largest difference 0, bar 1e-9); each row's share sums within 3.64e-12 of the old run's; every other value `identical()`; `zone_dist.tif` identical to move 16's distances. The province run took 14.6 min, beside another build on the same machine.
- **Acceptance** (`data/checks/wb_refit_accept_20260717.txt`, verdict ships): headwater MAE 30.57 % (shipped 30.72 %), nested 17.80 % (17.62 %), small 40.42 %, small median +16.5 % (+14.3 %), the median step in adjustment across a zone line 6.27 mm (147.65 mm, 21,739 pairs), gate arm headwater (the shipped fit's: margin), each equal to the candidates' 20 km line. `cfu` and `none` chosen again; donor shares, the snow predictors and the donor daily shape ship as before. The scoring md5 did not move (df3280b5).
- **What moved** (`data/checks/wb_refit_changes_20260717.txt`): annual runoff at 80.4 % of watersheds with a value (median absolute 13.44 mm); the month-0 pick at 10,656 of 4,532,843 segments, 8,622 to routed PCIC. Major-river ratios within 0.02 of the old.
- **The map:** in the three 1-degree blocks where the step fell most, the mean absolute difference in runoff between horizontal neighbours across a zone line fell from 738, 685 and 435 mm to 48, 77 and 29 mm.
- **The grid check, a wrong turn:** `runoff_annual.tif` against the raw balance plus move 16's `width_adj()` read 4.87e-4 mm (3.4e-6 relative) against a bar of 1e-6, so the one check on the edited grid code read DIFFERS and was left unattributed until tested. It is terra storing intermediate rasters as 4-byte floats: with `terraOptions(datatype = "FLT8S")` the same arithmetic meets the reference to 9.1e-13 mm, and the tif equals it rounded to 4 bytes exactly. The bar was set for double arithmetic.
- **Tables and the BUILD:** segment table 13 min; daily table 142 min (39 GB; 58 GB while assembling); BUILD 3 h 43 min, 512 parts, 33.35 GB, every value check 0 differing over 15,040,448,264 values, 130 parts byte-identical to the live build (105 routed where no pick moved, 25 balance). Main's move 20 merged before the tables; its code touches no hashed or table file, so nothing reran.
- **m4's disk:** two set-asides deleted with the owner's approval (`_pre208`, 40 GB; `_pre163`, 43 GB); the daily table and Docker's image growth during the BUILD's checks took it to 14 GB free at the low point.
- **Review:** nine rounds (Phase 2's code, 1-6; the reports and documents, 7-9), two enumerations; tests 4,504 passed, 0 failed.

## Evidence

`data/logs/266/` on the machine with the full province run (the run, refit, output, table and BUILD logs; `grid_attr*.R` and `map_steps.R` with their logs), moved into the main checkout's `data/logs/` before the worktree is removed (owed below).

## Owed

- The upload, the owner's: from the branch's worktree on the machine with the full province run, at a commit holding the BUILD's report (5b45fbe6 or later; `R/` and `scripts/` unchanged since the BUILD's a1f0a66c, since PUBLISH reads the report at HEAD), `WET_PUBLISH=1` with the BUILD's environment (the first output line must read `PUBLISH run`); recommended before the merge, so the report it rewrites is committed to the branch. After it, `wet_catalog_verify()` over the live manifest
- Once the upload has run: mark #263 and #44 done by hand, and start split issue (a)
- On the machine with the full province run, before the worktree is removed: move the old run to `data/wb/_pre266/768876badf` in the main checkout and the new run into `data/wb/`; move `data/logs/266/` into the main checkout's `data/logs/`; move the publish tree if the upload ran from the worktree
- Refresh the reduced bundle of the shipped fit on the machine that holds one, and reload the `discharge` tables from the new build where they are loaded
- `planning/backlog.md`'s tick for move 28 by `/gh-pr-merge`; moves 29, 31 and 32 then run on the new run

Closed by: the pull request for branch 266-backlog-move-28-ship-zone-line-blending
