# Code-check round 3 (#291)

## Checklist read

- code-check.md: under `## Mechanisms`, the prose of "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" (prose and its table) and "One fact derived twice"; the other eight Mechanisms H3s by index line only (not read: 8).
- code-check-python.md: opened; no Python in the diff, so no heading applies.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: by index only; the diff's code is base R report parsing (`grep`, `strsplit`, `as.numeric` on a report column, `round() ==`), checked directly against `data/checks/wb_validation_20260717.txt`. Headings read: 0 of each.
- index, diff and changed files read from file.

## The token guards (`known`, `base_known`)

75f083f5 adds one more use of the same token, `identical(basename(key_dir), "768876badf")`, to choose the licensed-use report's `rule:` line text. It is report text, not a stop. 84499dbb changes comments and prose only. Neither commit adds or removes an input the token leaves uncovered, so rounds 1–2's table still stands.

## Mechanism

Rounds 1 and 2 found the same thing. Prose that restates a report's figure or provenance was edited at the sentence the editor remembered changing. It was not re-derived from the rerun report or record. Two forms reach this diff:
- (a) a second copy of a changed figure left at the old value;
- (b) a provenance label ("run `768876badf`", "the fit before blending", "the commit the report names") assigned by era, or kept beside a report whose provenance moved, without reading which run or how many runs the record shows.

Every place the mechanism reaches was checked against the rerun reports and planning records:
- `research/monthly_error.md`: every balance figure, the size table, checks 2 and 3, the Fraser table and the header;
- `research/water_balance_method.md`: section 0's report list, the snow-share scope, the dry interior and small basins;
- `research/wally.md`, `research/segment_group.md`, `research/pcic_scenarios.md`, `research/chinook_sites.md`, `research/discharge_publish.md` and `research/README.md`;
- the amendments' comments in `scripts/wb_small_basin.R` and `scripts/wb_gauge_diversion.R`, including the cited `wb_validation` line numbers and the dry-zone weighted 43.5 %;
- CLAUDE.md;
- NEWS (176 of 283 and 27.3 %, recomputed from `segment_values.rds`);
- the vignette's gate guard (`provenance$gate_mae`: 30.57 / 30.69 / 17.80 / 21.52; band 20; arm headwater).

Each `768876badf` mention the branch added was checked against the record it names. Three places are wrong:

## Findings

- **[severity: fragile]** research/water_balance_method.md:294 — form (a). The dry-interior verdict bullet still reads "0–2 mm/yr against overshoots of **26–245 mm** in zone 24". The branch updated the other copy of this fact (line ~345) to 26–289 mm. The rerun licensed-use report (`data/checks/wb_gauge_diversion_20260717.txt`, zone-24 rows) gives held-out minus observed from 26 mm (08NM240, 375 − 349) to **289 mm** (08NL036, 458 − 169; it was 414 − 169 = 245 on the fit before blending). The section's Verified line says #53's report was rerun on the refit, so a reader takes 26–245 as the refit's. Replace it with 26–289, or label it as the fit before blending's.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (terminate by enumerating every claim and every copy of a changed fact)

- **[severity: fragile]** research/water_balance_method.md:296 — form (b), the same error round 2 caught. The sentence "Its numbers were set on the fit before blending (run `768876badf`)" is new on this branch. #45's numbers (42.8, 27.5, 30.7, 17.6) were set on 2026-10-07, on "fit_20260717, as shipped" (planning/archive/2026-10-issue-45-dry-interior-term/findings.md, lines 192–195 and the rule at 210–212). The run shipped then was `962a9cc2c4`: `e675918817` arrived with #16 on 2026-10-14, and `768876badf` with #163 in November. The figures happen to equal `768876badf`'s, because the gauge-diversion rerun reproduces 42.8 / 92.8 / 27.5, but the run that set them is not that one. Name `962a9cc2c4`, or say "on the fit then shipped, whose numbers `768876badf` reproduces" only if that has been measured for headwater and nested too.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a causal or historical claim about another system is settled by reading that system's own account)

- **[severity: fragile]** research/monthly_error.md:3 — form (b), a kept sentence that re-pointed. The header keeps "Two runs from a frozen copy at the commit the report names gave byte-identical reports (and two each at ba29835 and 7a8a5ac before code review rounds 1 and 2) (`data/logs/166/`)". The tracked report now names wet commit `7f98587d` (line 4). That rerun was made once:
  - `data/logs/291/` holds a single `gauge_monthly_compare.log`, one run, ending "done; report ...";
  - planning/active/findings.md:109 and task_plan.md:62 record no second run or byte-identity, unlike the small-basin, gauge-diversion and WALLY reruns, which were run twice.

  The sentence now asserts a reproduction that was not done for the report it describes. Either run the comparison a second time at `7f98587d` and compare, or scope the sentence to #166's report and say the #291 rerun was made once.
  - **Rule:** code-check.md "Verification that reads its own output" (re-derive each published claim from the artifact it names); also "A guard's scope, escape hatches, and remedies" (a kept present-tense justification must track its referent)

Checked and holding:
- monthly_error.md: April +8, no season above 7, zone 08 +10 to +29, zone 25 +41 / +30, zone 28 +32 / +36, +14 to +33, autumn −16 and Jul–Aug −21, every small-basin figure, the size table, 0.11 / 0.19, 0.32 / 0.37, and checks 2 and 3 unchanged in the report;
- water_balance_method.md: the table (93.7 / 43.5 / 0.6 / 1.4), "at least an order of magnitude" (the smallest ratio is Hedley, 49 / 2.1), 43.5 % printed by the licensed-use report, and Hedley 49 mm;
- segment_group.md: 1.02e-12, 1.4e-12, 4.1e-15, 3,341 / 4,693 / 340;
- wally.md: 88 %, 11.9, 2.1, and both fits run twice;
- pcic_scenarios.md: the old report read a0318b7;
- the old tracked small-basin, term, snow-share and WALLY reports each name `768876badf`, as the branch's text says.
