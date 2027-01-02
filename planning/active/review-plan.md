Review of the plan for #432, the backlog sweep of 2027-01-02, by a fresh reviewer on 2027-01-02.

Blockers raised: 2
Owner forks: 0

No second review was made: a backlog sweep's plan goes to the owner once a blocker has been raised.

## Findings and verdicts

| finding | probed | verdict |
|---|---|---|
| **Blocker 1.** Batch 78 had the diagnostics before the bundles, and three of them stop on a bundle from another fit | `scripts/gauge_monthly_compare.R:222-238`, `scripts/wally_compare.R:104-112` on PR #426's branch | true; the bundle comes first, in the batch and in #423's body edit |
| **Blocker 2.** Move 62 waited on move 58, which only registers the seasonal rule; its scoring on the 2026 season still needs the frame | move 58's plan, its summary and its owed list; the rule names `df0de9be8a` | true; the row waits on #401 too |
| Ordering: the term report before the small-basin check | `scripts/wb_small_basin.R:295` reads what the term script saves | true; added |
| Ordering: #431 can hold up move 61 if #425's upload is late | the code list on #425's branch | true; #431 is then taken out of the move |
| Ordering: other work also edits files on #425's code list | PR #426's file list; the code list | true; written under "Orders outside the moves" |
| Ordering: #429 runs the logger report again on the frame | #429's plan, lines 41 and 97 | true; the row waits on #429 |
| Ordering: a line added under "Order set at a plan gate" can be read as an order | the script that reads that heading | true; the line gets a heading of its own |
| Gap: a new baseline without the kriging leaves the temperature article's bundle unbuildable | move 58's plan, Phase 3 | true as planned there; said in the batch and its gate |
| Gap: keeping the three gauges where they are needs special code | `scripts/temp_baseline_traits.R:114-129` | true; said in the gate |
| Gap: `scripts/segment_lut_area.R` needs the province run the catchment tree names, and reads the frame | lines 91-96 and 327-331 | true; added to both batches |
| Gap: five scripts work a measure out the same way, not four | `scripts/station_snap_sweep.R:168` | true; corrected. It is on PR #426's branch and not on main |
| Gap: `scripts/pcic_routed_lib.R` is in three code lists | not probed beyond the catchment tree's | taken as given; said beside the condition |
| Gap: two notes in #423 were neither placed nor declined | #423's body | true; they wait for the next table build |
| Gap: the network join reads the table loaded in Postgres | move 53's archive, "Owed" | true; added |
| Gap: nothing said what follows if the upload is refused | the draft | true; one line in each batch and in the report |
| Scope: three comment lines may be edited here, one may not | #423's body | true; corrected |
| Assumption: "Nothing published changes here" | the article and the README are public pages | true; now "No published flow table changes here" |
| Acceptance: row 79 gave two of its gate's three questions | the draft | true; added |
| Touches: a figure, a research file and a report missing; the join files only if statuses change | `scripts/pcic_coverage_map.R:28`; the batch's own text | true; corrected |
| Count: leaving the three gauges out costs up to 4.9 at the logger sites | `data/checks/temp_baseline_own_line.txt:141` | true; corrected |
| Public text: the frozen record named a local branch | `findings.md` | true; the name is left out of the copy here |
| The umbrella printer leaves the title column blank without its titles file | the sweep's own run gives it one | no change: the titles are in the copy |

Everything else it read held: the counts, the lanes, the member checks and zero closures.

## Files the plan names

planning/backlog.md
scripts/gauge_monthly_compare.R
scripts/runoff_products_compare.R
scripts/wally_compare.R
scripts/wb_small_basin.R
scripts/wb_term_diagnose.R
scripts/discharge_publish_own.R
scripts/scenario_publish_lib.R
scripts/temp_baseline_traits.R
scripts/segment_lut_area.R
R/wet_station_snap.R
tests/testthat/test-scenario_output_lib.R
tests/testthat/test-wet_station_snap.R
tests/testthat/test-wet_station_daily.R
data/checks/temp_baseline_own_line.txt
data/checks/temp_baseline_frame.txt
