# Code check, round 7: documents and research prose over the blended refit (#266)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (tables skipped), with "A guard's scope, escape hatches, and remedies", "One fact derived twice", "A proxy is not the property", "Verification that reads its own output" and "Written data outlives the fix" read closely; under "Rules that stand alone", "Documentation Staleness". Other stand-alone headings not read (about 15).
- code-check-r.md: no heading read in full; the diff is prose, and no R tool, shape or pattern it uses is exercised (about 150 headings not read).
- code-check-shell.md: no heading read in full, for the same reason (about 120 not read).
- code-check-spatial.md: no heading read in full; the one spatial claim (the band's shares) was checked against `R/wet_zone_soft.R` directly (about 130 not read).

Figures checked against the reports themselves: `wb_validation_20260717.txt` and `wb_validation_aet-*` (gate lines), `wb_aet_compare`, `wb_pooled_test`, `wb_share_donor`, `wb_shape_daily` (and its diff), `wb_output`, `pcic_routed_compare` (summary and per-gauge lines), `segment_output`, `wb_refit_accept`, `wb_refit_changes`, the old `wb_share_snow` and `segment_output` via `git show origin/main:`. Every number the diff introduced or changed in section 0, NEWS.md, research/README.md and research/monthly_error.md matches its report, except as below. No host, machine, port, tunnel or private repo in any added line. #284 and #285 resolve to the split issues they are cited for.

## Findings

- **[severity: bug]** research/water_balance_method.md:150 — The unchanged bullet "The annual balance did not move" ends with "On the shipped fit `cfu`'s held-out annual, raw P − AET and gate equal those of the fit set aside before #16 to 8.4e-15 (`data/checks/wb_share_snow_20260717.txt`)". That report reads run 768876badf and was not rerun. The shipped fit is now the blended refit, and its held-out annual and gate do differ from the pre-#16 fit (the gate arm moved from margin to headwater, 30.72 % to 30.57 %; `wb_refit_accept_20260717.txt`). The sentence is false as written about the shipped fit. It should say "the fit before blending", as line 134 does.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "Documentation Staleness"

- **[severity: bug]** research/water_balance_method.md:134–145 — Two problems in the snow-share block:
  - The table's column header (line 136) still reads "shipped fit", but the paragraph above it now says the figures are the fit before blending.
  - The caveat names only "the regression's monthly-flow NSE and its peak-month error" as that fit's. Three other monthly-flow figures in the block also come from the old report:
    - the Liard January error, −76 % → −16 % (the refit's regression gives −17.4 % in `wb_share_donor_20260717.txt`);
    - "held-out gauge-months with zero predicted flow", 123 → 70;
    - the "Where it helps" January–April bias, "+8 to +16 % → 0 to +11 %".

  The caveat implies these hold on the refit, and at least the Liard figure does not.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/monthly_error.md:3 and :5 — The Produced-by line still names the inputs as "the shipped fit (HYDAT 2026-07-17, province run 768876badf)". Line 5 still says the balance is scored "held out (blocked CV), as it ships". Neither is true since #266. The gauge comparison these figures come from (`gauge_monthly_compare_20260717.txt`) read the build before blending, and section 0 of water_balance_method.md says so (#284). This file says it only inside the small-basin bullets (lines 11 and 35). Its other gauge-comparison statements read as describing what ships: April +10 %, no season off by more than 6 %, +14 to +31 % by season under 100 km², the routed-against-balance figures. The header was edited (the "what ships of them 2026-12-04" date was added) but its "shipped fit" label was left.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** research/water_balance_method.md:216 — "in the three 1-degree blocks where it fell most, the mean absolute difference … went from 738, 685 and 435 mm to 48, 77 and 29 mm." No tracked report prints these numbers. They come from the gitignored `data/logs/266/map_steps.R`, which `planning/active/progress.md:50` names but this line does not. Section 0's opening says every figure is read from the fit's tracked reports "unless a line names another source". This line names only `wb_runoff_annual.png`, which does not print them. The numbers have no named producer, and a cold reader cannot re-derive them.
  - **Rule:** none

- **[severity: bug]** CLAUDE.md:33, CLAUDE.md:44 (via the code comment it repeats), NEWS.md:3, research/water_balance_method.md:38 — Each says "each zone's share falls off linearly over a 20 km band". In `R/wet_zone_soft.R` it is the weight that falls off linearly: `max(0, 1 - d_k/(width/2))`. The share is that weight divided by the sum of weights. In a two-zone transition, the share inside zone k at x km from the line is `1/(2 - x/10)`. That is 0.5 at the line, 0.67 at 5 km and 1 at 10 km, so it does not fall off linearly (linear would give 0.75 at 5 km). The same wording is in the published manifest description (`scripts/discharge_publish.R:412`) and in the file's own header comment (line 4). The description does not match the code, and it ships publicly in NEWS and the manifest.
  - **Rule:** none

- **[severity: fragile]** NEWS.md:3 — "The segment tables are rebuilt on it". The daily segment table is not yet rebuilt. `data/checks/segment_daily_output_20260717.txt` still reads province run 768876badf, and its Phase 5 box (`planning/active/task_plan.md:111`) is unticked. Section 0's opening, unlike NEWS, names only "the segment table" (singular) as rerun, and lists the daily report in neither its rerun nor its not-rerun list. The NEWS line is true only once that run lands. If the daily rebuild were dropped from the pull request, both documents would be wrong about it.
  - **Rule:** none

- **[severity: fragile]** research/water_balance_method.md:11 — Section 0's opening lists the reports not rerun and ends "a line drawing on one of them says so (#285)". #285's body covers the small-basin, term, gauge-diversion, WALLY and snow-share scripts. It does not cover:
  - the runoff-products report, which scores the held-out balance at the 315 gauges (`research/runoff_products.md`);
  - the plateau report;
  - the candidates' report and the gate's main-stem record. These two are records by design.

  So the runoff-products comparison of the pre-blending balance is owed by no issue. Separately, the opening says the plateau report "still describe[s] the fit before blending (run 768876badf)". Per CLAUDE.md, `wb_plateau_p.R` "Needs no fit", and the report names no run.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
