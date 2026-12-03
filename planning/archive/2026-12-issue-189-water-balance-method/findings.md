# Findings — Backlog move 12: Research files around the current state (#189)

## Issue context

#189 is move 12; four of its five files landed in PR #262. The remaining member is #261 (spec in its body, read at the plan: `## Method, as #189 used it` and `## The pass`). #181 is closed as superseded. Owner decisions in #189's body: 2026-11-27 (water_balance_method.md split to #261) and 2026-11-28 (#181 closed; #189 stays open with #261 as its one member).

## At the plan (origin/main 1afc90d4)

- `research/water_balance_method.md`: 17,681 words by `wc`; soul's `research_check.sh`: words=16210 sections=16 verified=2026-11-13, flags `words` and `sections`.
- Section 0 headings: Inputs; Stations; Choices where the paper is silent; Skill with CGIAR AET (#11); Refit on HYDAT 2026-07-17 (#43); The ET experiment (#15); MOD16 (#18); Reproducing #15 and #18; The AET re-decided (#81); The AET incumbent since #89; Accepting the next refit (#83); dry interior (#45), plateau precipitation (#50), gauge side (#53); snow predictors (#16); daily shape (#70); donor shares (#102); main-stem gate (#47); BC Water Tools; Follow-ups. Sections 1–7: paper read against the build.
- #257 (TerraClimate/isolines) merged, and #199's verdict landed in the file, since #261 was written.
- PR #262's archive (`planning/archive/2026-11-issue-189-research-around-current-state/`) holds `numbers_check.py` and the table format to follow.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Spec: #261 body (copied at the plan, 2026-12-02)

**If we do it:** `research/water_balance_method.md` reads as what is true now about the open water balance, each number checked against its report. **If we never do:** readers replay a section 0 that grew one subsection per issue, with some present-tense figures that its own current reports no longer give.

Split from #189 (backlog move 12) at its owner decision of 2026-11-27: this one file is more than one pull request's work beside the other four, and it needs a stronger builder than that move's model. It is the part of #181 that #189's pull request does not do (`research/chinook_sites.md`, #181's other file, lands there). Left out of `planning/backlog.md` for the next `/backlog-sweep` to place. Wait for #257 to merge first: it edits this file.

## What is known

Measured 2026-11-27 at wet f1c698d3 (soul's `research_check.sh`): 16,109 prose words, 16 issue-headed sections, Verified 2026-11-13. Section 0 is about 12,500 words and sections 1–7 about 3,600. The nested-selection figure reads 32.5 % where `data/checks/wb_aet_compare_20260717.txt` (lines 29, 40, 47, 48) gives 30.7 %.

## Method, as #189 used it

- **No file is split, and the cited anchors stay.** In `research/water_balance_method.md` the headings `## 0.` and `## 7.`
  with their numbered items, and the subsection name "Accepting the next refit", stay. `scripts/wb_cv_lib.R`,
  `scripts/wb_gate_rule.R` and `scripts/wb_aet_compare.R` are hashed by `scripts/wb_score_md5.R` and cite section 0 or
  "section 7 item 3" (the latter also printed into a report); `scripts/wb_fit_accept.R`'s header cites "Accepting the next
  refit". **No file under `R/`, `scripts/`, `inst/`, `data/` or `data-raw/` is edited.**
- **soul's `research_check.sh` is a measure, not a target.** The aim is no `sections` flag and no `age` flag on a file whose
  claims were re-read. The `words` line (3,000) may stay flagged: sections 1–7 of `water_balance_method.md` alone were
  3,578 prose words on 2026-11-27 (a count of every non-table word). Known facts are not dropped to clear it. What this
  file says about that threshold goes in the archive README (#181 asks for the record that refines the rule).
- **No rerun and no PCIC request.** Claims are checked against tracked reports, committed logs, tracked bundles, code as
  it stands, and read-only reads that write no repo file (a HYDAT or fwapg query, an anonymous GET of wet's own bucket or
  water-temp-bc's). A claim only a rerun can check says it was not re-run and keeps its old date (#206's rule). **Do not run** `scripts/mad_parity.R` or `scripts/mad_basin.R` (they call PCIC fetch functions, which request
  on a cache miss, and PCIC's robots.txt disallows the data path), nor `scripts/discharge_publish.R`, any
  `scripts/departure_*` or `scripts/station_departure.R`, or any `data-raw/` script (they write reports, bundles or
  published output).
- **Dates stay per section.** A section whose claims were not all re-read (the paper in sections 1-7, database timings,
  the parity tables) carries its own older **Verified:** line, and the file's header says what the new date covers.
  `research_check.sh` reads only the first date on the first `**Verified:**` line.
- **At most two headings per file may name an issue** (three or more is the `sections` flag). In
  `water_balance_method.md` those are `## 0. As built in wet (#11)...` and "Reproducing #15 and #18"
  (`station_snap.md` cites it); "Accepting the next refit" and every other heading drop their numbers.
- **Where moved narrative goes.** To the `README.md` of the archive of the issue it came from (an issue carried by a move's
  PR goes to that PR's archive; where an issue has two directories, as #7 and #27 do, the one whose README covers the
  moved text, named in `findings.md`). Text goes under `## From research/<file>.md (moved by #189)`, verbatim, and only
  what the archive does not already say. Relative links inside a moved block may be re-pathed; old section names quoted in
  archive history or in moved blocks are not rewritten. Only archive `README.md` files are edited; dated review files, plans and findings stay as written.
- **How a file is checked.** Two tables in `findings.md`, and the script only helps them. (1) A claim-by-source row for
  **every number the new file keeps, unchanged ones included**: the claim, the report line (or query), the build or
  commit that source names, agrees or disagrees. A stale number carried over unchanged is what this catches. (2) A
  ledger of every paragraph and bullet of the old file, numbers or not: kept, moved to X, already in X (quote the line),
  or dropped with the reason. A verdict, limit or attribution is lost without any number leaving.

## The pass

- [ ] Section 0 around what ships, in this order: the provenance line (short); inputs; stations; method choices; the AET and how it is chosen (the incumbent rule, decision files); the gate; pooled zones; monthly shares (snow predictors, donor); the daily shape; skill of the shipped fit (HYDAT 2026-07-17); accepting the next refit; routed PCIC against the balance and the segment pick; the dry-interior diagnosis (#45, #50, #53 as one verdict with what remains open); reproducing #15 and #18; what it says about the BC Water Tools; follow-ups
- [ ] Known to disagree: the nested selection reads 32.5 % against 30.7 % shipped for stage 1, stage 2, "`cfu` alone" and the rescore on the shipped fit, and the BC Water Tools verdict builds on it. `data/checks/wb_aet_compare_20260717.txt` lines 29, 40, 47 and 48 give 30.7 for all, since #47's gate. Quote the current report; keep 32.5 only where dated as before #47 (a registered rule's disclosure). "`cfu` is the only variant kept by the override" is retired too. "The selected number is optimistic by about a point" and "32.3 % is the honest estimate" are the 2025-10-14 fit's: do not carry them as current
- [ ] Give every bullet under the #11 heading its own destination before moving anything. Current facts there: "Zone steps" (section 7 item 9, #199, `wb_runoff_annual.png`), "No output" (22,041 watersheds, `wb_output_20260717.txt`), the definition of pooled zones, Chapman's published figures. "Large rivers are good" is 2025-fit text: rewrite from the shipped report or move it
- [ ] **Keep PCIC's gridded run through fwapg in section 0** (the older-annual-table comparison at the 178 gauges). `scripts/pcic_coverage.R`, `data/checks/pcic_coverage_20260717.txt` and `pcic_scenarios.md` say section 0 is its only record: it is not a superseded comparison
- [ ] The routed-PCIC and per-segment-pick statements sit today under "Skill with CGIAR AET, as built in #11", a superseded heading: give them their own subsection before the #11 table and its commentary move to the #11 archive README
- [ ] Superseded results move to their archives: the #11 skill table, the 2025-10-14 fit's figures, the fold counts from before #89, the 1951–2012 and fwapg 7c30f58 comparisons, the retired override. A registered rule's text, a verdict and a disclosed limit stay
- [ ] Check every kept number against its tracked report (`data/checks/wb_*.txt`, `stations_wb.txt`, `climr_eccc.txt`, `pcic_routed_compare_20260717.txt`, `segment_output_20260717.txt`). Read the shipped fit's reports, not the unsuffixed 2025-10-14 ones, for any present-tense claim. A number with no tracked report (the #58 Prince George gauges, the #89 sandbox, side-channel sample counts, reprojection errors) names the commit or archive that made it, or moves there
- [ ] Re-read each follow-up against its issue's state (on 2026-11-27: #14, #76 and #199 open, #85 and #176 closed; #76 reads done in code while open, so say that and do not call it closed) and `monthly_error.md`'s current small-basin verdict
- [ ] Sections 1–7 (the paper read against the build) keep their numbering. Revise only statements about what wet does that are no longer true, and say in the header what was and was not re-read: the paper itself is re-read only where a claim is in doubt
- [ ] For each citation of this file by a script, report or article, confirm the cited **claim** is still under that anchor: `scripts/wb_cv_lib.R`, `wb_fit_accept.R`, `wb_gate_rule.R`, `wb_aet_compare.R` (section 7 item 3), `departure_pcic.R` (PCIC's calibration gauges unpublished), `pcic_coverage.R`, `discharge_publish_lib.R`, the interior-plateau comment in `vignettes/segment-discharge.Rmd`
- [ ] Run `numbers_check.py`, complete the two tables, commit
- [ ] Fix links, revise its row in `research/README.md`, run soul's `research_check.sh`, and record words before and after, each number that disagreed (with whose error it was) and what the pass says about the revise-in-place rule #181 tests

`planning/archive/` for #189 holds its `numbers_check.py` (candidate finder: numbers that left or appeared), the claim-by-source tables and the ledgers for the four files it did.

Relates to #181, #189.

## Phase 1: before (2026-12-03, after merging origin/main at 13c53e4a)

- `research/water_balance_method.md` unchanged on main since the plan (only `planning/backlog.md` moved: move 12 relabelled "the water balance file (1 issue)", model opus). soul `research_check.sh` (soul ad99b597): `words=16210 sections=16 verified=2026-11-13 FLAG words sections`; 17,681 words by `wc`, 820 lines.
- `numbers_check.py` copied to `planning/active/numbers_check.py` (unchanged); it compares origin/main's text with the tree's.
- Issue #189 read: OWNER, no "Answered at the plan gate" subsection, no open decisions.

## Destination map (moved blocks, by origin/main line numbers of the old file)

Each goes under `## From research/water_balance_method.md (moved by #189)` in the archive README named, verbatim, dedented by its first line's indent (a nested bullet would otherwise render as code). No issue in the list lacked an archive in the end: #47's gate text stays in the file, and the #14 and #44 lines are follow-ups, not moved blocks.

| old lines | block | archive README | why there |
|---|---|---|---|
| 44–60 | #11 skill table, pooled-zone paragraph | #11 | the README has some cells; LOO, in-sample per column and forced-other rows were not there |
| 68–69 | Chapman comparable 22.6 %; error concentrated (59 %, +56 to +234 %, Greata 746/281) | #11 | not there |
| 116–119 | "Large rivers are good" (2025-fit ratios) | #11 | README had Hope only |
| 161–168, 174–183, 185–197, 205–208 | #15 table (ω = 3.5 row, raw column), zone table (zone 17), river cost table, "Still unresolved" candidates | #15 | each lacked in the README |
| 232–239, 243–248 | #18 table (raw headwater), result line (5.1 and 3.4 points), zone table | #18 | README had zone 24 only |
| 130, 132–135, 139 | #43: "adds no years", gate fails by 0.03 with the 209/218 explanation, shipped rivers | #43 | partly there; these bullets were not |
| 292–306 | #81: as-shipped scoring paragraph, table with 2025 brackets, override sentence, stage 1 bullet (07a4c09) | #81 | README had headwater only |
| 327 | #89's Disclosed paragraph as registered (32.5 %) | #89 | the paragraph is reworded in the file now that the report reads 30.7 % |
| 70–76 | Prince George block (1.23, 1951–2012 per-gauge, older table) | #58 | not there |
| 85 | "Superseded: #39's scoring ... 18 large-river gauges 14.0 %" | #39 (`2026-10-issue-39-segment-article`) | the 14.0 % was nowhere; #43's README has the 183-gauge pair |
| 86, 99, 103, 106 | article's 26.8 % Nechako sentence; pick at gauges on 7c30f58 and 1951–2012; 7c30f58 province counts; Nechako flip shares and outlet counts | #163 | 59,206 and 24.2 % were there, the rest not |
| 104, 111 | 1951–2012 pick counts; 0.93–1.02 monthly sum on 1951–2012 | #103 | not there |
| 529, 532–535 | #70 result and bullets with the regression-month brackets | #70 | README had 0.971, 0.777, 0.849 only |
| 569, 571 | #102: daily shape rerun bullet; published bullet (08EE003 +379/+470 %) | #102 | not there |
| 504–516, 520, 595 | #16 table with the 2025-10-14 column; annual-did-not-move bullet naming the override; "published with #77, build acb820f" | #16 | the 2025 monthly-flow and Liard cells and acb820f were not there |

## Ledger of the old file (origin/main 13c53e4a)

| old paragraph or bullet | disposition |
|---|---|
| Verified/Issues/Produced/Status line | replaced, shorter; Status now quotes the shipped fit (the 2025-10-14 figures are in the #15 README) |
| Legend | kept |
| Inputs: P and T, three sub-bullets | kept; MAP ratio 1.03 → 1.035 and MAT "about 0" → −0.08 °C read from `climr_eccc.txt` (since #51) |
| Inputs: AET | kept, revised: "monthly shares still use CGIAR's monthly AET" was no longer true (donor shares use no AET since #102) |
| Inputs: zones, snow | kept |
| Stations, three bullets | kept, revised to the shipped report: 309 → 336 snapped, 290 → 315, 93 → 94 folds, 218/72 → 238/77 |
| Choices 2–20 | kept; 9 adds "pooled get no adjustment" and the hard boundary; 13–15 revised (donor ships); 16 kept |
| "Skill with CGIAR AET, as built in #11" heading, intro, table | moved to #11; replaced by "Skill of the shipped fit" (same columns, shipped report) |
| Pooled zones (decided in #43), four bullets | #11 text moved to #11; current definition and #43's test kept in "Pooled zones"; "mildly optimistic" caveat already retired in #43's README |
| What the numbers say: adjustment helps a little, 118/100 | already in #11 README ("with their own zone in the fold (n = 118): 34.1 % → 30.9 %"); replaced by 151/87 from the shipped report |
| Chapman's published figures | kept with shipped in-sample 21.7 % (22.6 % moved to #11) |
| Error concentrated (59 %, +56–234 %, Greata) | moved to #11; rewritten from the shipped report (40.4 %, 42.8 %, 92.8 %) |
| Prince George block | current per-gauge figures kept (they equal the tracked report's lines); 1.23, 1951–2012 figures, older-table pair moved to #58 |
| Routed PCIC closer: table scored, fingerprint history | kept for 5d50cc1; 7c30f58/1951–2012 sums already in #103 ("fingerprint 178918222.786650") and #58 ("sum(round(q,6)) 178035348.248310") |
| Coverage, 290 scores, by basin | kept; "(30.7 on fwapg 7c30f58's build...)" already in #163 ("on the Fraser from 30.7 to 27.2 %") |
| Period bullet | kept; 1951–2012 annual figures already in #103 ("mean abs 24.1 → 24.2 %, bias +0.2 → +1.4 %") |
| 7 far-low gauges | kept; the 11 on 7c30f58 already in #58 ("Eleven gauges sit on segments carrying under 20 %") |
| Against fwapg's older annual table, 178 gauges | kept in section 0 (the only record of PCIC's gridded run, per `pcic_coverage.R`) |
| Not like for like | kept (`departure_pcic.R` cites it) |
| Superseded: #39 | moved to #39 |
| What the article says (26.8 %) | moved to #163; replaced by one line on `pick`'s rule |
| Per-segment: table, pick, why own line (96,431 etc.) | kept; counts not in today's report marked "counted at #57" |
| At the gauges (pick) | kept for 5d50cc1; 7c30f58/1951–2012 figures moved to #163 |
| Province counts | kept; 7c30f58 counts moved to #163, 1951–2012 counts to #103 |
| Flips: Nechako | kept current shares; 7c30f58 shares and outlet counts moved to #163 |
| Flips: GUIC 73 % | kept as 72.7 % (the report's line) |
| Flips by edge type, by order | kept (agree with the report) |
| Definitions: routed annual sum 0.97–1.02 | kept, marked as measured on 7c30f58 at #103; 1951–2012 range moved to #103 |
| Since #103 both 1981–2010 | kept, history sentence already in #103 |
| Projections | kept; "add projection rows when a report needs them" replaced by a pointer to `pcic_scenarios.md` (move 7 decides what scenarios build on) |
| Large rivers are good | moved to #11; rewritten from `wb_output_20260717.txt` and the shipped area class |
| Zone steps | kept verbatim (current, #199/#263) |
| No output | kept, report named |
| Refit on HYDAT 2026-07-17: layout paragraph | kept in section 0's opening |
| Refit: reproduced exactly | kept as one sentence in "Reproducing #15 and #18"; detail already in #43 |
| Refit: adds no years / gate fails / shipped rivers | moved to #43; current facts kept in Stations, The gate, Skill |
| Refit: acceptance 30.90/31.18 | kept in "Accepting the next refit" (its tracked report) |
| Refit: pooled zones on short records | kept in "Pooled zones" |
| ET experiment: question, four variants, MOD16 deferred | kept, merged with MOD16's question into "The annual AET, and how it is chosen" |
| ET experiment: rule (a)–(d) | kept (registered) |
| ET table (2025-10-14) | moved to #15; replaced by the shipped report's table |
| Result, "optimistic by about a point", "32.3 % honest" | already in #15 ("32.3 % headwater ... the honest estimate after selection"); not carried as current |
| Where it helped (2025) | moved to #15; replaced by the shipped report's detail table |
| What it cost (river table) | moved to #15; one sentence kept |
| Who is wrong where: mismatch, lc, tc | kept; lc's zone 17 +345 % → +404.7 % (shipped report) |
| ω = 3.5 | kept with shipped figures (19.0 %, 66.2 %) |
| Still unresolved (candidates) | moved to #15; answered in "The dry interior" |
| Mechanics: one mask, land cover, gap fill | kept; "reproduces #11 byte for byte, 6e-16" already in #15 ("within 5.9e-16") |
| MOD16: produced by, question, mod16/gaps/cmod16 | kept in the AET subsection |
| MOD16 rule | kept (registered); "#15's stage re-run first" precondition already in #81 and #18 |
| MOD16 table, result line | moved to #18; replaced by the shipped report |
| Gap fill does not explain it (200 basins) | already in #18 ("37.5 % against 31.9 %"); replaced by the shipped report's 218 basins |
| (d) strict, cfu alone 33.2 % | already in #18 ("cfu alone scores 33.2 % headwater") |
| MOD16 zone table | moved to #18; shipped values in the detail table |
| Greata 281/419/499/693 | kept (shipped report gives 281, 419, 499; 693 = 743 − 50) |
| MOD16 what it says, attribution | kept |
| MOD16 mechanics: reprojection oracle, tiles, granules | kept; "province run reproduces #15's layers ... row order not stable" already in #18 and fixed by #76 |
| Reproducing #15 and #18 | kept verbatim (cited by `station_snap.md`, `wb_cv_lib.R`, CLAUDE.md) |
| AET re-decided (#81): intro | moved to #81 (it describes the 0.1-point override form) |
| #81 table with 2025 brackets | moved to #81 |
| "cfu is the only variant kept by the override" | moved to #81; retired as current (#47 retired the override) |
| #81 stage 1, 31.5 %, 68/26 | moved to #81 (already there in part) |
| #81 stage 2 (32.5 %) | already in #81 ("Stage 2 kept cfu (nested 32.5 % against 30.7 %)"); shipped report reads 30.7 since #47 |
| Shipped fit unchanged | already in #81 |
| What ships, from now on | kept (decision files) |
| #89: why, rule bullets, rejected | kept, condensed (rule bullets fold into the shared (a)–(d)) |
| #89 Disclosed | rewritten to the current report; the registered paragraph moved to #89 |
| #89 sandbox | already in #89's table |
| #91 run on the shipped fit | already in #91 ("94 of 94 ... nested 32.5 % against cfu as shipped 30.7 %") |
| Accepting the next refit | kept, heading drops "(#83)"; "adjust_override.txt until #47" parenthesis dropped (retired) |
| Dry interior #45: question, reference, verdict table, decomposition table, post hoc, why not settled | kept under "The dry interior" |
| #45 what would decide it, P-correction rule | kept as the verdict's last bullet |
| #50: question, verdict, post hoc, RFC file facts | kept |
| #50 "what would decide it", "cheaper is the gauge side" | dropped: answered by #53, which the section now carries |
| #53: question, HYDAT, how it works, verdict, table, bullets | kept; Greata's +386 % kept with its source (`wb_gauge_diversion_20260717.txt`, cv 243 against obs 50 mm; `pcic_routed_compare_20260717.txt` prints +391.4 % from an unrounded observed value) |
| #53 what is left for zone 24 | kept as the dry interior's verdict |
| Snow predictors (#16): intro, rule, table | kept; the 2025-10-14 column moved to #16, its median quoted |
| Snow: where helps / does not / annual did not move / stored months | kept; "decision files ... the adjustment override" sentence moved to #16 (override retired) |
| Daily shape (#70): intro, rule, result | kept; regression-month brackets moved to #70 |
| Daily shape bullets | kept without brackets (moved to #70) |
| Donor shares (#102): intro, rule, result table, helps, does not, leak | kept |
| Donor: daily shape on new months | merged into the daily shape (0.909 = 0.9091); bullet moved to #102 |
| Donor: what a donor publishes | kept, plus #158's tolerance |
| Donor: published as 8ca2dee | moved to #102 |
| Main-stem gate (#47) | kept as "The gate" |
| BC Water Tools | rewritten from the shipped report: 33/37 % (CGIAR), 28/31 % (cfu), in sample 22 % (were the 2025-10-14 fit's 33/38, 28/31/32 %) |
| Follow-ups #14 | kept |
| Follow-ups #15, #18, #16, #70, #102 (done) | dropped: each is a subsection now; #16's "build acb820f" moved to #16 |
| Follow-up: Budyko annual only | kept in the AET subsection |
| Follow-up: zone 24 | kept as a pointer to "The dry interior" |
| Follow-up: pre-#15 caches | moved into Inputs |
| Follow-up: #76 | kept, open issue, "done in code" |
| Follow-up: small basins (#176, #199) | moved into "The dry interior", "Small basins" |
| Follow-ups: climr note, terra#2195 | kept |
| — | added: #263 (blending refit) as a follow-up |
| Sections 1–7 | kept; a Verified line dated 2026-10-14 added under `## 1.` |

## Phase 3: claims kept, by source (read 2026-12-03, nothing rerun)

Sources, all tracked and naming the shipped fit (HYDAT 2026-07-17, province run 768876badf) unless noted (P and D name run 962a9cc2c4, the run set aside before #16, as they ran; an equivalence claim was cut in round 5 after two rewordings fell short): V `wb_validation_20260717.txt`, S `stations_wb_20260717.txt`, A `wb_aet_compare_20260717.txt`, G `wb_gate_main_stems.txt`, P `wb_pooled_test_20260717.txt` (names province run 962a9cc2c4, #43's record), O `wb_output_20260717.txt`, SS `wb_share_snow_20260717.txt`, SD `wb_share_donor_20260717.txt`, SH `wb_shape_daily_20260717.txt`, R `pcic_routed_compare_20260717.txt` (fwapg 5d50cc1), SO `segment_output_20260717.txt` (5d50cc1), T `wb_term_diagnose_20260717.txt`, PP `wb_plateau_p.txt`, D `wb_gauge_diversion_20260717.txt`, Z `wb_zone_candidates_20260717.txt`, F `wb_fit_accept_20260717.txt`, C `climr_eccc.txt`, I `wb_inputs.txt`, U `wb_upstream_identity.txt`.

| claim kept | source | verdict |
|---|---|---|
| 57 ECCC normals, MAP ratio median 1.035, MAT −0.08 °C, 30 observed years | C L3–7 | corrected (file said 1.03 and "about 0"; both round from these, the precise values now quoted) |
| averaging anomalies within 0.1 %; ClimateNA 160 k cells | #11 README | agrees (not rerun) |
| 43 zone features, 29 in BC | §5 (DBF read 2026-09/10) | agrees, not re-read |
| swe cap 3,000 mm, 584 capped; 513 over 5,000 mm | I L104; #16 | 584 agrees; 513 from #16 (not in I) |
| 45,879 filled cells, 36 passes; 835 bimodal cells | province run's `ex_filled_cells.txt` (gitignored), #16 | not re-read: said so |
| CGIAR and DEM cache keys, same bytes; builders keyed on code since #19 | #163 README ("byte- and value-identical"); #19 README | agrees (round 1 corrected "still not in their keys", which #19 had fixed) |
| 352 selected, 336 snapped, median 1.000, 309 on 2025-10-14 | S L11–16; F (290 on 2025-10-14) and #43 README | agrees |
| 315 calibrated, 94 folds, 238/77 | V L5, L10 | agrees (file said 290/93/218/72) |
| pooled zones fewer than 8, the nine zones | V L6 | agrees |
| AET table, every cell incl. fu35 | A L16–25 | agrees |
| stage 1/2 keep cfu, 94 of 94, nested 30.7, cfu alone 30.7, two-stage 30.7 | A L28–49 | corrected (file said 32.5 % for nested and "cfu alone") |
| #15: 31.2 vs 38.1, nested 32.3 | #15 README | agrees (dated to 2025-10-14) |
| 32.5 before #47 (#91) | #91 README | agrees |
| zone/Greata detail: cgiar, cfu, mod16, cmod16 in z17, z23, z24, <100 km², AET 281/499/419 | A L56–66 | agrees |
| Greata P 743, obs 50; implied AET ~693 | A L66; 743 − 50 | agrees |
| Skeena/Nass move 0.01–0.05 | #15 README ("0.01–0.05") | agrees, dated to #15 |
| lc zone 17 +404.7 % | A L57 | corrected (file said +345 %, the 2025 fit's) |
| conifer 441 vs 276; ratios 0.63/0.45/0.31/0.25; TC P 428 vs 614 | 441 and the ratios: #15's write-up commit 05ef399c (in no archive file); 276, 428/614: #15 findings | corrected in round 3 (the row had named #15 findings for all; the line now names the commit) |
| fu35 nested 19.0, ±20 66.2 vs cfu 17.6, 70.1 | A L20, L23 | agrees (file said 23.5 %, 39 %, the 2025 fit's) |
| MOD16 ≥ 80 %: 218 basins, 31.6/36.8/35.2 | A L51 | agrees (file said 200 basins, 31.9/37.5, the 2025 fit's) |
| MOD16 cover 91.5 %, basin median 0.99 | A L37 (1 − 208815.4/2442250 = 0.9145), L50 | agrees |
| mechanics: 0.3 vs 0.009 on 40 cells; 117 TC gap cells; 9 tiles not 12; 180 granules, 3.9 GB, 14 min | #15, #18 READMEs; 117 only in commit 05ef399c | agrees, dated "not re-run"; 117's source corrected in round 3 |
| gate: 30.72/30.69, 17.62/21.52, margin arm | V L17, G L23 | agrees |
| fu35 flips: 0.40, 1.41, 19.0 vs 24.6 | G L16, L26 | agrees |
| raw main stems 0.77/0.68/0.64/0.93 | #43 README | agrees, attributed (no tracked report gives raw rivers) |
| pooled test: 110, 39, 46.5/80.2, +9.06 to +62.27, 43.5/41.6/55.3 | P L6–24 | agrees |
| forced other 42.0 headwater | V L159 | agrees |
| snow rule; 0.856→0.874, 0.859, 0.708→0.727, zones 27–29, zone 27, peak 70.1→66.4, −14.8→−12.7, Liard Jan −76→−16, 123→70 of 3,780 | SS L13–38, V L21–22 | agrees |
| Jan–Apr +8 to +16 → 0 to +11; +0.05 vs +0.01; melt date +0.003 | SS L27–28, L19–20; V L21–22 | agrees |
| 2025-10-14 0.866 → 0.880 | #16 README ("0.8659 0.8803") | agrees |
| 6.6e-14 (#16's two runs), 5e-15 (#16); 8.4e-15 on the shipped fit | U; #16 README L32; SS L10 | corrected in round 1 (5e-15 was undated; U holds only the 6.6e-14) |
| donor rule; 0.8735/0.9389/0.9187, 0.8735/0.9353/0.9209; monthly 0.727/0.813/0.810; short-record 0.772/0.837/0.812 | SD L7–21, L88–90 | agrees |
| 0.9388 free curve | SH L33 | agrees |
| helps: 0.725→0.892, 0.494→0.753; Liard 0.785→0.911, −73.6/−80.4 → within 4 %; zone 27 0.511→0.942; peak 57.7/66.4, −6.2/−12.7, 85.9/75.9 | SD L17, L20, L53, L66–75 | agrees |
| does not: zones 17, 06, 16, 26; 01/02 under 0.005; lake 0.760→0.867 | SD L24–47, L52 | agrees |
| 08NM240/241 April 0.096/0.053 | #102 (bundled output) | not re-read: kept as #102 measured it |
| shape: 0.8994/0.9768/0.9824/0.9796; held-out 0.833/0.896/0.909/0.907; weights 0.795/0.752/0.741; +0.083 | SH L8–16 | agrees |
| leak 0.9824→0.9818; sensitivities 0.9829, 0.9812, 0.9789, 0.9799, 0.9736 | SH L18–28 | agrees |
| leaders 17/9/3 and margins; zone 11 −0.088; lake +0.0154; outside May–June +0.0057; largest gains | SH L82–122 | agrees |
| Bulkley windows 26.8→16.8, 5.6→−2.9, 3.0→5.5, −0.5→−2.3; held-out months +208 to +242, −29, −10 to −18 | SH L130–135 | agrees |
| free curve 0.909 = 0.9091 | SH L32 | agrees |
| 27 % in the fry-migration window | monthly-flow article (#65), kept as #70 cited it | not re-read |
| skill table, every cell; monthly NSE 0.81 | V L31–33, L74–76, L117–119, L158–160, L240–242 | agrees |
| own zone 151 28.5→28.3, pooled 87 34.4→34.9 | V L70 | agrees |
| 20 fitted zone levels | V L280–308 (29 − 9 pooled) | agrees |
| Chapman 16.1/77.8/0.92 | V L14–15; §2 | agrees |
| >10,000 km² 14.8 (raw 21.5); <100 km² 40.4 (raw 37.1) | V L66, L106, L109, L63 | agrees |
| rivers 0.93/0.99/0.81/0.81/1.13/1.02/1.04, 86 % in BC; PCIC 2,477 → 0.93 | O L37–45 (2477/2656.4) | agrees |
| dry zones 40 gauges 42.8 %, zone 24 92.8 %; raw +62.7/+47.5/+21.5/+93.1 | V L91–100 (weighted mean), L48–57; D L72 | agrees |
| zone steps 30.57/30.72, 17.80/17.62, 6/148 mm | Z (as #209 recorded) | agrees (line unchanged from main; Z read at #209) |
| 22,041 watersheds, 0.7 % | O L5 (22041/3245453 = 0.68 %) | agrees |
| acceptance 209 gauges, 30.90/31.18 | F L3, L11–12 | agrees |
| routed: fingerprint, 290/25, coverage by sub-drainage, balance 27.0 % at the 25 | R L3–5, L9, L72–80 | agrees |
| 47 groups, Liard 35, HAYR…, SKGT 1 of 6,935 | SO "By watershed group" (47 groups with routed 0) | corrected in round 2 (the file said 48; the listed groups sum to 47) |
| at 290: 23.1/27.6, 13.1/18.0, 64/54, +2.5/+9.0, 59 %; headwater, nested, 1,000–10,000; by basin | R L11–24 | agrees |
| period: −19.5→−11.5, +18.7→+15.8 at 279; 40 %/15 % | #103 README (7c30f58) | agrees, now dated to 7c30f58 |
| 7 far-low gauges; 283: 21.5/27.2; attributions; 08NE039 97 vs 490 | R L41–52 | agrees |
| Nechako lake gauges −9 to −29 % | #163 (per-gauge lines in R) | agrees as recorded at #163 |
| older table at 178: 25.3/26.3/30.3; 175: 25.1/25.2/30.4; 112: 18.1/23.3 | R L54–64 | agrees |
| Prince George five gauges | R L284, 285, 297, 298, 376 | agrees |
| SALR 1,794 km², 08KC001 4,227 km² | R L297; #58 | 4,227 agrees; 1,794 not re-read |
| pick at gauges: 3 fall, closer at 2; 23.0/23.1/27.6; 23.3/27.5 | R L29–35 | agrees |
| 96,431 off own line; 58,705; 8,126 (7,218); 29,600; 301/455, 203/390; 50,280 | #57 | not in SO: marked "counted at #57" |
| 72,242 off own line both, none flips | SO L16, L57 | agrees |
| 4,907,441; 4,538,224; 369,217; 3,374,133/2,904/1,155,806; 3,213,337 (70.9 %)/1,319,506; 163,700 (4.9 %), Fraser 54,398; basin 999 | SO L12–16, L20, L43 | agrees (163,700/3,374,133 = 4.85 %) |
| Nechako shares 0.4 %, LEUT 1.5, UEUT 1.7, UNRS 0.6, LNRS 0.3 | SO L47–52 | agrees |
| GUIC 72.7 % | SO L88 | corrected (file said 73 %) |
| edge types 5.1/5.1/0.6/11.8/10.9/5.3; order 5.4 → 0.9 | SO L62–80 | agrees |
| routed monthly sum 0.97–1.02, median 1.003 | #103 (7c30f58) | not re-read: dated to 7c30f58 |
| CMIP6 runs, two SSPs, 1950–2100; not every run through the crosswalk | `research/pcic_scenarios.md` L44, `research/pcic_channel_scale.md` L12 | corrected in round 3 (the file said 9 GCMs carried unchanged) |
| #45: 193 gauges, 192 basins, 174 basins 1.00 (0.99–1.01), closure 1 % | T L5, L9, L11 | agrees |
| #45 zone verdict table | T L20–42 | agrees |
| decomposition medians, r 0.32/−0.04, 1.44–1.65, 1.36–1.61, ω > 5 at half, Greata ω 14–21 | #45 README and findings | not in T: attributed to #45 (rerun by #209 unchanged) |
| median basin elevation 1,350–1,550 m | #45's write-up commit d623f6c2 | not re-read: source named in round 3 |
| ECCC: zone 15 6 stations 1.05, zone 17 1, 23/24 none; valley ratios | T L20–23, L118 | agrees; Beaverdell North 1.18 → 1.19 (T L118) corrected in round 2 |
| P-correction rule (a)–(e) | #45 findings L205–216 | corrected in round 3 (the file had "no loss ... or nested", where (c) allows nested +1.0 point and ±20 % −3 points, and "24 alone 92.8 %", no criterion) |
| #50: R 1.18 (1.51, 1.63); D 1.09, 13/46, LOO 1.07–1.14, bootstrap 0.98–1.28; 1.19, 1.20; 1 of 42 (2 %), 29 %, 21 %; catch 1.00; era 1.01/0.91, 1.12; P/SWE 1.61/1.51/1.16 | PP L22, L30–66 | agrees |
| #50 zone 24: 3 gauges 1.09–1.34, median 1.25, 11 courses; 9 % (up to 20 %), 25–40 % | #50 README/findings | not re-read line by line: attributed to #50 |
| RFC file facts (79 %, 0.97, 1.08, 419, −872, 1,011 rows) | #50, measured 2026-10-07 | not re-read: dated |
| #53: 117,945 rows; table 9/92.8/0/0.5, 40/42.8/1/1.2; Hedley 8.5 vs 49; groundwater 11 (9), 10 (8); Greata 14 % storage, +386 % | D L6, L10, L71–73, L145, L186, L189 | agrees |
| #53: 0–2 mm/yr, 26–245 mm; three storage-only flags | D per-gauge table | agrees as #53 read it (not re-summed) |
| small basins +14.3/+1.9/+16.5 | `wb_small_basin_20260717.txt` via `monthly_error.md` L33–35, Z | agrees |
| #76: 92b893c4da, 768876badf equal; 1.3e-12 | #76, #163 READMEs | agrees |
| Reproducing: tag 353721a v0.4.7, md5 da0005…, twelve reports | the section as written at #81 (verbatim) | not rerun: its own dated line kept |
| BC Water Tools: 33/37 % CGIAR, 28/31 % cfu (nested 31), 22 % in sample | A L16, L20, L29; V L240 | corrected (file gave the 2025-10-14 fit's 33/38, 28/31/32) |

### Citing files (each claim still under its anchor, 2026-12-03)

| citer | what it cites | where it is now |
|---|---|---|
| `scripts/wb_cv_lib.R` L17 | reproduce `fit_20251014` at tag `aet-15-record`, section 0 | "Reproducing #15 and #18", in section 0 |
| `scripts/wb_gate_rule.R` L19 | both fits' MAEs were public in section 0 before #47 | a statement about what was public then; the shipped fit's are in "The gate", fit_20251014's now in the #15 README and `wb_gate_main_stems.txt` |
| `scripts/wb_fit_accept.R` L3 | section 0, "Accepting the next refit" | heading kept (dropped only "(#83)") |
| `scripts/wb_aet_compare.R` L298 (and A L36) | section 7 item 3 (CGIAR's WorldClim period) | unchanged |
| `scripts/departure_pcic.R` L99 | PCIC's calibration gauges unpublished (#58) | routed subsection, "Not like for like"; also "The dry interior" |
| `scripts/pcic_coverage.R` L264 (and its report L40) | PCIC's gridded run through fwapg, section 0 | routed subsection, "PCIC's gridded run through fwapg" |
| `scripts/runoff_products_rule.R` L103 | TerraClimate P beside ours and PCIC's at the dry-zone gauges | "The dry interior", decomposition table |
| `scripts/discharge_publish_lib.R` | (plan listed it) | does not cite this file (grep) |
| `vignettes/segment-discharge.Rmd` L674, L1017 | zones 15, 17, 23, 24 as the interior plateaus; the file | "The dry interior" names the four |
| `CLAUDE.md` L80, L109, L43 | §0 results (#15, #18, #43, #16); tag `aet-15-record`; zone candidates | all in section 0 |
| `research/station_snap.md` L48 | "Reproducing #15 and #18", the 08EC013/08KD006 tie | verbatim |
| `research/runoff_products.md` L27 | the file called the isolines "independent" until scored | §5 already says "not an independent one" |
| `research/temperature_bayesian_alignment.md` L158 | the province run's upstream means | unchanged |
| `research/pcic_scenarios.md` L38 | PCIC's gridded run, §0 | as for `pcic_coverage.R` |
| `research/monthly_error.md` | small-basin verdict | section 0 "Small basins" agrees with its L11, L33–35 |
| archive READMEs | old section names | left as written (history) |

`scripts/wb_score_md5.R` hashes scripts, not this note, so no fit goes stale.

### Follow-ups against their issues (2026-12-03)

#14 open; #76 open (said "done in code" and open); #85, #176, #199, #158 closed; #263 open (added); #44 open (named beside #263); #5 closed, so the BC Water Tools line now points at #245 (open) for scoring their values.

### numbers_check.py (2026-12-03, against origin/main 13c53e4a)

LEFT 115 tokens, NEW 86, after excluding tokens on lines the branch adds to archive READMEs. Each LEFT token was read in context: the 2025-10-14 fit's figures (27.7, 31.2, 33.1, 38.1, 32.3, 23.5, 345, 166, 37.5/31.9 on 200 basins, 118/100, 46.4/46.6, 22.6), the pre-#47 32.5 and override sentence, 7c30f58 and 1951–2012 figures (178918222.786650, 178035348.248310, b45c5230, 341b078, 24.1, 13.0, +0.2, 0.5 %, 3.8/3.9), run keys (adc88b19c8, 962a9cc2c4, a80b045a), 29.8 (#89 sandbox), 0.873517978845096, 5.4e-14, 7.2e-11 and the #45/#50/#53 archive pointers: each is in an archive README or findings (#15, #18, #19, #58, #76, #81, #89, #91, #102, #103) or replaced by the shipped report's figure (Table 1). One fact was in no archive and is restored: the dry gauges' elevation band, 1,360–1,970 m (#50).

### Code-check enumeration (round 4) and its fixes

Round 4 opened the source of every one of section 0's 225 numeric lines (169 with figures, about 1,100 tokens) without reading Table 1; three failed: line 11's run label and figure (written in round 3 from a reviewer's note, not from #76: the run is the one set aside before #16, and the shipped fit equals it to 8.4e-15 on the annual balance), the `aet_winner.txt` reader list (7 at #89; the count is now cut, round 5: 13 files name it, 12 read it), and Greata's "one domestic licence" (D prints two consumptive points, all 01A). Fixed; round 5 checks the three fixes.

Round 5 found both reworded sentences short again (line 11's equivalence covered the diversion report's inputs but not the pooled test's; the reader count mixed files that name the file with files that read it). Per `/code-check`, a sentence found short twice is cut, not reworded: line 11 keeps only which run the two reports name, and the `aet_winner.txt` sentence keeps "read across the chain". For the owner: neither cut drops a measured fact (the 8.4e-15 identity stays in "Monthly shares"; the readers are a grep away).
