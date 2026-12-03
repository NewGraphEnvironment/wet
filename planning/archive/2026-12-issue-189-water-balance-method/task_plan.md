# Task: Backlog move 12: Research files around the current state (#189)

Move 12's four other files landed in PR #262 (closes #183, #184, #206). Its one remaining member is #261: consolidate
`research/water_balance_method.md` around what is true now about the open water balance, each number checked against its
report. #181 is closed as superseded; #189 stays open until #261's pass merges, then move 12 ticks in `planning/backlog.md`.
#261's body is the spec; the phases below are its `## The pass`, verified against the file as it stands today.

State at the plan (origin/main 1afc90d4): the file has 17,681 words by `wc` (16,210 prose words, 16 issue-headed
sections, `**Verified:** 2026-11-13` by soul's `research_check.sh`, flags `words` and `sections`). #261 said "wait for #257":
it has merged. Two later commits touched the file (#199's zone-candidate verdict, 09af7d7e; #243's runoff products,
57dbdb93): read the file again before the ledger, not the 2026-11-27 count.

## Decided at the gate

- 2026-12-02 (plan session, no owner gate: backlog move parked for review): the method is #261's, taken as written
  (no file split, cited anchors stay, no file under `R/`, `scripts/`, `inst/`, `data/` or `data-raw/` edited, no rerun, no
  PCIC request, dates per section, at most two issue-named headings, two tables in `findings.md`).
- The work lands as one PR, one phase group below; nothing here is split further.
- The archive directory is named for this branch's issue and the file (`planning/archive/2026-12-issue-189-water-balance-method/`);
  `planning/archive/2026-11-issue-189-research-around-current-state/` is PR #262's and is only read (its `numbers_check.py`
  is copied into this archive's `findings.md` workflow, not edited).

## Phase 1: Read, then ledger the old file
- [x] Re-read `research/water_balance_method.md` in full at origin/main (the review's folds, written into each phase below: a destination map, more citers, claim table before moves, a commit after Phase 2, three acceptance checks); run soul's `research_check.sh` (in soul's published tree, `skills/_shared/`, found by `soul_published_tree`) on it and record words, sections and verified date as the "before"
- [x] Copy `planning/archive/2026-11-issue-189-research-around-current-state/numbers_check.py` to this archive's working notes and run it later as the candidate finder (numbers that left or appeared)
- [x] Ledger in `findings.md`: every paragraph and bullet of the old file, numbers or not: kept, moved to X, already in X (quote the line), or dropped with the reason
- [x] Give every bullet under the #11 heading its own destination before moving anything: "Zone steps" (section 7 item 9, #199, `wb_runoff_annual.png`), "No output" (22,041 watersheds, `wb_output_20260717.txt`), the pooled-zone definition, Chapman's published figures; "Large rivers are good" is 2025-fit text: rewrite from the shipped report or move it

- [x] Destination map in `findings.md`, one row per block that moves: archive README it goes to. Archives exist for #11, #15, #16, #18, #39, #43, #45, #50, #53, #58, #70, #81, #83, #89, #99, #102, #103, #163, #188, #209; none for #14, #44 or #47. For a block whose issue has no archive, use the nearest that covers it (#47's gate: the PR #262 archive's neighbour #83 or this branch's own archive `2026-12-issue-189-water-balance-method`; the 1951–2012 and 7c30f58 comparisons: #103's or #58's, whichever README covers the moved text); name the choice in the map before moving
- [x] Run Table 1 (claim by source) on the old file's numbers first, so moved blocks and kept text are both checked once; moved text is verbatim, and a stale figure in it stays dated, not corrected (done as the draft was written: each kept number was read from its report while drafting, and Table 1 records them in Phase 3; moved blocks are verbatim and need none)

## Phase 2: Rewrite section 0 around what ships
- [x] Order: provenance line (short); inputs; stations; method choices; the AET and how it is chosen (incumbent rule, decision files); the gate; pooled zones; monthly shares (snow predictors, donor); the daily shape; skill of the shipped fit (HYDAT 2026-07-17); accepting the next refit; routed PCIC against the balance and the segment pick (its own subsection, no longer under the superseded #11 skill heading); the dry-interior diagnosis (#45, #50, #53 as one verdict with what remains open, and #199's zone-candidate verdict); reproducing #15 and #18; the BC Water Tools; follow-ups
- [x] Known to disagree: the nested selection reads 32.5 % against 30.7 % shipped for stage 1, stage 2, "`cfu` alone" and the rescore; `data/checks/wb_aet_compare_20260717.txt` lines 29, 40, 47, 48 give 30.7 since #47's gate. Quote the current report; keep 32.5 only where dated as before #47; retire "`cfu` is the only variant kept by the override", "the selected number is optimistic by about a point" and "32.3 % is the honest estimate" (2025-10-14 fit's)
- [x] Keep PCIC's gridded run through fwapg (older annual-table comparison at the 178 gauges) in section 0: `scripts/pcic_coverage.R`, `data/checks/pcic_coverage_20260717.txt` and `research/pcic_scenarios.md` name it as the only record
- [x] Superseded results move to the archive README of the issue that produced them (`## From research/water_balance_method.md (moved by #189)`, verbatim, only what the archive lacks): the #11 skill table, the 2025-10-14 fit's figures, fold counts from before #89, the 1951–2012 and fwapg 7c30f58 comparisons, the retired override. Registered rules' text, verdicts and disclosed limits stay. Only archive `README.md` files are edited
- [x] Commit after this phase (the rewrite and the archive README edits), so the diff can be reviewed before Phase 3
- [x] Sections 1–7 (the paper read against the build) keep their numbering; revise only statements about what wet does that are no longer true; the header says what was and was not re-read
- [x] Headings: only `## 0. As built in wet (#11)...` and "Reproducing #15 and #18" name an issue; keep `## 0.`, `## 7.` with numbered items and "Accepting the next refit"; every other heading drops its number

## Phase 3: Check every number, and every citing file
- [x] Table 1 in `findings.md`: a claim-by-source row for every number the new file keeps, unchanged ones included (claim, report line or query, the build or commit the source names, agrees or disagrees), from `data/checks/wb_*.txt`, `stations_wb.txt`, `climr_eccc.txt`, `pcic_routed_compare_20260717.txt`, `segment_output_20260717.txt`; shipped-fit reports, not the unsuffixed 2025-10-14 ones, for any present-tense claim; a number with no tracked report names the commit or archive that made it, or moves there
- [x] Read-only reads only (tracked reports, committed logs, bundles, code, a HYDAT or fwapg query, an anonymous GET); do not run `scripts/mad_parity.R`, `scripts/mad_basin.R`, `scripts/discharge_publish.R`, any `scripts/departure_*`, `scripts/station_departure.R` or any `data-raw/` script; a claim only a rerun can check says it was not re-run and keeps its old date
- [x] Re-read each follow-up against its issue (`gh issue view`): #14, #76 and #199 on 2026-11-27 were open, #85 and #176 closed; say #76 is done in code while open; `research/monthly_error.md`'s small-basin verdict
- [x] For each citation of this file by `scripts/wb_cv_lib.R`, `wb_fit_accept.R`, `wb_gate_rule.R`, `wb_aet_compare.R` ("section 7 item 3"), `departure_pcic.R` (cites #58: its claim is PCIC's calibration gauges unpublished, which must stay findable), `pcic_coverage.R`, `runoff_products_rule.R:103` (small-basin claim), `discharge_publish_lib.R`, `vignettes/segment-discharge.Rmd`, `CLAUDE.md` (lines naming section 0, the `fit_20251014` record and tag `aet-15-record`), `research/station_snap.md`, `research/runoff_products.md` (its quoted claim about the isolines), `research/temperature_bayesian_alignment.md`, `research/pcic_scenarios.md`, `research/monthly_error.md`, `research/README.md` and archive READMEs. `scripts/wb_score_md5.R` hashes scripts, not the note, so no fit goes stale: confirm the cited claim is still under that anchor

## Phase 4: Close out
- [x] Run `numbers_check.py`, complete both tables, commit
- [ ] Fix links, revise the file's row in `research/README.md`, run `research_check.sh`; the `words` flag may stay (sections 1–7 alone were 3,578 prose words): say so in the archive README, with words before and after, each number that disagreed (whose error), and what the pass says about the revise-in-place rule #181 tested
- [ ] `/code-check branch`, `/planning-archive`, `/gh-pr-push` (PR body `Closes #261` and `Relates to #189`; research only, so no `Bump:` line)

## Owed at the end (reported, done after merge)

- [ ] Check that the merge ticked move 12 in `planning/backlog.md` (this PR closes its umbrella and its one member)

## Validation

- [x] `git diff --stat origin/main...HEAD` touches only `research/`, `planning/` (archive READMEs, backlog) and nothing under `R/`, `scripts/`, `inst/`, `data/`, `data-raw/`
- [x] Every cited anchor still resolves (grep each citing file for the heading text)
- [x] `research_check.sh` shows no `sections` and no `age` flag
- [x] At most two headings name an issue (`grep -E '^#+ .*#[0-9]' research/water_balance_method.md`), the header says what was and was not re-read, and each section not re-read carries its own older **Verified:** line
- [x] Tests pass (nothing under test changes; `devtools::test()` not required for a research-only branch)
- [x] `/code-check` clean (once over the branch)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
