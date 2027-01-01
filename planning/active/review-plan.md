# Plan review of #425: station temperatures, the stream network and the scoring test in one download

Blockers raised: 2
Owner forks: 1

Reviewed 2027-01-01 by a fresh reader against the issue, the code and the stored files. "Checked" says what was run here before folding; the rest was accepted on the reviewer's evidence.

## Findings

1. **Blocker. Three gauges are missing from HYDAT 20260717, not one.** Folded. Checked: 07FA008, 08FB012, 08NHX18; the first two have coordinates in tidyhydat's table. Location falls back to that table, and check 4 holds 08NHX18 to be the only site with none.
2. **Blocker. The leave-out table had no usable rule.** Folded: the 28 scored loggers have rows too, unknown counts as connected in the leak-free holdout, kilometres decide nothing, and `pool` and `holdout` are two columns.
3. Acceptance. The logger water check compared the reader with itself. Folded: the 44 placed sites against the stored inputs that were scored.
4. Acceptance. The observed degree days had no stated source. Folded: from the stored scores, checked from the file.
5. Acceptance. No check covered the flags. Folded as check 9. Checked: 63 days at 29 gauges is in `data/checks/temp_fill_validate.txt`.
6. Acceptance. The manifest, zip and receipt could break the byte-identical claim. Folded: the manifest lists neither the zip nor the receipt.
7. Acceptance. A failed read-back could not be repaired. Folded: read back first, manifest last.
8. Gap. `fill_load()` drops 08NHX18. Folded: the two files are read directly. Checked in its code; the counts in `findings.md` corrected.
9. Gap. Names missing from the list of functions taken. Folded.
10. Gap. How a flag is made was not stated. Folded. Checked: 48 gauges have under 365 days, and the logger rule runs with no screen.
11. Gap. No list of the files a build rests on. Folded: `tds_code_files`.
12. Gap. The README had no source path and did not name the reach files. Folded.
13. Gap. The page's stored results had no place. Folded. Checked: the test holds the folder to a fixed list.
14. Gap. The example model's training set was open. Folded: fixed in the commit that registers it.
15. Gap. Decision 2 said nothing would be public when the code would be. Folded, and the files that wait are named.
16. Gap. Two decisions used words for a builder. Folded.
17. **Owner fork. The terms and authorship of the collection were decided silently.** Written as open decision 3.
18. Ordering. The network page's and roadmap's wording was written after the owner had read the page. Folded: drafted before it is sent.
19. Ordering. A README that never changes could name an address that moves (#417). Folded: it names none.
20. Assumption. Some sites are on lakes. Folded: kept, and the README says so.
21. Assumption. `gsdd` is installed from GitHub. Folded: version and how to install it.

Added here, not by the reviewer: version 1 names HYDAT 20260717 itself, because the shipped release is being moved on another branch.

No second review: an owner fork was raised, so the plan goes to the owner.

## Files the plan names

```
R/wet_catalog.R
R/wet_temp_daily.R
R/wet_logger_daily.R
R/wet_temp_fill.R
R/wet_temp_gsdd.R
R/wet_station_snap.R
R/wet_segment_traits.R
R/wet_air_daily.R
scripts/temp_fill_validate.R
scripts/temp_baseline_lib.R
scripts/temp_baseline_traits.R
scripts/temp_baseline_loggers_lib.R
scripts/temp_kriging_network_lib.R
scripts/segment_traits_lib.R
scripts/discharge_publish_own.R
scripts/vignette_map_lib.R
data-raw/vignette_bib.R
inst/extdata/temp_loggers
data/checks/temp_baseline_frame.txt
data/checks/temp_baseline.txt
data/checks/temp_baseline_loggers.txt
data/checks/temp_fill_validate.txt
tests/testthat/test-publish_own.R
tests/testthat/test-vignette_data.R
vignettes/articles/segment-temperature.Rmd
research/temperature_network_model.md
research/README.md
CLAUDE.md
NEWS.md
DESCRIPTION
_pkgdown.yml
```
