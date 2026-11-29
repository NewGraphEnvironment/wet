# Code-check round 3 (#209, #199)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (14), skipping the table rows; no heading under `## Rules that stand alone` read in full (none names a tool this diff uses beyond those below).
- code-check-r.md, by heading (8): "`tolerance` in testthat is RELATIVE…", "`system2(stdout = TRUE)` warns on a non-zero exit…", "`match()` treats NA as a matchable VALUE…", "Postgres row order is never fixed…", "`clusterApply()` returns `NULL` for no tasks…", "`identical()` on two reader results tests the reader…", "Rscript reads a script as it runs…", "`ifelse()` with an all-NA test…"; the rest of its headings (about 150) not read.
- code-check-spatial.md, by heading (8): "terra: `focal(na.rm = TRUE)`…", "`terra::project()` given only a CRS…", "`terra::distance(x, target = NA)`…", "terra: `mask()` is `touches = TRUE`…", "terra: `extract()` returns no row…", "terra keeps a result in memory…", "GDAL reserves 3,276 MB per process…", "terra: `align()` defaults to `snap = \"near\"`…"; the rest (about 100) not read.
- code-check-shell.md, by heading (1): "Git plumbing calls whose default answers a different question"; the rest not read.

Also run, in a throwaway worktree at HEAD (removed after): `tests/testthat/test-wb_zone_candidates_lib.R` and `test-wb_zone_candidates_rule.R` under `NOT_CRAN=true`: 0 failed, 0 errors, 0 skipped. Checked by hand: terra 1.9.50's `extract(SpatRaster, matrix)` returns no ID column, so `[, 1]` in the isoline step is the value.

## Findings

- **[severity: fragile]** research/monthly_error.md:35 — "With slope and solar exposure from the province run's DEM added (WALLY's two traits, as its report defines them)". The code does not compute them as WALLY's report defines them, and the rule says so: WALLY's solar exposure is a hillshade *with* shadows (planning/active/findings.md:70 quotes the report), while `zc_terrain()` uses `terra::shade()`, which casts none (rule header lines 62–67, scripts/wb_zone_candidates_lib.R:48–59); and the slope is that of a 30″ mean-elevation surface about 1 km across (rule header; findings.md:71), not the ground slope over WALLY's own catchment outlines. "As its report defines them" claims a definition match the registered rule itself disclaims. research/wally.md:3 ("WALLY's two DEM traits") and :55 ("WALLY's slope and solar exposure") say the same more loosely. Suggested wording: "slope and solar exposure as WALLY's report names them (here from the 30″ DEM, with no cast shadows)".
  - **Rule:** none

- **[severity: fragile]** scripts/wb_zone_candidates.R:546 and data/checks/wb_zone_candidates_20260717.txt:54–56,123 — the isoline section's "shipped" column is `pmax(raw_m + ship_m, 0)`, the adjusted balance floored at 0 cell by cell. The shipped method floors only the watershed value; "cells stay signed, so the adjustment remains linear through accumulation" (R/wet_wb_adjust.R:3–5), and no shipped product holds a per-cell balance (scripts/wb_output.R:63 floors the upstream mean; scripts/wb_map.R draws watersheds). So the column, and "shipped 103 mm" on report line 123 (repeated in planning/active/findings.md:94), is a cell-floored balance that the report labels "shipped" and the rule calls "the shipped adjusted balance", with nothing on the page saying it is floored. Where cells run negative, as in the dry interior, flooring raises the strip means and moves the difference between strips. The section decides nothing and no research sentence cites it, so no verdict moves; but the column measures something other than what its label and the rule name. Either drop the `pmax` (signed, as the method treats cells) or say "floored at 0 per cell" in the Strips sentence.
  - **Rule:** code-check.md "A proxy is not the property"

## Mechanism

Each earlier finding is a claim written from the design (what the rule and the plan mean the code to hold), checked by a guard or a sentence written from that same design, and never tied to the artifact or definition it names. The two lists that happened to agree are *what the text says is held* and *what the code compares*:

- R1 prose said blending lowers the small-basin bias, because that was the candidate's purpose. The report says it raises it.
- R1 CLAUDE.md placed the DEM and zone raster under WET_DATA_ROOT, because that is where the other inputs live. The code reads them from `data/`.
- R1: the files held to a commit were listed from memory ("the rule file"), not derived from what decides a verdict, so `wb_small_basin_rule.R` (B′'s verdict) was held to nothing.
- R1: the smoke-test escape assumed its caches were separate from the full run's. They are the same caches.
- R1: the DEM's lineage was checked by its grid, a proxy, where the claim is "the DEM the province run read".
- R2: in that fix, `na.rm = TRUE` dropped exactly the cells (a gap) the check exists to catch.
- R2: "two runs byte-identical" was carried forward from an earlier state of the report.

By construction, the candidate set is (a) every guard, with the NA, empty and dropped-row path of each, and (b) every sentence that names an identity or a lineage ("as registered", "equal", "the X that run read", "as the province run does", "WALLY's traits", "shipped"), each against the code. Round 3's two findings are both in (b): a label ("shipped", "as its report defines them") written from the intended meaning, where the code computes something else.

## Enumeration (a) guards: 69, failing toward pass: none

These are statements whose failure stops the run (`stop`, `stopifnot`, `if (…) stop`), parsed from the three files. scripts/wb_zone_candidates.R has 40, the lib 18 and the rule 11. "NA/empty" says whether an NA, empty input, zero-length vector or dropped row can make the guard pass.

scripts/wb_zone_candidates.R:
1. 47 `git()`: status attr non-NULL → stop. A failing git always sets a status. Cannot pass falsely.
2. 54 `held_md5`: `git show` exit status `identical(st, 0L)`. A missing file at the commit → non-zero. OK.
3. 57 `held_md5`: md5 at the commit equals the md5 now. Strings, no NA path (a missing working file → `md5sum` NA → `identical` FALSE → stop). Called twice (rule at 5c9b0174; small-basin rule at 9f5a0da5). The report's claim matches.
4. 66 release equals the rule's. 5. 67 run key equals the rule's. Scalars. OK.
6. 75 the tree is clean under `code_paths` and data/checks. Porcelain lists untracked files too; `git()` stops on a git error, so an error cannot read as "clean". The smoke test is no longer exempt.
7. 92 / 8. 97 / 25. 283: the rename returns FALSE → stop. OK.
9. 101 `one()`: exactly one match. Zero or two → stop. OK.
10. 117 `stopifnot`: aet, release, `identical` station order, `all.equal` obs. `all.equal` passes NA in the same positions on both sides; cal's obs has no NA by construction (`!is.na(st$obs)` in wb_cv_lib). OK.
11. 119 the fit's `code_md5` equals `score_code_md5`; `identical`. OK.
12. 122 `fixed_variant` is not NA. OK.
13. 124 fits' `code_md5` and `pooled_variant`. OK.
14. 126 cal$raw equals cv$raw (`all.equal`). An NA in matching places passes, but nothing downstream reads past it; parity 1 repeats the check. OK.
15. 153 parity 1 held-out equals cv_ann. An NA in the same positions would pass, but `p1_ann` would then print "NA", and the report prints 0. Not toward pass in effect.
16. 160 the gate line matches `want`. `want` is a regex, so its "." is a wildcard and it is unanchored. It compares rounded MAEs to 2 decimals; an NA MAE prints "NA" and fails. The report's sentence claims no more than that.
17. 164 the in-sample coefficients equal fits.rds (`all.equal` on data frames). OK.
18. 175 the iso sample key equals the rule's. The formula matches scripts/runoff_products_compare.R:266–270 (`md5(f_iso)`, sample_code, `"2"`). OK.
19. 181 `compareGeom(lay, hz, dem)`. Errors on a mismatch. OK.
20. 187 DEM: the NA-mismatch count is 0 (no `na.rm`, so a gap counts), the max |diff| is finite and ≤ 1e-3. R2's fix holds. Scope: on the mask only. The terrain reads the DEM unmasked, but the file is the one content-named `glo90_*` the province key hashes by basename. The report says "equals its elev there", which is accurate.
21. 196 zone raster: `xor`/`!=` with NA guarded, a count. OK. Scope: on the mask only, the same as 20.
22. 224 terrain is NA exactly off the mask. `is.na(...) != bad` has no NA. OK.
23. 244 every needed group has an extent. `all()` over the set; an empty `need` passes vacuously, but `codes` comes from 315 gauges and cannot be empty.
24. 270 per group and width: shares NA exactly off the mask. As 22. OK.
26. 345 every calibration watershed has upstream means (`anyNA` after `match`). OK.
27. 363 parity 2: no zone column of cal is missing from this path. OK.
28. 367 parity 2: diff ≤ 1e-9 and zones cal lacks are 0. An NA diff gives `NA || FALSE` → `if (NA)` → error (stops, not pass); `NA || TRUE` → stop. Compares 315 per-gauge rows (`up`), not the de-duplicated frame (the R1-era recycling bug). OK.
29. 376 / 30. 379 assertion (a): held-out values and MAEs through `zc_frame()`. OK.
31. 382 assertion (b): the sums are kept. An NA → `any(NA)` → `if (NA)` → error. It reads per watershed (314 rows), which covers every gauge because the two duplicates share a row. The claim "at every gauge" holds.
32. 400 the `parse()` counts equal the expected ones (`table` over named levels). A target that is missing or added changes a count. OK.
33. 418 insample is FALSE. 34. 421 `cv_ok`: the same checks as wb_small_basin.R:8–9.
35. 424 `d` has no NA. 36. 425 84 small and the registered medians. An NA in `got` → `if (NA)` → error. 37. 428 glacier range.
    - Compared with every non-assignment statement in scripts/wb_small_basin.R before `score_b`, the rewritten checks cover all of them (8, 9, 11, 18, 23, 26, 27, 31). None is left out.
38. 430 the station order of sb$d equals cal's. 39. 442 parity 3: the seven-trait line byte for byte against the tracked report (exactly one `^full ` line). Strong.
40. 449 B′'s two added traits have no NA. A lost layer name gives NULL → missing column → error. OK.
    - Implicit guards: `score()` indexes `base[["small"]]`, so a missing group fails by subscript. `zc_step_stat` refuses zero pairs.

scripts/wb_zone_candidates_lib.R (18):
- zc_zone_dist: 11 args, 14 no zone, 15 whole codes.
- zc_zone_soft: 30 args, 40 no weight (`w` cannot be NA).
- zc_terrain: 51 args.
- zc_fill_mask: 65 args, 72 passes exhausted.
- zc_frame: 86 paired z/zp, 88 one row per id, 91 a gauge with no share (`match` NA), 93 an NA share.
- zc_step_pairs: 110 shapes, 119 NA shipped adjustment on a zoned pair. Zero pairs is caught downstream by zc_step_stat.
- zc_nested: 132 args, 133 trait NA, 140 inner NA, 145 constant trait.
- None passes on NA or empty input.

scripts/wb_zone_candidates_rule.R (11):
- `zc_finite` (121), `zc_flag` (126), `zc_step_stat` empty (133), negative step (143), shipped step 0 (144), width names (153), no widths (170), `pass` vector (173), widths repeat (174), `zc_enters` string (185), `zc_band_read` counts (204).
- All refuse NA and empty input. The verdict comparisons (`<=`) cannot see an NA after `zc_finite`.

Every guard listed fails toward stop. Two have a narrower scope than their name: 20 and 21 hold on the analysis mask only, while the distances and terrain read the files unmasked. Their report sentences say "on the analysis mask" / "there", so neither overclaims. In practice the province run's key hashes each file's content-named basename, which closes the off-mask gap.

## Enumeration (b) claims: 49, overstated: 2 (plus 1 stated but not computed)

These are the prose sentences the branch wrote or changed, and the report's factual sentences.

NEWS.md (4): "No change to the package's functions" ✓ (no R/ in the diff). Scored under a rule registered first; blending passes, step 148 → 6 mm, headwater and nested within a fraction of a point; #263; the trait regression does not enter, B′ undecided ✓ (report lines 32, 38, 48–50). Small median +14.3 → +16.5 % ✓ (lines 35, 38). The term check reruns, every value unchanged (#226) ✓ (its diff is the cache key alone; progress.md Phase 1).

CLAUDE.md (8): candidates scored in #199 (the small-basin entry) ✓. The rule at 5c9b017 before the script ✓ (5c9b0174 precedes c494f436, which added the script and lib); refuses another version ✓ (`held_md5`); tests the verdicts ✓. The blending and trait-regression descriptions ✓. "Before any score it reproduces …" ✓ (parities 1 and 2, assertion b). Changes nothing; holds the small-basin rule ✓. Where it runs: DEM and zone raster under `data/`, the DEM held to elev, isolines pinned by the sample key under WET_DATA_ROOT, the smoke test from a committed tree ✓. Blending passes at 20 km (#263); the trait regression does not enter ✓. Byte-identical rerun: accepted (pending). Findings pointer ✓.

research/monthly_error.md (6): Verified/Issues header ✓, and "every value unchanged" ✓. Produced-by line ✓ (two runs: accepted). Answer bullet, B′ still undecided ✓. Answer bullet, blending +16.5 % ✓. **Catchment-traits bullet: "(WALLY's two traits, as its report defines them)" ✗ overstated** (finding 1); its numbers ✓ (+4.1 %, −11.6 to +15.5, 40.4 → 34.5). The blending sentence in that bullet ✓.

research/water_balance_method.md (3): 20 km band passed, with hw, nes and step numbers ✓. Blending coefficients is equivalent to blending shares, since the adjustment is linear in the shares. #263 ✓. §0 summary line ✓.

research/wally.md (6): header ✓. Status "WALLY's two DEM traits … did not enter" ~ (loose, see finding 1). "One regression over all gauges … only 3 zones hold 5 small and 5 larger" ✓ (#176's count). "With WALLY's slope and solar exposure added … undecided" ✓ in numbers, loose in "WALLY's". Hosted tool declined (the owner's decision, #209) ✓ (#209 body, answer 5a). Sign-in and 280 of 315 ✓ (the prior text; line 10).

scripts/discharge_publish_own.R comment (1): no table script sources or calls `zc_` ✓ (grep of segment_output.R, wb_output.R, segment_daily_output.R: no hit).

Report text (21):
- Rule registered first ✓.
- Small-basin rule as registered at 9f5a0da5 ✓.
- Rule and code commits ✓ (no code commit after 9e59a64c on HEAD).
- Fit and scoring md5 equal to the fit's ✓.
- Inputs and the sample key, the rule's ✓.
- Glacier count; terra and GDAL ✓.
- Caches: cap 25, 236 groups, 14 codes ✓.
- Gauges 315/238/77/84 ✓. "84 small" is cal's `< 100`; the MAE's class is `cut` (0,100] without gauges under 10 mm, the same 84 as the matching medians show.
- Nothing ships ✓.
- Parity 1 ✓. Parity 2 ✓. Zone raster and DEM ✓.
- Assertion (a) ✓. Assertion (b) and 315 of 315 ✓. Assertion (c) pointer ✓. Parity 3 ✓. Fill counts ✓.
- Baseline and gate ✓.
- **Step pairs "(both zones carry none)": stated, not computed.** The code counts pairs with equal shipped adjustments and never checks that both zones carry no adjustment. It is plausible (findings.md:93: "both zones pooled with none") and almost surely true, since equal values otherwise need a coincidence, but no line of code establishes it.
- Pooled-zone line ✓ (`wet_wb_pooled`, min 8, no adjustment under none).
- Verdict lines ✓.
- **Strips sentence: the "shipped" column is a per-cell-floored balance, which neither the sentence nor the header says ✗** (finding 2). "Over the 64 lines read" ✓.

index, diff and changed files read from file
