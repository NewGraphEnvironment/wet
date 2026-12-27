# Review round 8: the merge of origin/main (v0.13.0) at 53f15604

## Checklist read

- code-check-python.md: in full (nothing in this diff is Python).
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped. Weighed most: "A guard that fails toward pass", "A guard's scope, escape hatches, and remedies" and "A fix lands in one of two callers that share a harness", which covers grepping main's added lines after a merge. Rules that stand alone: none read, because none names a tool or shape this merge uses.
- code-check-r.md: read by heading. Read "`identical()` on two reader results tests the reader, not the file", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" and "A `data-raw/` script must load the source tree, not the installed package". The rest were not read, since none names a shape in this diff.
- code-check-shell.md: read by heading. Read "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", which the method below uses. The rest were not read.
- code-check-spatial.md: no heading read, because the merge touches no spatial code.

## Clean

No issues found. What was checked:

- **NEWS.md.** The branch's bullet sits under a fresh `# wet (development version)` heading above `# wet 0.13.0`, and main's 0.13.0 section is verbatim. This matches how every earlier release on this repo left the heading for the next branch (37917895, 9aa3fb07, ccbe6c20 and 79d55cd5 each promote `# wet (development version)`). The version is not bumped, as the conventions require.
- **Main's R changes and the segment-table guards.** Main changed `R/wet_db_load.R` and `R/wet_segment_monthly.R`. Both are in `publish_own` (`scripts/discharge_publish_own.R`), which the BUILD's and `segment_daily_output.R`'s "code changed since the table's commit" checks exclude. So neither guard now reads the segment tables as stale.
- **The scoring md5.** `scripts/wb_score_md5.R`'s `score_files_for()` hashes neither changed file. The segment bundle's new check `identical(cv_fit$code_md5, score_code_md5)` therefore stays true, as does every "fit made under other scoring code" refusal.
- **The vignette data guards.** `vd_commit()` (`scripts/vignette_data_lib.R`) only refuses uncommitted `R/`, `scripts/`, `data-raw/` and `data/checks/`. No bundle records `packageVersion("wet")`, and no test holds a bundle's `wet_commit` to the files changed since it. The only version-stamped bundle is `temperature_vignette_data.R`, which records cd and gsdd, not wet. So the DESCRIPTION bump to 0.13.0 stales no bundle.
- **The temperature baseline's code md5.** `tb_code_files` holds neither changed file.
- **Hashed code lists that hold main's or the branch's changed files.** `air_code_files` holds `R/wet_db_load.R`. `trait_code_files` holds `R/wet_db_load.R` and `R/wet_segment_monthly.R`, both changed on main since the traits build at 930a3e36, and `scripts/wb_small_basin.R`, changed on this branch. The two PUBLISH guards would refuse a re-upload from this tree. Both trees are already live, though: `data/checks/air_publish_2025.txt` records "The live build", and `research/catchment_traits_segments.md` says "published on 2026-12-15". A refused PUBLISH only forces a rebuild, which is what those lists are meant to do. So this is not a failure this merge introduces.
- **Main's added lines (outside `planning/`).** Searched for old build ids and the "not yet live" wording. The only hits name the traits tree's own build on run 768876badf, which is a correct fact about that tree.
- **Tests that hash files.** `test-air_publish_lib.R`, `test-segment_traits_lib.R`, `test-publish_report_live.R` and `test-wet_db_load.R` hash only temporary or fixture files, never a tracked report against current code.

index, diff and changed files read from file
