## Checklist read

- `code-check-python.md`: in full (no Python in the diff).
- `code-check.md`: the prose of all 14 H3 under "Mechanisms", without table rows; also "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op" and "Documentation Staleness". The other headings from the index only.
- `code-check-r.md`: `paste()` zero length; `identical()` on reader results; `sort()` and `order()` collation; durable names by hash; `match()` and NA; `expect_false(identical())`; `vapply()` dimnames; `tempfile()`; Postgres row order; Rscript reads as it runs; `clusterApply()`; `read.delim()`; `ifelse()`. The other headings from the index only (about 125).
- `code-check-spatial.md`: `extract()` beyond the raster; terra results in memory; a GDAL failure partway through a read; `terra::project()` given only a CRS; FWA main flow; FWA lookup area; watershed codes are not a place. The other 96 headings from the index only.
- `code-check-shell.md`: parallel writers; git plumbing. The rest from the index only; the diff holds no shell script.

index, diff and changed files read from file

## What each token covers

| token | computed from | what the guarded code reads that it does not cover |
|---|---|---|
| `so_hold_sizes()` (new) | the byte length of each later file against the 1981-2010 files' range, common and leap apart, 0.1 % either side | the bytes themselves; and a cut inside the tolerance (about 15 KB of a 14.7 MiB file, a third of the last day). The bands' own files are not yet held to rule 5's md5s when it runs, and a cut one among them widens the band; each is held later in the same run, before the report is written, so this closes |
| `n_cached == 60` | which files exist when `need` is probed | nothing beyond the size check above; but it is of the start of the run (finding 1) |
| `one_check()`'s `same` (new) | PNWNAmet's 1981-2010 accumulation, every column, `identical()` | the other runs' kept accumulations: it speaks for them only through the shared code and software. A change that acts on one run or on later years alone is not seen |
| `so_files_md5()` | the 60 files' md5s, sorted | which file is which year or variable (harmless: the depth is a sum over variables and a mean over years, each file's months read from its own time axis) |
| `so_code_md5()` | eight files of `R/`, which a test derives | the bodies of `so_monthly()` and `so_accumulate()` (`so_version`, by hand) and terra, GDAL and PROJ: accepted. It is taken in the parent, and the workers load the code later |
| `so_basin_md5()` | id, codes, area, lon and lat of each polygon in order, and the irregular pairs | nothing the accumulation reads. It is printed, and held to no reference |
| `so_hold_files()` | a run's 1981-2010 files against rule 5's report | the later files (size and time axis only) |
| `so_hold_inputs()` | the tree, the lookup and the ids in the case | `own_line` off the case (the "off line" count only), and the polygons' areas, codes and centroids, on which the segment count and the parity at four sites bear |
| `so_hold_bundle()` | the bundle's whole file | nothing |
| the commit line, with `f_ref` (new) | a clean `R/`, `scripts/`, `inst/vignette-data/` and the three reference reports | `DESCRIPTION` and `NAMESPACE`, which `load_all()` reads |

## Findings

- **[severity: fragile]** `scripts/scenario_output.R:71`, `:91`, `:128`, `:286`, `:309` — the report puts two moments beside each other when a fetch is running, as one is now. The files are probed once at the start (`need`, from which come `n_cached`, `built` and round 1's new `n_later`), and the request log is read at the end. This has already happened in the untracked `data/checks/scenario_output_20260717.txt` (commit c97997bc, before the fixes): it says "requests logged: 24, 24 of them answered 200", ending 02:38:30Z, and its table gives 0 files for every run in 2070-2099. The fetch asks for 2099 first, so those 24 requests are the 24 files of 2099, and the table should read 2 a run, or the log line should read none. Round 1's fix adds a second number taken at the start ("the files after 2010: N cached"), so the next report made during the fetch will disagree with its log line in one more place. It also makes the header's "byte-identical on a rerun at one commit" (line 23) untrue while files arrive, and the plan's run-twice check can fail for that reason alone. No flow is wrong: a period is built only from files probed and sized at the start. Reading the log beside `need`, before the size check, gives one moment; a report meant to be committed is still best made with no fetch running.
  - **Rule:** code-check.md "One fact derived twice"

## The four fixes, checked

- `so_hold_sizes()`: called on every build before anything is accumulated, on each later file once (2070 is not counted twice). It stops on a cut file, passes a file not yet cached and copes with no later files. The bands come from all 720 files of the twelve runs. A period is built only from files that were in `need`, so none is accumulated unsized.
- `one_check()`: on a made-up basin the kept and the fresh accumulation are `identical()` through `saveRDS()` and through a worker, and a change of a few units in the last place is seen. It runs before any other run is accumulated or read. Its two remedies work: raising `so_version` moves every key, and setting the whole directory aside makes every accumulation again.
- The change tables: the script's own loop, run on made-up flows with one pathway's 2011-2040 whole and the other's short of one model, prints one line per pathway and period in all four tables, and "not built" where one model is missing. The closing line counts runs and periods from the same `tasks$built` as the table above it.
- The clean-tree check: the three paths are the ones read, all three are tracked, and the check does not trip on the script's own untracked report.
- The unit tests for the lib, the worker exports and the publish exclusions: 178 pass, 0 fail, 1 warning about files this branch does not touch.

## Noticed, not a finding

- `scripts/scenario_output.R:18-19` says the database is checked "first"; the 720 files, and now the sizes, are checked before it.
- Private text: the diff's added lines searched for home paths, host labels, network names and disk figures; none found.
