# Code review, round 1 (#366)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the H3s under "Mechanisms" (long lines cut short in what was read), and 9 of the rules that stand alone or under Security: "Documentation Staleness", "Do not edit files a long test run is reading", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "Percent-encode a URL at construction, not at consumption", "Secrets in Committed Files", "Credentials", "\"Public bucket\" ≠ listable: GetObject vs ListBucket". The other headings were not read.
- `code-check-r.md`: the openings of 19 sections: regenerated binaries, testthat's failure snapshots, `R CMD build` and top-level directories, duckdb and `icu`, `system2()`, `clusterApply()`, `sort()` and `order()`, `match()` and NA, helper between roxygen and function, database driver values, Postgres row order, `::text` values, `paste()` with zero length, `ifelse()` with an all-NA test, tests under `R CMD check`, `$` partial matching, a fetcher's test helper, a `function(...)` mock, `download.file()` and HTTP status. About 118 headings not read.
- `code-check-spatial.md`: 6 sections: `upstream_route_measure`, main flow and edge types, lookup area and side channels, codes and places, a main stem's downstream end, `GNIS_NAME`. The rest not read.
- `code-check-shell.md`: 2 sections: "Git plumbing calls whose default answers a different question", "`a && b || c` runs `c` when any step before the `||` fails". The rest not read; the diff adds no shell script.

index, diff and changed files read from file (the changed files through the diff, and in the checkout where a definition was needed)

## What each token covers

| token | computed from | what the guarded code reads that it does not cover |
|---|---|---|
| parts digest of each live tree | every part's key and md5 in the manifest | the manifest's own provenance fields, used only by the commit guard. The parts' bytes are covered by the verify before and after the read |
| `WET_FWAPG_COMMIT` | a string the caller types, compared with two manifests' records | the database. The lookup is held to the published polygon on every segment, and the codes to the count of 71,402. **The main-flow tree's `upstream_area_ha`, `mainflow_tree_area` and `mainflow_tree_area_polygons` are covered by nothing but five Bulkley values** (finding 2) |
| the frame's key | the file's name | the frame's content (finding 5) |
| the stations file's md5 | the file's bytes | recorded only, compared with nothing; the release inside the file is checked |
| `segment_lut_area.txt` as "byte-identical over the same builds" | the two live builds | the database's tree tables (finding 2) |

## Findings

- **[severity: bug]** Rplots.pdf:1 — An R graphics device's default output (title "R Graphics Output", created 2026-12-22) was committed at the repo root in fbf3463d, the commit that names the published trees. Nothing in the diff makes or uses it. It is in neither `.gitignore` nor `.Rbuildignore`, and R's default exclude patterns do not match it either (both tested), so `R CMD build` ships it in the package and `R CMD check` notes a non-standard top-level file. `git archive HEAD` contains it.
  - **Rule:** code-check.md "A shared working tree, and what generators leave in it" ; code-check-r.md "`R CMD build` ships every top-level directory not in `.Rbuildignore`"

- **[severity: bug]** scripts/segment_lut_area.R:17, :59-62 and :338 (the header comment "The database must be the one the trees were built from", the commit guard, the report's `fwapg %s` line); data/checks/segment_lut_area.txt:5; CLAUDE.md, the `scripts/segment_lut_area.R` entry — The report says its fwapg is 5d50cc1, but that commit cannot have made the area every gap in the report is measured against.
  - Evidence: at 5d50cc1 (2026-10-27) `extras/mainflow_tree/` contains no `upstream_area_ha` and no `mainflow_tree_area` table (`git grep` finds none). Both arrive in c3be52c (2026-11-20), which is not an ancestor of 5d50cc1, and six later commits that day change `mainflow_tree_area.sql`, including which segment takes a polygon. The database read here holds those columns and tables, so its tree is from a later build that the report does not name.
  - Why it matters: `WET_FWAPG_COMMIT` is typed by the caller and compared only with the two manifests, so the guard passes whatever tree is loaded. The checks hold the tree's area at five segments. A tree rebuilt under other placement rules would move the gap tables, the falls, "how the tree came by its area" and the 600 and 3 changed picks, with every check still able to pass and the report still reading "fwapg 5d50cc1". #373 is told to reproduce these counts. CLAUDE.md's "byte-identical on a rerun over the same builds" has the same gap; the script's own header says "over one database and the same live builds".
  - The report needs to say what the commit covers (routed PCIC and the lookup, as the manifests record it) and identify the tree's area apart from it, by its own commit or a fingerprint of the columns read.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/catchment_traits_segments.md:65 — "That mends the Bulkley (6 falls to none) and leaves 1,773 of the 4,053" is false. 1,773 is the number of falls under the rule, not the number of the 4,053 that remain: the rule also makes falls that are not there as published, where a segment given the tree's area sits next to one keeping the published area.
  - Evidence: recomputed on 12 watershed groups from the published parts and fwapg, with `sla_falls()` agreeing with the recount (213 as published, 89 under the rule). Of the 89, 72 are among the 213 and **17 are new**; 141 are mended. Example, blue line 356363472 in FRAN: segment 701132153 reads 1,026.9 km² as published above which 701132152 reads 1,015.0, so no fall; under the rule the lower one reads 998.2 and the area falls by 1.7 %.
  - So fewer than 1,773 of the 4,053 remain, more than 2,280 are mended, and some are created. The sentence's own ending ("or where the two sources meet") names the cause but counts them as left over. The report's line (1,773 places under the rule) is right as it stands. A reader deciding #373 should know that the rule adds falls.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** planning/active/findings.md:86, against line 55 — "It gives the probe's numbers above unchanged" is false for one line. The probe has 3,685 segments in the case in basins over 1,000 km², 441 of them more than 5 % off; the report gives 3,600 (3,022 + 578) and 371 (312 + 59), as research/catchment_traits_segments.md:61 does. The likely cause is that the probe sized basins by the published area and the report by the tree's (not verified). The numbers put to the owner in decision 2 do not include this one, so the decision stands; the sentence and the probe's line need the difference stated.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** scripts/segment_lut_area.R:264-267 — The frame is accepted because its file name holds a key found somewhere in the tracked frame report; its content is never checked. `tb_frame_read()` in `scripts/temp_baseline_lib.R` exists for this: it takes the key from the report's `frame:` line and recomputes it over everything the frame holds. A frame file changed under its old name would give a wrong "of 209" list, printed under the right key. Today's file is sound: recomputing its key gives df0de9be8a.
  - **Rule:** code-check.md "A proxy is not the property"

## Checked, no finding

- Each number in the research files, help pages, `CLAUDE.md` and `NEWS.md` against `data/checks/segment_lut_area.txt`: they agree, apart from the finding on 1,773.
- "Main-flow segments": all 53,833 have the tree's source `mainflow`; none is reattached or followed.
- "Where no polygon carries a segment's own watershed codes" (`?wet_segment_traits`): true of 53,828 of the 53,833. For 5, such a polygon exists in another watershed group, which the lookup does not search.
- `wet_catalog_verify()` and `wet_catalog_digest()`: the code is unchanged, and the help matches it. The offline example runs and gives what its comments say; `test-wet_catalog.R` (22 blocks) and `test-segment_lut_area_lib.R` (7) pass, none skipped.
- Private text (host names, home paths, addresses, credentials, remote-shell recipes) in the added lines: none found. The script's database defaults are the ones the other scripts use.
