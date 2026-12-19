# Findings — Backlog move 40: GEOGLOWS scored at the gauges, the terra wording and the prior-art re-read (#299)

## Issue context

**If we do it:** GEOGLOWS v2's flow is scored at the calibration gauges beside the other runoff products in one report rebuilt on the blended fit, the terra wording says what was measured, and `research/runoff_prior_art.md` is re-read. **If we never do:** the crosswalk move 29's first pull request built is never used, and the runoff products report stays on the fit before blending.

Order: `planning/backlog.md`, move 40. Run `/planning-init <this issue>`: one phase, one PR. Its work is written in the member's body (the plan's remaining phases, from move 29's plan gate), and its plan and review record are in move 29's archive once that move's first pull request merges. It starts once moves 29, 34, 36, 37 and 38 have merged: move 29 builds the crosswalk and registers the amendment; move 34 rebuilds `inst/vignette-data/monthly_values.rds`, which the report holds to the fit's held-out annual; moves 36, 37 and 38 edit `CLAUDE.md` and `research/README.md` first (the owner's order, 2026-12-06). Moves 25 and 33 wait on this move.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 40, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 46: GEOGLOWS scored at the gauges, the terra wording, and the prior-art re-read

**Why here:** one runoff products rebuild on the blended fit serves all three of batch 33's members, which the member's pull request closes (#244, #258, #265), and reads #285's ask for that report's research statement and its date. Split from move 29 (its plan gate decided two pull requests), so it joins a move other than that one.

**Touches:** `scripts/runoff_products_compare.R`, `research/runoff_products.md`, `research/runoff_prior_art.md`, `research/README.md`, `research/pcic_scenarios.md`, `research/water_balance_method.md`, `CLAUDE.md`, `data/checks/runoff_products_compare_20260717.txt`

**Decided at the gate:** the plan in the member's body and in move 29's archive; any edit to the registered amendment after the first GEOGLOWS discharge value is read is a dated Amendment 2.

| issue | title |
|---|---|
| #297 | Backlog move 29, second PR: GEOGLOWS scored at the gauges, the terra wording and the prior-art re-read |


## Member #297

**If we do it:** GEOGLOWS v2's flow is scored at the calibration gauges beside TerraClimate, the isolines, the held-out balance and routed PCIC, in one runoff products report rebuilt on the blended fit; the terra wording says what was measured; and `research/runoff_prior_art.md` is re-read. **If we never do:** the crosswalk that the first PR built (`data/checks/geoglows_crosswalk_20260717.txt`) is never used, and the runoff products report stays on the fit before blending.

This is the second piece of backlog move 29 (#267), filed by its first PR as decided at #267's plan gate (two PRs). Placed nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it.

## What the first PR left

- Amendment 1 to `scripts/runoff_products_rule.R` is registered, and was re-registered before any discharge value was read; the last registration is the commit `scripts/geoglows_crosswalk.R` names as `amend_commit`. Any edit to it after the first GEOGLOWS discharge value is read is a dated Amendment 2.
- `scripts/geoglows_crosswalk.R` and its report: 217 of 315 calibration gauges matched to a reach, 89 with candidates and none within 10 % of the FWA area, 9 with no reach within 1 km. The table sits in the untracked cache, named by its canonical text md5 in the report. The area ratio runs by region: about 0.86 in the Peace (07E, 07F) and about 1.15 to 1.18 in the Stikine and Nass (08C, 08D). The compare report should state this, and `research/runoff_products.md` too.
- `scripts/runoff_products_compare.R` is untouched, so it refuses the amended rule file until its `rule_commit` moves.
- The plan's remaining phases and the review record are in the first PR's archive, `planning/archive/2026-12-issue-267-geoglows-crosswalk/`.

## The work (the plan's Phases 1, 2 and 5 to 7)

- **Before the rebuild:** move 34 (#291) has merged, and the bundle is the blended fit's by a direct read; `WET_DATA_ROOT` names the main checkout's `data/`, with the blended fit's reduced bundle in the shared `data/wb` and `768876badf` set aside as `_pre267`.
- **The terra wording (#258):** re-measure terra's exact extract on EPSG:3005 against the `"local"` label (50 SALR polygons; 250 m, 1 km and 4 km cells; terra 1.9.50), then reword `sample_group()`'s comment, `research/runoff_products.md` and the `CLAUDE.md` bullet, and grep for other copies.
- **GEOGLOWS scored (#244):** in `scripts/runoff_products_compare.R`:
  - move `rule_commit` to the amendment's commit, assert the byte prefix against a5e867c, and add the sanity line for the TerraClimate and isoline verdicts;
  - load the rule through `sys.source()` into a base-parented environment;
  - read the crosswalk table, held to its report's text md5 and gauges md5;
  - fetch the yearly store's Q chunks for the matched reaches through the logged `fetch()` (`logs/267/geoglows_fetch.tsv`). As the amendment's Provenance clause requires, every object the run reads from either store is fetched in that run, none read from an earlier copy, and every check that reads no discharge passes, with every Q chunk fetched, before any Q value is decoded;
  - after the last Q chunk of either store and before decoding, fetch the yearly `.zmetadata`, the river_id chunks and the daily river_id again; stop unless they equal the first fetch and the crosswalk report;
  - stop unless `cal`'s station numbers, `area_km2` and HYDAT lon/lat equal the crosswalk table's columns (the table was built on province run 768876badf; the scoring runs on the blended fit);
  - run the plumbing check against `daily.zarr`;
  - add GEOGLOWS to the report's sections, with the unmatched gauges by zone and the attribution;
  - run twice and `cmp` the two reports.
- **Research files (#244, #258, #285's ask):** `research/runoff_products.md` re-read against the rebuilt report, with a GEOGLOWS section and its disagreement-log rows; `research/README.md`, `research/pcic_scenarios.md:38` and `research/water_balance_method.md:11`; `CLAUDE.md` bullets for both scripts. The GEOGLOWS section also says the bucket's streams files (`hydrography/vpu=<n>/streams_<n>.gpkg`) declare EPSG:3857 while its unit boundaries declare EPSG:4326.
- **The prior-art re-read (#265):** each [S] claim in `research/runoff_prior_art.md` against its source, each [I] against what wet now measures, revised in place.

Closes #244, #258 and #265 when it merges; #285 gets a comment with its link.



## Read while planning (2026-12-19)

- Moves 29, 34, 36, 37, 38 and 39 merged (#267, #291, #293, #294, #295, #296 closed). #244, #258, #265 open; #285 closed.
- `inst/vignette-data/monthly_values.rds`: provenance province run `042b51cc4a`, built 2026-12-15; 315 gauges at month 0, 283 where routed PCIC carries at least a fifth of observed flow.
- This machine's shared `data/wb` holds one complete run, `768876badf`; move 34's reduced cut of `042b51cc4a` (fit directory without `aet_decision.txt` or `adjust_override.txt`, upstream cut, `stations_20260717.rds`) is in another worktree's `data/wb`.
- terra 1.9.50 links GDAL 3.13.0, whose Zarr driver lists blosc with lz4 and zstd; sf links GDAL 3.8.5.
- The daily store's Q shape as move 29 read it, 31,746 days from 1940-01-01, runs to 2026-11-30 and its first time chunk (31,047 days) to 2024-12-31: the store is being extended.
- The current report (`data/checks/runoff_products_compare_20260717.txt`) names the fit by scoring md5 and bundle md5, not by province run; Amendment 1 asks for both.
- `scripts/pcic_coverage.R:258` prints "GEOGLOWS v2: no report scores it yet" into `data/checks/pcic_coverage_20260717.txt:33`.
- The upstream draft on terra's per-polygon cost that #258's body names is open.

## Phase 1 (2026-12-19)

- Batch 46's member read FREE before building. The worktree's `data/wb` is move 34's reduced cut of `042b51cc4a` (36 files, md5s equal to the source's); a direct read gives `code_md5` = `score_code_md5` (df3280b5), 315 gauges at month 0, `wb_mm` = `cv_ann`, 283 shared gauges.
- Probe (logged to `logs/299/probe_fetch.tsv`, no Q chunk): the yearly `.zmetadata` is 4caa3f39, the crosswalk report's. The daily Q is [31747, 6838900] in chunks of 31047 x 50, blosc zstd, shuffle -1; its time runs to 2026-12-01.
- **The plan's zstd proof did not hold as written:** the daily `time` is blosc lz4, so decoding it proves nothing about Q's zstd. Proved instead on a synthetic store with Q's compressor object (zstd, shuffle -1): a window decodes to the source's values exactly.
- **GDAL 3.13.0's `gdalmdimtranslate` exits 0 when a chunk fails to decompress** and leaves netCDF's default fill (9.97e36) there, which is not the store's NaN fill, so the rule's missing-value test would take it as a discharge. `decode()` stops on any output but the progress bar; a test corrupts a chunk and sees it stop.
- Guards seen to stop, no Q fetched: the rule file with a byte appended (Amendment 1's message) and with its first line edited (the byte-prefix message), both from the script; a `river_id` chunk altered in the second fetch (from a rehearsal copy of the script); the table's text md5, gauges md5, one area, longitude or latitude moved by 1e-12 of itself, a gauge dropped, and an expected md5 altered (`tests/testthat/test-runoff_products_geoglows.R`).
- A rehearsal of the whole script in a scratch worktree, with Q's fetch and read replaced by made-up values, ran to the report before any discharge was read. Against the first report, each gauge's observed, routed, TerraClimate and isoline values are identical; 260 gauges' balance errors moved with blending; no gauge changed zone.

## terra's exact extract, re-measured (#258, 2026-12-19)

`terra::extract(exact = TRUE)`, terra 1.9.50 (GDAL 3.13.0), the first 50 SALR fundamental watersheds by id (median 0.13 km2, largest 0.70 km2), EPSG:3005 against the same raster and polygons labelled `"local"`; medians of 5 runs, on a 10-core machine other work was loading (load average about 9.5). On lon/lat at 0.01 degrees: 0.28 ms per polygon.

| cell | cells per polygon | projected, ms per polygon (range) | `"local"`, ms per polygon | speed-up | largest fraction difference |
|---|---|---|---|---|---|
| 10 m | 1,919 | 129 (110-141) | 38.4 | 3.4 | 3.0e-6 |
| 25 m | 348 | 68 (68-72) | 10.7 | 6.4 | 4.8e-7 |
| 50 m | 104 | 70 (64-74) | 3.4 | 20 | 1.3e-7 |
| 100 m | 35 | 76 (71-83) | 1.3 | 57 | 5.2e-8 |
| 250 m | 10 | 67 (62-74) | 0.74 | 90 | 7.2e-8 |
| 1 km | 2.8 | 78 (73-81) | 0.44 | 177 | 1.1e-7 |
| 4 km | 1.2 | 73 (72-74) | 0.40 | 183 | 8.6e-9 |

- Projected less `"local"` is 57 to 91 ms per polygon at every cell size, so the projected path costs a near-fixed amount per polygon on top of the work per cell. It scales with the number of polygons (1 km: 0.75, 1.78 and 3.39 s for 10, 25 and 50) and hardly with their size (250 m: 0.62 s for the 10 smallest, 0.74 s for the 10 largest), nor with the raster's extent (3.6 s for the 50 on the province-wide 1 km grid, 0.047 s `"local"`).
- The speed-up therefore depends on cells per polygon. The cause is not established: the script times calls, and on an equal-area grid the fractions agree either way.

<details><summary>The timing script (repeated with cells of 10, 25, 50 and 100 m)</summary>

```r
# #258: terra::extract(exact = TRUE), projected CRS against the "local" label against lon/lat
suppressMessages(devtools::load_all(quiet = TRUE))
conn <- DBI::dbConnect(RPostgres::Postgres(), host = "127.0.0.1", port = 5432, dbname = "fwapg", user = "postgres",
                       password = "postgres", connect_timeout = 10)
p <- wet_ws_geom(conn, "SALR"); DBI::dbDisconnect(conn)
p <- p[order(p$watershed_feature_id), ][1:50, ]
cat("terra", as.character(packageVersion("terra")), "GDAL", terra::gdal(), "polygons", nrow(p), "median km2",
    median(terra::expanse(p)) / 1e6, "range", range(terra::expanse(p)) / 1e6, "\n")
relabel <- function(x) { x <- terra::deepcopy(x); terra::crs(x) <- "local"; x }
grid <- function(v, res) {
  r <- terra::rast(terra::align(terra::ext(v) + 4 * res, res), resolution = res, crs = terra::crs(v))
  terra::values(r) <- seq_len(terra::ncell(r)); r
}
tm <- function(r, v, n = 5) { t <- replicate(n, { gc(FALSE); system.time(terra::extract(r, v, exact = TRUE))[["elapsed"]] }); t }
invisible(terra::extract(grid(p, 1000), p[1, ], exact = TRUE))   # warm up
pl <- relabel(p)
out <- NULL
for (res in c(250, 1000, 4000)) {
  r <- grid(p, res); rl <- relabel(r)
  a <- terra::extract(r, p, exact = TRUE); b <- terra::extract(rl, pl, exact = TRUE)
  same <- nrow(a) == nrow(b) && all(a$ID == b$ID) && all(a[[2]] == b[[2]])
  ta <- tm(r, p); tb <- tm(rl, pl)
  out <- rbind(out, data.frame(cell_m = res, rows = nrow(a), cells_per_poly = nrow(a) / 50, proj_ms_poly = 1000 * median(ta) / 50,
    proj_lo = 1000 * min(ta) / 50, proj_hi = 1000 * max(ta) / 50, local_ms_poly = 1000 * median(tb) / 50,
    speedup = median(ta) / median(tb), same_cells = same, max_frac_diff = if (same) max(abs(a$fraction - b$fraction)) else NA))
}
g <- terra::project(p, "EPSG:4326"); rg <- grid(g, 0.01)
tg <- tm(rg, g); cat("lon/lat 0.01 deg: ms per polygon", 1000 * median(tg) / 50, "rows", nrow(terra::extract(rg, g, exact = TRUE)), "\n")
print(out, digits = 4, row.names = FALSE)
r <- grid(p, 1000)
cat("by polygon count at 1 km (projected), s:", sapply(c(10, 25, 50), function(n) median(tm(r, p[1:n, ], 3))), "\n")
o <- order(terra::expanse(p)); cat("smallest 10 / largest 10 polygons at 250 m, s:", median(tm(grid(p, 250), p[o[1:10], ], 3)), median(tm(grid(p, 250), p[o[41:50], ], 3)), "\n")
big <- terra::rast("<WET_DATA_ROOT>/runoff_products/isolines_2197094c35.tif")[[1]]
cat("on the province-wide 1 km isoline grid, s for 50:", median(tm(big, p, 3)), " local:", median(tm(relabel(big), pl, 3)), "\n")
```

</details>

## The prior-art file, claim by claim (#265, sources read 2026-12-19 unless a date is given)

Kept: the source says it as the file did. Revised: the source or a measurement changed the text. Measured: `wet` has since measured it, and the file points to where.

| Claim | Source read | Verdict |
|---|---|---|
| Chapman's ET is CGIAR's, adjusted by land cover (Table 3); 600 m grid | the paper's PDF | kept |
| 45 stations, unregulated, at least 5 years; leave-one-out after Moore et al. (2011); MAE 16 %, 78 % within 20 %, monthly NSE 0.92 | the paper's PDF | kept; our LOO and blocked scores added |
| PCIC channel-scale: "Coast + Fraser now" | `pcic_hydrology.md` | revised: all four domains listed by 2026-11-23; scored and used |
| PCIC gridded VIC-GL | `pcic_hydrology.md` | kept; scored |
| climr's mosaic from 1981-2010 climatologies at 2.5 km, documented as 1961-1990 | climr's mosaic article, `downscale.R`; `downscale()` at one point | kept; resolved: the returned row is labelled 1961_1990 and wet takes it so |
| BC Water Tool's results per fundamental watershed | the ERD script | kept; estimates not released (#245) |
| climr not on CRAN; 0.2.2; Apache 2.0; last push | CRAN (404), DESCRIPTION, GitHub's API | kept; last push revised to 2026-11-03 |
| climr's access, `pre_cache()`, reference maps, the one normal period 2001_2020 | `database.R`, `data-lists.R`, NEWS | kept |
| climr's observed years "1901-2023/24" | README | revised: three series with their own years |
| A normal from `obs_years` | wet's `wet_climr_normals()` | measured |
| 247 variable codes, no AET or runoff; Eref and CMD formulas | `variables.csv`, `calc_Eref_CMD.R` | kept |
| "climr 0.2.2 does not compute Eref or CMD" (2026-09-26) | `downscale(vars = c("Eref_07", "CMD_07"))` at one point | revised: the monthly codes compute; the bare names are not codes |
| climr's raster route and centroid warning | `climr_with_rasters`, `downscale` reference | kept; the route is measured |
| CGIAR soil-water balance: AET, 30 arc-seconds; CC0 | figshare's API | kept, the snippet now the source; CC0 stands on the 2026-09-26 read, the API gives no licence now |
| CGIAR ET0 v3 | the paper, figshare's API | revised: v3.1 replaces v3.0, which was biased |
| TerraClimate 1/24 degree, 1958 on, CC0, variables | product page, paper | kept; the page gives the cell as about 4 km (1/30 degree) and no licence, so CC0 stands on the 2026-09-26 read; measured as AET and as runoff |
| MOD16A3GF 500 m, Penman-Monteith, from 2000 | NASA's collection record (the catalogue page answered empty) | kept; revised: Terra's acquisitions ended 2026-12-01; measured |
| GLEAM4 0.1 degree, 1980-2023, CC BY-NC-ND 4.0 | the paper, gleam.eu | revised: the NC-ND licence is the article's; the paper says CC BY for the data and the site restricts commercial use; release 4.3a reaches 2024 |
| ClimateNA grids: 1 km, 1991-2020, Hargreaves | product page | kept; the terms file not opened, still unverified |
| GEOGLOWS: from 1940, ERA5, 7 million reaches, CC BY 4.0 | AWS registry, the bucket's `licenses.md` | kept; TDX-Hydro's licence added; scored |
| GloFAS from 1979, 0.05 degree, licence; 1,996 gauges of at least 500 km2 | EWDS page, ECMWF's calibration page | revised: v5.0 operational since 2026-07-30, from 1980; the calibration page linked |
| TerraClimate has no glacier or groundwater terms | the paper | kept: the paper describes neither; its monthly shape is measured |
| Isolines: historical, OGL-BC; six streamflow inventories | open.canada, the BC catalogue, the inventory page | kept; scored |
| RiverATLAS: WaterGAP 2.2, sMAPE 35 %, CC BY 4.0 | the paper, hydrosheds | kept |
| GRADES-hydroDL: 2.94 million reaches, 0.25 degree LSTM, CC BY-NC-SA; GRADES deprecated | reachhydro's two pages | kept; "no longer recommended" is the page's wording |
| GRUN: 1902-2014, 0.5 degree, catchments to 2,500 km2 | the paper, figshare's API | kept; 10 km2 floor and the later ensemble added |
| Moore et al. 2012 | Crossref's abstract | kept, marked as the abstract |
| Eaton & Moore 2010 | none | not re-read |
| Canada1Water: free for research and decisions; 1 x 1 degree tiles | its site, Zenodo | kept; the data framework is CC BY 4.0; the tile size was not re-found |
| ECCC's NSRPS and GEM-Hydro | open.canada, the paper's abstract | kept; the MSC open data link answered 404 at its old address |
| Kovacek & Weijs: 712 catchments, kNN near the neural network; code CC BY 4.0 | the EGU26 abstract, Zenodo | kept |
| hess-2024-355 withdrawn | the preprint page | kept |
| HYDAT counts | HYDAT 2026-07-17 | revised: 1,076, 657, 462, 462 and 85 (were 1,074, 655, 460, 445 and 87); use in wet added |
| HYSETS 14,425; Caravan 4,621 of HYSETS; CAMELS-SPAT 1,426; BCUB 1.2 million, 1 km2 | the four papers, OSF, Zenodo | kept |
| Kovacek's table: 1,017 and 1,308 rows; 561 Canadian by prefix | the two CSVs | kept |
| Roberts 2017; Stedinger & Tasker 1985 | Crossref's abstracts | kept; the second was from memory and is now read |
| Parajka 2013; Arsenault 2023 | the PDFs | revised with what each covers |
| The validation protocol | `data/checks/wb_validation_aet-cfu_20260717.txt`, `scripts/wb_cv_lib.R` | measured: which items are in use and which are not |
| `cd` has no ERA5-Land evaporation or runoff | `cd` 0.6.13 | kept |

## The scoring run (2026-12-19)

- Two runs, 10:37 and 10:40 UTC, each fetching 120 objects afresh (31 of them Q chunks: 26 yearly, 5 daily), all answered 200. In each, the yearly `.zmetadata` and river_id were fetched first (rows 1 and 11) and again after the last Q chunk (rows 86 and 87, the last Q chunk at 85), and the run log puts the decode after "second fetch equal". The daily `.zmetadata` was the same in both (6c3f0e63).
- The second report is byte-identical to the first (`git diff --exit-code`), and a third run at 10:48 UTC, after a comment changed in the script, moved its code-commit line alone. `logs/243/runoff_products_fetch.tsv` gained no row.
- Against the report on the fit before blending: sample keys, isoline cell counts, sections 6 and 7, and every gauge's zone, observed, routed, TerraClimate and isoline values are identical; 260 gauges' balance errors moved.
- One change to `scripts/runoff_products_compare.R` after the first Q value was decoded, to its header comment alone (round 2: it said every check that reads no discharge passes before the decode; TerraClimate's plumbing check, its four-term split and the comparison of the first two products' verdicts with the rule as first registered run after it, and passed in every run). The report was rebuilt for its code-commit line. `scripts/runoff_products_rule.R` is unchanged on the branch.

## Claims in the changed documents, by evidence

| Claim | Evidence |
|---|---|
| The 30 rows of the disagreement log | generated from the report's sections 8 and 9, then compared back by script: 30 rows, none differing, missing or extra |
| Zone names in the log | the province's zone file (one typed from memory was wrong and corrected: zone 18 is the Upper Columbia Basin) |
| Medians, middle halves and shares in "The answer" | report section 4, the BC rows; monthly shares section 5 |
| Zones per verdict: TerraClimate theirs 13, unstable theirs 1; isolines not material 17, unstable 2 and 1 "ours", too few 7; GEOGLOWS theirs 6 | section 8, counted |
| Yearly against daily store within 0.002 % at five reaches | section 3, largest 0.0012 % |
| 217 matched, 89 and 9 not; none of 10 in zones 5 and 6, one of nine in zone 7 | section 2 |
| Area ratios by region | section 11 |
| Driest and wettest quarters, +37 and -49 % | computed from section 10's 217 rows: quarters of 54, 54, 54 and 55 gauges, medians +36.5, -10.7, -28.2 and -49.4 |
| Own years: -21 % province-wide; zone 15 +45 to +61 the largest move with a verdict | section 8 |
| terra's cost | the table above |

## Facts stated in more than one place, walked after round 3

Round 3 named the mechanism behind rounds 2's and 3's findings: a fact written by hand in several places, and a fix that edits the copy a reviewer quoted. The set is the 24 repeated facts it listed across `runoff_products.md`, `runoff_prior_art.md`, `research/README.md`, `NEWS.md`, `CLAUDE.md`, `pcic_hydrology.md` and the script's header. After this round's fixes:

| Repeated fact | What was done | Copies agree |
|---|---|---|
| GEOGLOWS's pattern (5 copies) | region words cut everywhere; every copy now states the quarters by observed runoff, computed from section 10 | yes |
| Licences to confirm (7 table rows and the closing list) | GRUN added; the list is the seven rows marked unverified, conflicting or resting on an older read | yes |
| Where PCIC's gridded score is (2) | both name `water_balance_method.md` section 0 | yes |
| How the channel-scale product is reached (2) | the portal, as `pcic_hydrology.md` has it | yes |
| What passes before discharge is decoded (2) | `CLAUDE.md` takes the script header's words | yes |
| Routed PCIC the default published flow (2) | both "on most segments" | yes |
| TerraClimate "theirs" (2) | both "13 zones" | yes |
| The other 17 | unchanged; round 3 read each copy against its source | yes |

The sentence on GEOGLOWS's pattern by region was reworded in round 2 and found short again in round 3, so it was cut to what section 10 shows instead of reworded again. Round 4 walked the 24 again, agreed on each, and added 13 the list had missed: 12 agree, and the thirteenth, GEOGLOWS's independence of gauges, was stated wider in one summary sentence than its documentation goes (it assimilates no observed flow; whether its model was calibrated to gauges is not stated). That sentence now says what the section below it says. The review ends on this walk of 37 repeated facts.

Cut with the pattern's region words: the exception for the Northern Interior Plains, and the inference that smoothed mountain precipitation explains the pattern.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The daily `time` array is lz4, so it could not prove the zstd decode | A synthetic zstd store with Q's compressor object |
| `gdalmdimtranslate` exits 0 on a failed decompression | `decode()` stops on any output but the progress bar |
