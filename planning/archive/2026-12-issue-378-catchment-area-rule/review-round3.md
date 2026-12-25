## Checklist read

- index: headings and first sentences read from the project instructions' copy of the same index, not from the index file; Python skipped (none in the diff)
- code-check.md: the prose of the 14 H3 under "## Mechanisms", in part: each cut at about 25 lines, the last ones at the output limit, table rows skipped; the other H3 by heading only
- code-check-r.md, each cut at about 45 lines: Postgres row order; a value compared as `::text`; `tolerance` is relative; `sort()` and `order()` collate; `match()` treats NA; a database driver's value; `$` partial-matches. The rest by heading only
- code-check-spatial.md: main flow edge types; lookup area; codes are not a place. The rest by heading only
- code-check-shell.md: by heading only (no shell in the diff)
- diff and changed files read from file; index as above

## What was run

- `trait_check_frame()` on a two-station frame, with the published `area_source` swapped, set to NA and set to junk: "compared 20, differing 0" each time (finding 2).
- Everything else was read, not run: no test, no database query, no build. The rehearsal report, the tracked count report and findings.md were the sources for the numbers.

## The mechanism, walked: a statement or guard wider than what it rests on

| place | verdict |
|---|---|
| help of `wet_segment_traits()`: 1.2 %, two thirds, one in seven, 1,773, 4,053, 362, 812, what is shared, what `own` means | holds, against the count report and findings.md |
| help of `wet_segment_monthly()` and `wet_segment_daily()` | holds: names `wet_balance`, and says routed flow does not depend on the polygon |
| help of `wet_db_load()` and its error message | holds: refused by `setequal()` before any delete |
| CLAUDE.md, the four changed passages | holds: names the balance's flow and routed `runoff_mm` |
| NEWS.md, last sentence of the new bullet | false: finding 1 |
| research/catchment_traits_segments.md, changed passages | holds; the compare and mutation sentences wait on runs, as told |
| research/discharge_publish.md, "the published flow tables still stand on the polygon's area" | loose, but its own bullets just above say routed flow does not use the area; see finding 1 |
| research/temperature_network_model.md, research/README.md, the receipt declaration, the manifest's source description | holds |
| report label of the frame check | false: finding 2 |
| area check, shared-polygon check, 53,833 line (both md5s), count script's rule check, compare script | each tests what its line says |

## Findings

- **[severity: bug]** NEWS.md:3 — "The published flow on those segments still stands on the polygon's area (#374)" is false for most of them. Routed PCIC's flow does not use that area. `data/checks/segment_lut_area.txt` says so ("Routed PCIC's flow does not use this area; its runoff_mm does"), and routed is the default source on 33,314 of the 53,833 segments; the balance is on 20,497. A reader would distrust, or correct, flow that is not affected. The changed help and CLAUDE.md say it correctly. Say "the water balance's flow there, and the `runoff_mm` published beside routed PCIC's, still stand on the polygon's area". NEWS.md is not in `trait_code_files`, so the fix does not stale the builds. The same loose wording is in research/discharge_publish.md (the paragraph after "22 have neither source") and in the count script's report header (scripts/segment_lut_area.R, "The flow tables stand on the area at that polygon's outlet there"); both are qualified nearby.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** scripts/segment_traits.R:475-476 (the frame check's report label) — it says "polygon, eight traits and area source read through wet_segment_traits()", under a heading saying each check reads the written parts. `trait_check_frame()` never reads `rows$area_source`. Its tenth comparison per station is `want$case` (from the database and the province run) against the fixed list of five gauges. Probed: a swapped, missing or junk `area_source` still gives "differing 0", so 209 of the 2,090 comparisons read nothing published. Nothing wrong gets published by it: `trait_check_area()` holds `area_source` on every row of the parts, and one row per part is compared through the reader. But the tracked report claims a check that cannot fail. The function's own comment and the research file describe it correctly. Either change the label to say the stations in the case are the five named, or compare `rows$area_source` with `want$area_source` too. Both files are in `trait_code_files`, so a fix needs the pair of builds rerun; otherwise leave it for the next build and record it.
  - **Rule:** code-check.md "A proxy is not the property"

Neither finding hits a sentence or function an earlier round changed. No security issue found. Private-text check of the added lines outside `planning/`: a search for home paths, host names, tunnels, local env files and key prefixes found only the build script's existing default for a local database.
