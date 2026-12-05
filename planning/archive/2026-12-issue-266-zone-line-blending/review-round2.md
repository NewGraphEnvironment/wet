# Code check, round 2 (Phase 1 staged diff, #266)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: by heading. Read "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "Tests that silently do not run". The rest not read (none names a tool, shape or pattern this diff uses).
- code-check-spatial.md: by heading. Read "terra: operator dispatch and edge cases in package code", "`terra::distance(x, target = NA)` measures FROM the NA cells, so every data cell reads 0". The rest not read.
- code-check-shell.md: by heading; no heading read (the diff holds no shell).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), and "Documentation Staleness".

index, diff and changed files read from file

## Verified (not findings)

- The bodies of `wet_zone_dist()` and `wet_zone_soft()` in `R/wet_zone_soft.R` are byte-identical to `zc_zone_dist()` and `zc_zone_soft()` at 045eb580 with only the names changed (extracted from both and diffed: no difference).
- Every operator the moved bodies apply to a SpatRaster (`==`, `>`, `&`, `!`, `is.na`, `-`, `/`, `sum`, `[[`, `names<-`) is a primitive, so S4 dispatch holds in package code and in the PSOCK workers with terra loaded but not attached; no `%in%` or `mean()` (the two traps the terra dispatch rule names).
- `scripts/wb_zone_candidates.R`: the main process loads the package through `scripts/wb_cv_lib.R`'s `load_all()`, and each worker runs `devtools::load_all()` before `sample_group()`, so `wet:::wet_zone_soft()` resolves in both. `lib_md5` is now length 2; `key_of()` pastes `c(...)` with `collapse = "|"`, so each key takes both md5s; `lib_md5` is printed nowhere in the report.
- No remaining caller of `zc_zone_dist()`/`zc_zone_soft()` in `scripts/`, `R/`, `tests/` or `data-raw/`; the remaining tests in `test-wb_zone_candidates_lib.R` use neither `two_zones()` nor `km_per_cell()`.
- The new tests' assertions were checked against the geometry by hand: column 18 is 3 cells from zone 2 (weight 0.4 at half a 10-cell band), columns 1 to 14 are 7 or more cells away (weight 0), and the conservation test's 1e-9 relative tolerance is tight on a sum of about 400.
- `CLAUDE.md:43` still names `zc_zone_soft()` in `scripts/wb_zone_candidates_lib.R`; the plan updates that line in a later phase (`task_plan.md`, the `CLAUDE.md` task), so it is not raised here.

## Clean

No issues found.
