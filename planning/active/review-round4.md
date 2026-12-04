# Code-check round 4 (#270): the R3 fix, 5cbe6ded, and an enumeration of every published column

## Checklist read

- `code-check-python.md`: in full (no Python in this diff).
- `code-check.md`: the prose of every H3 under `## Mechanisms` from "A guard that fails toward pass" through "Restore the bug and prove the guard fires" (skipping `|` rows), and "One fact derived twice"; not read: "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently" (6), and none of the standalone rules.
- `code-check-r.md`: "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; every other heading not read.
- `code-check-shell.md`, `code-check-spatial.md`: no heading read (the two commits under review touch no shell, sf or terra code beyond what earlier rounds read).

Index, diff and changed files read from file. `tests/testthat/test-segment_traits_lib.R` run at HEAD with `NOT_CRAN=true`: 88 expectations, 0 failed, 0 errors, 0 skipped.

## The R3 fix (ba33dc33) and 5cbe6ded

No defect of their own. Checked:

- `trait_check_status()` now takes `bc_fraction` and `coverage` from `codes` (the province run's upstream files, read again in `scripts/segment_traits.R:272-275`), matched on the lookup polygon fetched apart; the producer takes the same columns from the same files through `trait_ws()` and `trait_rows()`, so the check's path is apart from the producer's and only the input file is shared, which is the definition. Exact equality is right: the values pass through `crt_schema_conform()` (NA counts held) and float64 parquet unchanged.
- The rule's precedence (own < no_value < partial < other_line < no_watershed, each later assignment overriding) is the producer's first-match order; `short()` is the complement of the producer's `inside`, NA included.
- `match(a$lut_watershed_feature_id, codes$watershed_feature_id)` with NA on the left (no_watershed rows) could only attach a row if an upstream file held an NA id; that would fail toward FAIL here (stored NA share against a non-NA one) and the producer would already stop in `trait_conform()` (no_watershed rows must hold no trait), so it is not a silent path.
- 5cbe6ded: `watershed_group_code` is held to the stream table's on every row; the part writer and `trait_conform()` already refuse a row whose group is not its part's before writing.
- `chk_one` at `tolerance = 0`: the reader returns rows in input order and converts no numeric value, so exact equality holds.
- The report line at `scripts/segment_traits.R:416` does not name the group comparison; it claims less than the check does, which is not a finding.

## Findings

- **[severity: fragile]** `scripts/segment_traits.R:320-321`, `scripts/segment_traits_lib.R:259-260` — The pairwise cover check takes each polygon's `wscode`, `localcode` and `upstream_area_m2` from `poly`, the producer's in-memory `trait_ws()` output, not from the province run's upstream files. Its numerator is independent (`wet_fwa_upstream()` over the cache rows), but its denominator is the producer's pass-through, so a fault in `trait_ws()` that changes the area cover is divided by and the passed-through `upstream_area_m2` together moves both sides. Reproduced in a detached worktree: with `trait_ws()` setting `out$upstream_area_m2 <- up$upstream_area_m2 * 0.5` and dividing glacier and lake by it, every polygon's glacier changed and `trait_check_pairwise()` on the fixture basin reported `differing 0`. The frame check catches such a fault only where it reaches one of the 209 stations (a uniform factor would be caught there; one confined to polygons no station reads, or scaled by a share that is 1 at every station, would not). `research/catchment_traits_segments.md:46` says no check "passes through the code that made them", and the report's checks heading (`scripts/segment_traits.R:414`) says the same; for this check that is not so. The fix is the one R3 made for the shares: read `localcode` and `upstream_area_m2` with `wscode` from the upstream files (`codes_up` already reads those files) and merge on `watershed_feature_id`.
  - **Rule:** code-check.md, Verification that reads its own output

- **[severity: fragile]** `scripts/segment_traits_lib.R:242-247`, `scripts/segment_traits.R:327` — The pairwise check's irregular sample is drawn from `pairs[[cd]]`, the same `wet_upstream_irregular()` result the producer summed with. A polygon a faulty `wet_upstream_irregular()` omits gets a wrong sum from `wet_upstream_sums()` and is also absent from the check's irregular set, so it is reached only by the 200 random draws per basin (about 0.15 % of a basin's polygons on average). The check's reference sum itself does not use the pairs, so it would catch the polygon if drawn. `research/catchment_traits_segments.md:49` says the sample includes "irregular ones"; it does, as the producer defines them. Either qualify the sentence (irregular by the pairs the build used) or draw the irregular set from a source apart from the build; the fixture test passes `NULL` pairs to the producer only, never to both, so it cannot show this.
  - **Rule:** code-check.md, Verification that reads its own output

## Enumeration

Producer path: the build's segment query `q_seg`, `trait_rows()`, `trait_ws()`, the in-memory `poly`. "Apart" is the second SQL query at `scripts/segment_traits.R:261-271`; `codes_up` is the upstream files read again at 272-275.

| column | checks | source | independent of the producer? | rows | claim matches? |
|---|---|---|---|---|---|
| row set (which segments have rows) | row count = `count(*)` and no key twice (385-386); status check: every apart segment has a row, every row is an apart segment (lib 277, 299-301); every main-flow tree segment has a row (387-388) | `count(*)` of `fwa_stream_networks_sp`; the apart query; `fwa_stream_networks_mainflow_tree` | yes (apart is limited to `part_groups` from the build, but the total count closes that) | every row | yes (research 50) |
| `linear_feature_id` | as the row set; int32 in the part, matched exactly to apart | apart query | yes | every row | yes |
| `watershed_group_code` | status check vs apart's `s.watershed_group_code` (5cbe6ded); pre-write: one group per part (`trait_conform()`), equal to the part's code (`trait_part_write()`) | stream table column, apart query | yes | every row | yes (research 51); report line 416 names it not, claiming less |
| `watershed_feature_id` | status check `same_ws` vs apart's lookup join; frame check vs frame | lookup table (apart query); frame's snap | yes | every row; 209 stations | yes (research 48, 51) |
| `trait_status` | status check, rule restated with the 0.95 bar written out, own-line restated in R (`trait_own_line()`) against the SQL rule; tree no_watershed and other_line counts vs literals measured apart (390-392) | apart query; polygon `wscode`, `bc_fraction`, `coverage` from upstream files; literals | yes, except the no_value arm reads the published traits (said in the lib comment; 0 rows) | every row | yes (research 42, 51) |
| `point_x`, `point_y` | sf recompute at 2,000 seeded segments within 1e-7 (335-350); pre-write: no NA on any row, no empty geometry | separate `geom` query, `sf::st_line_sample()`; datum step `trait_point_pipeline` shared by design | yes, bar the pinned pipeline (accepted) | sample of 2,000 | yes (research 52) |
| `elev`, `e_km`, `n_km`, `snowmelt_doy_50`, `swe_max` | frame check, identical (308); one set per polygon (332-334, consistency within the parts, no source); one segment per part through the reader (311-316, reader vs parts) | frame (same province run, accepted) | yes (frame built by `scripts/temp_baseline_traits.R`) | 209 stations | yes (research 48, 55 say they are held only at the stations) |
| `log_area` | frame check at 1e-12 relative; one set per polygon | frame | yes | 209 stations | not exceeded, but research 55 names only "the five means" as unheld away from the stations; `log_area` is held there no better and is not named |
| `glacier`, `lake_cover` | frame check at 1e-9; pairwise sum at a seeded sample in every basin (15,084 values); one set per polygon | frame; caches (inputs) summed by `wet_fwa_upstream()`, over `poly`'s `upstream_area_m2`, polygon codes from `poly`, irregular sample from the producer's `pairs` | numerator yes; denominator, polygon codes and irregular selection no (`poly`, `pairs`) | 209 stations; seeded sample | no: research 46, 49 and report heading 414 ("none passes through the code that made the parts", "irregular ones included") exceed; findings 1 and 2 |
| `bc_fraction`, `coverage` | status check: stored value equal to the upstream file's, exactly (ba33dc33); pre-write: NA exactly on no_watershed rows | upstream files read again (`codes_up`) | path yes; input file shared, as defined | every row | yes (research 51, CLAUDE.md "its shares held to them") |
