# Task: Backlog move 46: The baseline frame's gauges off their own line, and the Nadina River logger's stream (#353)

**If we do it:** three gauges in the whole-station temperature baseline take their catchment traits from the right polygon, or are known to be fine as they are, and the Nechako logger NHG_01FW014 gets a stream, before the seasonal form and the candidate traits are scored on that frame. **If we never do:** those gauges' traits stay the river's polygon's, unexamined, under every later score, and the logger stays unplaced.

Batch 58, members #351 and #348. One pull request. The move's own text is #353's body; the two members' bodies carry no comment that asks for anything beyond their checkboxes, each of which is named in a phase below.

## Decided at the gate

The plan was drafted without a plan gate in its pane and parked for the coordinator's (2026-12-19). The plan review ran before the park (`planning/active/review-plan.md`); each phase says what it changed.

The owner's answers (#353's body, "### Answered at the plan gate, 2026-12-19"), recorded at the resume; the questions as asked are in this file at 13517dfc:

1. **The three gauges:** (a), left where they are in this move. The wrong segment under flow reads is filed as its own issue against the snap. If the measurement shows a score moving past decision 2's bar with a gauge on the river's own segment, the build stops that phase and asks.
2. **How far counts as moved:** (a), a printed digit: a rule statistic of either pool that prints differently from its committed report (one decimal for the gauges, two for the loggers), or a verdict whose words change.
3. **If the frame changes, before or after the catchment traits tree's rebuild:** (a), before.
4. **The Nadina River logger:** (a), placed only if what the holder published names the reach or shows the logger against the lake and the river's mouth; a map of the whole watershed does not count. Otherwise it stays unplaced and #348 ends there.

Corrected at the resume: decision 1's text said the river's own segment is in the gauge's present polygon at two of the three. That is the river's nearest segment *inside that polygon*. By `own_line_pick()` as this plan defines it, the nearest is 701621626 at 08MH141 (14 m, polygon 8898955) and 707355445 at 08NM050 (19 m, polygon 10637825), so all three change polygon; both were cut from the full run with the other two.

Decided in this plan (mechanism, each with its reason):

- **Phase 1 changes nothing a score is made from.** The measurement is a new script with a tracked report, outside every code list (`tb_code_files`, `tbl_code_files`, `trait_code_files`) and outside the alignment check's `scope`: it makes no modelling choice, it runs the baseline's and the logger pool's own functions on arranged copies of the frame. The review checked that those functions take in-memory frames and that no test lists `scripts/`. So nothing reruns unless decision 1 changes the frame or the logger is placed.
- **The measurement first reproduces what is committed.** The gauge scoring is top-level code in `scripts/temp_baseline.R` that `tb_take()` cannot take, so the script restates that glue. That is why it must give both pools' statistics as the committed reports print them before it scores any arrangement, and why a planted change must move a statistic.
- **"The river's own segment" is one function**, `own_line_pick()`, a single top-level assignment in the measurement script: among the segments within the snap's 1,000 m of the gauge's HYDAT point, on the stream the gauge's name gives (`stream_of()`, `scripts/station_sources_lib.R`), that pass the own-line test, have a lookup polygon and an area ratio inside the snap's own tolerance, the nearest, ties by `linear_feature_id`; none is a stop. If decision 1 is (b) the frame script takes it from the measurement script with `tb_take()`, so there is one definition, and the measurement script stays as it was run: its report is a record at frame `df0de9be8a` and it refuses another frame.
- **The gate's "polygon of the stream they sit on" is read as the river's own segment** (review, S1). None of the three sits on a stream with a usable polygon of its own: the two side channels carry the river's code and polygon, and 08NM050's 12 m connector is on a tributary whose polygons sum to 1.28 km², against the gauge's 5,956 km², which `wet_station_snap()`'s own area test refuses. That stream's area is reported and not scored. Decision 1 says so to the owner, and #351's body is rewritten to say it.
- **A checked segment is read by its id, not from a longer candidate list** (review, B1). `fwa_indexpoint()` returns one candidate a stream, its nearest point: at the logger's point with 20 candidates it returns 14 rows, the Nadina River's being its line through the lake (701169493, 539 m), never the segment above the lake (701166570, 799 m). So "the named river was the 8th", in #348 and #353, is the lake line. No candidate count is added and the station regulation rule is not touched.
- **#348's third box (should "no candidate on the named stream" look further) is measured, not built.** A site the name leg would place otherwise is a change to the logger pool's sites, so it is filed as its own issue naming move 46 and placed nowhere in `planning/backlog.md`, as the move's split rule says.
- **Where it runs.** Where the validation's pinned caches, the gauge frame and its scores, the logger inputs' sources (wet's logger cache, cd's cube at 0.6.13), the pinned HYDAT release, the water balance's stations file, fwapg with the main-flow tree, and the alignment check's PDFs are. The worktree holds no data: `data/temp_fill` and `data/wb_small_basin` are links to the main checkout's; so is `data/temp_baseline` (a rerun adds files named by their key beside the old ones and overwrites none); `data/wb/stations_<release>.rds` is linked and `data/wb/<run>/upstream` is a link to the 282-watershed cut move 38 used. Upstream means the cut lacks are cut from the full province run by the recipe in `planning/archive/2026-11-issue-213-temp-baseline-whole-station/progress.md` (Phase 2).
- **cd stays at 0.6.13 and gsdd at 0.3.0.9007**, the logger pool rule's pins: the build updates neither.
- **A question to the holder is drafted in the build's report to the owner, never into the repo**, and nothing is sent.
- **Research text pays for itself.** `research/station_temperature_fill.md` stood at 3,886 words against the 3,817 move 38 recorded as its cap: what a phase adds there it takes out of text it supersedes, and each of the eight figure literals the alignment check holds to that file still occurs once.

## Open decisions

5. **The scores moved past the bar, by hundredths of a °C-day: leave the three gauges where they are, or move them?** With the three on the river's own segment no verdict changes and every gauge-pool statistic prints as published (largest shift 0.019 °C-days). Three logger-pool statistics print differently in their second decimal: the regression blocked 245.87 to 245.89 and leak-free 250.44 to 250.46, the nearest-stations mean leak-free 245.02 to 245.03. Decision 2's bar is a printed digit, so decision 1 (a) stops here (`data/checks/temp_baseline_own_line.txt`).
   - (a) Recommended: leave them, as decision 1 (a). The traits differ by under 0.01 of a standard deviation, so the catchments are right. The wrong segment under flow reads is the real defect, and it is filed against the snap.
   - (b) move them to the river's own segment now: the frame's key changes, and the recovery, the baseline, the logger pool and the alignment check rerun; PR #337's reports go stale.
   If not answered: Phase 2 is not built and #351 stays open.

## Phase 1: The three gauges measured (#351)

Changes no file a score, a frame or a published tree is made from.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" NewGraphEnvironment/wet 353 353-backlog-move-46-the-baseline-frame-s-gau --batch 58` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop. It covers every phase below, all of them batch 58's.
- [x] Read the owner's answers in #353's body (its last `### Answered at the plan gate`), record them under "Decided at the gate" and move them out of `## Open decisions`. Decision 2's bar is a constant in the script before any score is read.
- [x] The worktree's data, as "Where it runs" says; `WET_PG*` at the fwapg that holds the main-flow tree; cd 0.6.13 and gsdd 0.3.0.9007 installed (checked, not changed). Run logs under `data/logs/353/`.
- [x] (Four polygons in the end: 8898955 and 10637825 too, see "Corrected at the resume".) First, the upstream means the cut is known to lack (review, O3 and A2): polygon 7712431 (08KH006's river segment, 702643531) and 9823778 (the Nadina River above the lake, 701166570), cut from the full province run. If that run cannot be reached: 08MH141 and 08NM050 are measured (their river segments, 701621541 and 707355666, are in polygons the frame already has), 08KH006's alternative is printed as not read, the report's last line says incomplete, that goes under `## Open decisions`, and the logger is not placed in this move.
- [x] `own_line_pick()` with its test, `tests/testthat/test-temp_baseline_own_line.R`, which takes it with `tb_take()`: made-up candidates for the nearest, the tie, a nearer segment that fails the own-line test or has no polygon, an area ratio outside the snap's tolerance, and none left (a stop). A restored defect (the own-line test dropped) turns it red.
- [x] `scripts/temp_baseline_own_line.R`, writing `data/checks/temp_baseline_own_line.txt` (names the frame key, both code md5s, the logger inputs' md5, the logger rule's commit and the published discharge build; byte-identical on a rerun against the same build; refuses a frame other than `df0de9be8a`, whose record it is):
  - every kept station's segment read from fwapg with `routed_own_line_sql` (taken with `tb_take()` from `scripts/pcic_routed_lib.R`): edge type, stream order, the two halves of the own-line test, the lookup polygon, and whether the main-flow tree holds it. It stops unless each station's polygon and codes equal the frame's, and unless the stations failing the test are exactly 08KH006, 08MH141 and 08NM050 (enumerated over all 209, then compared; a fourth stops the run and goes under `## Open decisions`);
  - why the snap is where it is: each failing gauge's candidates by `rg_sql_snap` (`scripts/station_regulation_lib.R`) at the snap's defaults, 1,000 m and 5, with each one's area ratio and distance (`wet_station_snap()` returns only its pick);
  - per failing gauge, `own_line_pick()`'s segment, its polygon, codes, distance, accumulated area and area ratio against HYDAT's gross drainage area, and its eight traits by the frame's own recipe (`upstream_read()` and `cover()` from `scripts/temp_baseline_traits.R`, the frame's glacier and lake caches), beside the frame's, with the differences; and the area of the snapped segment's own stream where it has polygons of its own;
  - deciding nothing alone: the published `pick` mean annual flow (`wet_segment_monthly()`, month 0) at the snapped segment and at the river's own, beside the gauge's own 1981–2010 mean where it has one;
  - the reproduction: the gauge pool's seven statistics from the frame and the pinned caches through `tb_cv()`, `tb_run()`, `tb_score()` and `tb_statistic()`, and the logger pool's through `tbl_frame()` and `tbl_score()` on inputs read as the logger script reads them, each equal to its committed report's rows as printed; refused otherwise. It calls none of `tbl_inputs_fixed()`, `tbl_gauge_held()` or `tb_recovery_first()` on an arranged frame;
  - three arrangements scored the same way: as it is; the three on the river's own segment (segment, polygon, codes, distance, area ratio, `lake`, area and traits replaced, `related` rebuilt by `share_related()`, folds by `wet_cv_folds()`); the three dropped (206 gauges). For each: both pools' statistics by candidate and pool, the benchmarks, `tb_verdict()` and `tbl_verdict()`, the transfer differences, each beside its unrounded difference from "as it is", and one line per arrangement saying moved or not moved by decision 2's bar;
  - `WET_OWN_LINE_PLANT=1` shifts one trait of one gauge by 1 % and writes no report; it must change that gauge's own row of the per-station errors and the unrounded statistic (review, C1: a printed mean over 209 stations might not register), its log under `data/logs/353/`.
- [x] The code-list tests still pass (`tests/testthat/test-temp_baseline_lib.R`, `test-temp_baseline_loggers_lib.R`, `test-segment_traits_lib.R`), and `data/checks/temp_baseline_recover.txt` still names the code md5 as loaded.
- [x] `findings.md`: the measurement's numbers. Commit; `/code-check branch` once before the pull request.

## Phase 2: The three gauges, by the owner's choice (#351)

The branch that runs is decision 1's answer; unanswered, (a).

Under (a):

- [ ] If the "river's own segment" arrangement moved past decision 2's bar: write that under `## Open decisions` in the required shape, build nothing more of this phase, leave #351 open, and go on to Phase 3.
- [ ] File the issue against the snap: a river's gauge can be snapped to a side channel or a connector in the right polygon, so reads by segment (modelled flow, the main-flow tree: 08KH006's segment is off it) get the wrong line; the three temperature gauges and the water balance's two; what Phase 1 measured. It names move 46 and is placed nowhere in `planning/backlog.md`.
- [ ] `research/station_temperature_fill.md`, the frame's section: why the three sit where they do, that their polygons are the river's, what moving or dropping them would do, and the open issue. `research/catchment_traits_segments.md` only where a sentence about `other_line` rows at the frame's stations needs it. `CLAUDE.md`: the script and its report, one clause beside the frame script's. #351's body rewritten to say what was found, how "its own reach" was read, and what was chosen.
- [ ] No file in a code list or in the alignment check's `scope` is in this phase's diff (`git diff --name-only origin/main...HEAD` against the four lists), so nothing reruns for the gauges.

Under (b) or (c):

- [ ] If a verdict of either pool changes under the chosen arrangement in Phase 1's report: write that under `## Open decisions`, change nothing in the frame, and go on to Phase 3 (review, O2: the owner chose before a number existed).
- [ ] Tests first. (b): the frame script takes `own_line_pick()`; the test derives that the measurement script then belongs in `tbl_code_files` and `trait_code_files`, as their derivation tests demand. (c): the reason order, which means first making a function of the inline chain at `scripts/temp_baseline_traits.R:220-225`. A restored defect turns one red.
- [ ] `scripts/temp_baseline_traits.R`: (b) after the snap and after the check against the water balance's stations file (made on the snapped segments, the moved gauges then listed), a gauge failing the own-line test takes the river's own segment and that segment's polygon, codes, distance, area ratio and `lake` (as `wet_station_snap()` reads it there), and the frame report lists each move; or (c) the reason "off its watershed's own line", after "not snapped". Kept as they are, because other code takes or anchors on them: the single top-level assignments `stuck_sd`, `truth_split`, `min_frac`, `upstream_read`, `cover`, `q_lake`, `lk_table`, `lk_key`, `f_lk`, and the header lines the alignment check quotes (`scripts/temperature_bayesian_alignment_check.R:87-88, 182-183`).
- [ ] Rerun, each from a committed tree with nothing edited while it runs:
  - the frame (new key). `scripts/temp_baseline_frame_compare.R df0de9be8a` exits 1 by design under (b), the three being shared stations whose held columns differ: read its output, which must name those three alone, in the columns above. Under (c) it passes on 206 shared stations. A fourth station or another column: stop, under `## Open decisions`. Commit;
  - the recovery: PASS twice, commit. A FAIL stops the phase and is reported; nothing is scored;
  - the baseline's scores, commit. They equal Phase 1's arrangement as printed: two paths, one answer.
- [ ] Expected red until Phase 4's amendment: `tests/testthat/test-temp_baseline_loggers_lib.R:353-354` holds `tbl_gauge_frame` to the baseline's report.
- [ ] Where a printed score or the station count moved: the alignment check's `figures` literals (`scripts/temperature_bayesian_alignment_check.R:173-176` hold `298.0` and `97.5` to the baseline's report) with both research files; and `data-raw/temperature_vignette_data.R`, which copies the count and each run's `gsdd_mae` into `inst/vignette-data/temperature_values.rds` for `vignettes/articles/segment-temperature.Rmd` (rounded to 5), rerun where its inputs are, or listed under "Owed at the end" with the reason.
- [ ] Then Phase 3, then Phase 4 (review, O1: one amendment and one rerun serve both), then the research files and `CLAUDE.md` as under (a), with the new frame key wherever a current statement names it. Records that name `df0de9be8a` as their own build's frame (`scripts/channel_temp_rule.R`, `data/checks/channel_temp_compare.txt`, `research/pcic_channel_scale.md`) stay.

## Phase 3: The Nadina River logger's stream (#348)

- [x] Read what the holder published beyond the site sheet, each with its read date: the package's map (in the supplementary archive wet's cache already holds), the record page's description and any report it cites (the host's robots.txt read first; one request each, logged under `data/logs/353/`; nothing fetched under a disallow). Beside them, deciding nothing alone: the atlas's elevation at the nearest point of each candidate against the sheet's 934 m and the Nadina Lake site's 933 m. It is settled only by text that names the reach, or a figure that shows the logger against the lake and the river's mouth so that one candidate fits; a map of the whole watershed settles nothing (review, G10).
- [x] The wider look, read only: with 20 candidates in the same 1,000 m, the sites of both series the name leg would place otherwise than their placement files do. NHG_01FW014 itself goes to the lake line (701169493), which is expected and not a placement. Any other site: file the issue described above; place none.
- [ ] (Not run: nothing settled it, so the logger stays unplaced.) Placed (settled under decision 4 (a) or (c), or decision 4 (b)), only with polygon 9823778's upstream means in the cut:
  - `scripts/temp_loggers.R`: `checked` names the segment (the Nadina River above the lake is 701166570, on its watershed's own line and on the main-flow tree). A checked segment that is not among the site's 5 candidates is read from fwapg by its id in a query of its own, with the columns `rg_sql_snap` gives (distance from the point, the measure at the nearest point of its line, name, blue line, watershed, codes, watershed group, upstream area), refused beyond `rg_snap_tolerance_m`, and appended to that site's candidates after `rg_snap_pick()` has run on the 5, so the stop's "or its name now places it" still reads the 5 and the rows built from `cand` (`:112-117`, `:143-144`) are filled. The header (`:6-18`) and the `checked` comment say so.
  - `Rscript scripts/temp_loggers.R place nhg`, then the series report, twice. Proved by: the placement file differs from `origin/main`'s in that one row; `data/checks/temp_loggers_nhg_15053907.txt` differs in four places (line 75's count and `checked 2`, line 76's `on tree 28`, line 80 gone, line 96 the site's row); the two runs are byte-identical; the Upper Bulkley placement file is untouched.
  - `tests/testthat/test-temp_baseline_loggers_lib.R:306` (`c(27L, 17L)` becomes 28 and 17); `research/station_water_temperature.md` ("27 sites sit on the Freshwater Atlas" and what follows it); `CLAUDE.md`'s logger paragraph where it describes `checked`. Expected red until Phase 4's amendment: the same test file's `:352`, the series md5.
- [x] Not placed: `research/station_water_temperature.md`, "Logger records": what each source says and the candidates. No code or placement edit. #348's body rewritten to say what was read and why it is left unplaced. Under decision 4 (c) the drafted question also goes in the build's report to the owner, and #348 stays open.

## Phase 4: One dated amendment to the logger pool's rule, and one rerun

Only if Phase 2 changed the frame or Phase 3 changed the placement file. After both.

- [ ] `scripts/temp_baseline_loggers_rule.R`: `---- Amendment 1, <date> (the owner's decision at move 46's plan gate, after the first scored run) ----`, appended as `scripts/station_regulation_rule.R` dates its amendments: which fixed inputs moved (`tbl_series_md5`, for the Nechako placement file's one row; `tbl_gauge_frame`, if the frame changed), why, and what had been seen (the logger pool's scores as first reported, and Phase 1's report). The new values, with the test lines that hold them (`tests/testthat/test-temp_baseline_loggers_lib.R:325-330`, and `test-temp_baseline_loggers_rule.R` if it pins either), in a commit of its own. `/code-check` that commit before the next box: a wording fix afterwards moves the commit, the script, the inputs' key and the report again (review, O4).
- [ ] `scripts/temp_baseline_loggers.R`: `rule_commit` moves to that commit, and its header and the report's rule line say "registered at 20845f71, Amendment 1 at <sha>".
- [ ] That the script refuses another version of the rule file is proved by a deliberate break in a copy of the tree (one character of the rule file changed: the run stops before it reads anything; logged). No test holds it today (review, C2).
- [ ] The logger pool rerun where the pinned caches are, twice, byte-identical. It reads its inputs afresh, since the inputs' key covers the script's own md5 (`tbl_key()`): the water from wet's logger cache, the air from cd's cube, the segments from fwapg; `tbl_same_build()` must still pass, and if the cube no longer gives the gauges' air build the phase stops and that goes under `## Open decisions`. With only the logger placed: every scored site's scores equal the report it replaces, and NHG_01FW014 is listed under "too little record to fit". With the frame changed: the statistics equal Phase 1's arrangement as printed.
- [ ] `Rscript scripts/temperature_bayesian_alignment_check.R` on the changed scope files: a new dated log, exit 0 with the quotes checked, and the rows it moves in `research/temperature_bayesian_alignment.md`.
- [ ] `CLAUDE.md` (the logger pool's sentence gains the amendment's commit) and `research/station_temperature_fill.md`, "The logger sites".

## Phase 5: Close out

- [ ] `devtools::test()` whole, from a committed tree; `lintr` compared per file against `origin/main`; `devtools::document()` changes nothing.
- [ ] A `NEWS.md` bullet under the development heading, and `Bump: patch` in the pull request's body.
- [ ] What the pull request ends, by branch (review, G11). #351: named as done unless Phase 2 stopped for the owner. #348: named as done when the logger is placed or left unplaced under decision 4 (a) or (b); left open under (c) with nothing settled. #353: named as done only when both members are; otherwise it stays open and the report says which member is left and why.
- [ ] The worktree's `data/logs/353/` copied into the main checkout's `data/logs/`.
- [ ] The archive README carries `## Measurement` and `## Evidence` (the log prefix), wrong turns kept.

## Owed at the end (reported, done after merge)

- [ ] Only if the frame changed: the catchment traits tree's BUILD rerun where the full province run is, with the new frame file copied there; its upload stays the owner's.
- [ ] Only if the frame or the logger pool's report changed: #342's body and PR #337 told which frame key and logger pool report they now score on.
- [ ] Only if the baseline's printed scores or station count moved and the temperature article's bundle could not be rebuilt in the build: that rebuild.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- The measurement: it reproduces both committed reports before it scores an arrangement; the planted 1 % shift moves the planted gauge's own error and the unrounded statistic; two runs are byte-identical; the three failing gauges are found by enumeration over all 209; the picker's test goes red on a restored defect.
- Nothing staled for the gauges under decision 1 (a): no code-list or scope file in Phase 2's diff; the three code-list tests pass; the recovery report's code md5 is the loaded one. (A placed logger still edits two scope files, in Phase 4.)
- A frame change: the frame comparison names only the three gauges; the recovery says PASS twice on the new frame; the new scores equal the measurement's arrangement.
- The logger's placement: one row of one placement file differs; the series report differs in the four places named; no scored site's score moves.
- The amendment: the deliberate break stops the logger script; the alignment check exits 0 on the changed files.
