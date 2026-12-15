# Findings — Backlog sweep 2026-12-04 (#286)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What the read found (2026-12-04, against the tree at 05072d9)

- The last pass (#275) ran today; the only commit since is its own merge. Unplaced: #279, #282, #283, #284, #285 (and #286, this sweep).
- **#279** (no comments): asked for at link's move 12 plan gate, 2026-12-04 (decision 3, "file an issue for wet discharge on the minimal network"). link's minimal network keeps every FWA segment end (link's `research/minimal_network.md`: "Most of its cuts are FWA's own segment ends ... which every build keeps"), so each minimal segment lies inside one FWA segment. knowledge has an open issue to retune its published flow thresholds on wet's discharge on the minimal network, rebuilding the evidence's flows with link's main-stem fill; it reads whatever #279 decides.
- **#282** (no comments): six archive READMEs name the internal repository (a case-insensitive grep for its name over `planning/archive/*/README.md`), and two more name the checker's script alone (eight in all, per the Plan review); 66 lines in 43 archived planning files do; 54 lines in `planning/` hold absolute local paths (`/Users/...`); `planning/backlog.md`'s older `**Verified:**` paragraphs name it four times. The issue's "about eleven lines" counts differently; the move measures.
- **#283** (no comments): `scripts/air_publish.R:208-209` takes `ST_Transform(ST_LineInterpolatePoint(...), 4326)`. Move 32's branch defines `trait_point_pipeline` in `scripts/segment_traits_lib.R:23` (not on main). The air tree is built and not uploaded: `data/checks/air_publish_2025.txt`, "The live build", "could not read .../air_temperature/fwa/v1/manifest.json".
- **#284, #285** (no comments): filed by move 28, which has no PR yet; its branch edits `research/monthly_error.md`, `research/water_balance_method.md`, `research/README.md`, `inst/receipt/discharge_fwa_v1.yaml` and `research/wb_runoff_annual.png`, and none of the four article bundles (`git diff --name-only origin/main...origin/266-backlog-move-28-ship-zone-line-blending`). #285's runoff products bullet is move 29's rebuild on the shipped fit (batch 33). `scripts/runoff_products_compare.R:122-128` and `scripts/wally_compare.R:104-111` stop unless `inst/vignette-data/monthly_values.rds`'s `wb_mm` equals the fit's `cv_ann`, which the refit moves and only #284 rebuilds.
- Research check: the same seven files flagged as the last pass (words: chinook_sites 3647, discharge_publish 3798, station_sources 3749, station_temperature_fill 3641, temperature_bayesian_alignment 3614, water_balance_method 13544; age: runoff_prior_art, verified 2026-09-26, carried by #265).
- Other repos: link's move 12 (in flight) and knowledge's retune bear on #279; nothing open outside this repository on the air tree's datum step or zone blending (org searches "air_temperature fwa", "datum pipeline", "zone blending").
- Open PRs in wet: none. Open moves' claims: #242, #266, #269, #270 carry `in-flight`; #267 and #280 do not.

## At the go (2026-12-05)

- Step 5's re-list: 46 open against 47 frozen; `GO-CLOSED: #270` (move 32's PR #287 merged after the park, v0.9.0); no `GO-NEW`, no `GO-MERGED`. #249 stays open in ticked batch 37 until the owner uploads `catchment/fwa/v1` (PR #287's body), so the coverage check counted it unplaced: placed as a single (mechanism, decided here).
- The parked draft applied to the moved file as a patch; one hunk failed only on move 32's now-ticked row and was applied by hand.
- Step 6's scan flagged `data/checks/air_publish_2025.txt` and `air_station_check_2025.txt` as a project slug (`<words>_20NN`); both are written in words in batch 41's Touches and #280's body (no other open move touches them, so `lanes` loses nothing). The revised bodies were shown to the owner and approved.
- Step 7: move 34 #291, move 35 #292, move 36 #293; #280 retitled and edited, #267 edited. Tick check clean on a copy; `lanes` prints only the report's clashes (24–34, 25–34, 28–34, 28–35, 29–34) and the older 23–31; model check clean. Step 8: no move waits on a PR.

## In review (2026-12-05 and 06)

- The pass's text scan, run over the plan files too, reads `air_publish_2025.txt`, `air_station_check_2025.txt` and the branch name `286-backlog-sweep-2026-12-04` as a project slug (`<words>-20NN`); each is this repository's own file or branch, so those hits are false positives, and the backlog file and every umbrella body scan clean.
- Errors: an issue body edited from a copy fetched hours earlier overwrote a section another session had written in between (#280, restored from its edit history). A body is re-read just before each edit.

## Frozen set

#4
#14
#44
#67
#76
#111
#113
#118
#124
#137
#140
#205
#214
#215
#217
#219
#223
#227
#232
#239
#240
#241
#242
#244
#245
#246
#249
#251
#252
#253
#258
#263
#265
#266
#267
#269
#270
#274
#276
#277
#279
#280
#282
#283
#284
#285
#286

## Draft of the pass

What step 5 writes into `planning/backlog.md`: the draft the lanes check read (kept under the git directory as `backlog_draft.md` on the machine that parked it), copied here whole by marker, not by line number. `#9001`, `#9002` and `#9003` stand in for the three new umbrellas until step 7 numbers them.

### 1. A new `**Verified:**` paragraph, after the last one (before "How to use this file")

**Verified:** 2026-12-04, a second pass, against 47 open issues · **Produced by:** a read of every open issue the file
did not place (#279, filed on the owner's decision at a plan gate in link; #282; #283, filed by move 32; #284 and #285,
filed by move 28) and its comments · each premise read against the tree at 05072d9 and against the branches of moves 28
and 32 (#283: `scripts/air_publish.R` still takes `ST_Transform(..., 4326)` of each midpoint, and move 32's branch defines
`trait_point_pipeline` in `scripts/segment_traits_lib.R`, which is not on the default branch yet; #284 and #285: move
28's branch edits `research/monthly_error.md` and `research/water_balance_method.md` and none of the four article
bundles, and `scripts/runoff_products_compare.R` and `scripts/wally_compare.R` each hold `inst/vignette-data/monthly_values.rds`
to the fit's held-out annual, which only batch 40 rebuilds, so move 29 waits on move 34; #282: eight archive READMEs name
the internal repository the research check lives in or its script, and 66 lines across 43 archived planning files name
the repository, beside absolute local paths in 54 lines) · the air tree is built and not uploaded (its build
report cannot read its live manifest), which #283's edit to `scripts/air_publish.R` meets as #274's edit to
`R/wet_db_load.R` does · the research check (the same seven files flagged as the last pass found:
`runoff_prior_art.md`, by age, is #265's; the other six by words alone, each organised by topic around the current
state and verified since 2026-11-27, `station_temperature_fill.md` among them, whose sections batch 36 rewrites: no
issue) · open issues and pull requests across the organisation on the minimal network, the air tree and zone blending:
knowledge has an open retune of its flow thresholds on wet's discharge on the minimal network, and link's move whose
plan gate asked for #279 is in flight; both bear on batch 42, and nothing outside this repository bears on the others · #286

### 2. The Moves table: rows 24, 25, 29 and 33 replaced (their `waits on`, and move 33's batches), rows 34 to 36 added after row 33

| - [ ] 24 | #240 | 26: PCIC's water temperature at the stations (1 issue) | **waiting** on PCIC's answer on how it would like bulk reads done, or mid-December 2026 with none (the owner, 2026-11-25) | J | 34 | opus |
| - [ ] 25 | #241 | 27: the registered scenario checks, and the research file re-read (2 issues) | **waiting** on PCIC's answer on how it would like bulk reads done, or mid-December 2026 with none (the owner, 2026-11-25) | J | 24, 34 | sonnet |
| - [ ] 29 | #267 | 33: GEOGLOWS at the gauges, the terra wording, the prior-art file re-read (3 issues) | open | L | 12, 28, 34 | opus |
| - [ ] 33 | #280 | 38, 41: the catchment traits in Postgres, the air tree's segment point (2 issues) | open | O | 32 | opus |
| - [ ] 34 | #9001 | 39, 40: diagnostics on the blended fit, the bundles and reports on the blended build (2 issues) | **waiting** on the upload of move 28's publish BUILD, the owner's | D | 28 | fable then opus |
| - [ ] 35 | #9002 | 42: mean annual discharge on link's minimal network (1 issue) | open | D | 28 | opus |
| - [ ] 36 | #9003 | 43: archived planning text that names internal tooling (1 issue) | open | P | — | sonnet |

### 3. The `## Order` table: five rows after row 38

| 39 | #9001 | diagnostics on the blended fit: #285 | 1 | each registered check rerun on a later fit as registered or under a dated amendment; `scripts/wb_share_snow.R`'s guard rethought or the script kept as #16's record; the two wording edits filed as their own issue, to ride the next province run and rescore | — | the diagnostics `research/` cites read the fit move 28 replaced; one machine and one fit serve all of them |
| 40 | #9001 | bundles and reports on the blended build: #284 | 1 | the three reports rerun, or each named as the record of the build it read; the segment-discharge article's sentences on the gate | — | everything here reads the live build, so one pass after the upload, and it shares `research/monthly_error.md` with batch 39, whose WALLY rerun reads its monthly bundle |
| 41 | #280 | the air tree's segment point, pinned as the catchment tree's: #283 | 1 | where the one constant both trees read lives; with batch 38, before the air tree's upload with a BUILD rerun, or after it with a republish | — | `scripts/air_publish.R` is in the air build's code list, as `R/wet_db_load.R` is, so one air BUILD rerun serves both batches |
| 42 | #9002 | mean annual discharge on link's minimal network: #279 | 1 | the owner's: a published table keyed to the minimal network's segments, a documented join onto them, or nothing in wet while knowledge rebuilds its flows by link's join; a published table waits on move 28's upload | — | one decision on where the join lives, read by knowledge's retune |
| 43 | #9003 | archived planning text that names internal tooling: #282 | 1 | the archive READMEs alone, as the issue asks, or every archived planning file, with the absolute local paths; where "keep new READMEs to that wording" is written down | — | one wording pass over the archive |

### 4. Batch 27's gate: its last two lines replaced by these four (from "Gate: under rule 5's fail")

Gate: under rule 5's fail, the choice in the Fraser returns to the owner with both generations' scores. `scripts/scenario_basis.R`
reads only the gauge table of `inst/vignette-data/monthly_values.rds` (segment, area, observed and routed flow), none of
which batch 40's rebuild of that bundle (move 34) changes, so it does not wait on it for that; it waits on move 34 because a
rerun there of the coverage report moves `research/pcic_scenarios.md`, which this batch edits.

### 5. Batch 33's text: the line "rebuilt once, on the fit move 28 ships, and all three products sit beside the same fit." replaced by

rebuilt once, on the fit move 28 ships, and all three products sit beside the same fit. It waits on move 34 too: the report holds `inst/vignette-data/monthly_values.rds` to the fit's held-out annual, which only batch 40 rebuilds on the blended fit. The rebuild also reads #285's ask for the runoff products research statement and its date (batch 39 leaves it here), and the report names it.

### 6. Five batch sections, before `## Singles`

### 39. Diagnostics on the blended fit

- [ ] Carried by move 34, #9001

#285 brings the diagnostics `research/` cites onto the fit move 28 ships, with zone-line blending, on the release already
shipped: `scripts/wb_small_basin.R`, which refuses a fit whose medians or scoring md5 it does not reproduce, so it cannot
run on the refit as it stands (`research/monthly_error.md`, "By basin size"); `scripts/wb_term_diagnose.R` and
`scripts/wb_gauge_diversion.R` ("The dry interior" in `research/water_balance_method.md`); `scripts/wally_compare.R`
(`research/wally.md`); and `scripts/wb_share_snow.R`, whose guard refuses any fit whose held-out annual differs from the
fit set aside before the snow layers, which blending moves by design. Each statement is read with its date, and a
script reruns only where its statement would change. `scripts/wally_compare.R` holds `inst/vignette-data/monthly_values.rds`
to the fit's held-out annual, so it reruns after batch 40 rebuilds that bundle. The runoff products report is move 29's:
it is rebuilt once, on the fit move 28 ships and the bundle batch 40 rebuilds, and batch 33 reads #285's statement on it,
so this batch leaves it there. Filed by move 28, so it joins a move other than that one and waits on it.
The two wording edits #285 names, in `R/wet_zone_soft.R` with `scripts/wb_province.R`'s header and in `R/wet_wb_fit.R`'s
`zp<k>` line, each change a hashed file (the province run key, the scoring md5), so they ride the next province run and
rescore, not this batch.

**Touches:** `scripts/wb_small_basin.R`, `scripts/wb_term_diagnose.R`, `scripts/wb_gauge_diversion.R`, `scripts/wally_compare.R`, `scripts/wb_share_snow.R`, `research/monthly_error.md`, `research/water_balance_method.md`, `research/wally.md`, `research/README.md`, `data/checks/wb_small_basin_20260717.txt`, `data/checks/wb_term_diagnose_20260717.txt`, `data/checks/wb_gauge_diversion_20260717.txt`, `data/checks/wally_compare_20260717.txt`, `data/checks/wb_share_snow_20260717.txt`

Gate: each registered check (small basins, term check, licensed use, WALLY) rerun on a later fit as registered or under a
dated amendment; `scripts/wb_share_snow.R`'s guard rethought for a later fit, or the script kept as #16's record of the
fit it read; the two wording edits filed as their own issue to ride the next province run and rescore.

### 40. The article bundles and reports on the blended build

- [ ] Carried by move 34, #9001

#284 rebuilds what reads the live build once move 28's publish BUILD is uploaded: the article bundles
(`inst/vignette-data/segment_values.rds`, `segment_map.rds`, `monthly_values.rds`, `chinook_sites_values.rds`), the Gosnell
site reports and the comparison article's Gosnell numbers (rebuilt on the new build, as move 28's plan gate answered on
2026-12-03), the segment-discharge article's gate check (the refit keeps the adjustment by the headwater arm, not the margin
arm), the two resampled group rebuilds (BULK, SALR, the first run of the sampler copy move 28 edited) and the published one
for BULK, and the monthly gauge, PCIC coverage and channel-scale reports, rerun or named as the record of the build each
read. The bundle scripts hold the tracked publish report to the live build, so they cannot run before the upload, and
after it `data-raw/chinook_sites_data.R` refuses until the Gosnell reports are rerun on the new build.
Filed by move 28, so it joins a move other than that one. Rerunning the gauge comparison revises
`research/monthly_error.md`, which batch 39 revises too, and batch 39's WALLY rerun reads the monthly bundle this batch
rebuilds, so the two are one move, this batch's monthly bundle first. A rerun of the coverage or channel-scale report moves
the PCIC research files moves 24 and 25 edit; those moves wait on PCIC until mid-December, so they wait on this one.

**Touches:** `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/departure_site_snow_gosnell_bulk_20260717.txt`, `data/checks/departure_site_snow_gosnell_morr_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `data/checks/channel_scale_pilot_20260717.txt`, `research/monthly_error.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/pcic_coverage.png`, `research/chinook_sites.md`, `research/segment_group.md`, `CLAUDE.md`

Gate: the three reports rerun, or each named as the record of the build it read (a rerun of the coverage report moves
the PCIC research files moves 24 and 25 also edit); the segment-discharge article's sentences on the gate and its word cap
(recorded in `CLAUDE.md`). The
upload is the owner's, and the move waits on it.

### 41. The air tree's segment point, pinned as the catchment tree's

- [ ] Carried by move 33, #280

#283 makes each air tree segment's point (the midpoint that picks its ERA5-Land cell) with the datum step pinned, as move
32's catchment tree does, through one constant both trees read, so one segment has one point on any database whatever grids
its PROJ ships. Today `ST_Transform(..., 4326)` applies the US Washington–Oregon HARN grid where the database holds it, about
2 % of segments, all south of 49.46° N, moved by up to about 2 m. `scripts/air_publish.R` is in the air build's code list,
so the edit refuses the upload of the tree already built, as batch 38's edit to `R/wet_db_load.R` does: one air BUILD rerun,
or one republish after the upload, serves both, and its report counts the segments whose cell moves. Waits on move 32,
which lands the constant. Filed by move 32, so it joins a move other than that one.

**Touches:** `scripts/air_publish.R`, `scripts/air_publish_lib.R`, `tests/testthat/test-air_publish_lib.R`, `scripts/segment_traits_lib.R` (move 32's, on the default branch once it merges), `research/air_temperature_segments.md`, `data/checks/air_publish_2025.txt`, `data/checks/air_station_check_2025.txt`

Gate: where the one constant lives (move 32's library as it lands, or a file both builds read, which enters both code lists);
with batch 38, before the air tree's upload with a BUILD rerun, or after it with a republish.

### 42. Mean annual discharge on link's minimal network

- [ ] Carried by move 35, #9002

#279 makes wet's mean annual discharge readable on link's minimal network, the network knowledge tunes its habitat
thresholds on, so the thresholds are tuned on the discharge link classifies on. The minimal network is the full network with
fewer cuts, and it keeps every FWA segment end, so each of its segments lies inside one FWA segment and could take that
segment's published value. Whether wet publishes a table keyed to the minimal network's segments, documents the join, or
leaves the join to knowledge's retune is open. knowledge has an open retune of its flow thresholds on wet's discharge on the
minimal network, which reads what this decides. Waits on move 28, which revises the publish research file and changes the
values a reader takes.

**Touches:** `research/discharge_publish.md`, and the table or reader the gate picks (named at the plan gate)

Gate (the owner's, since it may add stored data): a published table keyed to the minimal network's segments, a documented
join, or nothing in wet (a published table reads the uploaded build, so it waits on move 28's upload too); the main-stem
fill link applies, kept in link or described here.

### 43. Archived planning text that names internal tooling

- [ ] Carried by move 36, #9003

#282 rewords the lines in archived planning files that name an internal checker or the repository holding it, describing
each check by what it does ("the research-file staleness check"), and keeps new archive READMEs to that wording. No rerun
and no code.

**Touches:** `planning/archive/`

Gate: the archive READMEs alone (eight name the repository or the checker's script), as the issue asks, or every archived
planning file (66 lines in 43 files name the repository), with the absolute local paths in 54 lines; where "keep new
archive READMEs to that wording" is written down (a line in `CLAUDE.md`'s working conventions, or nowhere in this repo).

## Umbrella drafts

Each filed by step 7 through `--body-file`, as written here unless the go changes it. `#9001` to `#9003` are this file's stand-ins and appear in no body.

### Move 34

Title: `Backlog move 34: Diagnostics and article bundles on the blended build`

```markdown
**If we do it:** the diagnostics `research/` cites, the article bundles and the site and group reports read the fit and the build move 28 ships, with zone-line blending, so every number a reader sees is the product as published. **If we never do:** once move 28's build is uploaded the bundle scripts refuse to run, the articles keep quoting the build before blending, and the research statements built on the diagnostics keep describing a fit that no longer ships.

Order: `planning/backlog.md`, move 34. Run `/planning-init <this issue>`: one phase per batch, one PR. It waits on the upload of move 28's publish BUILD, which is the owner's, and on move 28's merge.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 34, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 39: diagnostics on the blended fit

**Why here:** the diagnostics `research/` cites read the fit move 28 replaced, and one machine (where the full province run is) and one fit serve all of them: `scripts/wb_small_basin.R`, which refuses a fit whose medians or scoring md5 it does not reproduce, so it cannot run on the refit as it stands; `scripts/wb_term_diagnose.R` and `scripts/wb_gauge_diversion.R` ("The dry interior" in `research/water_balance_method.md`); `scripts/wally_compare.R` (`research/wally.md`); and `scripts/wb_share_snow.R`, whose guard refuses any fit whose held-out annual differs from the fit set aside before the snow layers, which blending moves by design. Each research statement is read with its date, and a script reruns only where its statement would change. The two wording edits the member names (in `R/wet_zone_soft.R` with `scripts/wb_province.R`'s header, and `R/wet_wb_fit.R`'s `zp<k>` line) each change a hashed file, the province run key or the scoring md5, so they ride the next province run and rescore. `scripts/wally_compare.R` holds `inst/vignette-data/monthly_values.rds` to the fit's held-out annual, so it reruns after batch 40 rebuilds that bundle; the runoff products report is move 29's, which waits on this move and reads this member's ask for that report's research statement. Filed by move 28, so it joins a move other than that one.

**Touches:** `scripts/wb_small_basin.R`, `scripts/wb_term_diagnose.R`, `scripts/wb_gauge_diversion.R`, `scripts/wally_compare.R`, `scripts/wb_share_snow.R`, `research/monthly_error.md`, `research/water_balance_method.md`, `research/wally.md`, `research/README.md`, `data/checks/wb_small_basin_20260717.txt`, `data/checks/wb_term_diagnose_20260717.txt`, `data/checks/wb_gauge_diversion_20260717.txt`, `data/checks/wally_compare_20260717.txt`, `data/checks/wb_share_snow_20260717.txt`

**Decided at the gate:** each registered check (small basins, term check, licensed use, WALLY) rerun on a later fit as registered or under a dated amendment; `scripts/wb_share_snow.R`'s guard rethought for a later fit, or the script kept as #16's record of the fit it read; the two wording edits filed as their own issue, to ride the next province run and rescore.

| issue | title |
|---|---|
| #285 | Diagnostics that read the fit before blending (from move 28) |

## Batch 40: the article bundles and reports on the blended build

**Why here:** everything here reads the live build, so one pass after the upload: the article bundles (`inst/vignette-data/segment_values.rds`, `segment_map.rds`, `monthly_values.rds`, `chinook_sites_values.rds`), the Gosnell site reports and the comparison article's Gosnell numbers (rebuilt on the new build, as move 28's plan gate answered on 2026-12-03), the segment-discharge article's gate check (the refit keeps the adjustment by the headwater arm, not the margin arm), the two resampled group rebuilds (BULK, SALR, the first run of the sampler copy move 28 edited) and the published one for BULK, and the monthly gauge, PCIC coverage and channel-scale reports. The bundle scripts hold the tracked publish report to the live build, so they cannot run before the upload, and after it `data-raw/chinook_sites_data.R` refuses until the Gosnell reports are rerun on the new build. Rerunning the gauge comparison revises `research/monthly_error.md`, which batch 39 revises too, and batch 39's WALLY rerun reads the monthly bundle this batch rebuilds, so the two are one move, this batch's monthly bundle first. A rerun of the coverage or channel-scale report moves the PCIC research files moves 24 and 25 edit; those wait on PCIC until mid-December, so they wait on this move. Filed by move 28, so it joins a move other than that one.

**Touches:** `inst/vignette-data/segment_values.rds`, `inst/vignette-data/segment_map.rds`, `inst/vignette-data/monthly_values.rds`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/segment-discharge.Rmd`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `data/checks/departure_site_gosnell_bulk_20260717.txt`, `data/checks/departure_site_gosnell_morr_20260717.txt`, `data/checks/departure_site_snow_gosnell_bulk_20260717.txt`, `data/checks/departure_site_snow_gosnell_morr_20260717.txt`, `data/checks/segment_group_BULK_20260717.txt`, `data/checks/segment_group_SALR_20260717.txt`, `data/checks/segment_group_BULK_published_20260717.txt`, `data/checks/gauge_monthly_compare_20260717.txt`, `data/checks/pcic_coverage_20260717.txt`, `data/checks/channel_scale_pilot_20260717.txt`, `research/monthly_error.md`, `research/pcic_scenarios.md`, `research/pcic_channel_scale.md`, `research/pcic_coverage.png`, `research/chinook_sites.md`, `research/segment_group.md`, `CLAUDE.md`

**Decided at the gate:** the three reports rerun, or each named as the record of the build it read (a rerun of the coverage or channel-scale report moves the PCIC research files moves 24 and 25 also edit); the segment-discharge article's sentences on the gate and its word cap (recorded in `CLAUDE.md`). The upload is the owner's.

| issue | title |
|---|---|
| #284 | Article bundles, site reports and group rebuild reports on the blended build (from move 28) |
```

### Move 35

Title: `Backlog move 35: Mean annual discharge on link's minimal network`

```markdown
**If we do it:** habitat thresholds tuned on link's minimal network are tuned on wet's discharge, the discharge link's tuned bundle classifies on, so a tuned floor carries no change of discharge source between tuning and use. **If we never do:** the tuning keeps reading fwapg's discharge on the minimal network, and the nine Skeena watershed groups fwapg leaves empty stay out of any tuning on flow.

Order: `planning/backlog.md`, move 35. Run `/planning-init <this issue>`: one phase, one PR. It starts once move 28 has merged: that move revises the publish research file and the values a reader takes.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 35, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 42: mean annual discharge on link's minimal network

**Why here:** one decision on where the join lives. link's minimal network is the full network with fewer cuts and keeps every FWA segment end, so each of its segments lies inside one FWA segment and could take that segment's published mean annual value. knowledge has an open retune of its published flow thresholds on wet's discharge on the minimal network, rebuilding its flows with link's main-stem fill, which reads what this decides. The member was asked for at a plan gate in link, so it closes only on the owner's word.

**Touches:** `research/discharge_publish.md`, and the table or reader the gate picks (named at the plan gate)

**Decided at the gate:** the owner's, since it may add stored data: a published table keyed to the minimal network's segments, a documented join onto them, or nothing in wet while knowledge rebuilds its flows by link's join (a published table reads the uploaded build, so it waits on move 28's upload too); the main-stem fill link applies, kept in link or described here.

| issue | title |
|---|---|
| #279 | Mean annual discharge on link's minimal network, so thresholds are tuned on the discharge link classifies on |
```

### Move 36

Title: `Backlog move 36: Archived planning text that names internal tooling`

```markdown
**If we do it:** the planning archives read cleanly for an outside reader, and new archive READMEs keep to the same wording. **If we never do:** lines in archived planning files keep naming internal tooling that a reader of this repo cannot open, which is harmless but confusing.

Order: `planning/backlog.md`, move 36. Run `/planning-init <this issue>`: one phase, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 36, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 43: archived planning text that names internal tooling

**Why here:** one wording pass over the archive, no rerun and no code. Each line naming an internal checker or the repository that holds it is reworded by what the check does ("the research-file staleness check"). Measured on 2026-12-04: eight archive READMEs name the repository or the checker's script; across all archived planning files 66 lines in 43 files name the repository, and 54 lines hold absolute local paths.

**Touches:** `planning/archive/`

**Decided at the gate:** the archive READMEs alone, as the member asks, or every archived planning file, with the absolute local paths; where "keep new archive READMEs to that wording" is written down (a line in `CLAUDE.md`'s working conventions, or nowhere in this repo).

| issue | title |
|---|---|
| #282 | Archived planning READMEs name internal tooling by repository |
```

### #280 (move 33): the revised body and title

Title: `Backlog move 33: The catchment traits in Postgres, and the air tree's segment point`

The body keeps its text and its batch 38 section, with these changes: the opening line's "If we do it" gains "and the air tree's segment points no longer depend on which PROJ grids the database ships", and its "If we never do" gains "and an air tree segment's point, and so its cell near a cell edge, depends on the database image"; "one phase, one PR" becomes "one phase per batch, one PR"; and this section is appended:

```markdown
## Batch 41: the air tree's segment point, pinned as the catchment tree's

**Why here:** `scripts/air_publish.R` is in the air build's code list, as `R/wet_db_load.R` is, so one air BUILD rerun before the upload, or one republish after it, serves both batches. Each air tree segment's point (the midpoint that picks its ERA5-Land cell) is made with the datum step pinned, as move 32's catchment tree does, through one constant both trees read, so one segment has one point on any database. Today `ST_Transform(..., 4326)` applies the US Washington–Oregon HARN grid where the database holds it: about 2 % of segments, all south of 49.46° N, moved by up to about 2 m. The BUILD's report counts the segments whose cell moves. Waits on move 32, which lands the constant; filed by move 32, so it joins a move other than that one.

**Touches:** `scripts/air_publish.R`, `scripts/air_publish_lib.R`, `tests/testthat/test-air_publish_lib.R`, `scripts/segment_traits_lib.R` (move 32's, on the default branch once it merges), `research/air_temperature_segments.md`, `data/checks/air_publish_2025.txt`, `data/checks/air_station_check_2025.txt`

**Decided at the gate:** where the one constant lives (move 32's library as it lands, or a file both builds read, which enters both code lists); with batch 38, before the air tree's upload with a BUILD rerun, or after it with a republish.

| issue | title |
|---|---|
| #283 | Pin the air tree's segment point datum step, as the catchment tree does |
```
