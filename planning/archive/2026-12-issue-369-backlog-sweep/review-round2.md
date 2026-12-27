## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under "Mechanisms" (table rows skipped), and "Do not edit files a long test run is reading", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it" and "A link to a repo-hosted artifact must be *tracked*, not merely present"; the other 21 headings not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "git pathspec excludes: use the long form", "`grep -c` prints the count AND exits 1 when it is zero"; 74 not read.
- `code-check-r.md`: "Regenerated binaries churn git even when nothing changed" (in part: its evidence block was cut); 135 not read.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; 99 not read.
- Index, diff and changed files read from file: the index as headings and first sentences; of the changed files, `planning/backlog.md` at its changed sections, its table headers, its open rows and every open batch's Touches line, not end to end.

## Findings

- **[severity: fragile]** planning/backlog.md:1530 (batch 61, "After the move five scripts stop or fail where they find the shipped run in its place"), and its measurement line, planning/active/findings.md:69 ("from a read of every script that finds the run") — this hits earlier change (2). The five named are right, but a sixth belongs: `scripts/wb_upstream_identity.R`, which finds the run by `wb_key_dir()` (line 33). It compares every upstream column but the two snow ones with the run set aside before the snow layers, to 1e-10 relative, and stops on the first that differs. That includes `z<k>` and `zp<k>`, which are zone indicators in the set-aside run and blended shares in the shipped one, so it passes on `768876badf` and stops on `042b51cc4a`. It is a third record of the fit before blending, beside the two named. The batch writes in `CLAUDE.md` how "such a script" is pointed at the set-aside run, so a builder working from the count of five leaves this one out. It stops before writing, so its tracked report is not at risk. Say six scripts and three records, and add it to the line in `findings.md`.
  - Shown by: `grep -n 'wb_key_dir\|snow_cols\|rel_tol\|differs from the set-aside' scripts/wb_upstream_identity.R`. The same comparison, rewritten read-only over the reduced bundles on this machine (335 watersheds in 24 basins), gives a worst relative difference of 2.3e-15 between the pre-snow run and `768876badf`, with only the two snow columns added. The shipped run is not here, so its stop is read from the code and from the blend moving the shares by design, not run.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, no other finding

- The rest of the population of (2): every script under `scripts/` and `data-raw/` that calls `wb_key_dir()` or `trait_run_dir()`, or sources `scripts/wb_cv_lib.R`, was listed by search. The run checks and stop conditions were read, not each script end to end. `scripts/wb_gate_score.R` stops on both runs, because both fits record `gate_arm`, so the move changes nothing for it. `scripts/wb_small_basin.R` and `scripts/wb_gauge_diversion.R` hold values for both runs. No other pins a run, and the tests read none.
- Change (1): the refit's record gives 7 and 3 min for the two passes and 1 min for the daily shape.
- #368: 37 files, the same from both reports' commits. A second trace from the three table scripts and what they source reaches none of the 37. The list was last extended for the zone adjustment candidates.
- #370: no key file and no tracked scoring file changed between the run's commit (2830e93a) and 01ae2839, nor `scripts/wb_shape_daily.R` or the shape files checked. The five named chain reports carry no commit.
- `scripts/wb_refit_accept.R --run` does what batch 61 says, and 1e-9 relative is `scripts/segment_group.R`'s bar. A `data/wb` holding a link to one run is found by the call the finders use.
- Moves 23, 44, 45 and 47 each name a new script and none names the exclusion list; move 25 names no new script. PR #337's branch adds no script that finds the province run.
- Private text: searched the added lines for home paths, addresses, host labels and credentials; none found.

## Not checked

- The run key worked out from the cached inputs' names (all but one of the inputs are not on this machine), and what is held where the full runs are kept.
- Anything on GitHub: no API call was made, so the state of #371, PR #337 and move 25 is not checked here.
