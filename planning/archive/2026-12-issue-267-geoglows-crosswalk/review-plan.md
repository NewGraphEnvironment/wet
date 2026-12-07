# Plan review of #267 (backlog move 29), 2026-12-06

Blockers raised: 1
Owner forks: 3

One synchronous Plan review of the draft against #267, #244, #258, #265, #291, #285 and the code. Each finding probed where a read could settle it, then folded or declined.

## Findings and verdicts

- **B1 (Blocker): GDAL over `/vsis3/` bypasses the logged `fetch()`, so "registered before read" cannot be shown.** Folded: every GEOGLOWS byte is fetched by key through `fetch()` into a local mirror and decoded locally; one fetch log, `logs/267/geoglows_fetch.tsv`.
- **O1: the Zarr probe would decode `Q`.** Folded: the probe decodes `river_id` or `time` only.
- **O2: `/code-check` came after registration.** Folded: `/code-check` and an independent read before the registration commit; edits before the first read re-register, after it are Amendment 2.
- **O3: the crosswalk script had no rule guard.** Folded: the same guard as the compare script's.
- **O4: documentation read before registration.** Folded into "as seen before registration".
- **G1: the plumbing bound unstated.** Owner fork: added to Open decision 1 (recommended 0.5 %).
- **G2: no `WET_DATA_ROOT` would refetch TerraClimate and the WFS** (`root` defaults to `data`, script line 76). Folded: `WET_DATA_ROOT` and symlinks in Phase 1, and a hard stop when the raw files are missing.
- **G3: an sf, terra or GDAL upgrade regrids the isolines** (`iso_key` holds sf's GDAL; `scripts/wb_zone_candidates.R` reads a pinned surface). Probed: no Zarr decoder installed (Rarr, blosc, zarr, pizzarr absent); terra links GDAL 3.13.0, sf 3.8.5. Folded: no upgrade; terra's GDAL on the local mirror if it has blosc, else stop and ask (installing a decoder is a machine change).
- **G4: `wb_key_dir()` refuses two complete runs** (`scripts/wb_fit_lib.R:61-66`). Probed: the shared `data/wb` holds `768876badf` and five `_pre*` set-asides. Folded as mechanism: the old run set aside as `_pre267` unless move 34 already did it.
- **G5: two fetch logs, and an Owed item naming the worktree's logs.** Folded: GEOGLOWS logs to `logs/267/`, the check reads `logs/243/` for no new row; the Owed item rewritten.
- **G6: `river_id` and `time` never read.** Folded into Phase 5.
- **G7: `research/water_balance_method.md:11` goes stale.** Folded into Phase 6, read on `main` after move 34.
- **G8: distance method unstated.** Folded: EPSG:3005, in Open decision 1 and the amendment.
- **G9: verdicts under both versions heavier than needed.** Folded: the amendment appended after `rp_period_ratio()`, lines 1–186 byte-identical, a byte-prefix assertion; "(none)" left as it was.
- **G10: which years GEOGLOWS's mean covers.** Owner fork: added to Open decision 1 (recommended 1981–2010, the gauge's own years reported).
- **G11: the streams layer's schema unverified; the unit lookup.** Folded: schema read first, `DSContArea` from the model table if missing; a bbox read of the units' boundaries allowed.
- **G12: units holding a gauge, not all of BC; a "none" line in the log.** Folded.
- **A1: Phase 1 would run the whole script.** Folded: a direct read of the bundle against the fit.
- **A2: an RDS md5 moves with R's version.** Folded: the table identified by a canonical text dump's md5.
- **AC1: the grep cannot pass with the archives.** Folded: `planning/archive/` and `planning/backlog.md` excluded.
- **AC2: a glob as citation.** Folded: the exact archive path.
- **AC3: #285 may close first.** Folded: a comment with the PR's link either way.
- **AC4: coverage of #258 and #265.** Confirmed, nothing to change.
- **S1: more than one reviewable PR.** Owner fork: Open decision 3 (recommended two PRs, the first starting now).
- **Checks that held:** the `rule_commit` guard accepts an amendment commit followed by the move; no stage 1–3 cache key holds the script's or the rule's md5; the bundle on `main` is still the pre-blending one, so the wait is real; the gauge's area is the accumulated FWA area and calibration stations carry HYDAT's published location.

## Files the plan names

scripts/runoff_products_compare.R
scripts/runoff_products_rule.R
tests/testthat/test-runoff_products_rule.R
scripts/geoglows_crosswalk.R
data/checks/runoff_products_compare_20260717.txt
data/checks/geoglows_crosswalk_20260717.txt
research/runoff_products.md
research/runoff_prior_art.md
research/README.md
research/pcic_scenarios.md
research/water_balance_method.md
research/discharge_publish.md
inst/vignette-data/monthly_values.rds
scripts/wb_cv_lib.R
scripts/wb_fit_lib.R
scripts/wb_zone_candidates.R
scripts/station_regulation_rule.R
CLAUDE.md
