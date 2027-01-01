## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of the fourteen H3 under "Mechanisms", and "Documentation Staleness"; 24 headings not read.
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's"; "FWA main flow is not edge type 1000 alone"; "A relation between FWA watershed codes is not a place"; "Test HTTP range support by a 206, not by `Accept-Ranges`"; 99 headings not read past their index line.
- code-check-shell.md: "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count"; 80 headings not read past their index line.
- code-check-r.md: none by section, since the diff holds no R; 144 headings not read past their index line.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:2127 — batch 72 tells its builder that listing `R/wet_hydat.R` in `scripts/discharge_publish_own.R` needs one exemption in `tests/testthat/test-publish_own.R`, `own_reached`. It needs two. The same test block holds the list against a second trace, from the scripts that make the run and the fit, and requires the listed files found there to equal `fit_reached` (line 73, checked at line 92). `scripts/wb_stations.R`, one of `fit_scripts`, opens HYDAT through `wb_hydat()`, so that trace reaches `R/wet_hydat.R` too. Followed as written, the test still fails, and the reason given for the entry ("an edit moves no table") leaves out the claim the second list makes, that an edit changes neither the run nor the fit.
  - Shown by running the test's own `own_reach()` at HEAD with the file added to the list: reached from `table_scripts` TRUE, from `fit_scripts` TRUE; with `own_reached` extended the first set matches, the second does not until `fit_reached` gains the file as well.
  - Fix: name both `own_reached` and `fit_reached`, with a reason for each. The same sentence is in the body of #417 (batch 72), which a builder reads first. `planning/active/findings.md`:133 and `planning/active/backlog_edits.py`:105 hold it as the draft's record.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Held, so the next round need not repeat them

- `backlog_edits.py` over origin/main's file, with the four stand-in numbers replaced, is the committed `planning/backlog.md` byte for byte. Every table row has its header's column count (60 moves, 77 batches), and the sections run 1 to 77.
- The text of batches 71 to 77 is in the bodies of #417 to #420 word for word. The open issues are the 34 of the frozen set and the four umbrellas.
- Batch 71: the five defaults, what compares with them, the code lists and the discharge list are as stated. The address also serves the one `fwapg/extras` year file tried (1951), with the bucket's size and ETag.
- Batch 74: 44 placed sites, 28 scored, no two on one segment; two others sit on a gauge's segment and one on a scored site's, counted from the placement files and the frame.
- Batch 77: 65,634 on the tree, by kind 41,774, 13,514, 7,245 and 3,101, counted again in the database; 72,242 with both sources; the three gauges were on edge type 1100 and now sit on the river.
- Every path the new sections name exists, or is marked new. The lanes in `task_plan.md` agree with the Touches lines.
- Private text: searched for home paths, host names, tunnels and ports, local env files and repository references with a number in the added lines and the planning files; none found.
- Not a finding: `backlog_edits.py`:291 labels its #401 edit "now batch 74", where the batch is 73. The label is printed only when that anchor fails to match.
- Not checked: what rests on a past reading (the three requests for one part, the province archive's header date, the state of issues outside this repository).
