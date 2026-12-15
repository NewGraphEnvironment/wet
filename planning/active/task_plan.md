# Task: Backlog move 34: Diagnostics and article bundles on the blended build (#291)

**If we do it:** the diagnostics `research/` cites, the article bundles and the site and group reports read the fit and the build move 28 ships, with zone-line blending, so every number a reader sees is the product as published. **If we never do:** the bundle scripts refuse to run against the live build, the articles keep quoting the build before blending, and the research statements built on the diagnostics keep describing a fit that no longer ships.

Members: #284 (batch 40: bundles, site and group reports) and #285 (batch 39: diagnostics). One PR. Both were read free on 2026-12-15. Planned for a cheaper model to build: each phase says what to run, what must hold and what to do when it does not.

## State when planned (2026-12-15, measured; details in `findings.md`)

- The blended build is live: wet a1f0a66c, parts digest `7282f2f303c3cdaa9e08cb494e5a7bd1`, 512 parts. The tracked publish report names it, with all 512 parts identical.
- The blended fit is province run `042b51cc4a`, scoring md5 `df3280b5...` (unchanged by the refit). It is complete only on the machine with the full province run, in move 28's worktree there (`data/wb/042b51cc4a`). The machine that holds the reduced bundle and the diagnostics' caches ("the bundle machine", where this plan builds) still has the fit before blending, `768876badf`, in its shared `data/wb`.
- Between the two fits, no accepted station changes dominant zone, and at the 315 calibration gauges observed runoff, raw P − AET, the held-out regression shares of every specification and the held-out donor shares are identical. Only the adjusted annual balance moves. So the term check's verdicts and the snow predictors' share NSE cannot move; the small-basin, licensed-use and WALLY numbers can.
- The segment-discharge article's chunks, run on the blended build's values in a scratch copy, fail one check only: `isFALSE(ps$gate_pass)` in its limits.

## Decided at the gate

No plan gate was held in this session: the plan is parked for the coordinator's plan gate. What follows was decided in the plan (mechanism), each with its reason.

- **The worktree gets its own `data/`; the shared `data/wb` is not swapped here.** Another move in flight reads run `768876badf` from the shared directory, and `wb_key_dir()` refuses two complete runs. The swap is owed after the merge.
- **The small-basin and licensed-use checks rerun under a dated amendment that moves only the baseline medians or MAEs they assert**, keyed by province run so the fit before blending still reproduces. No threshold or test changes; the small-basin rule's one stop condition, that the fit reproduces four stated medians, now takes them by run. The new baselines: small +1.9 % raw and +16.5 % adjusted, larger −15.1 % and −6.4 %; dry zones 43.5 %, zone 24 93.7 %, all gauges 27.5 %. All but the larger gauges' pair are printed, or follow from zone rows printed, in `data/checks/wb_validation_20260717.txt` (lines 63, 74, 91, 93, 99, 100, 106), made before this plan; the larger pair comes from the stored held-out scores alone.
- **The term check reruns as registered, its script unedited.** Its ECCC cache is keyed on the script's md5, so an edit would download again, and `scripts/wb_small_basin.R` needs its cache made from this fit.
- **WALLY's comparison reruns as it stands**, after the monthly bundle.
- **`scripts/wb_share_snow.R` stays as #16's record of the fit it read.** Its guard asks whether adding the snow layers moved the annual balance, a question answered once; on a refit whose annual moves by design it has no meaning. The refit's own decision is in the validation report (0.8558 → 0.8735, kept), and the shares it compares are identical on both fits.
- **Of the three reports: the monthly gauge comparison and the coverage report rerun; the channel-scale pilot is named as the record of the build it read.** The pilot's rules compare PCIC with PCIC and with the gauges, so no verdict reads the balance. Only one column at six sites does. A cache miss in a rerun would send a request to PCIC, and how PCIC's paths are read is settled when moves 24 and 25 are planned, not here. `data/checks/scenario_basis_20260717.txt` is a record too: it reads observed flow, area and routed PCIC from the monthly bundle, and none of them moves.
- **The article's word cap stays 2,000** (1,777 words now). The gate sentence is rewritten, not added to.
- **The README is in scope**, though neither member lists it: its example prints the balance's months at Quick as they were before the donor shares (#102), so it was already stale on the last build (May 220 in the README, 280 there, 281 now), and its map is drawn from `segment_map.rds`.
- **`research/discharge_publish.md` is in scope**: it still says the blended build is "not yet live".
- **Split out, each filed as its own issue naming move 34 and placed nowhere in `planning/backlog.md`:** (a) the two wording edits in hashed files, for the next province run and rescore; (b) the station regulation statuses, whose rule takes 10 % of the published `pick` flow and whose report names the old build's digest.
- **The runoff products report is not here** (#285's comment): #297 rebuilds it and carries the whole ask in its own body.

## Phase 1: A worktree that reads the blended fit

Run on the bundle machine, in this branch's worktree. Environment for every R run below unless it says otherwise: `WET_HYDAT_RELEASE=20260717 WET_FWAPG_COMMIT=5d50cc1 WET_PGHOST=127.0.0.1`. `scripts/departure_site.R` alone connects through libpq's `PG*`, which are set on this machine; `WET_PCIC_YEARS` stays unset, since the package cache holds all 62 years. Logs go to `data/logs/291/`, each ending in an `EXIT=<n>` line.

- [x] Build the worktree's `data/` (every entry gitignored; `data/basin` and `data/checks` are tracked and stay). Links to the main checkout for what is only read: `hydz`, `pcic`, `snow`, `wally`, `wb_small_basin`. Copies for what a script writes into: `wb_term` (the files keyed `114b40232c` and `174d11f64d`), `gauge_div`, `departure`, `pcic_coverage`. Leave `WET_DATA_ROOT` unset, so `data/` is the root
- [x] Make `data/wb/` here, not a link: `stations_20260717.rds` and `042b51cc4a/`, cut read-only from the full run: `upstream/*.rds` filtered to the 335 watersheds of the shared reduced bundle plus `_complete`, `zone_dist.txt`, and `fit_20260717/` with `fits.rds`, `cv_aet-cfu.rds`, `aet_winner.txt`, `pooled_variant.txt`, `pooled_test.txt`, `shape_daily.rds`, `cv_shape_daily.rds` and `output/{100,400}.parquet` at month 0. Every file copied whole has the source's md5; `output/` month 0 equals the source's rows
- [x] The bundle is right: sourcing `scripts/wb_cv_lib.R` gives 315 calibration gauges in run `042b51cc4a`, `shipped_heldout()` accepts the fit, `fits.rds$gate_arm` is `headwater` and `code_md5` equals `score_code_md5`
- [x] The live build's guards pass: `vd_published("20260717")` (the tracked publish report names a1f0a66c, 512 of 512 parts), `vd_segment_report()` and `vd_routed_check()`. A refusal here stops the move: report it. A bare `DBI::dbConnect(RPostgres::Postgres(), connect_timeout = 10)` also answers, for the site scripts

## Phase 2: Gosnell's reports and the comparison article (batch 40)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 291 291-backlog-move-34-diagnostics-and-article --batch 40` (`T` from `soul_published_tree`, as `/planning-init` step 2 sets it). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop
- [x] `Rscript scripts/departure_site.R gosnell` (both window sets), then `Rscript scripts/departure_site_snow.R gosnell`. Do not edit either script: the bundle refuses series made by another version, and the other sites' series are the current scripts'
- [x] Diff the four reports against `HEAD`, every moved line attributed. Expected: the build digest, the balance's lines for the mouth segment, and the parts' md5s. The normal itself is routed PCIC (`pick`) and must not move: 34.4 and 8.7 m³/s under the Bulkley windows, 24.0 and 5.3 under the Morice's. The normal's error at the box gauges moves only where a gauge's `pick` did. The snow reports should come back byte-identical. Anything else is looked into before going on. Commit the reports
- [x] `Rscript data-raw/chinook_sites_data.R`; compare the new bundle with the committed one element by element: only `daily` (the balance's rows and part md5s), `normal`'s digest and error, and `provenance` may differ. Commit it
- [x] Render `vignettes/articles/flow-change-sparse-gauges.Rmd` from the installed branch and read every Gosnell sentence against the bundle. Expected: only the build digest printed under "Software and citation" moves. `chinook_sites_map.rds` is untouched (it draws gauges, which do not move)

## Phase 3: The segment and monthly bundles, the article and the README (batch 40)

- [x] Before building: the same member check as Phase 2, `--batch 40`
- [x] First, in `data-raw/segment_vignette_data.R`: put into `provenance` the gate's four MAEs (headwater and nested, adjusted and raw), computed from the stored scores and held to the tracked validation report at the two decimals it prints for the headwater pair, and the blending band's width (`wet:::wet_zone_band_km`, after `wb_zone_check(key_dir)`). Commit
- [x] At one HEAD, on one day, committing only after all three (the article refuses bundles read on different dates): `data-raw/segment_vignette_map.R`, `data-raw/segment_vignette_data.R`, `data-raw/monthly_vignette_data.R`. Every guard passes; each `published_check` has 0 differing; the group recipe returns BULK's picks; both data bundles name run `042b51cc4a`, build a1f0a66c and one read date
- [x] Compare each new bundle with the committed one. `gauges`' `obs_mm` and `routed_mm`, the routed rows of `segments` and `segments_daily`, `skill$obs` and `skill$routed_mm` are `identical()` to the old; the balance's values, the picks and provenance move. Run the segment map script a second time: it must leave its file untouched. Commit the three
- [x] `vignettes/segment-discharge.Rmd`, the limits check: it must hold `keep_adjust`, `gate_pass` TRUE and `gate_arm` `"headwater"`, and the comment above it says so. Rewrite its bullet: on headwater basins the adjustment beats raw precipitation less evapotranspiration by little (the numbers from the bundle: 30.6 against 30.7 %), on nested ones by more (17.8 against 21.5 %), and zones with too few gauges for their own adjustment get none. The check also asserts what the sentence says: adjusted below raw at headwater gauges, and a larger gain at nested ones. No "margin", no word on which arm of a rule decided
- [x] The same article, "Open water balance": one clause saying each zone's adjustment fades into the next across a band at the zone line, with the width from the bundle and a check on it
- [x] Read every sentence of "How good it is", "Flow in a timing window" and "Limits" against the new numbers, not only the checks. From the scratch run: routed is closer at 176 of 283 gauges (170 before), the balance's yearly mean absolute error is 27.3 % on those gauges and 27.5 % on all 315, zone 24 is 93.7 %, and the monthly range is −4 % (Sep) to +8 % (Apr) on the shared gauges. Word count under 2,000
- [x] README: run its example as written and paste the real output; `Rscript data-raw/readme_figure.R`; look at the PNG at its published width and hold the alt text and caption to it
- [x] `devtools::test(filter = "vignette_data")`; render the article from the installed branch. Commit the article, the README and the figure

## Phase 4: The reports that read the build (batch 40)

- [x] Before building: the same member check as Phase 2, `--batch 40`
- [x] `scripts/gauge_monthly_compare.R` (needs Phase 3 committed): its gauge table equals the new bundle's. Diff against the old report: observed and routed lines identical, so #67's check 1 and routed's side of every table stand. Checks 2 and 3 read the balance's share NSE, which did not move, so their verdicts must not either. Commit
- [x] `git fetch` and merge `origin/main` before touching `scripts/pcic_coverage.R`: an open pull request (#324) edits its header comment. Rerun nothing for it: no number moves
- [x] `scripts/pcic_coverage.R`: first correct the two lines that say no report scores TerraClimate's runoff or the isolines (`runoff_products_compare` does since #243); the GEOGLOWS line stays true until #297. Commit, then run. Routed shares, classes and the summary counts are unchanged; picks and the balance's MAE move. Then `scripts/pcic_coverage_map.R`: look at the PNG, and commit it only if it changed
- [x] The channel-scale pilot's report is not rerun or edited. Read the balance's month-0 flow at its six sites from the live build and note in `findings.md` which of the six moved, for the research file's table
- [x] Group rebuilds, on the machine with the full province run: push the branch; add a detached worktree there at its tip; link its `data/wb` to the directory holding `042b51cc4a`; run `WET_WB_RESAMPLE=1 Rscript scripts/segment_group.R BULK`, then `SALR`. Each report says `resampled: identical()`, 0 rows on one side only and 0 differing rows. This is the sampler copy's first run since #266 edited it, so a failure is a finding: attribute it (the copy, terra, or the run) before anything else is built on it. Then one deliberate break (`WET_GROUP_DROP=MORR`, whose report goes to the logs) to show the comparison still fails when it should. Copy the two reports back and commit
- [x] On the bundle machine: `WET_GROUP_FROM=published Rscript scripts/segment_group.R BULK`, 0 differing rows. Commit the report

## Phase 5: The diagnostics on the blended fit (batch 39)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 291 291-backlog-move-34-diagnostics-and-article --batch 39` (`T` as above). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop
- [x] For each of the five scripts, write into `findings.md` the research sentences that rest on it, with their dates, before running anything
- [x] **Amendments, in one commit of their own before either check runs.** `scripts/wb_small_basin.R`: Amendment 4, dated, at the end of the header's amendments, and `known` taken by `basename(key_dir)` (both runs' medians; any other run stops). Keep `known` and `got` one assignment each: the zone-candidates script takes them by name and counts them. `scripts/wb_gauge_diversion.R`: the dated amendment goes beside the baseline check near line 389, not in the header, because `scripts/station_regulation_lib.R` cites that file's earlier lines by number; the three baseline MAEs by province run in the same way. Each amendment states the new baselines and where each is printed, that they were known before the check ran on this fit, that the stop condition alone changed, and the verdicts as registered on `768876badf` (small basins: A concentrated, B undecided, C compensating; licensed use: not gauge side). On any run but `768876badf` the small-basin report's title and its "Reproduced before any check (registered, known before the rule)" line name Amendment 4 and its date instead, because the new medians were neither registered nor known before the rule; on `768876badf` the printed text does not change
- [x] The amendments change nothing on the fit before blending: in a second worktree whose `data/wb` links to the shared bundle, both amended scripts reproduce their verdicts and numbers there (`wb_small_basin` its tracked report line for line, apart from the commit or run it names). The licensed-use report was made on an older run (`962a9cc2c4`), so its provenance line differs. That worktree's `data/` holds links to the main checkout's `wb`, `hydz` and `wb_small_basin`, and its own copies of `gauge_div` and `wb_term`, the latter with `diagnose_20260717.rds` as the main checkout has it. Without the zones zip under `hydz` the ECCC cache key changes and the script stops, telling you to rerun the term check: never rerun it there, since it would download
- [x] `scripts/wb_term_diagnose.R`, unedited. Before it starts, check that `pcic_upstream_{100,200,300}_114b40232c.rds` and `eccc_climr_174d11f64d.rds` are in `data/wb_term/`: a miss would send requests to PCIC, so stop instead. Expected: every zone's verdict line identical, and only the provenance line and the dry zones' "held-out error" lines move. Any other moved line stops the phase
- [x] `scripts/wb_small_basin.R` (it reads the cache the line above just wrote), twice, byte-identical
- [x] `scripts/wb_gauge_diversion.R`, twice, byte-identical; the licence snapshot is still `9adbffe764`
- [x] `scripts/wally_compare.R` (needs Phase 3's monthly bundle committed), twice, byte-identical. No fetch: all five of its files are cached
- [x] If a registered verdict moves on this fit: the report stands as it ran, `research/` states both fits' verdicts, and nothing is built on it. A small-basin check B that reads "traits explain" makes the trait regression a candidate again, which is an issue to file, not work for this move
- [x] `scripts/wb_share_snow.R`: a header note, code untouched, saying it is #16's record, which fit its report describes, and why it refuses a refit. Re-measure that `cv_shares` is identical between the two fits and put that in `findings.md`
- [x] File the two split issues (#334 wording, #335 regulation), reading each file first. (a) The share described as falling linearly in `R/wet_zone_soft.R`'s header and `scripts/wb_province.R`'s (it is the weight that does), and `zp<k>` in `R/wet_wb_fit.R`, to ride the next province run and rescore. (b) The station regulation statuses against the blended build

## Phase 6: The research files and CLAUDE.md

- [x] Write `planning/active/claims.md`: every sentence in the files below that rests on a report this move reran, its old figure, its new one, and the report line it is read from. Edit from that list, and end the review on it
- [x] `research/monthly_error.md`: header, "The answer", "By region and season" (the balance's bullets), "By basin size" and its table, the Fraser table's balance column. All on the blended fit; the slope-and-solar trait line keeps its own fit and says so (its script is a record at a tag)
- [x] `research/water_balance_method.md`, section 0: the list of reports not rerun (line 11), "Monthly shares" (the table stays the fit before blending and says why), "The dry interior" with "Small basins", "Follow-ups". The acceptance numbers for a precipitation correction (line 296) are a rule fixed in #45's findings: leave them, and say which fit they were set on
- [x] `research/wally.md`, `research/segment_group.md`, `research/chinook_sites.md` ("Gosnell's normal"), `research/pcic_scenarios.md` (the sentence saying the coverage script still prints two stale lines goes), `research/pcic_channel_scale.md` (the balance column names the build it was read from)
- [x] `research/discharge_publish.md`: "What is published now" becomes the blended build (a1f0a66c, built 2026-12-04/05, uploaded and verified 2026-12-15), "Built, not yet live" folds into it, and each later "not yet live" goes. Figures from the live manifest, read on the day
- [x] `research/README.md` rows; `CLAUDE.md`'s lines on these scripts, the bundles and the article; a `NEWS.md` bullet under the development heading, no version changed
- [x] Enumerate what is left: `grep -rnE '768876badf|a0318b7|d554e3aa|before blending|not yet live|#284|#285|14\.3|\+14 %|−6\.7|21\.0 points|\+10 %|42\.8|92\.8'` over `research/`, `CLAUDE.md`, `README.md`, `vignettes/`, `scripts/`, `data-raw/`, each hit marked as a record or fixed. `claims.md` is the complete list; this grep is the backstop for what it missed

## Phase 7: Verify, review, archive

- [x] `devtools::test()` (failed and errors counted, no new skips), `lintr` per file against `origin/main`, `devtools::document()` with no diff, `pkgdown::check_pkgdown()`
- [x] Install the branch, build both articles with pkgdown, and diff the rendered text and attributes against `main`'s: only intended sentences and numbers differ. Offer the rendered segment-discharge article in a form that opens on a phone
- [x] `git fetch` and merge `origin/main`. In flight on 2026-12-15 and editing this move's files: move 37 (`CLAUDE.md`, `research/README.md`), PR #324 (`CLAUDE.md`, `research/README.md`, `scripts/pcic_coverage.R`), PR #290 (`CLAUDE.md`, `NEWS.md`, `research/discharge_publish.md`), PR #327 (`CLAUDE.md`, `tests/testthat/test-vignette_data.R`). Rerun the tests if it brings code
- [x] `/code-check branch`, at least three rounds, ending on `claims.md` and Phase 6's enumeration (five rounds, ended by enumeration: `review-verdict.md`)
- [ ] Tick #284's and #285's bodies item by item. #285's runoff products line stays unticked there and in #297, which does it. The PR body closes #291, #284 and #285, carries `Bump: patch`, and says what moved in a table
- [ ] `/planning-archive`

## Owed at the end (reported, done after merge)

- [ ] On the bundle machine: set the old run aside in the shared `data/wb` as `_pre267/768876badf`, as #297's body expects, and move this worktree's `042b51cc4a` bundle in, once no session there is reading the old one. Copy back the refreshed `wb_term`, `gauge_div`, `departure` and `pcic_coverage` files without overwriting: the old `diagnose_20260717.rds`, `gauges_20260717.rds`, Gosnell series and coverage table go beside the run set aside. Move `data/logs/291/` into the main checkout before the worktree is removed, and remove Phase 5's second worktree
- [ ] On the machine with the full province run: remove this move's worktree. Move 28's own swap there is still owed and is not this move's

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **Bundles:** each script's own guards against the live build, the tracked publish, segment, routed and daily reports and fwapg; and the old-against-new comparison, where everything the refit did not touch must be `identical()`.
- **Diagnostics:** the amended scripts reproduce the fit before blending, then run twice on the blended fit to the byte. The term check's verdict lines are known in advance not to move.
- **Group rebuilds:** `identical()` resampling, 0 differing rows, and a deliberate break that is caught.
- **Documents:** `claims.md`, one row per sentence, and the final enumeration.
