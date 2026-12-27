# Findings — Backlog move 34: Diagnostics and article bundles on the blended build (#291)

## Issue context

**If we do it:** the diagnostics `research/` cites, the article bundles and the site and group reports read the fit and the build move 28 ships, with zone-line blending, so every number a reader sees is the product as published. **If we never do:** once move 28's build is uploaded the bundle scripts refuse to run, the articles keep quoting the build before blending, and the research statements built on the diagnostics keep describing a fit that no longer ships.

Order: `planning/backlog.md`, move 34. Run `/planning-init <this issue>`: one phase per batch, one PR. It waits on the upload of move 28's publish BUILD, which is the owner's (move 28 has merged), and on move 36, which may add a line to `CLAUDE.md` first. Moves 24, 25, 33, 37, 38 and 40 wait on this move, since each also edits a file it edits.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 34, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 39: diagnostics on the blended fit

**Why here:** the diagnostics `research/` cites read the fit move 28 replaced, and one machine (where the full province run is) and one fit serve all of them: `scripts/wb_small_basin.R`, which refuses a fit whose medians or scoring md5 it does not reproduce, so it cannot run on the refit as it stands; `scripts/wb_term_diagnose.R` and `scripts/wb_gauge_diversion.R` ("The dry interior" in `research/water_balance_method.md`); `scripts/wally_compare.R` (`research/wally.md`); and `scripts/wb_share_snow.R`, whose guard refuses any fit whose held-out annual differs from the fit set aside before the snow layers, which blending moves by design. Each research statement is read with its date, and a script reruns only where its statement would change. The two wording edits the member names (in `R/wet_zone_soft.R` with `scripts/wb_province.R`'s header, and `R/wet_wb_fit.R`'s `zp<k>` line) each change a hashed file, the province run key or the scoring md5, so they ride the next province run and rescore. `scripts/wally_compare.R` holds `inst/vignette-data/monthly_values.rds` to the fit's held-out annual, so it reruns after batch 40 rebuilds that bundle; the runoff products report is move 40's (#297, move 29's second pull request), which waits on this move and reads this member's ask for that report's research statement. Filed by move 28, so it joins a move other than that one.

**Touches:** `scripts/wb_small_basin.R`, `scripts/wb_term_diagnose.R`, `scripts/wb_gauge_diversion.R`, `scripts/wally_compare.R`, `scripts/wb_share_snow.R`, `research/monthly_error.md`, `research/water_balance_method.md`, `research/wally.md`, `research/README.md`, `data/checks/wb_small_basin_20260717.txt`, `data/checks/wb_term_diagnose_20260717.txt`, `data/checks/wb_gauge_diversion_20260717.txt`, `data/checks/wally_compare_20260717.txt`, `data/checks/wb_share_snow_20260717.txt`

**Decided at the gate:** each registered check (small basins, term check, licensed use, WALLY) rerun on a later fit as registered or under a dated amendment; `scripts/wb_share_snow.R`'s guard rethought for a later fit, or the script kept as #16's record of the fit it read; the two wording edits filed as their own issue, to ride the next province run and rescore.

| issue | title |
|---|---|
| #285 | Diagnostics that read the fit before blending (from move 28) |

## Batch 40: the article bundles and reports on the blended build

**Why here:** everything here reads the live build, so one pass after the upload: the article bundles (`inst/vignette-data/segment_values.rds`, `segment_map.rds`, `monthly_values.rds`, `chinook_sites_values.rds`), the Gosnell site reports and the comparison article's Gosnell numbers (rebuilt on the new build, as move 28's plan gate answered on 2026-12-03), the segment-discharge article's gate check (the refit keeps the adjustment by the headwater arm, not the margin arm), the two resampled group rebuilds (BULK, SALR, the first run of the sampler copy move 28 edited) and the published one for BULK, and the monthly gauge, PCIC coverage and channel-scale reports. The bundle scripts hold the tracked publish report to the live build, so they cannot run before the upload, and after it `data-raw/chinook_sites_data.R` refuses until the Gosnell reports are rerun on the new build. Rerunning the gauge comparison revises `research/monthly_error.md`, which batch 39 revises too, and batch 39's WALLY rerun reads the monthly bundle this batch rebuilds, so the two are one move, this batch's monthly bundle first. A rerun of the coverage or channel-scale report moves the PCIC research files moves 24 and 25 edit, so they wait on this move. Filed by move 28, so it joins a move other than that one.

**Touches:** `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/departure_site_snow_gosnell_bulk_20260717.txt`, `data/checks/departure_site_snow_gosnell_morr_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `data/checks/channel_scale_pilot_20260717.txt`, `research/monthly_error.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/pcic_coverage.png`, `research/chinook_sites.md`, `research/segment_group.md`, `CLAUDE.md`

**Decided at the gate:** the three reports rerun, or each named as the record of the build it read (a rerun of the coverage or channel-scale report moves the PCIC research files moves 24 and 25 also edit); the segment-discharge article's sentences on the gate and its word cap (recorded in `CLAUDE.md`). The upload is the owner's.

| issue | title |
|---|---|
| #284 | Article bundles, site reports and group rebuild reports on the blended build (from move 28) |




## Measured while planning (2026-12-15)

Read-only, from a reduced copy of the blended fit in a scratch directory; nothing in the repository or on either machine's `data/` was changed.

### The two fits

| | before blending (`768876badf`) | blended (`042b51cc4a`) |
|---|---|---|
| accepted stations whose dominant zone moved | | 0 of 336 |
| raw P − AET, observed, held-out regression shares (every specification), held-out donor shares at 315 gauges | | `all.equal()` to the old |
| small gauges (84), median error, raw / adjusted | +1.9 / +14.3 % | +1.9 / +16.5 % |
| larger gauges (231), raw / adjusted | −15.1 / −6.7 % | −15.1 / −6.4 % |
| dry zones (40 gauges), MAE | 42.8 % | 43.5 % |
| zone 24 (9), MAE | 92.8 % | 93.7 % |
| all 315, MAE | 27.5 % | 27.5 % |
| gate | `gate_pass` FALSE, arm `margin` | `gate_pass` TRUE, arm `headwater` |

`identical(o$obs, n$obs)` holds; the others were tested with `all.equal()`.

### Who reads what

- `scripts/wb_term_diagnose.R`: `verdict()` reads P, AET, PCIC's terms and observed runoff, never `cv_ann`. Only `le_cv` ("held-out error") does. Its PCIC key is `114b40232c` and its ECCC key `174d11f64d` at this commit, and the caches of both exist.
- `scripts/wb_small_basin.R`: `known` stops it on the refit; check C refuses a term cache whose `cv_ann` is another fit's, so the term check runs first. Its name is in the catchment build's code list; that tree is already uploaded, so an edit blocks nothing now. It is not in the temperature baseline's code list, so move 37 is not staled. `scripts/wb_zone_candidates.R` takes `known` and `got` from it by name; that script is a record at a tag and does not run on this fit anyway (its parity 1 reads the validation report, now the refit's).
- `scripts/wb_gauge_diversion.R:389`: asserts 42.8, 92.8 and 27.5. Its tracked report is run `962a9cc2c4`'s.
- `scripts/wally_compare.R`, `scripts/gauge_monthly_compare.R`, `scripts/pcic_coverage.R`, `scripts/channel_scale_pilot.R`, `scripts/scenario_basis.R` and `scripts/runoff_products_compare.R` read `monthly_values.rds`; the first two hold it equal to the fit.
- `data/checks/station_regulation_20261028.txt` names the old build's digest, and its rule divides licensed use by the published `pick` flow. In neither member.

### The article on the blended values

A scratch run of every evaluated chunk of `vignettes/segment-discharge.Rmd` with the blended held-out scores, the live Bulkley months and days and the new pick counts: one failure, `limits: isFALSE(ps$gate_pass) is not TRUE`. On the committed bundles: none.

| | before | blended |
|---|---|---|
| balance, yearly MAE, shared 283 / all 315 | 27.2 / 27.5 % | 27.3 / 27.5 % |
| balance, middle half of errors (all) | −16 to +24 % | −16 to +22 % |
| balance, median monthly NSE, shared / all | 0.82 / 0.81 | 0.83 / 0.82 |
| balance, monthly median error, lowest and highest (shared) | −3 % (Jun), +10 % (Apr) | −4 % (Sep), +8 % (Apr) |
| gauges where routed is closer, of 283 | 170 | 176 |
| headwater / nested MAE | 30.7 / 17.6 % | 30.6 / 17.8 % |

Month-0 balance on the Bulkley gauges' segments: 08EE003 12.41 → 11.83 m³/s, 08EE004 118.35 → 118.81, 08EE013 3.78 → 3.70; picks unmoved (routed). Body prose: 1,777 words.

README example at Quick, balance, months 0 to 12: 118 45 50 48 86 220 303 203 109 106 98 87 62 → 119 34 28 28 85 281 334 205 119 86 93 81 46; routed unchanged. Most of this predates blending: the bundle from the last build (a0318b7) already reads 118 34 28 28 85 280 333 204 119 86 92 80 46 there. The README's example dates from 2026-10-16, before the donor shares (#102).

### Gosnell

Its normal is routed PCIC on mouth segment 139028198, and MORR is not among the groups whose picks moved (`data/checks/wb_refit_changes_20260717.txt`), so its routed numbers should not move. Every site series in the shared `data/departure/` carries the current scripts' md5.

## Research sentences resting on the five diagnostics (read 2026-12-15, before any rerun)

- `scripts/wb_small_basin.R` → `research/monthly_error.md` line 3 (header: the small-basin diagnosis dated 2026-11-23), line 5 (scored "as it shipped before blending"), "The answer" line 11 (raw +1.9 %, adjusted bias), "By basin size" lines 33–35 (84 gauges, +1.9 / +14.3 %, larger gauges, traits undecided); `research/water_balance_method.md` line 11 (listed among reports not rerun) and line 347, "Small basins" (+14.3 %, "not rerun, #285", +16.5 % after blending); `research/README.md` row ("+14 %").
- `scripts/wb_term_diagnose.R` → `research/water_balance_method.md` "The dry interior" (verified 2026-10-07; #209's rerun 2026-11-29): 42.8 % over 40 gauges, zone 24 92.8 %, the registered verdict table (zone 24 9 gauges, dry zones 40), the correction's acceptance numbers (10 points below 42.8 %, 27.5 %, 30.7 %, 17.6 %).
- `scripts/wb_gauge_diversion.R` → the same section: licensed use 0–2 mm/yr against overshoots of 26–245 mm in zone 24, Greata +386 % held out (243 mm against 50 mm), Hedley Creek 49 mm overshoot.
- `scripts/wally_compare.R` → `research/wally.md` (verified 2026-11-23, candidate 2026-11-29): "The answer" — held-out balance's median zone R² 60 % over 25 classes, routed PCIC 74 % over 23, province R² 87 % (balance) and 90 % (routed), against WALLY's in-sample figures.
- `scripts/wb_share_snow.R` → `research/water_balance_method.md` line 134 ("kept on the fit before blending ... not rerun on the refit"), the table at 136 and line 150 ("The annual balance did not move"); stays the record of the fit it read.

## Diagnostics on the blended fit (2026-12-15)

- Term check (`scripts/wb_term_diagnose.R`, unedited; keys computed here first: PCIC 114b40232c, ECCC 174d11f64d, both cached, so no request): every verdict line identical; moved only the provenance line and the held-out error of zones 15 (−2 → −7 %), 17 (+47 → +42 %) and 24 (+55 → +47 %). Log `data/logs/291/wb_term_diagnose.log`.
- `cv_shares` re-measured: `identical()` between `768876badf` and `042b51cc4a` (as are `cv_share`, `obs` and the station order); `cv_ann` differs.
- `scripts/wb_small_basin.R` is in the catchment build's `trait_code_files` (`scripts/segment_traits_lib.R:196`): Amendment 4 means a catchment PUBLISH of the current tree would be refused as built under other code. That tree is uploaded already; the next catchment BUILD rebuilds anyway.
- The amendments on the fit before blending (worktree `wet-291-old` at cc6a0617, `data/wb` linked to the shared `768876badf` bundle, its own `wb_term` with `diagnose_20260717.rds` as the main checkout has it): `wb_small_basin_20260717.txt` byte-identical to the tracked report; `wb_gauge_diversion_20260717.txt` differs only in its provenance line (tracked: run 962a9cc2c4, scoring 94d05b19; now 768876badf, df3280b5), every number and the verdict as tracked. Logs `data/logs/291/old_wb_*.log`.
- Small basins on the blended fit (twice, byte-identical): medians small +1.9 / +16.5 %, larger −15.1 / −6.4 %; small-minus-larger adjusted contrast +21.0 → +22.9 points; A concentrated, B undecided (full model small median +3.0 %, interval −4.2 to +9.8 %; small MAE 40.4 → 33.1), C compensating, small basins in PCIC's cover adjusted median +27.7 → +22.5 %. Every verdict as registered.
- Licensed use on the blended fit (twice, byte-identical; licence snapshot unchanged): dry zones 43.5 %, zone 24 93.7 %, all 27.5 %; every step and verdict as before ("not gauge side"), the naturalized fall at f 1 dry 1.2 → 1.4 points, zone 24 0.5 → 0.6.
- Group rebuilds on the machine with the full run (worktree `wet-291-group` at e6d9ec74, `data/wb` linked to move 28's run): BULK and SALR `resampled: identical()` (20,970 and 4,587 polygons), 0 rows on one side, 0 differing rows in every column (largest q difference 1.02e-12 and 9.24e-14); the sampler copy's first run since #266 passes. The break `WET_GROUP_DROP=MORR` on BULK: 3,341 watershed and 4,693 balance-segment rows differing (largest 340 m³/s), 257 watersheds beyond tolerance, so the comparison still fails when it should. SALR picks: balance 17 → 6. Logs and the break's report in `data/logs/291/`.
- Gosnell (`scripts/departure_site.R gosnell`, both window sets, 17 min; then the snow script, 1 min): the two site reports moved only in the normal's build digest (d554e3aa → 7282f2f3) and the parts' md5s; the normal (34.4 and 8.7 m³/s under BULK's windows, 24.0 and 5.3 under MORR's) and its error at the box gauges did not move. Both snow reports byte-identical.
- Chinook bundle (at f8b18e6e): only `normal`'s digest (its routed and balance window means identical), `daily` (balance rows at Maxan, Naver and Swift up to 10 % at Naver; Gosnell's balance rows unchanged; every routed value identical, the routed part md5s changed where the part's picks moved) and `provenance` differ.
- The segment data script refuses an uncommitted article (it runs the committed recipe): the article's edits go in before the three Phase 3 bundles, which are rebuilt together at that HEAD.
- Phase 3 bundles at 751f81bf (2026-12-15): every published check 0 differing; both data bundles name run 042b51cc4a, build a1f0a66c, one read date. Identical to the committed bundles: `gauges` except `wb_mm`, the routed rows of `segments` (78) and `segments_daily` (2,190), `skill$obs` and `skill$routed_mm`. Moved: `skill$mod`/`err_pct`, picks (routed 3,213,337 → 3,219,925, balance 1,319,506 → 1,312,918, far-low 163,700 → 157,112), BULK recipe (balance 813 → 793), provenance (adds `gate_mae` 30.57/30.69/17.80/21.52, `zone_band_km` 20). The map script's second run left its file untouched.
- Articles rendered against a scratch install of the branch (not the shared library) and against `main`'s, text diffed: segment-discharge moves only the band clause, the limits bullet, and numbers (routed closer at 176 of 283, MAE 27.3 / 27.5 %, NSE 0.83 / 0.82, monthly −4 % (Sep) to +8 % / +7 % (Apr), zone 24 94 %, the timing-window balance columns, routed share 66 %, the build read); every sentence still holds. Words up to "Software and citation" +22 against `main` (about 1,799 of 2,000). flow-change-sparse-gauges moves only the digest (7282f2f) and the commit. The README figure redrawn: alt text and caption hold. `devtools::test(filter = "vignette_data")`: 18, 0 failed.
- Channel-scale pilot (not rerun; its report read the build before blending, parts d554e3aa): the balance's month-0 flow at its six sites from the live build (read 2026-12-15), against the report: headwater 0.13 → 0.13, Salmon 33.60 → 33.85, Quesnel 104.99 → 105.00, confluence 9.13 → 9.32, Hope 2,701.66 → 2,671.77, Lillooet 86.95 → 88.43 m³/s; five of six moved, routed unchanged at all six.
- Gauge comparison (`scripts/gauge_monthly_compare.R` on the new monthly bundle): 368 lines moved, all the balance's side or the provenance line; every routed column and every check's verdict (#67's checks 1–3) unchanged. Balance median monthly error on the 283 shared gauges now −4.2 (Sep) to +8.1 (Apr).
- WALLY (`scripts/wally_compare.R`, twice, byte-identical, no fetch): only the balance's columns move; median zone R² 60 % over 25 classes and 1 of 25 classes at or above WALLY's unchanged; RMSE/STEYX median 2.16 → 2.09; province R² 87 → 88 %, RMSE 12.5 → 11.9 l/s/km². No registered verdict moved on this fit anywhere in Phase 5.
- `scripts/pcic_coverage.R` refuses an uncommitted `data/checks/` (vd_commit): its first run stopped on the gauge report; rerun after committing.
- Coverage report (rerun at 36aee2bc): only provenance, the two corrected lines and each group's balance MAE (last column) moved; every class, share and summary count unchanged. The map redrawn from the new table is byte-identical, so `research/pcic_coverage.png` is not committed.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `segment_vignette_data.R`: "commit vignettes/segment-discharge.Rmd first: its recipe is run" | Commit the article before the bundles; rebuild all three at the new HEAD |
