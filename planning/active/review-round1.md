## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under "Mechanisms" (table rows and evidence blocks skipped, very long lines cut at 900 characters), and "Documentation Staleness"; the other 24 headings not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "git pathspec excludes: use the long form", "`grep -c` prints the count AND exits 1 when it is zero"; 74 headings not read.
- `code-check-r.md`: "`identical()` on two reader results tests the reader, not the file"; 135 not read.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's"; 100 not read.
- index, diff and changed files read from file. Of the changed files, `planning/backlog.md` was read at its changed sections, its table headers and open rows, batch 60 and every open batch's Touches line, not end to end.

## Findings

- **[severity: fragile]** planning/backlog.md:1515 — the scoring chain's cost is not the one its record gives. The text says "two passes, about 11 min, and the daily shape, 1 min" (12 in all), and #371's body says "about 12 min with the daily shape". The refit's record gives pass A 00:01 to 00:08 and pass B 00:08 to 00:11, so 7 and 3 min, 10 for the two, and the daily shape 1 min more, 11 in all. `planning/active/findings.md:70` has the 7 and the 3. It costs a builder nothing but a minute, but three copies of one fact disagree. Say "about 10 min, and the daily shape, 1 min" here and "about 11 min with the daily shape" in #371 and in its draft in `findings.md`.
  - Shown by: `grep -n 'Pass A\|Pass B\|wb_shape_daily.R cfu' planning/archive/2026-12-issue-266-zone-line-blending/progress.md`
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md, batch 61, "After the move the logger scoring, the off-line gauge check and the catchment build stop or fail" (and `planning/active/findings.md`, "Who needs `768876badf`") — the list of scripts that need the older run leaves one out. `scripts/wb_zone_candidates.R:74` stops unless the run it finds is `768876badf` (`zc_run_key`, `scripts/wb_zone_candidates_rule.R:105`). The batch writes in `CLAUDE.md` how such scripts are pointed at the set-aside run, so a builder working from this list documents three stops and one silent wrong build and misses the fourth stop, whose tracked report is reproduced only on that run. Add it to the sentence, or say the list is taken from a search for the key and for `basename(key_dir)`.
  - Shown by: `grep -n 'zc_run_key' scripts/wb_zone_candidates*.R`
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and true

- #368: 37 files outside `publish_own`, the same 37 since 87aa0663 and since fd6df743 (each guard's own exclusions, at 01ae2839). A separate parse-tree trace from the three table scripts and what they source reaches functions in 21 files under `R/`, none of the 37; `R/wet_station_daily.R` and `R/wet_station_list.R` are not reached. The list was last extended for the zone adjustment candidates (c494f436).
- #370: none of the 16 key files changed between 87aa0663 and 01ae2839, and no tracked scoring file since the fit. #334's edits are in two key files and one scoring file. Both run finders stop on two complete runs and look one level deep.
- `scripts/wb_refit_accept.R --run` checks what batch 61 says; the 1e-9 relative bar is `scripts/segment_group.R`'s; the five named chain reports hold no commit; the two segment reports do. The refit's archive does record the R, terra, GDAL and sf versions (`progress.md:22`). Province run 14.6 min, balance output 4 min, daily table 142 min and 39 GB.
- The baseline's logger and off-line scripts stop on another run, the catchment build reports FAIL, and `scripts/temp_baseline_traits.R` does not check.
- Moves 23, 44, 45 and 47 each list a new script and none lists the exclusion list; PR #337 adds six scripts and conflicts with main. `CLAUDE.md` is in the Touches of moves 25, 44, 45 and 47.
- 45 issues open besides #371. Batches 61 and 62 agree with #371, #368 and #370 but for the minutes above. Both tables keep their column counts, and the batch numbers, umbrella and carry lines agree.
- Private text: searched the added lines for home paths, host names, addresses and private repository names. One private repository name, in `planning/active/progress.md:33`, inside the resume block; the same block is in earlier archives. Nothing in `planning/backlog.md`.

## Not checked

- The run key itself, worked out from the cached inputs' names: those inputs are not on the machine this review ran on.
- What is held where the full runs are kept: the older run whole, its `pooled_variant.txt`, move 16's caches, and the held copies of the fit's files.
- That no issue elsewhere in the organisation bears on #368 or #370.
