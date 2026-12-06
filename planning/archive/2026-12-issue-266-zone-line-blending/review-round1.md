# Code check, round 1 (#266, Phase 1 staged diff)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped); "Documentation Staleness". Not read: the other 25 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" (none names a tool or shape this diff uses).
- code-check-spatial.md: "terra: operator dispatch and edge cases in package code"; "terra keeps a result in memory whenever it fits, so a per-class loop over a large grid accumulates full-grid rasters"; "`terra::distance(x, target = NA)` measures FROM the NA cells, so every data cell reads 0"; "terra: `align()` defaults to `snap = "near"`, so the aligned window need not contain the input" (the tests crop with the default snap). The other terra headings and the rest of the file not read (about 140 headings).
- code-check-r.md: "A `data-raw/` script must load the source tree, not the installed package"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "Inserting a helper between a roxygen block and its function rebinds `@export`". The rest not read (about 150 headings).
- code-check-shell.md: no heading read; the diff holds no shell.

Checks run (read-only; nothing in the tree edited):

- Bodies: the staged `wet_zone_dist()` and `wet_zone_soft()` equal HEAD's `zc_zone_dist()` and `zc_zone_soft()` line for line once the names are swapped (a `diff` of the extracted functions came out empty). Only the comment above `wet_zone_soft()` gained a sentence.
- Moved tests: the five tests in `tests/testthat/test-wet_zone_soft.R` equal HEAD's `test-wb_zone_candidates_lib.R` lines 11-102, with `lib <- local_lib()` dropped and `lib$zc_zone_` changed to `wet_zone_` (`diff` empty over that range).
- Callers: no `zc_zone_dist`/`zc_zone_soft` call is left outside `planning/archive/`. `scripts/wb_zone_candidates.R` reaches the moved functions through `wet:::`. The master gets them from `devtools::load_all()`, which `scripts/wb_cv_lib.R:8` runs unconditionally, and each PSOCK worker from its own `load_all()` (line 303), so `wet:::` resolves to the source tree and not to an installed copy.
- Cache keys: `lib_md5` is now a length-2 vector. It is used only inside `key_of()`, which pastes with `collapse = "|"`, and it is printed nowhere, so the dist, terrain and sample keys (and stage 4 through `sample_key`) all take in `R/wet_zone_soft.R`. That keys on more than before, never less.
- terra dispatch in the package: `sum()`, `is.na()`, `!`, `==`, `/`, `>` and `[[` on a SpatRaster are primitives or group generics. They dispatch with terra only imported, as `R/wet_aet_landcover.R` already relies on. The `%in%`/`mean()` trap does not apply.
- The cap constant (25) equals what the script computes as `zc_cap_km`: max(40/2, 10) + 5. A cap of at least 10 km leaves the 20 km shares unchanged.
- Tag `zone-candidates-record` resolves to 045eb580. `git log -1 --format=%h zone-candidates-record -- R scripts data-raw DESCRIPTION` reads db2992e5, and the tag is on origin.
- The stale `zc_zone_soft()` reference in `CLAUDE.md` (the `scripts/wb_zone_candidates.R` line) is already a task in this plan (task_plan Phase "CLAUDE.md: ... the candidates line"), so it is not reported.

## Clean

No issues found.

index, diff and changed files read from file
