## Outcome

This is the first PR of backlog move 29 (#267), Phases 3 and 4 of its plan, under the owner's gate answer of two PRs. It registers Amendment 1 to `scripts/runoff_products_rule.R`: GEOGLOWS v2's yearly retrospective store, scored as runoff depth over each reach's own drainage area, through a crosswalk from each calibration gauge to one TDX-Hydro reach. The crosswalk takes the reach within 1 km of the HYDAT location whose drainage area is within 10 % of the gauge's accumulated FWA area, picked by area ratio, then distance. The PR also builds that crosswalk: `scripts/geoglows_crosswalk.R` and `data/checks/geoglows_crosswalk_20260717.txt`. No GEOGLOWS discharge value has been read.

The amendment took 15 `/code-check` rounds. Each round from 2 on found a defect inside the previous round's fix, and all of them were one mechanism: a fix registered a property of one step and assumed the neighbouring step (the decoder, the copy read, the caller, the timing, the parser) reads the same thing. Rounds 8–11 ended it by walking from each scored number back to the bucket's bytes. The crosswalk's own runs then found two things the walk could not see: a metadata copy whose keys were in another order, and streams files declaring EPSG:3857. Each was re-registered before any discharge was read, as were rounds 12–14's fixes. The amendment the crosswalk holds to is d8233ea3.

Phases 1 (the rebuild's prerequisites), 2 (#258) and 5–7 (scoring GEOGLOWS in `scripts/runoff_products_compare.R`, the research files, and the prior-art re-read for #265) are filed as #297. That includes two scoring-run steps the last review round carried into Phase 5.

## Measurement

- **Crosswalk:** 217 of 315 calibration gauges matched a reach, 89 had candidates with none within 10 % of the FWA area, and 9 had no reach within 1 km (all under 100 km²). Matched area ratios run 0.902–1.099 (median 1.008); distances have a median of 37.5 m and a 90th percentile of 452 m. No reach serves two gauges. The report is byte-identical on a rerun from the mirror (runs 6/7, 8/9, 10/11 and 12/13), and the table's canonical text md5 (76da1cfb) did not move across the re-registrations.
- **The area ratio runs by region, not by scatter.** The median ratio of each gauge's pick, or of its candidate nearest in area, is about 0.86 in the Peace (07E, 07F: 5 of 28 matched) and 1.15–1.18 in the Stikine and Nass (08C, 08D: 2 of 20). It is 0.91–0.93 in 09A–10C, and 1.0–1.07 on the Fraser and the coast (08K–08N: 144 of 162 matched). By processing unit: 704 1.011, 705 1.079, 801 0.910, 804 0.928. So most unmatched gauges come from a regional offset between TDX-Hydro's DSContArea and the FWA's accumulated area. Its cause is untested; it is recorded for #297's report and `research/runoff_products.md`.
- **The store as read (2026-12-06):** Q is `<f4` with fill "NaN", blosc lz4 and chunks [85, 5000], and its only attribute is `_ARRAY_DIMENSIONS`. river_id is `<i4` in one chunk (17.6 MB). time is `days since 1940-01-01`, `proleptic_gregorian`. Processing units within 10 km of a gauge: 704, 705, 706, 801 and 804; 706 holds no reach within 1 km of any gauge.
- **Decoder:** the GDAL terra links (3.13.0, with Zarr and blosc) decodes river_id through `gdalmdimtranslate`. sf links GDAL 3.8.5. Nothing was installed or upgraded.
- The wrong turns are in `findings.md`'s Errors table: an `identical()` on reordered keys, a mirror missing `.zgroup`, a CRS the rule had not foreseen, and a "byte-identical" rerun that never ran.

## Evidence

- Fetch log: `data/logs/267/geoglows_fetch.tsv` under `WET_DATA_ROOT`. Every bucket request has its time, status, bytes and md5, and no Q chunk is among them.
- Run logs: `data/logs/267/geoglows_crosswalk_run*`.
- Review: `review-round*.md`, `review-amendment-read.md` and `review-verdict.md` in this directory.

## Owed

- #285: a comment with this PR's link; its body's runoff products line ticked by hand once this PR has merged, if #285 is still open.
- Logs: `data/logs/267/` sits under `WET_DATA_ROOT` (the main checkout's `data/`); check the worktree's own `data/logs/` holds nothing before the worktree is removed, and move anything there into the main checkout's.

Closed by: the pull request for branch 267-backlog-move-29-geoglows-at-the-gauges-t
