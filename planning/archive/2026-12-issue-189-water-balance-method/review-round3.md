# Review round 3 (#189 / #261): research/water_balance_method.md section 0 rewrite

## Checklist read

- code-check-python.md: in full. The branch's one Python file, `planning/active/numbers_check.py`, runs only git and reads text. None of the rules apply: it is not named after a stdlib module, uses no `re.match` with `$` for validation, and does no network, mkstemp or urllib work.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence skipped), plus "Documentation Staleness". The other stand-alone, Security and Spreadsheets-and-PDFs headings were not read: the diff has no code, config, secret or spreadsheet.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read. The diff changes no R, shell or spatial code, and nothing under R/, scripts/, inst/, data/ or data-raw/.

## The mechanism

Rounds 1 and 2 found the same mechanism each time. Table 1's source column was filled in from where a figure was *believed* to come from: main's text, or an issue number written beside the figure. It was not filled in by opening the source. Main's sentence and the Table 1 row then agree with each other, because one was written from the other. The verdict ("agrees", "attributed", "not re-read") rests on that agreement, not on the report or archive. Two kinds of place are reached by this:

1. Table 1 rows whose source is an archive or "as #N recorded".
2. Sentences carried over from main unchanged, which got no row or a row nobody checked.

Every such row and every carried-over numeric sentence in section 0 was read against the report or archive it names. Rows that hold were checked against their sources:
- #11 README: 0.1 %, 160 k.
- #16 README and review-plan: 513, 584, 45,879 cells and 36 passes, 835.
- #15 README: 0.01–0.05, 0.30/0.009, 428/614.
- #18 README: 9 tiles, 180 granules, 3.9 GB, 14 min.
- #43 README: raw 0.77/0.68/0.64/0.93.
- #102 review-round4: April 0.096/0.053.
- #65 README: 27 %, and about 70 % (69–72 %).
- `wb_zone_candidates_20260717.txt`: 30.57/17.80/6/148/+16.5.
- #103 README: −19.5/−11.5, +18.7/+15.8, 40 %/15 %, and 0.97–1.02 with median 1.003 (re-queried in #103 review-round1).
- R lines 276–279: −9 to −29 %.
- #28 findings: SALR 1,794.
- #57 progress and review-round4: 96,431/58,705/8,126/7,218/29,600/301 of 455/203 of 390/50,280.
- #45 findings L163–175: 1.44–1.65, 1.36–1.61, r = 0.32/−0.04.
- T: Greata ω 13.55/20.56, 8 of 8, 6 stations at 1.05.
- PP: zone 24 1.09/1.25/1.34, 11 courses (4/11 = 0.36, 2/11 = 0.18), dry gauges 1,360–1,969 m.
- #50 findings: 79 %, 0.97, 1.08, 419, −872; PP L24: 1,011 rows.
- D's per-gauge table: zone 24 L 0.0–2.1 mm/yr, overshoot 26–245 mm, Hedley 8.5 against 49, groundwater 11/9/10/8.
- #76 README: 1.29e-12. #163 README: 768876badf equal to 92b893c4da.

The ones that fail are below.

## Findings

- **[severity: bug]** research/water_balance_method.md:98. The line reads "conifer 441 mm against 276 mm, #15", followed by "conifer 0.63, shrub 0.45, barren 0.31, snow/ice clamped at 0.25". No #15 archive file holds 441 or any of those ratios. `grep -rn` over `planning/archive/2026-09-issue-15-et-experiment/` finds only the Table 3 value 276 (findings.md L28) and TC P 428 / climr 614 (findings.md L52). No tracked report holds them either. They first appear in commit 05ef399c's research write-up, not in the archive. Table 1 (planning/active/findings.md:234) gives "#15 findings (input facts, not fit)" as the source, but #15's findings do not hold these figures. The convention says a figure attributed to an issue must match that issue's archive, and this one does not.
  - **Rule:** code-check.md "Verification that reads its own output"

- **[severity: bug]** research/water_balance_method.md:108. "TerraClimate has no cell on 117 coastal cells of the grid". The figure is in neither the #15 nor the #18 archive (no `117` anywhere in either directory). It is not in `data/checks/wb_inputs.txt` or `wb_province_run.txt` either. It was carried unchanged from main (first written in 05ef399c). Table 1 (findings.md:238, "mechanics: ... 117 TC gap cells ... | #15, #18 READMEs | agrees") reports an agreement with sources that do not contain the number. The subsection header's "checked when built, in #15 and #18" points the reader at archives that do not hold it.
  - **Rule:** code-check.md "Verification that reads its own output"

- **[severity: bug]** research/water_balance_method.md:312. "(median basin elevation about 1,350–1,550 m)" has no source. It is not in `wb_term_diagnose_20260717.txt`, whose dry-zone tables carry no elevation, and not in the #45 archive (grep for 1,350 / 1,550 / 1350 / 1550 finds nothing). It was carried unchanged from main (first written in d623f6c2). Table 1 has no row for it, although the method requires a row for "every number the new file keeps, unchanged ones included". Line 11 says every figure comes from the shipped fit's reports unless a line names another source, and this line names none.
  - **Rule:** none

- **[severity: bug]** research/water_balance_method.md:289. The line says the P-correction rule is "fixed in #45's findings", then restates it as "no loss overall (27.5 %), headwater (30.7 %, +0.5 point allowed) or nested". #45's registered rule (`planning/archive/2026-10-issue-45-dry-interior-term/findings.md` L210–214, item (c)) allows nested MAE up to 1.0 point above 17.6 %, and nested within ±20 % up to 3 points lower. "No loss ... nested" is a stricter rule than the one registered. "(24 alone 92.8 %)" sits inside the threshold clause, but it is not a criterion in (a). The sentence was carried from main unchanged. Table 1 (findings.md:291, "P-correction rule ... | #45 findings; V; D L72 | agrees") reports agreement with a source whose (c) reads differently.
  - **Rule:** none

- **[severity: bug]** research/water_balance_method.md:275. "hydromosaic serves streamflow from 9 CMIP6 GCMs ... on the same `subid`s as the historical run, so fwapg#6's crosswalk carries them unchanged (fwapg#25)". That is main's sentence, kept in present tense. Two later tracked research files contradict it:
  - `research/pcic_scenarios.md` L44: CNRM-ESM2-1 has series at outlets where PNWNAmet has none, so fwapg's job "would refuse it as it stands", and TaiESM1 has no series at any coast outlet scored.
  - `research/pcic_channel_scale.md` L12 and L26: 8 GCMs on the coast, not 9.
  
  Table 1 (findings.md:286) marks it "not re-read (robots.txt)". But no PCIC request is needed to see the contradiction: both files are in the repo, and the line itself points to `pcic_scenarios.md`.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/active/findings.md:213. The legend says every source names "the shipped fit (HYDAT 2026-07-17, province run 768876badf) unless noted", and notes only P. But D (`wb_gauge_diversion_20260717.txt` L3) names "province run 962a9cc2c4, scoring code 94d05b19…". Section 0 line 11 makes the same claim for the whole section ("that fit's tracked reports", run 768876badf), and the dry interior's #53 figures (lines 287, 328–338) come from D. The values are the same: the annual held-out balance agrees across the runs to 1.3e-12 (#76, #163). So no number is wrong, but Table 1 misreports the build its source names.
  - **Rule:** none

- **[severity: fragile]** planning/active/findings.md:307. The citer row records `scripts/wb_gate_rule.R` L19 ("both fits' headwater and nested MAEs, adjusted and raw, were public before this rule was written (... research/water_balance_method.md section 0 ...)") as found in '"The gate" and the AET table (section 0)'. The AET table now holds the shipped fit only. Section 0 no longer gives fit_20251014's adjusted and raw headwater and nested MAEs: they moved to the #15 archive README, and they are in `wb_gate_main_stems.txt`. The script's sentence is in the past tense, so it stays true as history, and the script cannot be edited. But a reader who follows it to section 0 today finds one fit's numbers, not both, and the Table 1 row says the claim is still under its anchor.
  - **Rule:** code-check.md "Documentation Staleness"

index, diff and changed files read from file
