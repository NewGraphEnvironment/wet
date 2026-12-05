# Code-check round 3: staged diff (#266, Phase 1)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); "Documentation Staleness" under Rules that stand alone. Other stand-alone headings not read (none names a tool or shape this diff uses).
- code-check-r.md: by heading — "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "Never name a durable artifact by a hash the library reserves the right to change". The rest not read (about 150 headings), as none names a tool or pattern the diff uses.
- code-check-spatial.md: by heading — "`terra::distance(x, target = NA)` measures FROM the NA cells, so every data cell reads 0", "terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre". The rest not read (about 110 headings).
- code-check-shell.md: no heading read; the diff holds no shell.

## Clean

No issues found.

What was checked, beyond reading the diff line by line:

- **Bodies unchanged, by parse rather than by eye.** `zc_zone_dist()` and `zc_zone_soft()` sourced from the library at tag `zone-candidates-record`, and `wet_zone_dist()` and `wet_zone_soft()` sourced from the staged `R/wet_zone_soft.R`: `deparse(body())` and `formals()` identical for both pairs. The staged library, against the tag's, lost exactly those two functions; every other function in it deparses identically.
- **The tag.** `zone-candidates-record` is an annotated tag on origin, resolving to 045eb580; `git log -1 --format=%h zone-candidates-record -- R scripts data-raw DESCRIPTION` reads db2992e5; the tracked report is the same at the tag and at HEAD. At the tag the script, its library and its cache keys are self-contained, so nothing in this diff reaches the record's rerun.
- **Callers.** No file outside the planning archive calls `zc_zone_dist()` or `zc_zone_soft()` after the diff (`git grep`). The two call sites in `scripts/wb_zone_candidates.R` now use `wet:::`; the main process gets the namespace through `scripts/wb_cv_lib.R`'s `load_all()`, and each PSOCK worker through its own `devtools::load_all()` before `clusterApplyLB()`, so `wet:::wet_zone_soft` resolves in `sample_group()` on a worker.
- **Keys.** `lib_md5` becomes a two-element vector; its three uses all pass through `key_of()`, which pastes with `|`, and it is printed nowhere. The distance, terrain, sample and upstream keys all rekey at HEAD, as the header says. The script's cap, `max(max(zc_widths_km) / 2, zc_strip_km) + 5`, is 25 under the registered rule (widths 5, 10, 20, 40; strip 10), equal to `wet_zone_cap_km`.
- **Other hashes that reach the new file.** `scripts/wb_score_md5.R` names its files and does not include `R/wet_zone_soft.R`, so neither fit is staled. `scripts/departure_donors.R` hashes every `R/*.R`, so its cache rekeys, which is how it is designed. `R/wet_zone_soft.R` is not in `scripts/discharge_publish_own.R`, so the publish guards count it as a table input and refuse tables built before it: the fail-safe direction, and the plan's stated decision.
- **Package mechanics.** terra is in `Imports`; there is no `Collate` field; the two constants and functions are internal (nothing exported). The new test file calls the internals unqualified, which works under `devtools::test()` and under `R CMD check` (testthat's test environment inherits from the namespace) and reads no source file.
- **The new tests reach what they claim.** The crop test's columns 18 and 1 to 14 sit 3 and 7 or more cells from zone 2 under a 5-cell half band, so they test weight kept and weight absent; the `e2` crop is 11 or more cells from zone 2 whichever way terra snaps it. The conservation test checks per-zone sums on a symmetric two-zone grid, where the claim holds exactly.

Not findings (planning text, no code contradicted): `planning/active/task_plan.md` still points at an "Open decisions" section the diff removed (the "Decided at the gate" intro, the Phase 4 stop line, Phase 1's "now wait on open decision 4"). `CLAUDE.md` line 43 still places `zc_zone_soft()` in the library; the plan's Phase 6 `CLAUDE.md` task already covers that line.

index, diff and changed files read from file
