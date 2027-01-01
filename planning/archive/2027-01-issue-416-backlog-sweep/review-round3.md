## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of the fourteen H3 under "Mechanisms", and "Documentation Staleness"; 24 headings not read.
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's"; "FWA main flow is not edge type 1000 alone"; "A relation between FWA watershed codes is not a place"; "Test HTTP range support by a 206, not by `Accept-Ranges`"; 99 headings not read past their index line.
- code-check-shell.md: "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count"; 80 headings not read past their index line.
- code-check-r.md: none by section, since the diff holds no R; 144 headings not read past their index line.
- index, diff and changed files read from file (the index by its headings; the older sections of planning/backlog.md only where a claim pointed at them)

## Findings

- **[severity: fragile]** planning/backlog.md:2129-2130 (batch 72) and 515 (its Order row): "Two reports become records" is wrong in its count and in its timing. Three tracked reports rest on the two lists, and all three are out of date already at HEAD, before batch 71 or 72 edits anything.
  - The third is `data/checks/temp_holdout_sensitivity.txt`. Its script sources `scripts/temp_trait_candidates_lib.R`, prints that list's md5 as its own code, and stops unless `temp_trait_candidates.txt` names the same one.
  - Already out of date: `ttc_code_of(ttc_code_sums())` at HEAD gives 6e09d2b1, where `temp_trait_candidates.txt` and `temp_holdout_sensitivity.txt` both name 5b2be8a3. Three listed files changed since that report's commit (919c49c4): `R/wet_catalog.R`, `R/wet_db_load.R` and `R/wet_segment_monthly.R`. For the flow reports, four files of `tf_inputs_code` changed since 1c7d4203, and `tf_code_md5()` gives f3ebc46f where `temp_flow_20260717.txt` names 8b3b9eac. `CLAUDE.md` already calls those reports the record of one run.
  - Why it matters: the Order row gives this as the reason the two batches share a move ("one change dates both"), and that reason is void. A builder would also believe that `scripts/temp_holdout_sensitivity.R` and `scripts/temp_trait_candidates.R` still reproduce their reports until this move lands. The first stops now; the second would score again under a new key. The harm is small: nothing that works today stops working, and the instruction that neither report is made again stays right.
  - Fix: say that the reports resting on the two lists, `temp_holdout_sensitivity.txt` among them, are records already, and that this edit changes nothing there. Give the Order row another reason for the pairing. The same cell says "one file and its test", where **Touches** now names six files. Other copies: the body of #417 (the "Why here" line and the bullet), `planning/active/findings.md`:119 and 135, and `planning/active/backlog_edits.py`:38 and 107.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

## The mechanism

A list of affected places was written from the files an issue or a first search named, and its count was then stated as if the population had been searched. Batch 72's exemptions, batch 71's scripts and the finding above share it. The finding adds a second half: the state of those places was assumed from the edit being planned and not read at HEAD. Where the population is a code list, the list and every report that prints its md5 have to be read together.

## Lists checked

Each list was made again from the repository at HEAD.

| Batch | List | Source population | Result |
|---|---|---|---|
| 71 | the default addresses (5) | every tracked file holding the bucket's https address | agrees; the publish libraries' four are named beside them |
| 71 | what holds a publish library to the default | every use of the five constants | agrees: two libraries stop, two tests hold the others |
| 71 | scripts that compare the address with the default (4) | the same search, and every `attr(, "manifest")` | agrees: no fifth; the other readers compare the parts' digest |
| 71 | tests and article checks that compare it | the same search over `tests/` and `vignettes/` | agrees; all seven files are in **Touches** |
| 71 | stored addresses (3 bundles) | every tracked `.rds`, its strings searched | agrees; no other bundle holds one |
| 71 | documents that state it | the same search over `research/`, `man/`, `README.md` and `_pkgdown.yml` | agrees. The segment article also prints the bundle's stored address (line 1043), which still works |
| 71 | the three trees' code lists | `air_code_files`, `trait_code_files`, `sp_code_files` | agrees |
| 71 | trees waiting to be uploaded (none) | each live tree's digest against its tracked report | agrees for all four |
| 71 | scripts that would set a cache header (4) | every `--cache-control` | agrees; parts and the fit's files carry none, manifests and receipts `no-cache` |
| 71 | the discharge build's list (5 files) | `publish_own`, and the test's own trace | agrees; `R/wet_segment_monthly.R` is reached and already in `own_reached` |
| 72 | exemptions the list's test needs (2) | `own_reach()` from the table scripts and from the fit scripts | agrees |
| 72 | scripts that open HYDAT through the file (2 named) | `own_reach()` from each script | one more, `scripts/wb_shape_daily.R`; not a finding, since the same `fit_reached` entry covers it |
| 72 | code lists holding `R/wet_hydat.R` (2) | every code list and every `md5sum()` over `R/` | agrees on the lists. The reports under them: the finding |
| 72 | where the skip class is caught (1) | every use of `wet_hydat_unavailable` | agrees |
| 73 | lists a new rule and test join | `publish_own`, the worker test, the alignment check's `scope` | agrees; only the first applies |
| 74 | what the network's key covers (2 files) | `tkg_network_files` | agrees |
| 74 | what an amendment to the logger rule reaches | every file naming the rule, its script or its report | agrees. The alignment check's script changes too only if the amendment sets a new top-level constant, and then it stops and names it |
| 74, 76 | the worker test | its named list of scripts | agrees: a script with workers has to be added by hand |
| 75 | what reads the article, its bundle and its chain | every use of their names | agrees; the article's lines in `README.md` and `_pkgdown.yml` stay true |
| 76 | documents on the network object | every mention of the object and of #412 | agrees |
| 77 | documents that describe flow off a segment's own line | every mention of `other_line`, 96,431 and side channels | agrees |
| 77 | the gauges named as evidence (3) | the snap comparison's moved gauges | agrees. `research/station_snap.md` already names a gauge on a channel of its own, 08GE001, for the batch's first search |

## Held, so the next round need not repeat them

- At HEAD the code each of these reports names is the code as it stands: `temp_seasonal.txt` and its recovery, `temp_kriging.txt` and its recovery, `temp_baseline.txt`, `temp_baseline_loggers.txt`. So batches 73 and 74 start from scores that are current. The installed cd and gsdd are the logger rule's.
- The four manifests are the same bytes at both addresses.
- Every path the seven sections name exists, or is marked new. All seven sections are in the umbrella bodies.
- The shared files between moves 57 to 60, taken from **Touches**, hold nothing the lanes in `task_plan.md` leave out.
- Private text: searched the added lines for home paths, host names, tunnels and ports, local env files and repository references with a number; none found.
- Not checked: what rests on a past reading outside this repository, and the counts in batches 74, 76 and 77 that rounds 1 and 2 took from the placement files and the database.
