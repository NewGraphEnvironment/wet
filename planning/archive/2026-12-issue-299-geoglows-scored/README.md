# GEOGLOWS v2 scored at the calibration gauges (#299)

The question was how far GEOGLOWS v2's flow, a global product that by its documentation assimilates no observed flow, sits from observed flow at `wet`'s calibration gauges, beside the held-out balance, routed PCIC, TerraClimate and the 1961–1990 isolines, under a rule and an amendment registered before any of its discharge was read (#244). With it went the report's move to the blended fit (#297), terra's per-polygon cost stated as measured (#258) and a re-read of the prior art against its sources (#265).

## Outcome

GEOGLOWS runs a median 20 % below observed at the 217 gauges matched to one of its reaches. The rule reads "not material" province-wide, because two medians 17 points apart are under its 20; it is "theirs" in six zones, high on the Fraser Plateau and low in five southern and coastal ones. What is known now is in `research/runoff_products.md` and `research/runoff_prior_art.md`.

## Measurement

- GEOGLOWS −20.2 % median at 217 gauges (middle half −40.5 to +3.4; 32 % within ±20 %), the balance −3.6 % and 53 % at the same gauges. By quarters of observed runoff: +36.5 % in the driest (20 to 347 mm), −49.4 % in the wettest (1,287 mm and more).
- The yearly store against the daily store, 1981–2010: 0.0012 % at most at five reaches.
- The report on the blended fit against the one before: 260 gauges' balance errors moved; every TerraClimate and isoline value, and sections 6 and 7, are identical. TerraClimate is "theirs" in 13 zones, where it was 14.
- terra's exact extract on a projected CRS costs 57 to 91 ms per polygon beyond its work per cell; a `"local"` label removes it, 3 times faster at 10 m cells and about 180 times at 1 to 4 km. The earlier wording, one factor for every cell size, was replaced.

## What went wrong on the way

- GDAL's `gdalmdimtranslate` exits 0 on a chunk it cannot decompress and writes 9.97e36 in its place. The decoder stops on any output but the progress bar, tested on a corrupted chunk.
- The plan's proof that the GDAL build reads zstd used the daily store's `time`, which is lz4. It was proved on a synthetic store with the discharge array's own compressor before any discharge was fetched.
- "High in the dry interior, low in the wet mountains" was stated, given an exception in review, and found to need another. It was cut to what the report shows, the quarters by observed runoff.

## Evidence

- `data/checks/runoff_products_compare_20260717.txt`, `data/checks/geoglows_crosswalk_20260717.txt`.
- `data/logs/299/` (the runs), `data/logs/267/geoglows_fetch*` (every object fetched). Three runs, each on a fresh fetch: the first two byte-identical, the third moving the code-commit line alone.
- `findings.md`: the terra table and script, the prior art claim by claim, the claims in the changed documents by evidence, and the walk of the repeated facts.
- `review-plan.md`, `review-round*.md`, `review-verdict.md`.

## Left open

- Which drainage map is right where TDX-Hydro's areas differ from the Freshwater Atlas's by region.
- #355: the coverage report still says nothing scores GEOGLOWS.
- #245: the BC Water Tool's modelled estimates, when released.

## Owed

After the merge:

- [ ] #285: a comment with this PR's link (the issue is closed; nothing to tick).
- [ ] The worktree's copied `data/wb` goes with the worktree; the runs' `raw/geoglows_run/` directories are kept, their size reported, their removal the owner's.
- [ ] The upstream draft on terra's per-polygon cost that #258's body names: a comment with the re-measured numbers from this move's archived `findings.md`.

The two scoring runs' and the rebuild's fetched directories are about 128 MB each. This worktree's own `data/logs/` was empty when the plan was archived.

Code commits: 1b5b9554, e494d550, 0e9bb02a; reports: 717bf352, e5759990.

Closed by: the pull request for branch 299-backlog-move-40-geoglows-scored-at-the-g
