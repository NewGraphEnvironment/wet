## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of the fourteen H3 under "Mechanisms", "Documentation Staleness", and ""Public bucket" ≠ listable: GetObject vs ListBucket"; 23 headings not read.
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's"; "FWA main flow is not edge type 1000 alone"; "A relation between FWA watershed codes is not a place"; "Test HTTP range support by a 206, not by `Accept-Ranges`"; 99 headings not read past their index line.
- code-check-shell.md: "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count"; 80 headings not read past their index line.
- code-check-r.md: "A library call that dispatches on a global option is not a pure function", in part; 143 headings not read past their index line.
- index, diff and changed files read from file (the index by its headings; the older sections of planning/backlog.md only where a claim pointed at them)

## Findings

- **[severity: fragile]** planning/backlog.md:2086-2092 and 2104 (batch 71), and 342-343 (the **Verified:** block): four scripts ask whether the live build is being read by comparing with wet's default, not three. `scripts/vignette_data_lib.R`:69, in `vd_published()`, holds `attr(cat_pub, "manifest")` to `wet:::wet_catalog_url`, and it is missing from the prose and from **Touches**. A builder who follows the batch gives the new comparison to the other three and leaves this one. After the default moves, anyone who sets the option to the bucket, which the batch says keeps working, is then refused by `scripts/pcic_coverage.R`, `data-raw/segment_vignette_data.R`, `data-raw/segment_vignette_map.R` and `data-raw/monthly_vignette_data.R`. So "One internal comparison ... serves all of them" is not true of the work as listed.
  - Shown by running `vd_published("20260717")` at HEAD with the option naming the other of the two addresses, both serving the same live build: it stops with `identical(attr(cat_pub, "manifest"), wet:::wet_catalog_url) is not TRUE`. With the option unset it passes. After the move the same happens with the two addresses exchanged.
  - The plan review raised this file and it was declined (`planning/active/review-plan.md`, item 6), because it refuses on purpose when an option is set. That is equally true of the three scripts the batch does change, and the batch's reason for changing them, a reader who sets the option to the bucket, applies here unchanged. The decline is not in the batch's text, so a builder cannot see it.
  - Fix: add the file to the sentence and to **Touches**, and make the count four; or say in the batch that this one is left refusing, and why. The other copies: the bodies of #417 (batch 71) and #409 (its fifth item names the three), `planning/active/findings.md`:32, its copy of the batch and its #409 edit, and `planning/active/backlog_edits.py`. Run the lanes again if **Touches** changes.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Held, so the next round need not repeat them

- Batch 72's reworded bullet, run in a scratch copy of HEAD with `tests/testthat/test-publish_own.R`: with `R/wet_hydat.R` listed alone, two of its tests fail; with `own_reached` also extended, one still fails; with `own_reached` and `fit_reached` both extended, none does. The two reasons the bullet asks for are the ones the test's comments ask of each list.
- The same bullet is in `planning/backlog.md`, #417's body, `findings.md` and `backlog_edits.py`. All seven batch sections are in the umbrella bodies, `findings.md` and `backlog_edits.py` word for word. The script over origin/main's file, with the four stand-in numbers replaced, is the committed file byte for byte. The #401 edit's label now says batch 73.
- Batch 71, apart from the finding: the code-list claim (`R/wet_catalog.R` in all three trees' lists, each of the other four files in at least one), the five files on the discharge build's list, and the guard that takes any address in the report's line.
- Batch 72: both temperature reports' lists hold `R/wet_hydat.R` and files of batch 71.
- Batches 73 and 74: the swings and gains, 17 of 28, the alignment check's scope, the two files the network's key covers, one station a segment, and the stop on another province run.
- Batch 75: the chain's states, the script's refusals, the release check in the map's script, and the three places the article still shows kriging as a test to come. Its chunk and the tests read nothing that a new element beside `baseline` breaks.
- Batch 76: 52,293 segments, 11 stations, 49,076 lines, 44 outlets, `other_line`, and the SSNbler build. Batch 77: the three gauges' moves, 72,242 segments with both sources, and what the historical rows read.
- Each new Order row's gate says what its section's gate asks. The Singles edits are true. The **Verified:** block's other sentences that the repository can show hold: only `CLAUDE.md` changed between 34949689 and origin/main, and both pull requests are merged there.
- The bodies of #401, #405 and #409 to #413 agree with the batches, apart from the finding. `task_plan.md` and `progress.md` agree with git: the base, the commits, the frozen set of 34 and its split of 12, 18, 3 and 1.
- Private text: searched the added lines for home paths, host names, local ports, local env files and repository references with a number; none found.
- Not checked: what rests on a past reading outside this repository (the three requests for one part, the province archive's header date, the state of other repositories' issues), and the counts by kind in batch 77, which round 1 took from the database.
