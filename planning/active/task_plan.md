# Task: Backlog move 44: station sources on the blended build, the UTC-7 day stamps, and the joined gauges in the departure scripts (#341)

Four batches, one pull request, in the order 51, 52, 56, 53. Batch 51 (#335, #321) refreshes the regulation statuses and explains Five Mile Creek's two outlying years. Batch 52 (#317, #319, #339) corrects what the readers say about day stamps and settles the all-zero provisional record. Batch 56 (#345, #361) settles the snap's `lake` flag and the gauges it puts off their river. Batch 53 (#316) has the departure scripts read the two joined gauges. Every edit under `R/` lands before batch 53, whose donor cache is keyed on every file there.

## Decided at the gate

No owner was at this gate; these are the plan's own mechanism choices, made 2026-12-27. What is the owner's is under "Open decisions".

- **All eight members stay in this pull request.** The moves it waited on (34, 37, 38, 40, 41, 42, 47) and PR #337 are merged.
- **The regulation script runs from the snapshot directory it already has** (20261124, `WET_REG_SNAPSHOT`), linked into this checkout's `data/`, so it makes no request to the province.
- **#319 needs no change of day labels.** At all 271 stations whose provisional days overlap HYDAT's, the label as it is matches HYDAT's own day best, 13 of the UTC-7 stations stamped 08:00 UTC among them (`findings.md`). The check is kept as `scripts/station_day_stamps.R` with a report, so the claim has a producer.
- **`scripts/temp_flow_inputs.R` keeps its own all-zero filter.** It is harmless beside any answer to decision 2, and editing it would stale more.
- **The logger baseline's report is rerun.** `R/wet_station_daily.R` and `R/wet_temp_daily.R` are in `tbl_code_files`, so batch 52 stales the logger code md5 in `data/checks/temp_baseline_loggers.txt`; the issue does not list this. Three lines may move: the logger code, the logger key and the inputs' name and md5, since the key hashes both files and the inputs are read afresh. The old and new inputs' water, air and segments must be equal and every score identical; if the air cube was rebuilt since, the run refuses, and the report stays as the record and is said to be.
- **A new script compares two versions of the snap**, `scripts/station_snap_compare.R`: the sweep script refuses a database that has fwapg's migration and measures a migration, a different question.
- **The donor script scores both versions of its rule in one run**, as the rule's amendment text asks, so what #316 moves is separated from what batches 51, 52 and 56 move.
- **Reports that batches 51 and 56 stale are rerun whatever the answer to decision 7**: the donor test reads the regulation table and 08NH0001's days, and Naver's box holds two gauges the snap change moves (08KH006, 08KG003).
- **A site report's rule line changes only where its box holds a joined gauge**, so the other sites' reports stay byte-identical unless a snap moved.

## Open decisions

1. **Five Mile Creek's provincial flows read two to four times too high from January 2021 to spring 2023: keep, flag or drop those days?** Five nearby gauges agree that the fault is in this gauge's record. In January 2022 it averages 7.6 m³/s, where the federal gauge's highest January day in 33 years was 0.85.
   - (a) Recommended: drop them. The days read as missing, so no average or trend can use them. The province's files are untouched, and a later edit brings the days back. If the final dates differ from this span by more than a month, you are asked again.
   - (b) flag them. The days still come back, marked as unchecked, and anything that does not look at the mark uses the high flows. A later edit undoes it.
   - (c) keep them, and say so in the documentation. Anything reading this creek uses the high flows. They can still be dropped later.
   If not answered: the days are kept, as (c), and #321 stays open with the evidence.
2. **One gauge of 298, Harrison River below Morris Creek (08MG022), reports a flow of 0 on all of its 1,400 days: drop, flag or only document it?** It most likely measures water level only.
   - (a) Recommended: drop a gauge's unapproved record when it has never read above 0. Asking for that gauge then gives nothing instead of a dry river. A stream that is dry only on some days is unaffected; one that has never once had flow in the record would be dropped too, and today there is none. A later edit undoes it.
   - (b) flag it. The zeros still come back, with a mark that every user has to know about. A later edit undoes it.
   - (c) document it. The zeros still come back and read as a dry river. Nothing to undo.
   If not answered: the record is dropped, as (a).
3. **The stream temperature test that used measured flow (#325) has three reports made from a set of gauges that has since been replaced, and this move edits the code that reads its flow. Rerun the test, or leave its reports as the record?** Its saved inputs were already unusable before this move, so the next temperature move has to build its own either way.
   - (a) Recommended: leave them. The finding, that flow does not improve the model, stands as published. The test can still be rerun later.
   - (b) rerun it on the current gauges. That is about an hour and a half of computing after its scripts are adapted, and its published numbers would change. The old reports stay in the history, so it can be undone.
   If not answered: the reports stay as the record, as (a).
4. **When wet cannot match a gauge to a stream, what should its "sits at a lake outlet" answer say?** Today it says yes or no about a stream the gauge is not on.
   - (a) Recommended: leave it blank. No result in wet changes, and the one outside user we know of already blanks it. A later edit undoes it.
   - (b) keep the yes or no, and explain in the help that it means nothing for an unmatched gauge. Nothing to undo.
   If not answered: it is left blank, as (a).
5. **Some river gauges are matched to a side channel or a short connector beside the river, where the published flow can be far too small (0.28 m³/s on the Quesnel, which carries about 240). Move them to the river?** This affects 37 of 1,867 matched BC gauges, 8 of them among the 453 the water balance uses or tests on.
   - (a) Recommended: move such a gauge to the nearest piece of the same river, within 500 m and with a drainage area within 2 % of the one it had. By a first count 29 of the 37 move, 7 of the balance's 8 among them. The Klinaklini's west channel gauge, which is on a channel by name, stays. Nothing published changes by itself, and a later edit undoes it. If the final count moves any other gauge, you are asked again.
   - (b) a smaller fix: move only where the river was already one of the five streams wet looks at. The Quesnel, Taku and Wapiti gauges stay on their side channels. A later edit undoes it.
   - (c) leave the matching as it is and list the gauges in the documentation. Nothing to undo.
   If not answered: the matching is left as it is, as (c), and #361 stays open with the count.
6. **If gauges move, when do the water balance and the temperature model pick up the new places?** At the five balance gauges that would move, the balance's published flow differs by at most 2.2 % between the two places.
   - (a) Recommended: at the next federal data release, when the balance is rebuilt anyway. Nothing published changes now. Until then the temperature model's gauge set cannot be rebuilt without a workaround, and when it is, the three gauges you chose on 2026-12-20 to leave where they are would move, unless you say otherwise then. It can be brought forward at any time.
   - (b) now. The balance and every report made from it are rerun, about a move's work of its own, and the published flow tables are uploaded over the live ones. The live tables can be put back only from a copy kept beforehand.
   If not answered: they wait for the next release, as (a).
7. **The scripts that track how stream flow has changed read approved federal days for each federal gauge. At the two gauges the province took over (Corkscrew Creek and Five Mile Creek), may they go on with the province's days, which nobody has approved?** The test of outside gauges already reads those two provincial records, as separate gauges; this would make them one record with the federal one.
   - (a) Recommended: yes, with the change dated in both written rules and each day counted once. Five Mile Creek joins only if decision 1 drops its high days; otherwise only Corkscrew Creek does. Naver Creek's reports and, where its numbers move, the comparison article are updated, and the test's result is shown under the old rule beside the new. A later edit and rerun undo it.
   - (b) no. The scripts go on reading those gauges to 2007 and 2015 only. Reports that the other batches affect are still rerun. Nothing to undo.
   If not answered: the rules stay as they are, as (b), and #316 stays open.

## Phase 1: batch 51, the regulation statuses and Five Mile Creek's years (#335, #321)

- [ ] Before building: the backlog's members re-check for batch 51, as /planning-init step 4 gives it
- [ ] Set up `data/`, and both sets of database variables (`WET_PG*`, and the bare `PG*` that `scripts/departure_site.R` reads): link the caches this move reads from the main checkout, copy `data/departure/`; confirm the database answers (`connect_timeout`) and stale first-party packages the work uses are current (fresh is behind; install and report it)
- [ ] #321: `scripts/station_hydat_join_years.R` → `data/checks/station_hydat_join_years_20261028.txt`: 08NH0001's daily and monthly flow against 08NJ168's own federal range and against 08NE087, 08NH115, 08NJ026, 08NJ130 and 08NJ160 (the plan's monthly count: above the 1983–2015 maximum for the calendar month at most references in every month from January 2021 to April 2023 but June 2021, and in October 2016 alone outside it); the day status and hour grades through the span; the first and last day of the excursion by a test stated in the script's header before it is run (the ratio outside each reference's 1983–2015 range for that calendar month, at most references); what the join's verdict is with the span left out. Runs in about a minute, byte-identical on a rerun
- [ ] #321: apply decision 1. Dropped or flagged days go through the read-time day rules in `R/wet_bcenv_daily.R` and into `wet_bcenv_read_key()`, with a test that reads them under both numbers and shows the days either side are kept. They are dropped after the plausibility cap's median is taken, so the cap does not move, and `?wet_station_daily` says so, since a gap inside one source gives no warning. `scripts/station_sources_harvest.R` gives the rule its own count and tag, where it would now call the days dropped "by the plausibility bound"; rerun it and `scripts/station_sources_bound.R`, whose complete-day count moves
- [ ] #335: rerun `scripts/station_regulation.R` on the live build (no request made: check the snapshot directory is unchanged after). Its "shipped before" comparison points at an older commit, so diff the table against the one shipped now, by station, and name why each moved status moved: the blending, or #374's area rule (HRB2634 and 08LG0013 are the two it can reach)
- [ ] Commit the reader, then the regulation table, then rerun `scripts/station_hydat_join.R` once (it refuses uncommitted code or registries, and the shipped-join tests fail until it has run); both pairs must still join, or stop and report. The registered rule is not edited
- [ ] `research/station_sources.md`: the counts under "Regulation per non-HYDAT station", and what Five Mile Creek's years are in place of "unresolved"

## Phase 2: batch 52, the day stamps and the all-zero record (#317, #319, #339)

- [ ] Before building: the backlog's members re-check for batch 52, as /planning-init step 4 gives it
- [ ] `scripts/station_day_stamps.R` → `data/checks/station_day_stamps_<read date>.txt`, one read of the provisional daily flow: stamp hour by station, offset and sub-drainage; the day label against HYDAT 20260717 at lags −1, 0 and +1; the stations whose every value is 0. The archive is live, so the report carries its read date and row count
- [ ] #319: the comment above `wet_provisional_daily()` states the two stamps, where each holds, and that the label matches HYDAT's day; give the counts the report gives (the plan's read found 18 UTC-7 stations at 08:00 UTC and 20 at 07:00, the issue 16 and 22: say which population each counts)
- [ ] #317: `wet_temp_daily()`'s step 2 names the Peace, the Liard and the Columbia and Kootenay basins; read `R/wet_bcenv_daily.R`'s "Peace and Liard" line against the provincial files and leave or correct it with the reason
- [ ] #339: apply decision 2 in the provisional reader, judged on the station's whole archive record, never on `from`/`to`, and carried to its real-time days, which would otherwise bring the zeros back; tests for an all-zero record, a record with some zeros, an all-zero provisional record after a HYDAT one, and a failed read; `?wet_station_daily` says it
- [ ] `devtools::document()`; `CLAUDE.md` "Station flow after HYDAT" and `research/station_flow_departure.md` where decision 2 needs them
- [ ] Decision 3: leave #325's three reports, and say in `CLAUDE.md` and `research/station_temperature_fill.md` that they are the record of the reader at v0.16.1; or rerun the chain

## Phase 3: batch 56, the snap (#345, #361)

- [ ] Before building: the backlog's members re-check for batch 56, as /planning-init step 4 gives it
- [ ] Tests first, on toy candidates: `lake` is `NA` on a refused snap (decision 4); a pick on its own line never moves; an off-line pick moves only within the distance and area limits; no river segment in reach leaves the pick; a segment with another watershed code is not the river; only an accepted pick moves, and only to a segment that is accepted too; a moved pick on an accepted snap has a `lake` that is not `NA`; ties go to the lowest segment id
- [ ] #345 and #361 in `R/wet_station_snap.R` under decisions 4 and 5. Under 5(a) the river's segments come from one query over the off-line picks only (own-line test as `routed_own_line_sql`, nearest first, the same watershed code as the pick's polygon), and return blue line, measure and codes, which `wet_snap_lake()` now looks up among the candidates alone; the distance search runs first in a query of its own (joined in one statement it passed 90 seconds). The two limits are arguments, the distance capped at `tolerance`. So every other station's result is untouched; `lake`, area, ratio and distance are then the new segment's. Document the rule in `?wet_station_snap`. `vm_catchments()` (`scripts/vignette_map_lib.R`) finds a snapped segment among `fwa_indexpoint()`'s five, so it takes the measure from the snap instead
- [ ] `scripts/station_snap_compare.R` → `data/checks/station_snap_compare_20260717.txt`: the picks before (the function at `dacbdc50`) and after, over every BC HYDAT gauge with a drainage area and every station a caller snaps, with each moved station's old and new segment, area, distance and published flow. Assert 08GE001 stays, 08KD006 is as it was, no accepted station becomes refused, and the moved list is the 29 in `findings.md`; any other goes to the owner
- [ ] From the moved list, name what each move stales, by caller: the balance's stations, `scripts/wb_output.R`, the departure and snow scripts, the baseline's frame, the bundles and maps, the air station check, the channel-scale pilot and `scripts/departure_pcic.R` (measured, not rerun). `scripts/temp_baseline_traits.R` stops where its snap differs from the stations file, so the frame waits on the refit: say so. For the air station check compare both snaps on one station list, since its live archive list moves by itself; rerun it and any bundle a moved station is in
- [ ] Decision 6: nothing rebuilt; `research/station_snap.md` lists the rows that will differ beside 08KD006. The baseline's three gauges stay where they are in its frame, by the owner's answer of 2026-12-20
- [ ] `scripts/station_regulation_lib.R`'s comment and `research/station_sources.md` say the regulation picker is the snap as it was before this change

## Phase 4: batch 53 and the reruns the first three batches owe (#316)

The amendments and the joined reads are built only under decision 7(a). The reruns happen whatever its answer.

- [ ] Before building: the backlog's members re-check for batch 53, as /planning-init step 4 gives it
- [ ] `/code-check` over Phases 1 to 3 first: a later fix under `R/` would stale the donor cache, and one in the two reader files the logger report
- [ ] Rerun `scripts/temp_baseline_loggers.R` as "Decided at the gate" says. `data/checks/temp_baseline_own_line.txt` is the record of its frame and is not rerun
- [ ] 7(a): a commit of its own, before any score: the dated amendment appended to `scripts/departure_donors_rule.R` and to `scripts/departure_site.R`'s header, saying what had been seen (the join's ratios, the donor report, this plan's probes), that Five Mile Creek joins only without its high days, that the "no unchecked day" sensitivity covers joined days too, and that the outside count falls from 75 to 73. The donor script's `rule_commit` moves to it in the next commit, and neither is rebased
- [ ] 7(a): `scripts/departure_site.R`: joined gauges in the box, and only those, read `c("hydat", "bcenv")`; a failed provincial read stops the run (its read muffles warnings today)
- [ ] 7(a): `scripts/departure_donors.R`: the HYDAT side reads the joined record, and the joined provincial stations leave the outside candidates; each station-day is mapped to one identity and the run stops on a day held twice; both rule versions are scored in one run on this move's inputs; the report's "approved days" line says what is read
- [ ] 7(a): tests: a joined pair counted once, a gauge that is not joined unchanged, and 08NH0001 put back among the candidates stops the run
- [ ] Commit, then the site runs, each followed by its snow run, Swift's and Naver's first (the donor script reads their reports), others beside them as the database and memory take. All seven if `scripts/departure_site.R` changed, since the bundle refuses series of another version; else those whose box holds a moved gauge. Naver's and Swift's reports name gauges that move; no Maxan or Gosnell report does, so Maxan's parity checks must still pass. A site with no joined and no moved gauge must be byte-identical (Gosnell's names the live build)
- [ ] The donor script, in the background (about 25 minutes cold; longer with two rule versions)
- [ ] Attribute the donor report's changes: batches 51, 52 and 56 (old rule, old report against new inputs) apart from #316 (old rule against new). 08NH0001 is the only outside station behind 7 of the 50 gauges scored leave-one-out and 8 of the 53 leak-free, so also compare the two rules on the gauges both score
- [ ] Commit the reports, then rebuild `inst/vignette-data/chinook_sites_values.rds` (it refuses an uncommitted tree); install the branch before building the article; where numbers moved, revise the article and `research/chinook_sites.md`, each sentence held by its check, within the article's word cap
- [ ] `research/station_sources.md` and `CLAUDE.md` say which record the departure scripts read at the two gauges

## Phase 5: close out

- [ ] The full test suite, split into independent groups of files run at the same time, with skips counted; `lintr` per file against `origin/main`; `pkgdown::check_pkgdown()`; `R CMD check`
- [ ] Every tracked report this move writes is byte-identical on a rerun, or says why it is not (the live archive)
- [ ] Run logs moved to the main checkout's `data/logs/341/`, and new caches with them
- [ ] `/code-check branch`, `/planning-archive`, `/gh-pr-push`; members left open by an answer are named in the pull request

## Owed at the end (reported, done after merge)

- [ ] The next HYDAT release's refit rebuilds the stations file under the changed snap (only under decisions 5(a) or (b) with 6(a)); the temperature baseline's frame can be rebuilt after it, with the owner asked about its three gauges

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: #335 by a station-by-station diff with a cause for each move; #321 by five references agreeing and a dated span; #317 and #319 by the stamps report; #339 and #345 by tests that fail on the code as it is now; #361 by the before-and-after comparison over every BC gauge with a drainage area; #316 by the once-only assertion and its planted break, both rule versions' verdicts and the byte-identical reports elsewhere.
