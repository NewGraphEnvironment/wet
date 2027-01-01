## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of the fourteen H3 under "Mechanisms" (tables and evidence blocks skipped), and "Documentation Staleness"; 24 headings not read.
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's"; "FWA main flow is not edge type 1000 alone"; "A relation between FWA watershed codes is not a place"; "Test HTTP range support by a 206, not by `Accept-Ranges`"; 99 headings not read past their index line.
- code-check-shell.md: "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count"; 80 headings not read past their index line.
- code-check-r.md: none by section, since the diff holds no R; 144 headings not read past their index line.
- index, diff and changed files read from file (the index by its headings; the older sections of planning/backlog.md only where a claim pointed at them)

## Clean

No issues found.

## A. Round 3's fix, sentence by sentence

Every code list and every key over `R/` that holds `R/wet_hydat.R`, from a search of `scripts/`, `data-raw/`, `tests/` and `R/`:

| List | Report that rests on it | State at HEAD |
|---|---|---|
| `tf_inputs_code` (`scripts/temp_flow_lib.R`) | `temp_flow_inputs_20260717.txt`, which prints a key made from the list, not an md5 of it | earlier code: four of the ten files differ from 1c7d4203 |
| the same, through the inputs | `temp_flow_20260717.txt`, `temp_flow_recover.txt`; their own list, `tf_code_files`, does not hold the file | earlier code: both name 8b3b9eac, HEAD gives f3ebc46f |
| `ttc_code_files` (`scripts/temp_trait_candidates_lib.R`) | `temp_trait_candidates.txt` | earlier code: names 5b2be8a3, HEAD gives 6e09d2b1 |
| the same | `temp_holdout_sensitivity.txt` | earlier code: names 5b2be8a3 for the traits. Its other code, the seasonal one (7bfa8fd2), is current and does not hold the file |
| every file in `R/` (`scripts/departure_donors.R`, its cache key) | `departure_donors_20260717_20261028.txt` prints neither the key nor an md5 of it | no claim goes out of date |
| every file in `R/` (`scripts/station_hydat_join.R`) | asks only that they are committed; no md5 is kept | no claim goes out of date |

- "The file is in the code lists of ...": holds, both lists. "As files of batch 71 are": holds; the first has two of them, the second four.
- "already name earlier code than main's": holds for all five reports. "None is made again for this": an instruction, and right.
- The Order row's new reason holds: both batches change where wet fetches from. The old reason is gone from the file, from #417's body, from `findings.md` and from `backlog_edits.py`.
- Batch 71, four scripts: each of the four compares with the default at HEAD. Three stop or file the report as a local tree's as the sentence says, and `vd_published()` stops. All four are in **Touches** and on the discharge build's list.
- Batch 72, two exemptions: `own_reached` and `fit_reached` are the two sets the test compares, and each comment asks the reason the bullet gives.
- `backlog_edits.py` over origin/main's file, with the four stand-in numbers replaced, is the committed file byte for byte. Every paragraph of the seven sections is in its umbrella's body and in `findings.md`. The #401 edit's label says batch 73.

## B. Current states, consequences and counts

| Batch | Sentence | Source | Verdict |
|---|---|---|---|
| 71 | keys, sizes and ETags are the bucket's | the four manifests read at both addresses give one parts digest each; a range request for the scenario one gives 206, the same ETag and size at both | true |
| 71 | a part carries no cache header | a header read of one part a tree, and every `--cache-control` in the publish scripts | true; only manifests and receipts carry one |
| 71 | two libraries stop unless their address is wet's default; tests hold the other two | `discharge_publish_lib.R`:9, `air_publish_lib.R`:12, `test-wet_segment_traits.R`:72, `test-scenario_publish_lib.R`:84 | true |
| 71 | each script asks that address what is live and verifies there | the four publish scripts read and verify at their own address | true |
| 71 | the segment readers do not check parts | no reader in `R/` calls `wet_catalog_verify()` | true |
| 71 | none of these three is waiting to be uploaded | each tree's live digest against its tracked report (air 5d56e3b1, catchment 9e1dbd86, scenario 4f88e376) | true, and the discharge tree's too (1ae9e657) |
| 71 | each tree is built again before its next upload | the three lists, and the guard each publish script runs | true. The air and catchment trees need it already, from edits since their builds |
| 71 | the five files are all on the discharge build's list | `publish_own` | true; so are the scripts the batch edits |
| 71 | the report's guard takes any address; the live test expects wet's default | `vd_published()`'s pattern; `test-publish_report_live.R`:107-109 | true |
| 71 | move 53 uploads from its own branch, and its report will name the bucket's address | its pushed head leaves the address and the publish library alone | true |
| 71 | a table loaded after this names the new address | `R/wet_db_load.R`'s comment; the one place wet reads it back does not compare the address | true |
| 72 | the two refusals, the one request served, about six requests | #405's body | agrees |
| 72 | stopping leaves the checks as they are; the helpers that reach ECCC go | `wet_hydat_check()`, `wet_hydat_remote()`, `wet_hydat_download()` | true |
| 72 | the tests skip on one class of error; the helper's comment says a served release is downloaded | `helper-hydat.R` | true |
| 72 | not on the list, so a build over earlier tables refuses | `publish_own`, and the guard over all of `R/` and `scripts/` in `discharge_publish.R` | true |
| 72 | move 53 does not meet this while it takes no merge | its pushed head has not merged main and does not edit `R/wet_hydat.R` | true |
| 73 | 29.5 and 19.0, next 8.8; leaving them out takes the gain under the margin | `temp_holdout_sensitivity.txt`; for all 209 stations the gain becomes 7.2 and 8.0 | true |
| 73 | the earlier test used 10; #401 stays open | `CLAUDE.md`, the rule's margin; #401 is open | true |
| 74 | 28 sites; 4.1 and 1.1; both intervals include zero; 17 of 28 | `temp_kriging.txt`, `temp_baseline_loggers.txt` | true |
| 74 | the scoring guard refuses another network | `temp_kriging.R`, and the report's network line | true |
| 75 | the page shows kriging as a test still to come | its holdout section, caption and last section | true |
| 75 | every input is `in_place` already; what is not is PCIC's model and the network model's two boxes | `temperature_chain_nodes.csv` | true |
| 75 | stays identical only under July's release, since move 53 moves the default | the default is July's at HEAD and October's on move 53's branch; the map's script holds the bundle to its release | true |
| 75 | the word cap is 1,350 | the article's own check | true |
| 76 | 49,076 lines; 65,634 flagged `other_line` | `temp_kriging_network.txt`, `segment_traits_768876badf.txt` | true |
| 76 | the fork has open work on each watershed group's network | its issue is open, with no pull request for it | true |
| 77 | 96,431; 65,634 and its four kinds; 72,242 with both sources | `segment_traits_768876badf.txt`, `segment_output_20260717.txt`; the kinds add up | true |
| 77 | what the historical and scenario rows read today | `research/water_balance_method.md`, and the scenario tree's rule | true |

The **Verified:** block: only `CLAUDE.md` differs between 34949689 and origin/main, pull requests 414 and 415 are merged, none of the six new issues has a comment, the two fork issues moves 54 and 56 wait on are open with no pull request, and the open issues are the 34 and the four umbrellas. A pull request opened in this repository since, number 421, changes none of this.

## C. The rest

- Private text: searched the added lines for home paths, host names, local addresses, local env files and remote-login commands; none found.
- Not checked: what rests on a past reading outside this repository (the three requests for one part, the province archive's header date, the program that reads the table comment, the backups of the pinned releases, the count of 154 stations), and the counts rounds 1 and 2 took from the placement files and the database.
