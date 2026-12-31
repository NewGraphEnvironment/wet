## Checklist read

Diff read from git (`--first-parent --remerge-diff 355670a7..HEAD`: merge fd9d0bbc and commit eab5c22a). Checklists: the index of rules in the repo's CLAUDE.md (code-check.md, code-check-shell.md, code-check-r.md, feature-workflow.md); the full checklist files were not opened.

## Checked

- NEWS.md: against main it only adds the development heading and the #223 bullet; against the branch it only adds the 0.18.0 section. The bullet is above `# wet 0.18.0`, not under a release. Nothing lost or doubled. OK
- tests/testthat/test-worker_exports.R: main's `scenario_publish.R = 4L` and the branch's `temp_kriging_recover.R = 4L`, `temp_kriging.R = 3L` are each there once; the named scripts exist; the file run alone gives 28 expectations, 0 failed, 0 skipped, no error. OK
- CLAUDE.md, DESCRIPTION, research/README.md: the changed lines from each parent reach HEAD exactly (set of +/- lines identical both ways), no repeated long line, no contradiction found between the two sides' edits. OK
- DESCRIPTION is at 0.18.0, 2026-12-31, crate >= 0.29.0 (main's), with SSN2 in Suggests (the branch's); CITATION.cff agrees. OK
- No conflict marker in any tracked file at HEAD. OK
- No file main changed is in `tkg_code_files`, so the merge does not stale the kriging recovery report. OK
- "checked on every watershed group": fwapg#19 is closed (2026-12-21), all 246 groups and seven basins run on SSNbler 1c49549; the published sweep table has 253 rows. 250 of 253 had no node error, the other three are explained. The phrase says checked, not clean, so it is true. No other current text in research/ says the check is open; planning/backlog.md:47 does, in a dated sweep note that its lines 244 and 844 supersede (not in this diff). OK
- Private text: no home path, host name or private repository name in the lines added to the resolved files, CLAUDE.md, DESCRIPTION or research/. OK

## Clean

No issues found.
