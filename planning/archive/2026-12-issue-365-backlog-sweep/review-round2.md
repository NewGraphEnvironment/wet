# Code check, round 2: branch 365-backlog-sweep-2026-12-21 against origin/main (a121b47c)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, and "Documentation Staleness"; the other headings not read (24).
- code-check-spatial.md: "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; 98 not read.
- code-check-r.md and code-check-shell.md: no heading matches the diff, which holds no R or shell code; 136 and 77 not read beyond the index.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:1413-1414 (repeated in the body of #366, batch 59, and in the body of #363, where it comes from): "the catchment tree is the one manifest a caller cannot name without an internal" is false. The air temperature tree is in the same position: `wet_air_catalog_url` (`R/wet_air_daily.R`:146) is internal too, and `wet_air_daily()` reads it exactly as `wet_segment_traits()` reads `wet_traits_catalog_url` (`R/wet_air_daily.R`:63, `R/wet_segment_traits.R`:58). wet publishes three trees, and `wet_catalog()`'s default covers one. The catchment URL is also written out in the help already, in `?wet_db_load`'s example (`R/wet_db_load.R`:73), so a caller can pass it as a string without an internal; what is missing is an exported name for it.
  - Why it matters: this sentence is the premise of an owner's gate on a lasting public interface. A session that trusts it puts "export the catchment URL" or "a way for `wet_catalog()` to name the tree" to the owner without the air tree, and the air tree is left as the odd one out behind an interface only a deprecation undoes. Batch 59's Touches does not list `R/wet_air_daily.R` either.
  - Fix: say the catchment and air trees' URLs are both internal, and put to the gate whether the air tree's is named the same way (`R/wet_air_daily.R` in Touches only where the gate reaches it; it is in the air tree's code list).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:1454 and batch 60's gate (repeated in the body of #366, batch 60): the gate offers a rebuild of the catchment tree "in this move" and Touches names `data/checks/segment_traits_768876badf.txt` as the report it writes, but `768876badf` is no longer the shipped province run. The shipped fit is on `042b51cc4a` (`data/checks/segment_output_20260717.txt`, line 3). `scripts/segment_traits.R` names its report by the run it finds (lines 65-67), so a rebuild on the shipped run writes another file. It also prints FAIL when that run is not the baseline frame's (line 375), the frame's is still `768876badf` (`data/checks/temp_baseline_frame.txt`, line 3), and the upload refuses a report holding a FAIL (line 94). `scripts/segment_point_trees.R`:26-29 then stops on finding two `segment_traits_*.txt`.
  - Why it matters: a rebuild on the shipped run cannot be uploaded until the frame is rebuilt on that run, which reruns the baseline's recovery and scores. The batch says the frame changes only if the rule moves a frame gauge's segment, so the owner would choose "in this move" without seeing that cost. It does not arise if the rebuild runs where `768876badf` is still the one complete run; whether any machine is in that state was not checked.
  - Fix: one sentence in batch 60 and its gate saying which province run a rebuild uses, and that on the shipped run the frame is rebuilt first and the report takes the new run's name.
  - **Rule:** none

## Checked and found right

- Round 1's four fixes hold in the file. Batch 56's caller list matches a search for `wet_station_snap(` over `scripts/`, `data-raw/` and `R/`; `scripts/temp_loggers.R` does use the regulation rule's copy of the picker; batch 59 and #366 say the donor cache is built once; #342's Order line names move 47 and why.
- #364's measurement, rerun read-only on the local fwapg: the five segments read 1,103.4 km² through polygon 7653647 (local code 400.431358.758376) and pass the own-line test; the neighbours below read 1,050.5 to 1,056.4 and those above 886.0. The main-flow tree gives the first 1,056.0 and the other four 881.7, so "the outliers read high" holds.
- #361's distances and flows match `data/checks/temp_baseline_own_line.txt`; the 5 of 336 and 3 of 117 match the issue.
- Code lists: `R/wet_catalog.R` and `R/wet_segment_traits.R` sit where batch 59 says; `R/wet_station_snap.R` is in none of the baseline's, the logger pool's or the fit's scoring lists, so batch 56 stales none of them by editing it. The donor cache is keyed on every file under `R/`.
- Every backticked path in batches 56, 59 and 60 exists, except the two introduced as new.
- `list`, `lanes`, `free` and `prwaits` parse; 366, 341 and 342 tick cleanly on a copy; move 44's 8 issues and the other counts match the Order rows. PR #337 is open and the fwapg fork's issue 19 is closed.
- The bodies of #341, #342, #364 and #366 agree with the file apart from the two findings above.
- No private host, credential or client detail in the diff; the other repositories the batches name are public.
