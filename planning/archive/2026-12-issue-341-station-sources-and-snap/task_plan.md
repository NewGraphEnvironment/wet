# Task: Backlog move 44: station sources on the blended build, the UTC-7 day stamps, and the joined gauges in the departure scripts (#341)

Four batches, one pull request, in the order 51, 52, 56, 53. Batch 51 (#335, #321) refreshes the regulation statuses and explains Five Mile Creek's two outlying years. Batch 52 (#317, #319, #339) corrects what the readers say about day stamps and settles the all-zero provisional record. Batch 56 (#345, #361) settles the snap's `lake` flag and the gauges it puts off their river. Batch 53 (#316) has the departure scripts read the two joined gauges. Every edit under `R/` lands before batch 53, whose donor cache is keyed on every file there.

## Decided at the gate

No owner was at this gate; these are the plan's own mechanism choices, made 2026-12-27. What is the owner's is under "Answered at the plan gate".

- **All eight members stay in this pull request.** The moves it waited on (34, 37, 38, 40, 41, 42, 47) and PR #337 are merged.
- **The regulation script runs from the snapshot directory it already has** (20261124, `WET_REG_SNAPSHOT`), linked into this checkout's `data/`, so it makes no request to the province.
- **#319 needs no change of day labels.** At all 271 stations whose provisional days overlap HYDAT's, the label as it is matches HYDAT's own day best, 13 of the UTC-7 stations stamped 08:00 UTC among them (`findings.md`). The check is kept as `scripts/station_day_stamps.R` with a report, so the claim has a producer.
- **`scripts/temp_flow_inputs.R` keeps its own all-zero filter.** It is harmless beside any answer to decision 2, and editing it would stale more.
- **The logger baseline's report is rerun.** `R/wet_station_daily.R` and `R/wet_temp_daily.R` are in `tbl_code_files`, so batch 52 stales the logger code md5 in `data/checks/temp_baseline_loggers.txt`; the issue does not list this. Three lines may move: the logger code, the logger key and the inputs' name and md5, since the key hashes both files and the inputs are read afresh. The old and new inputs' water, air and segments must be equal and every score identical; if the air cube was rebuilt since, the run refuses, and the report stays as the record and is said to be.
- **A new script compares two versions of the snap**, `scripts/station_snap_compare.R`: the sweep script refuses a database that has fwapg's migration and measures a migration, a different question.
- **The donor script scores both versions of its rule in one run**, as the rule's amendment text asks, so what #316 moves is separated from what batches 51, 52 and 56 move.
- **Reports that batches 51 and 56 stale are rerun whatever the answer to decision 7**: the donor test reads the regulation table and 08NH0001's days, and Naver's box holds two gauges the snap change moves (08KH006, 08KG003).
- **A site report's rule line changes only where its box holds a joined gauge**, so the other sites' reports stay byte-identical unless a snap moved.

## Answered at the plan gate, 2026-12-28 (the owner's, in the issue's "Answered at the plan gate, 2026-12-28")

1. **Five Mile Creek's high provincial days: (a) drop them.** They read as missing. If the final dates differ from January 2021 to April 2023 by more than a month, the owner is asked again.
2. **08MG022's all-zero record: (a) drop** a gauge's unapproved record when it has never read above 0.
3. **#325's three reports: (a) leave them** as the record.
4. **`lake` on a refused snap: (a) `NA`.**
5. **Gauges off their watershed's own line: (a) move** to the nearest piece of the same river, within 500 m and with an area within 2 % of the one it had. 29 of the 37 are expected to move; if the final count moves any other gauge, the owner is asked again.
6. **When the balance and the temperature model take the new places: (a) at the next HYDAT release's refit.** Nothing is rebuilt now.
7. **The two joined gauges in the departure scripts: (a) yes**, by a dated amendment in both rules, each day counted once; Five Mile Creek joins because decision 1 drops its high days. The donor test shows the old rule beside the new.

## Phase 1: batch 51, the regulation statuses and Five Mile Creek's years (#335, #321)

- [x] Before building: the backlog's members re-check for batch 51, as /planning-init step 4 gives it
- [x] Set up `data/`, and both sets of database variables (`WET_PG*`, and the bare `PG*` that `scripts/departure_site.R` reads): link the caches this move reads from the main checkout, copy `data/departure/`; confirm the database answers (`connect_timeout`) and stale first-party packages the work uses are current (fresh is behind at 0.66.0; only the map scripts use it, so it is installed only if a map is rebuilt)
- [x] #321: `scripts/station_hydat_join_years.R` → `data/checks/station_hydat_join_years_20261028.txt`: 08NH0001's daily and monthly flow against 08NJ168's own federal range and against 08NE087, 08NH115, 08NJ026, 08NJ130 and 08NJ160 (the plan's monthly count: above the 1983–2015 maximum for the calendar month at most references in every month from January 2021 to April 2023 but June 2021 (and June 2022, too few days for a ratio), and in October 2016 alone outside it); the day status and hour grades through the span; the first and last day of the excursion by a test stated in the script's header before it is run (the ratio outside each reference's 1983–2015 range for that calendar month, at most references); what the join's verdict is with the span left out. Runs in about a minute, byte-identical on a rerun
- [x] #321: apply decision 1. Dropped or flagged days go through the read-time day rules in `R/wet_bcenv_daily.R` and into `wet_bcenv_read_key()`, with a test that reads them under both numbers and shows the days either side are kept. They are dropped after the plausibility cap's median is taken, so the cap does not move, and `?wet_station_daily` says so, since a gap inside one source gives no warning. `scripts/station_sources_harvest.R` gives the rule its own count and tag, where it would now call the days dropped "by the plausibility bound"; rerun it and `scripts/station_sources_bound.R`, which reads the days before the faulty ones are left out, as the cap does, so only its code md5 moves
- [x] #335: rerun `scripts/station_regulation.R` on the live build (no request made: check the snapshot directory is unchanged after). Its "shipped before" comparison points at an older commit, so diff the table against the one shipped now, by station, and name why each moved status moved: the blending, or #374's area rule (HRB2634 and 08LG0013 are the two it can reach)
- [x] Commit the reader, then the regulation table, then rerun `scripts/station_hydat_join.R` once (it refuses uncommitted code or registries, and the shipped-join tests fail until it has run); both pairs must still join, or stop and report. The registered rule is not edited
- [x] `research/station_sources.md`: the counts under "Regulation per non-HYDAT station", and what Five Mile Creek's years are in place of "unresolved"

## Phase 2: batch 52, the day stamps and the all-zero record (#317, #319, #339)

- [x] Before building: the backlog's members re-check for batch 52, as /planning-init step 4 gives it
- [x] `scripts/station_day_stamps.R` → `data/checks/station_day_stamps_<read date>.txt`, one read of the provisional daily flow: stamp hour by station, offset and sub-drainage; the day label against HYDAT 20260717 at lags −1, 0 and +1; the stations whose every value is 0. The archive is live, so the report carries its read date and row count
- [x] #319: the comment above `wet_provisional_daily()` states the two stamps, where each holds, and that the label matches HYDAT's day; give the counts the report gives (the plan's read found 18 UTC-7 stations at 08:00 UTC and 20 at 07:00, the issue 16 and 22: say which population each counts)
- [x] #317: `wet_temp_daily()`'s step 2 names the Peace, the Liard and the Columbia and Kootenay basins; read `R/wet_bcenv_daily.R`'s "Peace and Liard" line against the provincial files and leave or correct it with the reason
- [x] #339: apply decision 2 in the provisional reader, judged on the station's whole archive record, never on `from`/`to`, and carried to its real-time days, which would otherwise bring the zeros back; tests for an all-zero record, a record with some zeros, an all-zero provisional record after a HYDAT one, and a failed read; `?wet_station_daily` says it
- [x] `devtools::document()`; `CLAUDE.md` "Station flow after HYDAT" and `research/station_flow_departure.md` where decision 2 needs them
- [x] Decision 3 (a): #325's three reports stay; `CLAUDE.md` already calls them the record of one run (main, e6e4ae5a), so add only that this move's reader edits stale their inputs key, there and in `research/station_temperature_fill.md`

## Phase 3: batch 56, the snap (#345, #361)

- [x] Before building: the backlog's members re-check for batch 56, as /planning-init step 4 gives it
- [x] Tests first, on toy candidates: `lake` is `NA` on a refused snap (decision 4); a pick on its own line never moves; an off-line pick moves only within the distance and area limits; no river segment in reach leaves the pick; a segment with another watershed code is not the river; only an accepted pick moves, and only to a segment that is accepted too; a moved pick on an accepted snap has a `lake` that is not `NA`; ties go to the lowest segment id
- [x] #345 and #361 in `R/wet_station_snap.R` under decisions 4 and 5. Under 5(a) the river's segments come from one query over the off-line picks only (own-line test as `routed_own_line_sql`, nearest first, the same watershed code as the pick's polygon), and return blue line, measure and codes, which `wet_snap_lake()` now looks up among the candidates alone; the distance search runs first in a query of its own (joined in one statement it passed 90 seconds). The two limits are arguments, the distance capped at `tolerance`. So every other station's result is untouched; `lake`, area, ratio and distance are then the new segment's. Document the rule in `?wet_station_snap`. `vm_catchments()` (`scripts/vignette_map_lib.R`) finds a snapped segment among `fwa_indexpoint()`'s five, so it takes the measure on the snapped segment itself
- [x] `scripts/station_snap_compare.R` → `data/checks/station_snap_compare_20260717.txt`: the picks before (the function at `dacbdc50`) and after, over every BC HYDAT gauge with a drainage area and every station a caller snaps, with each moved station's old and new segment, area, distance and published flow. Assert 08GE001 stays, 08KD006 is as it was, no accepted station becomes refused, and the moved list is the 29 in `findings.md`; any other goes to the owner
- [x] From the moved list, name what each move stales, by caller: the balance's stations, `scripts/wb_output.R`, the departure and snow scripts, the baseline's frame, the bundles and maps, the air station check, the channel-scale pilot and `scripts/departure_pcic.R` (measured, not rerun). `scripts/temp_baseline_traits.R` stops where its snap differs from the stations file, so the frame waits on the refit: say so. For the air station check compare both snaps on one station list, since its live archive list moves by itself; rerun it and any bundle a moved station is in
- [x] Decision 6: nothing rebuilt; `research/station_snap.md` lists the rows that will differ beside 08KD006. The baseline's three gauges stay where they are in its frame, by the owner's answer of 2026-12-20
- [x] `scripts/station_regulation_lib.R`'s comment and `research/station_sources.md` say the regulation picker is the snap as it was before this change

## Phase 4: batch 53 and the reruns the first three batches owe (#316)

The amendments and the joined reads are built only under decision 7(a). The reruns happen whatever its answer.

- [x] Before building: the backlog's members re-check for batch 53, as /planning-init step 4 gives it
- [x] `/code-check` over Phases 1 to 3 first: a later fix under `R/` would stale the donor cache, and one in the two reader files the logger report
- [x] Rerun `scripts/temp_baseline_loggers.R` as "Decided at the gate" says. `data/checks/temp_baseline_own_line.txt` is the record of its frame and is not rerun
- [x] 7(a): a commit of its own, before any score: the dated amendment appended to `scripts/departure_donors_rule.R` and to `scripts/departure_site.R`'s header, saying what had been seen (the join's ratios, the donor report, this plan's probes), that Five Mile Creek joins only without its high days, that the "no unchecked day" sensitivity covers joined days too, and that the outside count falls from 75 to 73. The donor script's `rule_commit` moves to it in the next commit, and neither is rebased
- [x] 7(a): `scripts/departure_site.R`: joined gauges in the box, and only those, read `c("hydat", "bcenv")`; a failed provincial read stops the run (its read muffles warnings today)
- [x] 7(a): `scripts/departure_donors.R`: the HYDAT side reads the joined record, and the joined provincial stations leave the outside candidates; each station-day is mapped to one identity and the run stops on a day held twice; both rule versions are scored in one run on this move's inputs; the report's "approved days" line says what is read
- [x] 7(a): tests: a joined pair counted once, a gauge that is not joined unchanged, and 08NH0001 put back among the candidates stops the run
- [x] Commit, then the site runs, each followed by its snow run, Swift's and Naver's first (the donor script reads their reports), others beside them as the database and memory take. All seven if `scripts/departure_site.R` changed, since the bundle refuses series of another version; else those whose box holds a moved gauge. Naver's and Swift's reports name gauges that move; no Maxan or Gosnell report does, so Maxan's parity checks must still pass. A site with no joined and no moved gauge must be byte-identical (Gosnell's names the live build)
- [x] The donor script, in the background (about 25 minutes cold; longer with two rule versions)
- [x] Attribute the donor report's changes: batches 51, 52 and 56 (old rule, old report against new inputs) apart from #316 (old rule against new). 08NH0001 is the only outside station behind 7 of the 50 gauges scored leave-one-out and 8 of the 53 leak-free, so also compare the two rules on the gauges both score
- [x] Commit the reports, then rebuild `inst/vignette-data/chinook_sites_values.rds` (it refuses an uncommitted tree); install the branch before building the article; where numbers moved, revise the article and `research/chinook_sites.md`, each sentence held by its check, within the article's word cap
- [x] The article's closing section says its flows are from the HYDAT release: name the provincial record at Corkscrew Creek too, once Naver's bundle holds it
- [x] `research/station_sources.md` and `CLAUDE.md` say which record the departure scripts read at the two gauges

## Phase 5: close out

- [x] The full test suite, split into independent groups of files run at the same time, with skips counted; `lintr` per file against `origin/main`; `pkgdown::check_pkgdown()`; `R CMD check`
- [ ] Every tracked report this move writes is byte-identical on a rerun, or says why it is not (the live archive)
- [x] Run logs moved to the main checkout's `data/logs/341/`, and new caches with them
- [ ] `/code-check branch`, `/planning-archive`, `/gh-pr-push`; members left open by an answer are named in the pull request

## Owed at the end (reported, done after merge)

- [ ] The next HYDAT release's refit rebuilds the stations file under the changed snap (only under decisions 5(a) or (b) with 6(a)); the temperature baseline's frame can be rebuilt after it, with the owner asked about its three gauges
- [ ] The 14 site and snow series this branch made replace the main checkout's in `data/departure/` once the branch is merged; until then they wait in its `data/logs/341/departure_after/`, because the scripts on `main` read the older ones

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: #335 by a station-by-station diff with a cause for each move; #321 by five references agreeing and a dated span; #317 and #319 by the stamps report; #339 and #345 by tests that fail on the code as it is now; #361 by the before-and-after comparison over every BC gauge with a drainage area; #316 by the once-only assertion and its planted break, both rule versions' verdicts and the byte-identical reports elsewhere.
