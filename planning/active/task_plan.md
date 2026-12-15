# Task: Backlog sweep 2026-12-15 (#329)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be
started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report (steps 0 to 4, run in the plan session); the
owner's yes to it is the go, and the build writes `planning/backlog.md`, files two umbrellas, edits move 42's umbrella
to carry #249's last ask, comments the three agreed closures' reasons, and opens one pull request that closes this
issue and the three closures when it merges.

Sweep: 2 moves, 5 batches, 3 closures, 59/59 placed

## Decided at the gate

- Started for the coordinator's plan gate, as a reviewed park, with no plan gate in its session; that
  gate never passes a sweep plan, so the owner's yes is the go (the owner's decision of 2026-11-18, and the sweep's own
  rule).
- Two new moves, not folds. No open move's batches touch the station files #316, #317, #319, #321 and #335 edit, and the
  only open temperature moves (37 and 38) carry plans already written in their members' bodies, which #331, #332 and
  #333 would rescope. So a station move (44) and a temperature-candidates move (45).
- Batch 52 (#317, #319) rides move 44, not a move of its own: its `R/` edits must land before batch 53's donor rerun,
  whose cache key hashes every file under `R/`, so the cache is built once (about 24 minutes cold), and both batches run
  where the provincial and archive caches are.
- #321 is batch 51's, not batch 53's: its body asks for its answer "before anything reads the joined Five Mile Creek series
  as one record (#316)", and it shares the join table and `research/station_sources.md` with #335's regulation rerun,
  whose md5 change refuses the join until it reruns.
- #331, #332 and #333 are one move in two batches, each candidate under its own registered rule, all three in new
  scripts only (as PR #337 did): the seasonal form and the two traits are scored on the baseline's frame and holdout
  through a side table keyed to the frame, so no file the recovery report hashes changes and neither the recovery nor
  the baseline reruns (a mechanism decision, after the Plan review; it also drops move 45's clash with moves 37 and 38 on
  the baseline's lib, frame and recovery files). The shared cost is the one scoring harness on one frame and holdout.
  The plan for move 45 may split batch 55 (a groundwater measure is research of its own); the split rule in the file's
  header covers it. #332 and #333 each close once their rule is scored and the follow-up (#332's trait on every
  segment; #333's equation term) is filed as its own issue.
- Batch 53 leaves `scripts/departure_pcic.R` as #122's record: it scores 1951–2012, before any provincial day.
- #330 is a single: an outside contributor's suggestion of a method (`{mgcv}` with the network as a Markov random field
  or a distance smoother) with no deliverable of its own. It names #214, and can join move 23 as a second network
  model scored on the same holdout once the owner says so. The plan posts nothing on it; a reply to the contributor is the
  owner's.
- #325 is a single: planned and built outside any move on its own branch; its pull request, PR #337, opened during the
  pass and closes it. Move 45's state cell is `**waiting** on PR #337`, the form the merge opens by itself.
- #336, filed one minute after the first freeze and found by the Plan review, is read and placed: a single, since the
  owner picks among its options (none chosen); the set is re-frozen at 59 before the go.
- #334 is a single beside #76: each of its edits changes a hashed file, so it rides the next province run and rescore
  (open decision 1).
- #249's last ask (the catchment reader timed over HTTPS into its research file) folds into batch 48 (move 42), which
  reads the published catchment tree through `wet_catalog()` and edits that file; move 42 is not the move that carried
  #249 (move 32), so the fold is allowed. Batch 48 also rewrites the "not yet published" status lines of the air and
  catchment research files; the publish research file's "not yet live" lines are already rewritten on move 34's branch.
- Model cells: move 44 `opus` (multi-file code with registered rules to amend: the rubric's default); move 45
  `fable then opus` (two registered rules and a groundwater measure to choose among unread sources: ambiguous design,
  routine build, as moves 31 and 32 were). No existing row's model changes.

## Open decisions

1. ECCC now serves HYDAT 2026-10-19, the trigger the owner set on 2026-10-27 for #76 (08KD006's snap) to ride "the next HYDAT release's refit"; #334 (the zone-share wording) rides the same refit, and no move plans it.
   a. Leave both as singles riding a refit no move plans yet; the refit is filed when the owner chooses (recommended: a whole province run, rescore, acceptance under the registered rule, segment tables and a publish, and everything pinned to release 2026-07-17, the departure scripts, the chinook article and the donor rule among them, then moves too)
   b. File the refit on HYDAT 2026-10-19 now as its own issue carrying #76 and #334; the next sweep places it, after move 34
2. Move 45 and move 23 (kriging) clash on one research file. By the sweep's default the new move waits on the open one, unless the report ranks it above.
   a. Move 23 waits on move 45 (recommended: move 23 already waits on an outside check, and move 45 settles the form and traits the kriging predicts and is built from)
   b. Move 45 waits on move 23, the default, so it waits on that outside check too

## The report

### Proposed closures

Three, each done, each filed by the owner, so each closes only on the owner's word (the yes to this report). The build
comments each reason and the pull request closes them at the merge.

- **#263** (ship zone-line blending at 20 km): done. Its body's asks and their verdicts: the two gate decisions, how a
  refit on the same release is accepted and the 20 km band (decided at move 28's gate, PR #288); the chain's four items,
  `R/wet_zone_soft.R` (done), the runoff map redrawn (done, ffb3c2d9), the three descriptions rewritten for blending
  (done, PR #288) and the article bundles (handed to #284, move 34); the fit refitted and accepted
  under `scripts/wb_refit_accept_rule.R` (done, PR #288); what moved written up (done, `data/checks/wb_refit_changes_20260717.txt`);
  the publish BUILD (done, PR #288); "Owed: the upload ... then this issue is done" (done: the live manifest's
  `wet_commit` is a1f0a66c, uploaded 2026-12-15, recorded on `main` in b3561e0a); the "Before the next publish BUILD"
  section (cleared by #266, as the body says). The articles and diagnostics that read the live build are #284 and #285
  (move 34), not this issue.
- **#44** (blend the zone adjustment across zone boundaries): done. Measure (done in #199), design (done), pre-register
  (done, `scripts/wb_zone_candidates_rule.R`), score (done, `data/checks/wb_zone_candidates_20260717.txt`), built (done in
  #266), "done once that build is uploaded" (done, as above).
- **#283** (pin the air tree's segment point datum step): done. The point made through `trait_point_pipeline` (done,
  PR #306); the air BUILD rerun and the segments whose cell moves counted (done, `data/checks/air_point_compare_2025.txt`: 8 cells changed);
  the upload (done: the live air manifest's `wet_commit` is cb9767d6, uploaded 2026-12-15, recorded on `main` in 02341dad).

Not closed: #249, whose third "Done when" item ("the published parts load by segment id for any watershed group") the
last pass tied to timing the reader over HTTPS into the research file, which is not done; it joins batch 48.

### Moves and batches

Two new moves (umbrellas filed by the build; `#9044` and `#9045` stand in for their numbers):

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| 44 | #9044 | 51, 52, 53: station sources on the blended build, the UTC-7 day stamps, the joined gauges in the departure scripts (5 issues) | open | B | 33, 34, 37, 38, 40, 41, 42 | opus |
| 45 | #9045 | 54, 55: the seasonal form, floodplain share and groundwater on the temperature baseline holdout (3 issues) | **waiting** on PR #337 | G | 33, 34, 37, 38, 40, 41, 42, 44 | fable then opus |

**Batch 51, station sources on the blended build** (#335, #321). Gate: a provincial year found not to measure the
gauge's flow goes to the owner (keep, flag or drop its days); the join's registered rule changes only by a dated
amendment. Why here: one session over the regulation snapshot, the provincial days and HYDAT; the regulation rerun
changes the status md5 the join table records, so the join reruns once, after #321 says what its two years are. The donor
test reads the regulation table too, so batch 53's donor report moves for two reasons, which the plan attributes apart.
**Touches:** `scripts/station_regulation.R`, `inst/extdata/station_sources/regulation_20261028.csv`,
`data/checks/station_regulation_20261028.txt`, `scripts/station_hydat_join.R`,
`inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`,
`scripts/station_hydat_join_rule.R`, `tests/testthat/test-station_hydat_join_rule.R` (only under an amendment),
`research/station_sources.md`, and a new `scripts/station_hydat_join_years.R` with its report under the checks folder.

**Batch 52, the UTC-7 stations' day stamps in the readers** (#317, #319). Gate: none for the owner, unless the label
check finds days labelled a day off; that fix changes what `wet_station_daily()` returns, so it goes to the owner.
`headless`: likely. Why here: both came from move 43's re-read and need one read of the archive's stamps by station;
their `R/` edits land before batch 53's donor rerun. **Touches:** `R/wet_temp_daily.R`, `man/wet_temp_daily.Rd`,
`R/wet_station_daily.R`, and a new `scripts/station_day_stamps.R` with its report, if the label check is kept as a script.

**Batch 53, the joined gauges in the departure scripts** (#316). Gate (the owner's, two registered rules): provincial
days admitted by a dated amendment to `scripts/departure_site.R`'s header rule ("HYDAT approved days only", #120's) and
to `scripts/departure_donors_rule.R`, each day counted once across a station's own and joined numbers. Why here: it reads
the join batch 51 checks, and rebuilds the donor cache once, after batch 52. Split from move 26. Waits on move 34, which
rebuilds the chinook sites bundle and edits the comparison article and `research/chinook_sites.md`. Run cost: the bundle
refuses a site series made by another version of the site script, so an edit to it reruns all seven site runs and their
snow runs; the plan says whether the reports' rule line changes at every site or only where a box holds a joined gauge.
`scripts/departure_pcic.R` stays #122's record (1951–2012, before any provincial day). **Touches:**
`scripts/departure_site.R`, `scripts/departure_donors.R`, `scripts/departure_donors_rule.R`,
`tests/testthat/test-departure_donors_rule.R`, `data/checks/departure_site_naver_bulk_20260717.txt`,
`data/checks/departure_site_naver_cotr_20260717.txt`, `data/checks/departure_site_snow_naver_bulk_20260717.txt`,
`data/checks/departure_site_snow_naver_cotr_20260717.txt`, `data/checks/departure_donors_20260717_20261028.txt`,
`inst/vignette-data/chinook_sites_values.rds`, `vignettes/articles/flow-change-sparse-gauges.Rmd`,
`research/chinook_sites.md`, `research/station_sources.md`, `CLAUDE.md`.

**Batch 54, the seasonal form at glacier and snowmelt streams** (#331). Gate: the rule registered before any score (the
group, the margin, the holdout); scored on predicted parameters or on the logger pool. Why here: it reuses #325's forms
(read, not edited) and the baseline's frame and holdout as moves 37 and 38 leave them, in new scripts only, so the
recovery's hashed code is untouched. **Touches:** `research/station_temperature_fill.md`, `research/README.md`,
`CLAUDE.md`, and a new `scripts/temp_seasonal.R` with its rule, lib, test and report.

**Batch 55, floodplain share and groundwater as baseline traits** (#332, #333). Gate: the groundwater measure, picked
once each candidate is read; which floodplain layer, and whether it covers every watershed group the frame holds; each
trait's rule registered before any score; a trait that passes enters `wet_segment_traits()` and the published catchment
tree only through its own issue (stored data, the owner's). Why here: both add an upstream-share trait, by the recipe the
catchment traits use, in one side table keyed to the baseline's frame, scored on batch 54's holdout by the same new
scripts. Each issue closes once its rule is scored and its follow-up is filed. **Touches:**
`research/station_temperature_fill.md`, `research/catchment_traits_segments.md`, and a new
`scripts/temp_trait_candidates.R` with its rules, side table and report.

Existing rows that change: move 42's state becomes `open` (the two uploads landed) and its batches cell gains "the
catchment reader timed (2 issues)", with `## Order` row 48 gaining #249; move 23's `waits on` gains 45 (open decision 2).
Batch 48's section gains #249's last ask and the two status lines, and its sentence on waiting for the uploads says they
landed. Singles: #263, #44, #283 and #249 leave; #325, #330, #334 and #336 join; #214's line names move 45. No model cell and no older Touches line changes.

### Ranked top three

1. **Move 34 (#291), in flight.** Built to its review on its branch; moves 24, 25, 33, 40, 41, 42, 44 and 45 wait on it,
   and its bundles read the blended build that went live today.
2. **Move 37 (#294), in flight.** The baseline rerun on the screened fill; moves 23, 33, 38, 40, 41, 42, 44 and 45 wait
   on it, and #336, which it found, waits on the owner's choice of option.
3. **Move 33's pull request (PR #290).** Built and held only for the two trees' uploads, both landed on 2026-12-15; it
   still waits on moves 34, 37, 38 and 40 for `CLAUDE.md`, as its row says, and moves 41, 42, 44 and 45 wait on it.

No recurrence promotes anything: no new issue names a failure seen again since it was filed.

### The lanes the pass makes

The lanes check over the draft prints no `UNKNOWN` and 16 new clashes, every one with a new move:

- Move 44 clashes with 33, 37, 38, 40, 41 and 42 on `CLAUDE.md`, and with 34 on the chinook sites bundle, the comparison
  article, `research/chinook_sites.md` and `CLAUDE.md`. Move 44 waits on all seven. Batches 51 and 52 share no file with
  them; batch 53's `CLAUDE.md` line (the sentence saying the departure scripts read the joined gauges' HYDAT years only)
  is what holds the move, and it cannot be left stale.
- Move 45 clashes with 33 (`CLAUDE.md`, `research/catchment_traits_segments.md`), 34 (`research/README.md`, `CLAUDE.md`),
  37 and 38 (`research/station_temperature_fill.md`, `research/README.md`, `CLAUDE.md`), 40 (`research/README.md`,
  `CLAUDE.md`), 41 (`CLAUDE.md`), 42 (`CLAUDE.md`, `research/catchment_traits_segments.md`) and 44 (`CLAUDE.md`). Move 45
  waits on all eight.
- Move 23 clashes with 45 on `research/station_temperature_fill.md`; open decision 2 says which waits.

No older batch's Touches line is narrowed.

### Research issues

None. Seven files are flagged, each settled by an earlier pass: `runoff_prior_art.md` by age (#265, batch 46), and six
by words alone, each organised by topic and verified since 2026-11-27. `station_water_temperature.md` is no longer
flagged.

### The umbrellas, as the build files them

**Title:** `Backlog move 44: Station sources on the blended build, the UTC-7 day stamps, and the joined gauges in the departure scripts`

```markdown
**If we do it:** each non-HYDAT station's regulation status reads the published flow as it ships; Five Mile Creek's two outlying provincial years are explained before anything reads the joined record; the readers' documentation says which stations' day stamps are UTC-7 and what hour each stamp is; and the departure scripts read the two joined gauges' own 1981–2010 baselines into recent years. **If we never do:** the statuses rest on the build before blending, the joined record carries two unexplained years, `wet_temp_daily()`'s documentation names only some of the UTC-7 basins and a comment gives 16 stations' stamps the wrong hour, and a departure at Corkscrew or Five Mile Creek is read from donors alone.

Order: `planning/backlog.md`, move 44. Run `/planning-init <this issue>`: one phase per batch, one PR, batches in the order 51, 52, 53. It waits on moves 33, 34, 37, 38, 40, 41 and 42 (`CLAUDE.md`; with 34 also the chinook sites bundle, the comparison article and `research/chinook_sites.md`).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 44, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 51: station sources on the blended build

**Why here:** #335 reruns `scripts/station_regulation.R` from its WFS snapshot (no new request) on the blended build, whose regulation report still names the catalog digest of the build before it; a station moves only where its licensed share crosses 10 % of a `pick` that is the balance. #321 finds why 08NH0001's 2021 and 2022 provincial years, joined under 08NJ168, sit two to three times above every HYDAT year against the reference gauge (a rating change or gauge move, the reference gauge in the November 2021 atmospheric river, or the days' provincial status), before batch 53 reads the joined record as one series. The join table records the regulation table's md5, and `wet_hydat_joins()` refuses a joined number when it differs, so the join reruns once, after both. The donor test reads the regulation table too, so batch 53's donor report moves for this reason and for #316's, which the plan attributes apart. #335 was filed by move 34, so it joins a move other than that one.

**Touches:** `scripts/station_regulation.R`, `inst/extdata/station_sources/regulation_20261028.csv`, `data/checks/station_regulation_20261028.txt`, `scripts/station_hydat_join.R`, `inst/extdata/station_sources/hydat_join_20261028.csv`, `data/checks/station_hydat_join_20261028.txt`, `scripts/station_hydat_join_rule.R`, `tests/testthat/test-station_hydat_join_rule.R` (only under an amendment), `research/station_sources.md`, and a new `scripts/station_hydat_join_years.R` with its report under the checks folder (named at the plan gate)

**Decided at the gate:** a provincial year found not to measure the gauge's flow goes to the owner (keep, flag or drop its days), never decided by the plan; the join's registered rule changes only by a dated amendment.

| issue | title |
|---|---|
| #335 | Station regulation statuses on the blended discharge build (from move 34) |
| #321 | Why 08NH0001's 2021 and 2022 provincial years sit far above every HYDAT year |

## Batch 52: the UTC-7 stations' day stamps in the readers

**Why here:** #317 names the basins UTC-7 covers in `wet_temp_daily()`'s documentation (the Peace, the Liard, and the Columbia and Kootenay basins), where it says "the Peace and parts of the Kootenays". #319 corrects the comment above `wet_provisional_daily()` in `R/wet_station_daily.R`, which says every daily flow stamp is 08:00 UTC, local midnight: at the 16 UTC-7 stations with flow in the Peace and the Liard it is 01:00 local standard time; and it measures whether those days' date labels match the day each mean covers. Both came from move 43's re-read and need one read of the archive's stamps by station. Their edits under `R/` land before batch 53 reruns the donor test, whose cache is keyed on every file there, so that cache is built once.

**Touches:** `R/wet_temp_daily.R`, `man/wet_temp_daily.Rd`, `R/wet_station_daily.R`, and a new `scripts/station_day_stamps.R` with its report under the checks folder, if the label check is kept as a script (named at the plan gate)

**Decided at the gate:** nothing for the owner, unless the label check finds days labelled a day off: that fix changes what `wet_station_daily()` returns at those stations, and goes to the owner.

| issue | title |
|---|---|
| #317 | wet_temp_daily() documentation: the UTC-7 stations are the Peace, the Liard and the Columbia and Kootenay basins |
| #319 | Daily flow stamps at 16 UTC-7 stations are 01:00 local standard time; the comment says local midnight |

## Batch 53: the joined gauges in the departure scripts

**Why here:** #316 has `scripts/departure_site.R` and `scripts/departure_donors.R` read the two HYDAT gauges the provincial station at their site continues (Corkscrew Creek, 08JC017 by 08JC0002; Five Mile Creek, 08NJ168 by 08NH0001) with `c("hydat", "bcenv")` where `wet_station_list()`'s `continues_hydat` names the gauge, each day counted once across a station's own and joined numbers. Both scripts' registered rules read HYDAT approved days only, so provincial days enter only by a dated amendment to each. The tracked reports whose box holds either gauge are rerun (Naver Creek's two site reports, their two snow reports and the donor report); where Naver's numbers move, the chinook sites bundle and the comparison article follow. The bundle refuses a site series made by another version of the site script, so an edit to it reruns all seven site runs and their snow runs. `scripts/departure_pcic.R` scores 1951–2012, before any provincial day, so it stays #122's record. It reads the join batch 51 checks, and rebuilds the donor cache once, after batch 52. Split from move 26, so it joins a move other than that one.

**Touches:** `scripts/departure_site.R`, `scripts/departure_donors.R`, `scripts/departure_donors_rule.R`, `tests/testthat/test-departure_donors_rule.R`, `data/checks/departure_site_naver_bulk_20260717.txt`, `data/checks/departure_site_naver_cotr_20260717.txt`, `data/checks/departure_site_snow_naver_bulk_20260717.txt`, `data/checks/departure_site_snow_naver_cotr_20260717.txt`, `data/checks/departure_donors_20260717_20261028.txt`, `inst/vignette-data/chinook_sites_values.rds`, `vignettes/articles/flow-change-sparse-gauges.Rmd`, `research/chinook_sites.md`, `research/station_sources.md`, `CLAUDE.md`

**Decided at the gate (the owner's, two registered rules):** provincial days admitted by a dated amendment to `scripts/departure_site.R`'s header rule ("HYDAT approved days only") and to `scripts/departure_donors_rule.R`, each day counted once across a station's own and joined numbers.

| issue | title |
|---|---|
| #316 | Read the joined HYDAT gauges in the departure scripts |
```

**Title:** `Backlog move 45: The seasonal form, floodplain share and groundwater on the temperature baseline holdout`

```markdown
**If we do it:** we learn, each under a rule registered before any score, whether air2stream's seasonal form helps where glaciers or late snowmelt drive the water, and whether floodplain extent or groundwater upstream helps predict a reach's water temperature; what passes, the reach model starts from. **If we never do:** glacier-fed reaches keep the air-only form, which misses them by about 145 °C-days of growing-season degree days against about 116 elsewhere, and two candidate traits that bear on warming are never tested.

Order: `planning/backlog.md`, move 45. Run `/planning-init <this issue>`: one phase per batch, one PR, batch 54 first. It waits on the merge of PR #337 (#325, air2stream with discharge, whose forms and scores batch 54 reuses), and on moves 33, 34, 37, 38, 40, 41, 42 and 44 (`CLAUDE.md`; with 37 and 38 the baseline's frame and holdout, which they rerun first, and its research file). Move 23 (kriging) waits on this move.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 45, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 54: the seasonal form at glacier and snowmelt streams

**Why here:** #331 tests air2stream's five-parameter seasonal form, which needs no discharge, where glaciers or late snowmelt drive the water. In #325's breakdown (seen after its run, so not a test) the seasonal term cut the air-only form's growing-season degree-day error at the 70 glacier stations from 144.9 to 135.7 °C-days. The five parameters are predicted from catchment traits and scored on data those numbers were not drawn from (the whole-station holdout's predicted parameters, or the logger pool), beside the three-parameter baseline in the group and outside it. It reuses #325's forms (`scripts/temp_flow_forms.R`, `scripts/temp_flow_lib.R`, read, not edited) and the baseline's frame and holdout as moves 37 and 38 leave them. As PR #337 did, it is new scripts only, so no file the recovery report hashes changes and neither the recovery nor the baseline reruns.

**Touches:** `research/station_temperature_fill.md`, `research/README.md`, `CLAUDE.md`, and a new `scripts/temp_seasonal.R` with its rule, lib, test and report (named at the plan gate)

**Decided at the gate:** the rule registered before any score: the group (glacier share upstream, and the snowmelt date or not), the margin, the holdout; scored on predicted parameters or on the logger pool.

| issue | title |
|---|---|
| #331 | The seasonal form at glacier and snowmelt streams: does it beat air alone on the baseline holdout? |

## Batch 55: floodplain share and groundwater as baseline traits

**Why here:** #332 computes each station's upstream floodplain share (floodplain area over upstream area) from the published valley-bottom and floodplain layers, built from the national 30 m DEM and the Freshwater Atlas. #333 first finds a province-wide measure of groundwater contribution (a baseflow index from separating flow at the gauges and carried to segments, aquifer or surficial geology mapping, or a modelled baseflow share); a groundwater term in the equation comes later, only if the trait points that way. Each is an upstream-share trait computed by the recipe the catchment traits use, in one side table keyed to the baseline's frame (new scripts only, as batch 54), and scored on batch 54's holdout. Each issue closes once its rule is scored and its follow-up is filed as its own issue: for #332 the trait on every segment, in `wet_segment_traits()` and the published tree, if it passes; for #333 the groundwater term in the equation, if the trait points that way.

**Touches:** `research/station_temperature_fill.md`, `research/catchment_traits_segments.md`, and a new `scripts/temp_trait_candidates.R` with its rules, side table and report (named at the plan gate)

**Decided at the gate:** the groundwater measure, picked once each candidate is read; which floodplain layer, and whether it covers every watershed group the frame holds; each trait's rule registered before any score; a trait that passes enters `wet_segment_traits()` and the published catchment tree only through its own issue (stored data, the owner's).

| issue | title |
|---|---|
| #332 | Floodplain extent upstream as a catchment trait: test it on the baseline holdout |
| #333 | Groundwater in the temperature model: a groundwater trait first, an air2stream term later |
```

**Move 42's umbrella (#308), edited, not filed.** Three edits to its current body (each old text occurs once in it
today):

1. Old, then new:

```text
It waits on the owner's uploads of the catchment tree and of the air tree move 39 rebuilds, and on moves
```

```text
The owner's uploads of the catchment tree and of the air tree move 39 rebuilt, which it waited on, landed on 2026-12-15; it waits on moves
```

2. At the end of batch 48's "Why here" paragraph, old, then new:

```text
Filed by move 39, so it joins a move other than that one.
```

```text
Filed by move 39, so it joins a move other than that one. #249's last ask joins it: the catchment reader, `wet_segment_traits()`, timed over HTTPS on the published tree and written into `research/catchment_traits_segments.md`, which this batch edits and whose tree it reads; move 32 shipped every other ask of #249. The "not yet published" status lines of `research/air_temperature_segments.md` and `research/catchment_traits_segments.md` are rewritten for the uploads with it.
```

3. After the members table's #302 row, a new row:

```text
| #249 | Catchment traits and a prediction point for every stream segment |
```

### The closure comments, as the build posts them

- #263: `Done: the blended publish BUILD is live (manifest wet_commit a1f0a66c, uploaded 2026-12-15, recorded on main in b3561e0a), the upload this issue owed. The articles and diagnostics that read the live build are #284 and #285 (backlog move 34). Closed by the backlog pass of 2026-12-15 (#329).`
- #44: `Done: zone-line blending ships in the live build (a1f0a66c, uploaded 2026-12-15), the map without steps at zone lines this issue asked for (built in #266 for #263). Closed by the backlog pass of 2026-12-15 (#329).`
- #283: `Done: the air tree rebuilt with the pinned segment point is live (manifest wet_commit cb9767d6, uploaded 2026-12-15, recorded on main in 02341dad); the segments whose cell moved are counted in data/checks/air_point_compare_2025.txt. Closed by the backlog pass of 2026-12-15 (#329).`

### Placed count

The frozen set is 59 open issues (in `findings.md`). Placed after this pass: 59. Of those, 25 are members of open
moves' batches (#316, #317, #319, #321, #331, #332, #333 and #335 placed by this pass, and #249 folded into batch 48;
#244, #258 and #265, batch 33's, are carried by batch 46), 10 are the open moves' umbrellas (#239, #240, #241, #280,
#291, #294, #295, #299, #307, #308; the new two are filed by the build and are not in the frozen set), 20 are singles
(#325, #330, #334 and #336 added), and 3 are closed by this pass (#263, #44, #283). #329, this sweep's own issue, is named only on the
`**Verified:**` line and counted placed, as every earlier pass counted its own. None is transferred or on a track. None is
newly left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing

## Phase 1: Write the pass (sweep steps 0, 5 and 6)

- [ ] Catch up first: `git fetch -q origin && git merge origin/main`. Where `planning/backlog.md` changed since d7e3573f
  (move 34, 37 or 33 merged, a tick, a closure), apply the patch under `## Draft text` in `findings.md` with `--3way` or
  by hand to `main`'s file as it now stands, apply each `GO-CLOSED` step 5 prints, and re-read the open moves' claims
  (the claim read on each open umbrella) and the three live manifests, rewriting the `**Verified:**` block's clauses where
  they changed
- [ ] `/backlog-sweep` step 0 again; write `findings.md`'s `## Frozen set` to the
  frozen set file under the git directory every time, replacing whatever file is there (an earlier run's set must not stand), and refuse
  when that section is missing or empty
- [ ] Step 5: re-list against the frozen set (apply each `GO-CLOSED`, leave each `GO-NEW` for the next pass, name each
  `GO-MERGED`), then write the pass into `planning/backlog.md` from the patch under `## Draft text` in `findings.md`.
  Then run the coverage check with `SWEEP_ISSUE=329`
- [ ] Step 6: after the go stamp, draft the two new umbrella bodies above as the step's umbrella drafts
  under the git directory; save #308's body as it stands beside them under a name the step's draft count does not read,
  and draft the whole new body, the three edits above applied to it, as the third draft (three drafts). Run the
  public scan over `planning/backlog.md` and the three drafts, and the same masked public scan over
  `planning/active/task_plan.md` and `findings.md` before the push. A body the scan makes you rewrite goes under
  `## Open decisions` for the owner to read again, and is not filed

## Phase 2: File the umbrellas, edit #308, comment the closures (sweep step 7)

- [ ] File move 44's and move 45's umbrellas with `--body-file` and the titles above; the members check on each new body lists #335 and #321 under 51, #317 and #319 under 52, #316 under 53; #331
  under 54, #332 and #333 under 55
- [ ] Write the two numbers in place of `#9044` and `#9045` everywhere in `planning/backlog.md` (Moves rows, `## Order`
  rows, batch carry lines) and in move 45's body where it names move 44 by number (it names none by issue number today)
- [ ] Re-read #308 first. If its claim is not empty, change nothing on it and write that under `## Open decisions`. If
  its body is not byte for byte the saved copy, redraft from the body as it now is and scan again. Then
  `gh issue edit 308 --body-file` with the draft, and its member list reads #302 and #249 under 48
- [ ] The tick check on a copy, then the lanes check over the file: the 16 new clashes and no `UNKNOWN`; move 23's `waits on`
  `20, 31, 37, 38, 45`; then the model check
- [ ] Comment each closure's reason on #263, #44 and #283 (the text above), without closing them: the pull request body
  closes them at the merge

## Phase 3: Commit, review, archive, pull request (sweep step 8)

- [ ] Step 8 on this branch, never the default branch: open any move whose PR merged, then commit `planning/backlog.md` alone
  ("Backlog pass: 2 moves, 5 batches, 3 closures (#329)"); no answer ledger in this repo
- [ ] `/code-check` after the last edit to `planning/backlog.md`; a fix it makes to an umbrella's text is scanned again and
  written under the same byte-for-byte guard
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #329`, `Closes #263`, `Closes #44` and
  `Closes #283`, each outside any code span

## Validation

- [ ] Tests pass (no code changes; the coverage, tick, lanes and model checks are this pass's tests)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the coverage check places all 59 frozen issues bar #329; the tick check ticks every open move
on a copy, moves 44 and 45 included (each batch section carries its line); the lanes check prints the 16 new clashes and no
`UNKNOWN`; the public scan reads the file and the three bodies clean; the members check reads each new umbrella's members
under their batches and #249 under batch 48 of #308's body; the backlog parser reads move 42 `open`, move 45
`waiting`, and move 23's `waits on` as `20, 31, 37, 38, 45`.
