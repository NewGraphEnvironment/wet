## Checklist read

- `index`: every heading up to the spreadsheet section of `code-check.md`, where my output was cut; the first sentences I did not read from this file.
- `code-check-python.md`: in full. No Python in the diff.
- `code-check.md`: the prose of all 14 H3s under "## Mechanisms" (table rows skipped), plus "Documentation Staleness", "Percent-encode a URL at construction, not at consumption", "An assertion that matches an interpolated value cannot see the claim around it", ""Public bucket" ≠ listable: GetObject vs ListBucket". The other headings were not read.
- `code-check-r.md`: read "A database driver's value is not a base R type", "as.POSIXct on a Date pins UTC midnight", "`sort()` and `order()` collate by `LC_COLLATE`", "Regenerated binaries churn git", and the start of "`match()` treats NA as a matchable VALUE". My output limit cut off "Postgres row order", "`system2(stdout = TRUE)`", "`data.frame()` recycles a scalar", "`ifelse()` with an all-NA test", "`c(name = x)`", "Forked `parallel::mclapply()`" and "`read.delim()`": for those, index line only. About 110 other headings not read.
- `code-check-shell.md`: read "Quoting". "S3 multipart ETag", "`aws s3 cp` cannot tell a missing key" and "Git plumbing calls" were cut off: index line only. About 75 others not read.
- `code-check-spatial.md`: read "A coordinate stored as an attribute", "A raster's drawn footprint", "A Freshwater Atlas main stem's downstream end", "FWA `upstream_route_measure` misses", "FWA main flow is not edge type 1000 alone", and most of "FWA lookup area follows watershed codes". "A relation between FWA watershed codes is not a place": index line only. About 90 others not read.

index, diff and changed files read from file

(Of the diff itself I read the changed files in full, the added lines of CLAUDE.md, NEWS.md and `research/`, and `planning/active/findings.md` and part of `progress.md`; `review-plan.md`, `review-round1.md` and `task_plan.md` only by search.)

## Findings

Measured on the trial build's files, and read-only on the database the build reads. The README and the dictionary ship inside version 1, so each wrong sentence below is published for good.

- **[severity: bug]** `inst/extdata/temp_dataset/README.md:55`, `inst/extdata/temp_dataset/column.csv:39` (`flag`), `scripts/temp_dataset_lib.R` `tds_flags()` — a stuck sensor is only partly flagged, and the README says it is one season. Gauge 08LG048 reads exactly 4.00 (mean, lowest and highest) on **all 586** of its days, 2024-05-23 to 2025-12-31. 275 are flagged `one_value_season` (March to November 2025). The other 311, the whole summer of 2024 among them, have an empty `flag`. A modeller who follows "Leave them out of training if you like" still trains on 311 days of a stuck sensor at 4 °C through a summer. The repo already records it (`research/station_temperature_fill.md:111`, "reads 4.0 °C on all 586 days"). Check 9 cannot see it: it holds the flags to the same March–November rule and the same one season. Hits an earlier round's subject (flags), not one of its changed items.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "Verification that reads its own output"

- **[severity: bug]** `inst/extdata/temp_dataset/README.md:61`, `research/temperature_test_data.md:28` — "Side channels are not in it" is false. The published network holds 41,909 reaches of the atlas's secondary-flow edge types (1100: 23,709; 1150: 1,160; 1300: 1,919; 1350: 15,121), about 8,500 km. `research/temperature_network_model.md:15` has it right: main flow "plus the stretches of side channel that keep tributaries attached to it". The table has no edge type column, so a reader cannot find this out from the files.
  - **Rule:** code-check-spatial.md "FWA main flow is not edge type 1000 alone" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `inst/extdata/temp_dataset/README.md:61` — "{n_gaps} steps cross a small gap between two lines" is false for most of the 97. Distance between the two lines: median 258 m; 75 are over 100 m, 12 over 1 km, and 3 over 10 km. Reach 223033455 steps 162 km to 234019960 on the Peace River, 223008036 steps 129 km to the same reach, and 223039045 steps 12.7 km. Anyone measuring stream distance, or trusting those joins, is misled, and nothing in the table gives the gap's size. (The field was filled from the tables in an earlier round; the word "small" was not checked.)
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** `inst/extdata/temp_dataset/column.csv:47` (`upstream_area_ha`) — "Area that drains to the reach's lower end, its own land included" is not true of the reaches that carry a river across the border (edge type 6010, 246 in the table). The land they cross is only added at the next reach down. Reach 863099270 (Kootenay River, 263 km) reads 2,019,667 ha, and the next reach, 709 m long, reads 3,205,370. Reach 868144444 (Beaver River, 261 km, order 6) reads **887 ha**, and the next, 142 m long, 767,847. 863099152 reads 59,438, then 165,442. The values are low by up to 11,900 km², and a model that weights by area at such a reach gets a nonsense weight. Neither the README nor the dictionary mentions these reaches. Check 3 passes because the area only has to not fall.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "Verification that reads its own output"

- **[severity: bug]** `inst/extdata/temp_dataset/column.csv:48` (`stream_order`) — "Strahler stream order" with no exception, but 171 reaches hold 0, which is no Strahler order: it means none was assigned (161 are border reaches). Ten of them drain over 1,000 km²; reach 863099105 holds 0 with 2,015,873 ha upstream, and the next reach down is order 7. A model using order as a predictor or a filter takes a large river as smaller than a headwater.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: bug]** `inst/extdata/temp_dataset/README.md:55` — "`flag` marks days that look like a sensor out of the water" reads as a screen of the whole record, and the text goes on to say only short gauges and loggers went untested. Only the day on either side of a gap was tested. Long spells of sensor in air are in the table with no flag at screened gauges: 08NG065 has 54 unflagged days with a mean above 28 °C between 2013-06-29 and 2013-09-18, up to 34.2 °C; 08JC002 has 11 in 2017; 08NC004 reads 29 to 33.5 °C on 25–27 April 2025. So a reader who drops flagged days believes the rest is clean. None of those three gauge-years is scored, but the README invites training on every day. The dictionary's `edge_day` and `edge_screened` rows say "beside a gap"; the README does not.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `inst/extdata/temp_dataset/README.md:3` — "{n_loggers} are temperature loggers on smaller streams" is false of many of the 50. Several are on large rivers: the Nechako at Miworth (47,002 km² upstream, order 8), above Cluculz Creek (26,208) and off Dellwood Road (25,488), the Stuart (14,886) and the Middle River (7,094). Others are in lakes or a reservoir spillway (Cheslatta Lake, Nadina Lake, Ness Lake, Skins Lake Spillway). Five of the 28 scored loggers are above 7,000 km², so the second score is not a small-stream score, as a reader would take it to be. NEWS.md says only "50 loggers", which is right.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `inst/extdata/temp_dataset/column.csv:42` (`t_air_c`) — "in the site's ERA5-Land cell" is false at 7 sites, whose own cell has no data and whose air is a neighbouring cell's (the build's own report, check 2: "7 in a neighbouring cell"). The files never say so, nor which seven, so a reader who takes the site's cell finds no data or another series.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `inst/extdata/temp_dataset/column.csv:38` (`status`) — "The publisher's grade: provisional throughout" gives the publishers a grade they did not give. For all 64,714 logger days the word is a constant in our reader (`R/wet_logger_daily.R:467`). For the gauges, the archive's own approval field holds codes 1 and 4 or nothing for most years, which `R/wet_temp_daily.R:98-102` says are "treated as provisional". It is our label, not the publisher's.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `scripts/temp_dataset_check_lib.R:95` — the line "every site with air has every day of the window once" does not check that. It compares each site's row count with the window's length, and looks for repeated days only after `a` has been cut to the 60 seeded days. A site with one day repeated and another missing, both outside those 60, has the right count and passes. `tds_gather()` refuses repeats upstream, so the trial's table is not in doubt; the check's own claim is.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Checked and found right

- The README's `gsdd` recipe gives the published `gsdd_obs` at the four seasons tried (three gauges, one logger).
- Counts in the README, `research/temperature_test_data.md` and NEWS.md: 353 sites, 303 gauges, 50 loggers, 209 and 28 scored, 889 and 62 seasons, 352 others each, 30 with no reach, 97 steps, ten checks.
- 08MH028 is the only placed site whose reach's own upstream area is more than 5 % from its traits' area.
- All 11 `partial` sites are under 95 % inside BC. `regulated`, `lake_outlet`, `name`, `km` and the coordinates are empty only where the dictionary says.
- No daily mean lies outside its lowest and highest reading, and no day of water is held twice.
- The rewritten loop check in `tdc_network()` takes away the right reaches.
- Private text in the added lines: searched for home and scratch paths, host names, tunnels, tokens and email addresses; none found.
