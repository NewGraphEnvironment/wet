# Review round 4 (#189 / #261): enumeration of every numeric line in section 0

## Checklist read

- code-check-python.md: in full. The branch's one Python file, `planning/active/numbers_check.py`, has not changed since round 3 and runs only git and reads text. None of the rules apply: it is not named after a stdlib module, and it uses no `re.match` with `$` for validation, no network, no mkstemp and no urllib.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows and evidence skipped. The ones that bear on this round are "Verification that reads its own output", "One fact derived twice", "A guard's scope, escape hatches, and remedies" and "The probe is broken before the world is". I also read "Documentation Staleness" under the stand-alone rules. The other stand-alone, Security and Spreadsheets-and-PDFs headings were not read: the diff has no code, config, secret or spreadsheet.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read. The diff changes no R, shell or spatial code, and nothing under R/, scripts/, inst/, data/ or data-raw/.

index, diff and changed files read from file

## Method

The candidate set was built mechanically: `awk 'NR>=9 && NR<=378 && /[0-9]/'` over `research/water_balance_method.md`, which gives 225 lines. Each line is classed as:
- (a): it carries no claim figure (headings, issue numbers, commit shas, dates, file names, code or section-7 item numbers);
- (b): it carries claim figures, and each figure was read against the source the line names, or else against the shipped fit's tracked reports under line 11.

Table 1's verdicts were not used. Sources were opened directly:
- every tracked report: V, A, SS, SD, SH, P, PR, SO, T, PP, D, O, `wb_gate_main_stems.txt`, `wb_fit_accept_20260717.txt`, `wb_zone_candidates_20260717.txt`, `wb_upstream_identity.txt`, `climr_eccc.txt`, `wb_inputs.txt`, `stations_wb_20260717.txt`, `data/basin/100_report.txt`;
- the archive READMEs and findings of #11, #15, #16, #18, #43, #45, #50, #53, #57, #65, #70, #76, #89, #91, #102, #103, #163 and #209;
- the commits `git show 05ef399c`, `d623f6c2` and `6be3e11:data-raw/segment_vignette_data.R`;
- `research/pcic_channel_scale.md` and `research/pcic_scenarios.md`;
- the code where a line states a code parameter.

For the zone 15 and 24 medians at lines 307–308, I recomputed T's per-basin table with python. Every value agrees with #45's findings L163, within the rounding of T's printed mm.

Lines 344–363 ("Reproducing #15 and #18") match main's text. Line 346 is main's L269 plus the clause from main's L129.

Abbreviations: V `wb_validation_20260717.txt`, AC `wb_aet_compare_20260717.txt`, SS `wb_share_snow_20260717.txt`, SD `wb_share_donor_20260717.txt`, SH `wb_shape_daily_20260717.txt`, P `wb_pooled_test_20260717.txt`, PR `pcic_routed_compare_20260717.txt`, SO `segment_output_20260717.txt`, T `wb_term_diagnose_20260717.txt`, PP `wb_plateau_p.txt`, D `wb_gauge_diversion_20260717.txt`, O `wb_output_20260717.txt` (all under `data/checks/`).

## Anchors

- `## 0.` (L9) and `## 7.` (L540) resolve.
- Section 7 holds items 1–23 and is byte-identical to origin/main.
- "### Accepting the next refit" (L219) and "### Reproducing #15 and #18" (L342) resolve.
- Two headings name an issue: L9 (#11) and L342 (#15, #18, #81).

## Enumeration

| line | verdict | source opened |
|---|---|---|
| 9 | (a) no claim figure | heading |
| 11 | DISAGREES (1.3e-12 and 'run before #76' for 962a9cc2c4) | P L3, D L3 (962a9cc2c4); #76 README L17 (1.29e-12 is e675918817 vs 92b893c4da); SS L10 (8.4e-15 vs 962a9cc2c4) |
| 13 | (a) no claim figure | heading (30″ grid: wb_inputs.txt res 0.0083333) |
| 15 | agrees | wb_inputs.txt (climr, GLO-90) |
| 16 | agrees 0.1 % | #11 README L22 |
| 17 | agrees 57, 1.035, −0.08 | climr_eccc.txt L3–5 |
| 18 | agrees 1°, 160 k | #11 README L46, findings L113–119 |
| 19 | agrees (no figure but v3/cfu) | AC L5 |
| 20 | agrees 43, 29 | section 5 L505 (43 features); V zone rows 01–29 |
| 21 | agrees 3,000/584; 513, 5,000–10,000, 835 (#16); 45,879/36 per layer | wb_inputs.txt L104; #16 review-plan L21, README L42, findings |
| 22 | agrees | #19, #23, #163 READMEs (round 2) |
| 26 | agrees 352, ≥10 | stations_wb_20260717.txt L11, L4 |
| 27 | agrees 336, 1.000; 309 and no years (#43) | stations_wb L14, L16; #43 README L37 |
| 28 | agrees 315, 95 %, 94, 238/77 | V L5, L10 |
| 30 | (a) no claim figure | heading |
| 32 | (a) no claim figure | section ref |
| 34 | (a) no claim figure | item number |
| 35 | (a) no claim figure | item numbers |
| 36 | (a) no claim figure | item number |
| 37 | (a) no claim figure | item number |
| 38 | agrees 8 | V L6 |
| 39 | (a) no claim figure | item number |
| 40 | (a) no claim figure | item number |
| 41 | (a) no claim figure | item number |
| 42 | (a) no claim figure | item numbers |
| 43 | agrees (5 predictors) | SD L4 |
| 44 | agrees 365.25, 28.25 | R/wet_doy_month.R L2–3 |
| 48 | (a) no claim figure | issue numbers |
| 49 | (a) no claim figure | Table 3, NRCan 2020 (names) |
| 50 | (a) no claim figure | period name |
| 51 | agrees ω 2.6; 1.5/2.0/3.5 | AC L5 |
| 53 | agrees 2001–2020, 10 yrs, 65529–65535, 91.5 %, 0.99 | AC L33, L36 (1−208815.4/2442250), L46; R/wet_mod16_aet.R L55 min_years 10 |
| 54 | (a) no claim figure | no figure |
| 56 | (a) no claim figure | issue numbers |
| 57 | agrees 2.0 | AC L11 |
| 59 | agrees 1.0, ±20, 3 | AC L11 |
| 62 | (a) no claim figure | #81 |
| 64 | 0.9 agrees (31.6−30.7); script list DISAGREES (7 named, 12 read it) | AC L18–19; grep -l aet_winner scripts/ |
| 66 | (a) no claim figure | dates only |
| 68 | agrees 315 | AC L3 |
| 70 | (a) no claim figure | table header |
| 72 | agrees | AC L18 |
| 73 | agrees | AC L19 |
| 74 | agrees | AC L20 |
| 75 | agrees | AC L21 |
| 76 | agrees | AC L22 |
| 77 | agrees | AC L25 |
| 78 | agrees | AC L26 |
| 79 | agrees | AC L24 |
| 81 | agrees 94, 30.7 (x3) | AC L30–31, L44–45, L53–55 |
| 82 | agrees 31.2/38.1/32.3; 32.5 | #15 README L28–32; #91 README L7 |
| 84 | agrees 743, 50 | AC L66 |
| 86 | (a) no claim figure | header |
| 88 | agrees | AC L57,L61,L63,L64 z17 |
| 89 | agrees | AC z23 |
| 90 | agrees | AC z24 |
| 91 | agrees | AC <100km2 |
| 92 | agrees 281/499/419/419 | AC G_aet |
| 94 | agrees 693 (743−50); 0.01–0.05 | AC L66; #15 README L85 |
| 98 | agrees +404.7; 441/276/ratios | AC L58; git show 05ef399c L172 |
| 99 | (a) no claim figure | Table 3 |
| 100 | agrees 428/614 | #15 findings L52 |
| 101 | agrees 19.0/66.2 vs 17.6/70.1 | AC L24, L22 |
| 102 | agrees 218, 31.6/36.8/35.2 | AC L49 |
| 103 | (a) no claim figure | issue numbers |
| 105 | (a) no claim figure | issue numbers |
| 106 | (a) no claim figure | #11 |
| 107 | agrees 1″, 0.3, 0.009, 40 | #15 README L36 |
| 108 | agrees 117 | git show 05ef399c L184 |
| 109 | agrees 9, 12, 180, 3.9 GB, 14 min | #18 README L32, findings L32 |
| 113 | agrees 1.0; 0.77/0.68/0.64/0.93 | AC L4; #43 README L18, L41 |
| 115 | agrees 30.72/30.69, 17.62/21.52, 2 of 20, 0.40, 1.41, 19.0/24.6 | V L17; wb_gate_main_stems.txt |
| 117 | (a) no claim figure | #83 |
| 121 | agrees 8, zone list | V L6; P L4 |
| 122 | agrees 1–9, 110 | P L8–14 |
| 123 | agrees 39, 46.5, 80.2, +9.1/+62.3 | P L15–20 |
| 124 | agrees 110, 43.5/41.6/55.3 | P L17–19 |
| 126 | agrees 42.0/30.7 | V forced-other and headline rows |
| 130 | agrees 12; about 70 % | #65 README L20 (69 %) |
| 132 | agrees 0.01, 12, 10 mm, 3,000 | SS L7; SD L13; #16 review-plan L21 |
| 134 | agrees 315; 0.866→0.880 | SS L4; #16 README L67 |
| 138 | agrees | SS L13 |
| 139 | agrees 0.859 | SS L9 |
| 140 | agrees | SS L13 |
| 141 | agrees 41 | SS L18 |
| 142 | agrees 12 | SS L14 |
| 143 | agrees 241 | SS L32–33 |
| 144 | agrees | SS L32–33 |
| 145 | agrees 19, −76→−16 | SS L24, L28–29 |
| 146 | agrees 123/70/3,780 | SS L38 |
| 148 | agrees +8–16→0–11, +0.05/+0.01, +0.003 (0.0035, rounding) | SS L26–27, L19–20, L8–9 |
| 149 | agrees zone 27 both fits | SS L14; #16 README L71 |
| 150 | agrees 6.6e-14; 5e-15 (#16); 8.4e-15 | wb_upstream_identity.txt L6; #16 README L77; SS L10 |
| 152 | agrees 0.939/0.874 | #70 README L31 |
| 154 | (a) no claim figure | commit, predictor names |
| 156 | agrees k 5 | SD L4; scripts header |
| 159 | (a) no claim figure | 0.01 rule (SD L6); date |
| 161 | agrees 315 | SD L3 |
| 165 | agrees | SD L7 |
| 166 | agrees | SD L8 |
| 167 | agrees | SD L13 |
| 168 | agrees 110 | SD L74 |
| 170 | agrees 0.9389/0.9388 | SH L36 |
| 173 | agrees | SD L17 |
| 174 | agrees 19, 0.785/0.911, −74/−80, 4 % | SD L22, L59–61 |
| 175 | agrees five <0.75, 0.511/0.942 | SD every-zone rows |
| 176 | agrees 241, 57.7/66.4, −6.2/−12.7, 85.9/75.9 | SD L65–67 |
| 177 | agrees four zones, 01/02, 0.760/0.867 | SD every-zone rows, L18 |
| 178 | agrees 0.0036 | SD L7–8 |
| 179 | agrees 0.096/0.053 (#102 review) | #102 review-round4 (round 3) |
| 180 | (a) no claim figure | #68 |
| 184 | agrees 27 %, 365, dates | #65 README L29; inst/vignette-data/life_history_bulk.csv |
| 186 | agrees k 5, 6 PCs, 12 | scripts/wb_shape_daily.R L178–179 |
| 188 | agrees all | SH L3, L9–10, L13–17 |
| 190 | agrees 0.9824/0.9818 | SH L28–29 |
| 191 | agrees 17/9/3, margins, 0.088, 0.0154, 0.0057, gains | SH leader table |
| 192 | agrees 0.9829/0.9812/0.9789/0.9799/0.9736/0.0005 | SH L19–23 |
| 193 | agrees | SH Chinook table |
| 194 | agrees 0.909/0.9091 | SH L35 |
| 195 | (a) no claim figure | #99 |
| 199 | (a) no claim figure | 12 shares (V) |
| 201 | agrees 315/238/77 | V L10 |
| 203 | agrees | V raw rows |
| 204 | agrees | V headline rows |
| 205 | agrees | V LOO rows |
| 206 | agrees | V in-sample rows |
| 207 | agrees | V forced-other rows |
| 209 | agrees 0.81 | V headline NSE_mon |
| 212 | agrees 30.72/30.69, 151/87, 28.5→28.3, 34.4→34.9, 17.6/21.5, 21.7 | V L17, L60 |
| 213 | agrees 16.1/77.8/0.92/45; 21.7, 20 levels | V L14–15; section 1 L455; V coefficients (9 pooled) |
| 214 | agrees 14.8/21.5; 0.81–1.13, ratios, 0.93, 86 % | V area_class; O L36–45 |
| 215 | agrees 40.4/37.1, 42.8, 40, 92.8, 62.7/47.5/21.5/93.1 | V area_class, raw zones; D dry row |
| 216 | agrees 20 km, 30.57/30.72, 17.80/17.62, 6/148 | wb_zone_candidates_20260717.txt L27, L32, L38 |
| 217 | agrees 22,041, 0.7 % | O L5, L4 |
| 221 | (a) no claim figure | dates (#83 Verified) |
| 223 | agrees 209, 30.90/31.18 | wb_fit_accept_20260717.txt |
| 227 | agrees 10 mm, 1.0 | scripts/wb_fit_accept.R L40, L116 |
| 228 | (a) no claim figure | #85 |
| 238 | (a) no claim figure | #58 |
| 239 | agrees fingerprint | PR L4–5 |
| 240 | agrees 290/315/25, 19, 2/3/1, 27.0, 47, 35, 1 of 6,935 | PR L9, L68–75; SO group table |
| 241 | agrees all | PR L11–22 |
| 242 | agrees 279, −19.5/−11.5, +18.7/+15.8, 40 %/15 %, about a point | #103 README L12–13, findings L65 |
| 243 | agrees 7, 283, 21.5/27.2, 97/490, −9 to −29 | PR L44–53, per-gauge 08JA* |
| 244 | agrees 178, 175, 112, 2,477, 0.93 | PR L55–64; 100_report.txt L64; O L45 |
| 245 | agrees per-gauge, 30 km, 4,227; 1,794 (#28) | PR per-gauge; git show 6be3e11 data-raw L129 |
| 246 | agrees ≥10, 1981–2010 | PR L79–82 |
| 248 | (a) no claim figure | #57 |
| 249 | (a) no claim figure | column list |
| 251 | agrees 0.2 | SO L6 |
| 254 | agrees 13 | SO table |
| 255 | agrees 4,538,224; 96,431 (#57) | SO L11; #57 progress L29 |
| 256 | agrees 58,705, 301/455, 203/390 | #57 progress L29, review-round1 L22, review-round2 L14 |
| 257 | agrees 8,126, 7,218 | #57 progress L29, review-round4 L68 |
| 258 | agrees 29,600 | #57 progress L29 |
| 259 | agrees 72,242 | SO L15 |
| 260 | agrees 3/290, 2, 23.0/23.1/27.6, 23.3/27.5 | PR L24–33 |
| 261 | agrees 4,907,441 | SO L11 |
| 262 | agrees 369,217; 50,280 (#57); 999 60 | SO L11; #57 findings L43; O L31 |
| 263 | agrees | SO L13 |
| 264 | agrees 3,213,337/70.9/1,319,506/163,700/4.9/54,398 | SO L14, L19 |
| 266 | agrees 0.4, 1.5/1.7/0.6/0.3 | SO Nechako table |
| 267 | agrees 72.7, 19/55 | SO GUIC; PR 08LG056 |
| 268 | agrees | SO edge-type table |
| 269 | agrees 5.4, 0.9 | SO order table |
| 271 | agrees 12, 0.97–1.02, 1.003 (#103) | #103 README L41 |
| 274 | (a) no claim figure | period names |
| 275 | agrees SSP2-4.5/5-8.5, 1950–2100 | research/pcic_channel_scale.md L23; pcic_scenarios.md L44 |
| 280 | (a) no claim figure | dates (#209 rerun: #209 README L3) |
| 282 | agrees 42.8, 40, 92.8 | D dry/24 rows |
| 287 | agrees 0–2, 26–245 | D per-gauge L, cv−obs |
| 288 | agrees 1,360–1,970, 50, 128 | PP dry gauge elev; T obs |
| 289 | agrees (a)–(e) | #45 findings L210–216 |
| 291 | (a) no claim figure | #45 |
| 292 | agrees 193/192, 1.00, 0.99–1.01, 174, 1 % | T L4, L8–10 |
| 297 | agrees | T zone 15 |
| 298 | agrees | T zone 17 |
| 299 | agrees | T zone 23 |
| 300 | agrees | T zone 24 |
| 301 | agrees | T dry |
| 303 | agrees 1.5, half | #45 findings L104 |
| 307 | agrees (1.43, 1.20, 1.48, 152, 138, 52) | #45 findings L163; T per-basin table within rounding |
| 308 | agrees | #45 findings; T per-basin (1.61,1.15,1.65,302,199.5,131) |
| 309 | agrees 155 | #45 findings L167 |
| 311 | agrees 1.44–1.65, 1.36–1.61, 1.15, 37, 0.32/−0.04, 5, 14–21 | #45 findings L163–175; T w>5, Greata ω |
| 312 | agrees 8 of 8, 1,350–1,550 (d623f6c2), 500 m, 6, 1.05, 1, ratios | T Fu counterfactual, ec column, ECCC rows; git show d623f6c2 |
| 314 | agrees 900–2,100, April 1 | PP L18 |
| 316 | agrees 1.18, 1.51, 1.63 | PP L26, L36, L44 |
| 317 | agrees 1.09, 13/46, 1.07–1.14, 0.98–1.28, 1.15/1.05, 1.19, 1.20 | PP L48–55; #50 findings L165–166 |
| 318 | agrees 1 of 42, 29 %, 21 % | PP L63–65 |
| 319 | agrees 1.00 | PP L21 |
| 320 | agrees 2011–2012, 7/29, 1.01/0.91, 1.12, 1.61/1.51/1.16, 9/20 %, 25–40 %, 3, 1.09–1.34, 1.25, 11 | PP L49–52, L63–65, dry gauge table; #50 findings L88 |
| 321 | (a) no claim figure | #51, 1961–1990 period |
| 322 | (a) no claim figure | date |
| 323 | agrees 2011, 79 %, 0.97, 1.08, 419, −872 | #50 findings (round 3) |
| 325 | agrees 1,011, 1984–1990, 12 | PP L23 |
| 327 | (a) no claim figure | #53 |
| 328 | agrees 117,945 | D L6 |
| 329 | agrees 10 %, f = 1 | D header, L69 |
| 330 | agrees 0.05/0.20 and sensitivities | D L83–110 |
| 332 | (a) no claim figure | header |
| 334 | agrees 9, 92.8, 0, 0.5 | D zone 24, L69 |
| 335 | agrees 40, 42.8, 1, 1.2 | D dry, L69 |
| 337 | 0–2, 26–245, +386, 243/50, 14 %, three agree; 'one domestic licence' NOT GIVEN (D: cons 2) | D per-gauge 08NM173, S column |
| 338 | agrees 11, 9, 10, 8, 8.5, 49 | D groundwater line; 08NL050 |
| 340 | agrees +14.3, +1.9, 20 km, +16.5 | V area_class; wb_zone_candidates L27, L38, L47–50 |
| 342 | (a) no claim figure | heading |
| 344 | (a) no claim figure | dates |
| 346 | matches main (L269 + L129) | origin/main |
| 349 | (a) no claim figure | code |
| 350 | (a) no claim figure | code |
| 351 | (a) no claim figure | code |
| 352 | (a) no claim figure | code |
| 353 | (a) no claim figure | code |
| 359 | (a) no claim figure | file name |
| 360 | (a) no claim figure | run key, #76 |
| 361 | (a) no claim figure | file name |
| 363 | matches main verbatim | origin/main |
| 367 | agrees 33/37, 28/31, 22 | AC L18, L22, L30; V in-sample row |
| 371 | (a) no claim figure | #14 |
| 372 | agrees 20 km | wb_zone_candidates L42 |
| 373 | (a) no claim figure | zone 24 (name) |
| 374 | agrees 0.942 | SD zone 27 |
| 375 | agrees 92b893c4da, 768876badf, 1.3e-12 | #76 README L15–17; #163 README L31 |
| 377 | (a) no claim figure | upstream issue |

Totals:
- 225 numeric lines: 56 class (a) and 169 class (b).
- The class (b) lines hold about 1,100 numeric tokens, once issue numbers, shas and backticked code are excluded. This count includes zone numbers and periods. Every claim figure among them was checked.
- 3 lines fail (11, 64, 337). The rest agree with the source opened.

## Findings

- **[severity: bug]** research/water_balance_method.md:11. The line says P and D "name the province run before #76 (`962a9cc2c4`), whose fit equals the shipped one to 1.3e-12 relative (#76)". The run key is right: P L3 and D L3 name 962a9cc2c4. Both the label and the figure are wrong.
  - **The label.** 962a9cc2c4 is the run #16 set aside (`data/wb/_pre16/962a9cc2c4`, the 2026-09-28 run). "The run before #76" is e675918817, which #76 set aside (`_pre76`). Line 360 of the same file says so.
  - **The figure.** #76's 1.29e-12 (#76 README L17) compares the fit under e675918817 with the one under 92b893c4da. It does not involve 962a9cc2c4.
  - **What the shipped reports do measure.** 962a9cc2c4's fit against the shipped run is in SS L10: cfu's held-out annual, raw P − AET and gate agree to 8.4e-15. Nothing measures "its fit" more broadly than that. A 962a9cc2c4 fit predates the snow predictors (#16), so its monthly shares are not the shipped ones at any tolerance.
  - **How it got here.** Round 3's fragile finding wrote "agrees across the runs to 1.3e-12 (#76, #163)". The fix copied that into line 11 and into Table 1's legend (planning/active/findings.md:213) without opening #76. This is a fix written under the wrong assumption.
  - **The fix.** Name it as the run set aside before #16, and cite SS's 8.4e-15 on the annual terms P and D use.
  - **Rule:** code-check.md "Verification that reads its own output"

- **[severity: fragile]** research/water_balance_method.md:64. The line says "`aet_winner.txt` is read by `wb_validate.R`, `wb_output.R`, `segment_output.R`, `discharge_publish.R`, `pcic_routed_lib.R`, `wb_fit_accept.R` and `wb_share_snow.R`". That is a present-tense list of seven scripts.
  - `grep -l aet_winner scripts/` finds five more readers: `segment_daily_output.R:62`, `segment_group.R:158`, `wb_gate_score.R:55`, `wb_shape_daily.R:118` and `wb_share_donor.R:22`. All five were added after #89's findings (2026-10-16), between 2026-10-17 and 2026-11-13. #89 findings L24 itself names four.
  - The list was carried from main's L325 into the current-state section. The argument it supports (removing the file is a wider change) only gets stronger. But the enumeration, read as written, is false today.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** research/water_balance_method.md:337. The line says "Greata Creek (+386 % held out: 243 mm against 50 mm observed) has one domestic licence, plus a storage licence at 14 % of its annual runoff volume". The +386, 243/50, 14 % (S 0.14) and the storage licence (stor 1) all agree with D's 08NM173 row.
  - The count "one" is in neither D nor the #53 archive (grep "domestic" there finds only the purpose list). D's row prints `cons 2` (top purpose 01A 100 %). Per `scripts/wb_gauge_diversion.R:287`, that column counts consumptive licence-purpose PODs upstream after repeat removal.
  - The sentence was carried from main (written in fc6678b1). It sits in a subsection whose own Verified line names D as its producer, and D does not give it.
  - Two rows can be one licence at two PODs or two licences, so this is not shown wrong. But it is a figure its named source does not give: the round-3 mechanism.
  - **Rule:** none
