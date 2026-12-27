# Review round 6: the merge of origin/main (77616221) into the branch, resolved at 2ec049d1

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness". 24 other headings not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and "Git plumbing calls whose default answers a different question". 76 not read.
- `code-check-r.md`: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight" and "Numeric routines that err at their edge, and `round()`". 137 not read.
- `code-check-spatial.md`: no heading read (103 not read): the resolution holds prose only, and no spatial call.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** CLAUDE.md:72 (beside the block at 81-85) — main's sentence "The October caches without a date are read by nothing since #276" is false in the merged tree. The branch's scripts read all three of them: `scripts/temp_flow_inputs.R:41-42` reads `water_2002_2025.rds` and `air_2002_2025.rds`, and `scripts/temp_flow.R:199` reads `validate_scores.rds`. At the branch's base the sentence said #213's scripts still read them, so each side was right alone and the merge made it wrong. It matters because someone who trusts it can delete those files, and then the rebuild the new research bullet asks for ("until their inputs are built again") cannot run. Fix: say in the branch's own block that `temp_flow_inputs.R` and `temp_flow.R` read the undated October caches, and qualify the sentence at line 72 ("by nothing but #325's scripts").
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** research/station_temperature_fill.md:3, :209 and :210 — the merged file no longer says which archive read the discharge forms ran on, and one re-landed sentence is false when read against the read it does name. The branch's header carried "water ... as read 2026-10-07, air from cd 0.6.1's daily cube"; the resolution took main's header, which names only the 2026-12-03 read and cd 0.6.13, and the new frame bullet names the earlier frame but not the earlier read. Line 210 then compares the runs with "the fill's hidden-season open loop" and says single years differ by up to 1.5 °C-days. That holds against the October scores the script read (largest difference 1.50, means 131.6 and 131.6). Against the 2026-12-03 scores, the only ones the merged header names, the means still agree (131.6 and 131.6) but the largest single-year difference over the same 780 station-years is 4.5. Fix: add to the frame bullet that the runs read the October caches (archive read 2026-10-07, cd 0.6.1) and that line 210's comparison is with that read's scores. No table value is in doubt: over the frame's stations the two reads hold the same days, water equal to 1e-14 °C and air identical.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and holding

- CLAUDE.md: against `origin/main` the merge adds 6 lines and removes none; the block is byte-identical to the branch's copy at 18474e5d. Everything from the synced conventions down is main's.
- Research file, main's side: against `origin/main` only the header line and the seasonal-hysteresis bullet change; the rest is added lines.
- Research file, the branch's section: against 18474e5d the only differences are the two new bullets. Every number, the table included, is unchanged.
- "Not done": main's three revised bullets stand, and the branch's hysteresis clause and "No discharge in the model" bullet are both there. The branch's older wording of the validation and no-record bullets is superseded by main's.
- No conflict marker is left in either file.
- Frame bullet, "earlier frame `edfbc29809`": the three `data/checks/temp_flow*.txt` reports and the inputs cache (the recovery through its inputs id).
- Frame bullet, "same stations, truth years and own `a1`-`a3`": the #294 archive README, and both frame files compared directly: stations, truth and the three parameters are `identical()`.
- Frame bullet, "stand beside its benchmark": 97.5 on 889 truth years in `data/checks/temp_flow_20260717.txt` and in `data/checks/temp_baseline_own_line.txt`, which is on the new frame.
- Frame bullet, "refuse to run on it": both scripts call `tb_frame_read()`, which now returns `df0de9be8a`, then `tf_inputs_read()`, which stops because the inputs were built on `edfbc29809`. Rebuilding the inputs is necessary but not the whole of it: main also changed `scripts/temp_baseline_lib.R` and `scripts/temp_fill_validate.R`, both in `tf_code_files`, so `temp_flow.R` needs the recovery rerun and committed too, as CLAUDE.md's run order says.
- Three-gauges bullet: in the inputs cache all three (08KH006, 08MH141, 08NM050) have the pick `pcic_routed`, the pick series equal to routed PCIC and none rebuilt. The mean pick is 0.29, 0.99 and 0.007 m3/s against 250, 6.6 and 18.4 measured. Their measured flow is their own HYDAT record, with provisional days at 08KH006. All three are scored (12, 1 and 7 held-out years). #361 is open and is about this.
- Cross-references: "above, #351" and "#276's frame above" both resolve to "A station with no record", which precedes the section.
- Main's text against the section's findings: nothing else in the research file, or in `research/temperature_network_model.md`, contradicts them.
- Header: the dates, issues and three discharge scripts are right, `data/checks/temp_flow_*.txt` matches the three reports, and b71536b0 is the registration the scripts name. The gap is the archive read, above.
- Private text in the two newly written bullets and the header: none found of host names, local paths, credentials or client names.
