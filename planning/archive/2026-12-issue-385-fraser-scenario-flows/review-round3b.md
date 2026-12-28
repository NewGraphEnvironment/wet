## Checklist read

- index: the R, spatial, shell and general headings, by heading (first sentences from the copy in the project instructions)
- code-check.md: the prose of all 14 H3 under "## Mechanisms", in full (table rows skipped); the other sections not read
- code-check-r.md: 27 sections read (long lines cut at 300 to 900 characters), the rest (about 105) not: `on.exit()` at top level; `$` partial-matches; regenerated binaries; tests that silently do not run; `strsplit()` trailing field; `identical()` on two reader results; `sort()`/`order()` and LC_COLLATE; `identical(-0, 0)`; scalar helper recycling; `vapply(USE.NAMES = FALSE)`; abort inside a C++ warning handler; `match()` and NA; `as.integer("NaN")`; `unlist()` names; `tolerance` is relative; `[[` on an atomic vector; `data.frame()` recycling; a database driver's value; Postgres row order; Rscript reads as it runs; range totals by difference; a fetcher's test helper; `c()` dispatch; `system2()` status; `clusterApply()` on no tasks (with the forked-worker, `c(name = x)` and `trace()` sections beside it); `read.delim()` quoting; `ifelse()` all-NA; numeric routines and `round()`
- code-check-spatial.md: 7 sections read, the rest (about 95) not: terra `extract()` beyond the raster; terra keeps results in memory; GDAL cache and PSOCK workers; `terra::project()` given only a CRS; FWA main flow edge types; FWA lookup area follows codes (with "a relation between codes is not a place"); a label slice on a grid edge
- code-check-shell.md: headings only; the diff holds no shell
- code-check-python.md: not read, as asked

index, diff and changed files read from file

## Enumeration

Load on the machine was about 80. Nothing was run in the checkout but `load_all()` and small reads; no request was made to PCIC.

### A. Every string that states a result (47)

"Same moment" means the expression reads the objects the reported values were made from. A guard named in "if false" stops before the report is written.

| # | where | asserts | population and expression | reads all of it, same moment | if false |
|---|---|---|---|---|---|
| 1 | out:79 stamp | files cached | `need$file`, all 2,856 | yes | count only |
| 2 | out:85, 89 stamps (fetch) | files to fetch, fetched | `todo`; 89 is reached only if every `gridded_fetch()` returned | yes | stops at the first failure |
| 3 | out:98 stamp | tree, lookup, case are the segment report's | `so_hold_inputs(rd)`, all groups | yes | stops |
| 4 | out:109 stamp | polygons, segments, case | `ws`, `seg`, `seg$case` | yes | count only |
| 5 | out:180 stamp | PNWNAmet equal at four sites; made or cached | `parity_lines()` on 4 sites from the kept accumulation | yes | stops |
| 6 | out:193 stamp | kept is the one made afresh; identity and join hold | `chk` on the kept `d` | yes | stops |
| 7 | out:198 stamp | accumulations made, from cache, seconds | `acc$made`, 48 | yes | count only |
| 8 | out:220 stamp | run-periods taken to segments | `length(q_ann)` | yes | count only |
| 9 | out:284 stamp | changes made | loop over `combos` built | yes | not reached |
| 10 | out:299 | nothing here is published | constant | true today (no upload in the script) | not computed |
| 11 | out:300 | wet commit | HEAD at start, tree clean over R, scripts, bundle, 3 references | yes | stops if dirty |
| 12 | out:301 | a change is within one run | `change_of()` pairs `paste(r, so_base)` with `paste(r, period)` | yes | by construction |
| 13 | out:302 (3 lines) | md5s of tree, lookup, case | `sfl_input_lines(rd)`, the `rd` that gave `seg` | yes | stops |
| 14 | out:303 | polygons, irregular pairs, md5 | `ws`, `irr`, `basin_md5` | yes | count only |
| 15 | out:304 | accumulation code md5, version | `code_md5`, in every key read | yes; at HEAD the md5 is still 07eadf1a... | n/a |
| 16 | out:288 none/log line | requests, 200s, GiB, first and last | `log`, whole file, read beside `need` | yes; rechecked: 2136, 2136, 31.48 | count only; claims nothing about the files |
| 17 | out:308-309, 13 lines | each run's 1981-2010 files are rule 5's | `files_md5` of the 60 files behind each accumulation | yes, 13 of 13 (a base period is always built) | stops |
| 18 | out:310 | N files after 2010, each a whole year's size within 0.1 % | every cached later file in `need`; bands from all 720 base files | yes; rechecked, each run and variable has one size a year type, 2136 of 2136 | stops |
| 19 | out:312 | fresh accumulation identical to the kept one | `identical()` over all 15 columns, 644,710 rows, PNWNAmet only, as the line says | yes | stops |
| 20 | out:313-314, 4 lines | annual flow equals the pilot's | kept `d` at 4 sites, printed value against printed value | yes | stops |
| 21 | out:315 | identity in June, 644,710 polygons, within 1e-9 | every polygon: 644,656 with a value compared, 54 with none compared as having none in both | yes | stops |
| 22 | out:317 | join over SALR, polygons, area and twelve depths | `chk$oracle$n` rows, area and the depth matrix | yes | stops |
| 23 | out:319 | segments, the segment report's count | `nrow(seg)` against the "By basin" row | yes; recounted 1,012,101 | stops |
| 24 | out:322-324 | files per run and period, md5 or "not built" | `tasks$n_cached`; md5 from the accumulation's own files | yes, 48 of 48 | prints "not built" |
| 25 | out:327-330 value | segments with a value | `!is.na(q[, 1])`, held to all 13 columns | yes | stops |
| 26 | zero | annual flow of zero | `q[v, 1] == 0` | yes | count only |
| 27 | tree | scaled to the tree's area | `v & area_source == "mainflow_tree"` | yes | count only |
| 28 | off line | off the polygon's line | `v & !own_line` | yes; recounted 12,248 | count only |
| 29 | part cover | under full coverage | `v & coverage < 1`; no coverage lies between 1 - 1e-9 and 1, so rounding adds none | yes | count only |
| 30 | out:333 | segments further down their river | `sum(seg$case)`; recounted 11,807 | yes | count only |
| 31 | out:336-339 segments | how many | `sum(ok)`, rows with all six models | yes | count only |
| 32 | quantiles | of the six models' median over segments | `es$median[ok]` | yes; one line recomputed (D) | n/a |
| 33 | all up, all down | share of segments agreeing | same `ok` rows, percent above or below 0 | yes; recomputed (D) | n/a |
| 34 | out:252 "not built", 4 tables | period's files not all cached | `combos$built`, all six runs of that pathway and the period | yes | n/a |
| 35 | out:341 | N gauges rule 5 scored | `nrow(g)`, table length held to rule 5's own count | yes | stops |
| 36 | out:342 year | median over the gauges | `en$median`, no NA dropped | yes | an NA would print "-" |
| 37 | all up, all down | gauges agreeing | `ag`, 73 | yes | count only |
| 38 | no gl., count of 11 | year without the gauges over 5 % glacier | `g$glacier` at three decimals; no gauge prints 0.050, and rule 5's report has 11 too | yes | n/a |
| 39 | "the CMIP5 runs carry no glacier model" | constant | agrees with the run descriptions in `R/wet_pcic_url.R` | n/a | not computed |
| 40 | months | median over the gauges by month | `med()` drops NA; no cell in the report is NA | yes here | a gauge with a zero base month would leave the median unsaid; none does |
| 41 | out:349 glacier, star | share, over 0.05 | `g$glacier` | yes | n/a |
| 42 | base | six models' median 1981-2010 flow | `q_gauge` base columns | yes; recomputed (D) | n/a |
| 43 | d m3/s, median, lowest, highest, sign | six models' change | `change_of(.., 1)` | yes; recomputed (D) | n/a |
| 44 | out:354 months | median (lowest, highest) | `change_of(.., m)` | yes; recomputed (D) | n/a |
| 45 | out:359-361 | rows a period and in all, 12 runs | `n_val * 13 * 12`, `* 48`; `n_val` held equal over every built run and period | yes | stops |
| 46 | out:362 | ensemble rows | `n_val * 13 * 2`, `* 8` | yes | as above |
| 47 | out:364 | runs and periods not built, counts assume the same cells | `tasks$built` | yes | line absent when all are built |

Comments that state a result, walked the same way: out:2-3, 5-8, 10-16, 21, 23-25, 38, 50, 69, 73, 128, 137, 139, 150-152, 166, 177, 204, 212, 227 and lib:4-23, 30, 43-44, 53-55, 60, 68-69, 74-75, 85-86, 97-99, 113-148, 167-170, 177, 191, 210-211, 225, 234, 243-286 hold against the code. **out:18-20 does not** (finding 1). The definitions in lib:4-23 are in c97997bc (02:26Z), before the first request (02:33Z), and no later commit changes them.

### B. Every guard (40)

| # | guard | can it pass vacuously |
|---|---|---|
| 1 | lib:101 `so_hold_sizes()` | with no later file it passes and the report says "0 cached", which is true; NA size is refused |
| 2 | lib:94 `so_size_out()` | bands from 720 files, common and leap both present; no |
| 3 | lib:133 identity ids | no |
| 4 | lib:135 NA pattern | no; a one-sided NA stops, which is what `so_rel()` alone would skip |
| 5 | lib:142 nothing to compare | stops on an empty set |
| 6 | lib:151 join outside the basin | no |
| 7 | lib:160 NA pattern of the join | no; a polygon of the group missing from the basin would show as an NA against a depth |
| 8 | lib:179 a file is not cached | no |
| 9 | lib:202 rename | no |
| 10 | lib:205 key inside the file | no |
| 11 | lib:214 polygon not in the accumulation | no |
| 12 | lib:227 lengths | no |
| 13 | lib:253 `so_hold_files()` | exact line, count of 1; a regex is not used; no |
| 14 | lib:262 `so_hold_inputs()` | returns no lines if `rd` lacks its md5s (tried), but `sfl_segments()` always gives three, each refused when NA by `sla_md5_all()`; not reachable |
| 15 | lib:272 "By basin" heading | count of 1; no |
| 16 | lib:274 basin row | one row after the heading; no |
| 17 | lib:280 `so_hold_bundle()` | exact line, count of 1; no |
| 18 | lib:292 table and gauges lines | count of 1 each; no |
| 19 | lib:294 table end | a table running to the last line errors on NA; stops |
| 20 | lib:295 table length | held to the count on another line; no |
| 21 | out:34 git status | no |
| 22 | out:42 clean tree | a missing reference is not listed by git, but `readLines()` then stops |
| 23 | out:46 data root | no |
| 24 | out:48 mode | no |
| 25 | out:75 base files cached | 720 files of the twelve runs; PNWNAmet's 60 are not in `need` (guard 8 stops on them later) |
| 26 | out:93 | guard 1 |
| 27 | out:97 | guard 14 |
| 28 | out:108 segment count | no |
| 29 | out:115 | guard 17 |
| 30 | out:121 site or gauge segment | an unmatched site or gauge gives NA and stops |
| 31 | out:133 60 files | no |
| 32 | out:171 key and polygon order | no |
| 33 | out:174, 200 | guard 13; the loop covers 12 runs, since guard 25 makes every base period built |
| 34 | out:179 `parity_lines()` | 4 named sites; NA prints "NA" and is refused |
| 35 | out:184 kept is fresh | no |
| 36 | out:189 tolerances | NaN makes `if` stop; no |
| 37 | out:213 one mask over 13 columns | no |
| 38 | out:214 months' volumes are the year's | an all-NA run gives `max()` of nothing and passes, but `n_val` would then differ or be 0 beside the table; not reachable while guard 34 holds |
| 39 | out:295 one count for all | counts, not masks; unequal masks of one size would lower "segments" in row A31, which equals 1,011,999 in all six lines |
| 40 | parity's own table read (`pilot_wet_acc()`) | heading count of 1; no |

### C. The cache key against what the cached value depends on

| dependency | in the key |
|---|---|
| RUNOFF and BASEFLOW files, 30 years | yes: md5 over their sorted md5s, the same files `wet_pcic_monthly()` opens (same box, years, run, directory) |
| run, period name | yes |
| the years behind a period's name | through the files |
| the box | through the files (it chooses them) |
| polygons: id, both codes, area, longitude, latitude, row order | yes, at 17 digits |
| irregular pairs | yes, both columns |
| R/ code: `wet_pcic_monthly`, `wet_runoff_monthly`, `wet_pcic_fetch`, `wet_pcic_index`, `wet_pcic_url`, `wet_ws_sample`, `wet_ws_frame`, `wet_upstream_means`, `wet_upstream_sums` and its helpers | yes, 8 files, derived by a test from what the three entry points reach |
| `so_monthly()`, `so_accumulate()`, `so_months` | no: `so_version`, raised by hand; the lib's comment names the two functions, and an unraised edit is caught at run time against PNWNAmet |
| `so_depths()` | no: raised by hand, named in CLAUDE.md; the lib's comment does not name it, and `one_check()` calls the two functions inside it, so the run-time check would not see an edit to `so_depths()` alone. It is one line composing the two |
| R, terra, GDAL, PROJ | no: caught at run time by the identity against PNWNAmet's kept file, and the stop message names the remedy |
| `md5_text()` (scripts/channel_scale_lib.R) | makes the key's name only; a change gives new keys, not stale values |
| tree, lookup, segments | not used by the cached value |

No undocumented dependency is missed. Two bounds: the run-time check stands for all runs through PNWNAmet's file alone, so removing only that file by hand would let the others stand unchecked after an unraised edit; and `so_depths()` as above.

### D. Recomputed independently (own SQL, own R, no `so_*` or `sfl_*` function)

| quantity | report | recomputed |
|---|---|---|
| segments in the Fraser, in the case, off line | 1012101, 11807, 12248 | 1012101, 11807, 12248 |
| 08MA001, RCP 8.5, 2070-2099: base, change m3/s | 115.471, -30.899 | 115.471, -30.899 |
| annual median, lowest, highest % | -26.8, -31.3, -10.9 | -26.8, -31.3, -10.9 |
| twelve months | +141(+119,+215) +158(+106,+220) +205(+102,+220) +239(+101,+337) +57(+11,+146) +14(+7,+33) -54(-70,-17) -78(-85,-58) -79(-84,-64) -10(-25,+5) +150(+120,+193) +169(+133,+220) | the same, all 36 numbers |
| segments line, RCP 8.5 2070-2099: count, 5/25/50/75/95 % | 1011999, -1.4 +8.4 +19.1 +29.4 +57.4 | 1011999, -1.4 +8.4 +19.1 +29.4 +57.4 |
| all up, all down | 44.5, 1.8 | 44.502, 1.816 |

No segment has a value from some models and not others.

## Findings

- **[severity: fragile]** scripts/scenario_output.R:18-20 — the header says the build needs "the 720 files of 1981-2010 rule 5 read" and the database, and that "it checks both before it accumulates anything". Only the database is held first (line 97). For the files, line 75 checks that the 720 are present, not that they are the ones rule 5 read. That check, `so_hold_files()`, runs at line 174 after PNWNAmet has been accumulated and at line 200 after all 48 run-periods have been. PNWNAmet's 60 files, which rule 5 also read and the build also needs, are in neither the 720 nor the check at line 75, so a cache without them is found only once a worker starts on them. The report cannot be false for it, since both checks still stop before anything is written. The cost is a full set of accumulations made and kept from files that are then refused, and a comment that claims an order the code does not have. This is the round's own mechanism (a comment asserting a check at another moment than the code makes it), and none of the guards patched since round 1. Either say that presence is checked first and identity before the report, or hold the md5s of the 780 files before the cluster starts.
  - **Rule:** code-check.md "A guard that fails toward pass" (its "Where the guard sits": a comment stating a property is an unexecuted claim)
