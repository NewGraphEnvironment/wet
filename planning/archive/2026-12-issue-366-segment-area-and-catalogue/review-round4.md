# Code review, round 4 (#366)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3s under "Mechanisms" (tables skipped), and 6 more sections: "An assertion that matches an interpolated value cannot see the claim around it", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Secrets in Committed Files", "\"Public bucket\" ≠ listable: GetObject vs ListBucket", "Do not edit files a long test run is reading". 19 headings not read.
- `code-check-r.md`: 24 sections, evidence blocks skipped and the longest cut short: Postgres row order, a range total from running totals, duckdb and `icu`, `sort()` and `order()`, `file.info()`, `clusterApply()`, database driver values, `::text` values, `strsplit()`, `$` partial matching, a fetcher's test helper, `cli` styles, `load_all()` and `data/`, `skip_if_not()`, a `data-raw/` script and the installed package, `lintr` and the installed package, `match()` and NA, `nzchar(NA)`, `ifelse()` with an all-NA test, `sprintf("%g")` into SQL, a `function(...)` mock, forked `mclapply()`, `information_schema`, `as.integer("NaN")`. 113 headings not read in full.
- `code-check-spatial.md`: 5 sections, all on the FWA: main flow and edge types, lookup area and side channels, codes and places, `upstream_route_measure`, a main stem's downstream end. 96 headings not read in full.
- `code-check-shell.md`: none in full (77 headings); the diff adds no shell script.

index, diff and changed files read from file (the changed files through the diff, and in the checkout where a definition was needed)

## The candidate set

About 205 sentences the branch wrote or changed, counted by script over the added words: `CLAUDE.md` 11, `NEWS.md` 4, roxygen in `R/` 41 (`man/` repeats them), `research/` 51, `_pkgdown.yml` 1, comments and report strings in the two scripts 44, test comments 10, the report 43. The sentences on the segments, the areas, the lookup and the tree were checked against the database, the report or the code; those on the catalogue functions against `R/wet_catalog.R` and `R/wet_db_load.R`. Three claims fail, the first in several copies. The earlier rounds compared each number with the report; the first finding is one where the report's own label is wrong, so number and report agree.

## Findings

- **[severity: bug]** research/catchment_traits_segments.md:54 — "14,654 are river segments (edge types 1200 and 1250)" is false for 6,197 of them (42 %). Edge type 1200 is not a river type: the atlas's own code table has it as "Construction line, main flow", and here it is mostly the line drawn through a lake.
  - Evidence: `whse_basemapping.fwa_edge_type_codes` gives 1250 as "Construction line, double line river, main flow" and 1200 without "river". I rebuilt the case in SQL (53,833 by the same rule) and joined each segment's `waterbody_key` to the atlas's waterbody layers:

    | edge type | waterbody | segments | km |
    |---|---|---:|---:|
    | 1250 | river | 8,457 | 2,569 |
    | 1200 | lake | 5,124 | 973 |
    | 1200 | wetland | 1,065 | 263 |
    | 1200 | reservoir | 7 | 3 |
    | 1200 | none | 1 | 0 |

    So 8,457 of the 14,654 are on a river polygon.
  - Copies: the row label `river (1200, 1250)` in `scripts/segment_lut_area_lib.R`:53 (`sla_kind()`), its test (`tests/testthat/test-segment_lut_area_lib.R`:102), both gap tables of `data/checks/segment_lut_area.txt` (the case and the control), and the table in `planning/active/findings.md`. The body of issue #364 has "14,654 river".
  - Why it matters: the paragraph exists to say what kinds of segment are affected, and it never mentions lakes, though 5,124 are lake lines (`planning/active/task_plan.md` does say the case holds "lake and wetland segments"). `research/water_balance_method.md`:275 names the two types correctly, as "construction main flow (1200)" and "double-line river main flow (1250)", so the repo now says both. The counts are right for the edge types; only the name is wrong. Splitting 1200 from 1250, or naming the row for what it holds, settles it.
  - This sentence and label are from the commits before round 1; no round's fix touched them.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check-spatial.md "FWA main flow is not edge type 1000 alone"

- **[severity: bug]** research/catchment_traits_segments.md:63 — A running maximum "keeps the values that read high and carries them to every segment below" is false. It carries a high value only down to where the river's own area reaches it, and since that value is the area at an outlet further down the same river, it is normally reached.
  - Evidence, on the section's own example (blue line 360873822): the five segments read 1,103.4 km², the lowest of them at measure 215,473. The river's own area reaches 1,103.4 at measure 213,487, about 2 km below, at the reach that carries the polygon's code (segment 17076277). Of the 411 main-flow tree segments on the line below the lowest of the five, 403 already have at least that area, so the running maximum changes 8 of them, not all.
  - Why it matters: this is the published reason for refusing the simpler repair. The reason holds without the quantifier: `?wet_segment_traits` says the maximum "carries the values that are too large downstream", which is true. `CLAUDE.md` gives the instruction and no reason, so it is not affected.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/catchment_traits_segments.md:69 — "Of the places wet reads a segment's area at a station, 5 of the baseline frame's 209 gauges ... and 2 of the 44 placed loggers, one 5.2 % off" names a population and then gives two of the five station groups the report counts, leaving out the ones with the largest gaps.
  - Evidence: `data/checks/segment_lut_area.txt`, "Who reads such a segment", also has 11 of 336 accepted calibration gauges (07FD004 6.29 % off), 2 of 117 short-record test gauges, and 16 of 204 stations outside HYDAT (08MB0001 27.22 %, 08LF0011 24.10 %, 08NK0012 8.50 %, 08NM0060 8.11 %). A reader of the sentence takes 5.2 % as the worst case at a station. Naming the two groups as the water temperature ones, or adding the others, makes it true.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The round 3 fixes, checked

- `NEWS.md`'s sentence holds for all 53,833: each one's polygon is coded below the segment on its own stream, which is how the case is defined.
- The comment on the part readers matches `clusterApplyLB()`. The header's "four connections while the parts are read, and on up to seven after" is right at the start and the end; in between, a reader that finishes before the other two takes a database job, so there can be five or six while parts are still being read. Nothing rests on it, so it is not a finding.
- The time in the header ("two to four minutes on a busy machine") was not measured here.
- Since round 2 the script changed in comments only, and both scripts parse.

## Checked, no finding

- The Bulkley example in the database: the five segments read 1,103.4 km² through one polygon, and the tree has 1,056.0 at one and 881.7 at four, between neighbours at 1,056.4 and 886.0.
- 16,698 of the case hold a polygon or a share in the tree and 37,135 hold none, as written. "The whole polygon goes to the highest segment lying in it" is the fwapg fork's own rule for reaches with no polygon of their codes.
- The other numbers in the research files, help pages, `CLAUDE.md` and `NEWS.md` against the report, and the report's tables against their totals: they agree.
- `wet_catalog(tree = )`: the refusals, the option order and the ID check do what the help says. The bodies of `wet_catalog_verify()` and `wet_catalog_digest()` are unchanged, and each `reason` in the help is one the code returns.
- The check on the published polygon fails, not passes, when only one side is missing.
- Added lines searched for home paths, host names, network and email addresses, credentials and private repositories: none found, bar the script's database defaults, which the other scripts use. The other repositories named in full are public.
- Neither `scripts/segment_lut_area.R` nor the test suite was run.
