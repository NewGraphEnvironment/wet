# Code review, round 5 (#366)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3s under "Mechanisms" (tables and evidence blocks skipped), and 3 more sections: "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it". 22 headings not read.
- `code-check-r.md`: 15 sections, evidence blocks skipped and very long lines cut short: Postgres row order, `clusterApply()`, `sort()` and `order()`, `ifelse()` with an all-NA test, a helper between roxygen and its function, a `function(...)` mock, a fetcher's test helper, duckdb and `icu`, a database driver's value, `c(name = x)`, `skip_if_not()`, tests that silently do not run, `load_all()` and `data/`, `tempfile()`, regenerated binaries. 122 headings not read.
- `code-check-spatial.md`: 4 sections, all on the FWA: main flow and edge types, lookup area and side channels, codes and places, `upstream_route_measure`. 97 headings not read.
- `code-check-shell.md`: none (77 headings); the diff adds no shell script.

index, diff and changed files read from file (the changed files through the diff, and in the checkout where a definition was needed)

## Clean

No issues found.

## The round 4 fix, checked

- **The split of 1200 from 1250.** Recounted in the database by the same rule, province-wide: 8,457 segments and 2,569 km of type 1250, 6,197 and 1,238 km of type 1200, and 180,805 and 473,178 in the control. The two new rows add up to the row they replace in every count column of both tables. The atlas's code table names 1250 as double line river.
- **"No other line moved"** (`progress.md`): the report before and after the fix differs only in those rows, once the column widths are set aside.
- **No copy of the old label is left** outside `review-round4.md`, which quotes it. The body of #364 has the split.
- **The running-maximum sentence.** On five watershed groups (BULK, LCHL, UNRS, FRAN, ELKR) 925 segments are in the case. 884 have a segment carrying their polygon's code below them on the line, and at all 884 the river's own area there is at least the segment's own.
- **The stations sentence**: every count and percentage is the report's, and 204 is the number of stations in the regulation table with a segment.

## Checked, no finding

- "Main-flow segments" in the help pages, `NEWS.md` and `CLAUDE.md`: all 53,833 have the tree's source `mainflow`, and none has one of the atlas's secondary-flow edge types. The 13,996 "other edge types" are 12,713 of type 1410, 1,141 of 1400, 91 of 2000 and 51 of 1425.
- The numbers in the research files, help pages, `NEWS.md`, `CLAUDE.md` and `planning/active/findings.md` against the report, and the bodies of #364, #373 and #374 against it: they agree.
- The bodies of `wet_catalog_verify()` and `wet_catalog_digest()` are unchanged. Their help example changes a file only in a temporary directory of its own, so no later example reads it. `traits$code == "BULK"` picks one part of the live catchment manifest.
- `progress.md`'s list of review commits names two of the four by hash; its wording is not false, so it is not a finding.
- `test-segment_lut_area_lib.R` (7 blocks) and `test-wet_catalog.R` (22): no failure, no error, none skipped.
- Added lines searched for home paths, email and network addresses and remote-shell recipes: none found.
- `scripts/segment_lut_area.R` was not run, nor the whole test suite.
