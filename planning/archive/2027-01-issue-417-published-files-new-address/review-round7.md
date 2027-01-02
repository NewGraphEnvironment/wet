# Review round 7 (#417)

How the branch took its base in: the merge b863c7ad (8a5676cd with e1cf1d7d, v0.19.0) and the notes after it (10f5f525). Reviewed on 2027-01-02.

## Checklist read

- `code-check.md`: "A fix lands in one of two callers that share a harness", "One fact derived twice" and "Documentation Staleness". The other headings were not read.
- `code-check-python.md`, `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: not read, beyond the first lines of the index.
- Both diffs were read, and the seven files both sides changed were compared word by word with each parent, and their blank lines line by line.

## Enumeration

98 rows: 92 true, 5 false (two findings), 1 not checked here. "Bucket" is the bucket's own address, "new" the readers'. Every live read was anonymous, on 2027-01-02.

### 1. What the merge could lose

| # | place | claim or hunk | how checked | verdict |
|---|---|---|---|---|
| 1 | merge | seven files changed on both sides, five in conflict | the two name lists intersected; five conflict marks in the remerge diff | true |
| 2 | merge | every file only one side changed is that side's | each blob at HEAD compared with both parents; the only others that differ are the four notes of 10f5f525 | true |
| 3 | merge | no conflict marker left | searched in the five files | true |
| 4 | `CLAUDE.md` | nothing of the base lost | word diff against e1cf1d7d: the only words gone are the old sentence on what `wet_hydat()` downloads and the clause on how the 2026-10-19 zip came, both superseded by #405 | true |
| 5 | `CLAUDE.md` | nothing of the branch lost | word diff against 8a5676cd: every change is the base's | true |
| 6 | `NEWS.md` | nothing lost on either side | no word is: from `# wet 0.19.0` on it is the base's file, and the bullet above is the branch's. The blank line the branch had under its bullet is; finding 1 | **false** |
| 7 | `research/README.md` | nothing lost on either side | word diff against both; 22 rows in the base and here | true |
| 8 | `research/discharge_publish.md` | nothing of the base lost | word diff against e1cf1d7d: additions, and the manifest's address | true |
| 9 | `research/discharge_publish.md` | nothing of the branch lost | word diff against 8a5676cd: what is gone describes the replaced build, and the sentence that no part had been overwritten | true |
| 10 | `research/pcic_scenarios.md` | both sides kept | the base's "live until 2027-01-02" and the branch's manifest address both stand | true |
| 11 | `scripts/discharge_publish_own.R` | both sides kept | the base's 25 added names and the branch's `R/wet_hydat.R` all stand; no duplicate, every file exists (test) | true |
| 12 | `tests/testthat/helper-hydat.R` | both sides kept | the branch's comment, the base's release | true |

### 2. `CLAUDE.md`, "Data Sources"

| # | place | claim or value | how checked | verdict |
|---|---|---|---|---|
| 13 | :141 | the "Published by wet" line is the branch's, and the base's line holds nothing more | word diff: the base's line is contained in it | true |
| 14 | :141 | the publish reports name the bucket's address | the live-build line of `discharge_publish_20261019.txt` | true |
| 15 | :141 | the publish scripts stay on the bucket | the four publish libraries; the address test passes | true |
| 16 | :142 | shipped release 20261019 since #393, 20260717 before | `scripts/wb_fit_lib.R:22` | true |
| 17 | :143 | the base's line on the scripts kept on July's record | identical to the base's | true |
| 18 | :144 | `wet_hydat()` downloads nothing | `R/wet_hydat.R`; its three download helpers are gone, and nothing names them | true |
| 19 | :144 | the stop names the file, the page, where to put it, the line that checks it | `wet_hydat_missing()` | true |
| 20 | :144 | the full check takes about half a minute | 33 and 40 s in `findings.md` | true |
| 21 | :144 | a live test that needs a missing release skips | `helper-hydat.R` skips on the classed error alone | true |
| 22 | :144 | it refuses a file cut short or of another release | `wet_hydat_check()`; tests pass | true |
| 23 | :146 | backups of 2025-10-14, 2026-07-17 and, since #393, 2026-10-19 | three folders listed in the backup; the md5 files not opened | true |
| 24 | :146 | a person downloads a new release in a browser | the owner's answer, `task_plan.md`, decision 9 | true |
| 25 | :147 | three edits move the pin | all three now read 20261019: `wb_fit_lib.R:22`, `helper-hydat.R:5`, `test-wet_station_daily.R:435` | true |
| 26 | :147 | 20260717 is still read by tests that name it | `test-wet_station_daily.R:778` | true |

### 3. `NEWS.md`, `research/README.md`, `helper-hydat.R`

| # | place | claim or value | how checked | verdict |
|---|---|---|---|---|
| 27 | `NEWS.md:1` | the branch's bullet sits under a development heading, above the released one | so in the source; on the site 0.19.0 is no heading but the end of that bullet; finding 1 | **false** |
| 28 | `NEWS.md:3` | the new default, and the option's value for the old address | `R/wet_catalog.R`; the bucket's address answers 200 | true |
| 29 | `NEWS.md:3` | the three sibling options | `R/wet_catalog.R` and the readers | true |
| 30 | `NEWS.md:3` | scripts and live tests download no HYDAT | row 18; nothing the base brought downloads it | true |
| 31 | `NEWS.md:5` | 0.19.0's text | identical to the base's | true |
| 32 | `research/README.md:22` | on HYDAT 2026-10-19, uploaded 2027-01-02 | the manifest's fit release, and the parts' Last-Modified | true |
| 33 | `research/README.md:22` | what it moved (#393) | the file has that section | true |
| 34 | `research/README.md:22` | the address readers start from and the bucket's own (#409) | the file's "Where" | true |
| 35 | `research/README.md:22` | the rest of the row | identical to both parents' | true |
| 36 | `helper-hydat.R:1-4` | nothing is downloaded; a cached file of another release is an error | the code; row 21 | true |
| 37 | `helper-hydat.R:5` | default 20261019 | the shipped release | true |

### 4. `research/discharge_publish.md`

| # | place | claim or value | how checked | verdict |
|---|---|---|---|---|
| 38 | :3 | the base's clause on the build uploaded that day, #393 | identical to the base's, but for the joining semicolon | true |
| 39 | :3 | every file of the four trees was checked at the new address before that upload | the run's output was opened at 14:02:47 UTC and closed at 14:05:09; the upload ran from 13:51 to 15:52 UTC by #393's `progress.md`. The check ran during the upload, before it had overwritten any part; finding 2 | **false** |
| 40 | :3 | the parts it overwrote were checked there after it | checked again: 303 of 303 at the new address have the manifest's md5 as their ETag | true |
| 41 | :3 | issues #393 and #409 added | both are cited in the file | true |
| 42 | :3 | produced by: the 20261019 reports | each file exists; the base's text | true |
| 43 | :7 | the manifest is the same file at both addresses | both fetched: 259,106 bytes, equal, one ETag | true |
| 44 | :7 | build of 2027-01-01 (UTC) | `built` reads 2027-01-01T14:28:32Z | true |
| 45 | :7 | uploaded on 2027-01-02 | the manifest's Last-Modified, 15:52:13 UTC | true |
| 46 | :7 | wet e482b727, segment table 84e71f1b, daily table 4270ff77 | the manifest's `provenance` | true |
| 47 | :7 | fit 20261019, run `47d09f623f`, its scoring code | the manifest's `fit`: release, run and `score_code_md5` | true |
| 48 | :7 | crate 0.29.0, arrow 25.0.1, duckdb 1.5.6 | the report's lines 3 and 4 | true |
| 49 | :7 | 303 of the 512 parts changed | 303 md5s differ from the earlier build's parts, as bundled with the article; 303 parts have a Last-Modified of 2027-01-02 | true |
| 50 | :7 | every file was checked through an anonymous read | #393's record (760 of 760); the 512 parts checked again here at both addresses | true |
| 51 | :105 | keys, sizes and ETags are the same at both | 512 parts asked for at each address, no ETag differs from the manifest's | true |
| 52 | :105 | "before that day's upload" every file the four manifests list matched | as row 39; finding 2 | **false** |
| 53 | :105 | 760, 323, 247 and 15 | the run's output: each count of each count, no failure | true |
| 54 | :105 | the bucket's address still answers | 200 | true |
| 55 | :106 | the cache setting, read 2027-01-02 | `findings.md`; the setting was not read again | not checked here |
| 56 | :106 | 303 parts overwritten | row 49 | true |
| 57 | :106 | within an hour of it each matched the new manifest there | 15:52 to 16:34 UTC is 42 minutes; all 303 match again here | true |
| 58 | :106 | all had been asked for there earlier the same day | the 760 of 760 run asked for every part; it matched the earlier manifest (digest `1ae9e657...`), and the first overwrite is at 14:04:40 UTC, so each was asked for before it changed | true |
| 59 | :106 | "showed the same", that no copy is kept | it follows from rows 57 and 58; here every part at the new address answered as a miss | true |
| 60 | :106 | the last sentence, on a cache header or a clearing | identical to the branch's | true |
| 61 | :107 | the reports name the bucket's address | row 14 | true |

### 5. The notes (10f5f525)

| # | place | claim or value | how checked | verdict |
|---|---|---|---|---|
| 62 | `README.md:9` | the upload then overwrote 303 parts | row 49 | true |
| 63 | `README.md:9` | within an hour all 303 matched at the new address | row 57 | true |
| 64 | `README.md:9` | all had been asked for there earlier that day | row 58 | true |
| 65 | `README.md:9` | the default did not wait for an upload | 442e2806, 14:19 UTC, before the upload's end | true |
| 66 | `README.md`, Owed | the line on move 53's upload is gone | it is done: rows 57 and 75 | true |
| 67 | `README.md`, Owed | the other three trees are built again before their next upload | the air and catchment lists hold files the branch changed and none the base did; the scenario list holds `wet_catalog.R` and four more of the branch's | true |
| 68 | `findings.md:77` | 16:34 UTC | the check script was written at 16:34 UTC | true |
| 69 | `findings.md:79` | the upload ended at 15:52 UTC, the manifest's own time | Last-Modified 15:52:13 UTC; #393's record says the same | true |
| 70 | `findings.md:79` | 42 minutes later | 15:52 to 16:34 | true |
| 71 | `findings.md:79` | one manifest at both, build e482b727 | rows 43 and 46 | true |
| 72 | `findings.md:79` | parts digest `fad0752471d0bd5c933b0f5a55744492` | `wet_catalog_digest()` on the live manifest, and the report's line 11 | true |
| 73 | `findings.md:79` | 303 of 512 differ, and all match by size and ETag | row 49; asked for again | true |
| 74 | `findings.md:79` | "the build read at 13:59" | the run that read it began at 14:02:47 UTC, and the library it ran from was installed at 14:02; finding 2 | **false** |
| 75 | `findings.md:79` | the smallest, downloaded there, has the new md5 and not the earlier one | downloaded: 29,513 bytes, md5 `fb9461ec...`, the manifest's; the earlier is `1330b26c...` | true |
| 76 | `findings.md:79` | the same ETag at both addresses | asked for at both | true |
| 77 | `findings.md:79` | an overwritten part is not answered from an old copy | rows 57, 58 and 75 | true |
| 78 | `progress.md:14` | after the archive, `main` moved | archived 8a5676cd 16:16 UTC; `main`'s tip 16:33 UTC | true |
| 79 | `progress.md:14` | move 53 merged as v0.19.0, its upload done | the tag, and row 45 | true |
| 80 | `progress.md:14` | five conflicts, main's text with this branch's wording | rows 1, 4 to 9 | true |
| 81 | `progress.md:14` | the overwritten parts read at both addresses | rows 73 and 76 | true |
| 82 | `task_plan.md:66` | ticked: one overwritten part at both addresses, equal ETags | row 76 | true |

### 6. The branch's code against what the base brought

| # | place | question | how checked | verdict |
|---|---|---|---|---|
| 83 | the base's added lines | any comparison of a manifest with a default | every added line under `R/`, `scripts/`, `data-raw/` and `tests/` naming a manifest, an address or `wet_catalog`; the address test reads the merged tree and passes | true: none |
| 84 | the base's added lines | any use of a removed HYDAT helper, or a download | the same lines; the names searched in the whole tree | true: none |
| 85 | `scripts/wb_release_changes.R` | reads the published tree | from a copy on disk, held to the digest its report names; no default address | true |
| 86 | `scripts/wb_gauge_area_compare.R` | reads HYDAT or the live tree | neither by address | true |
| 87 | `scripts/station_snap_sweep.R` | reads HYDAT | `wb_hydat()`, so a missing release stops with the message | true |
| 88 | `scripts/wb_stations.R`, `wb_shape_daily.R`, `wb_output.R` | still what the publish list says `wet_hydat()` is reached by | the three callers among the scripts behind the tables and the fit; the walk in `test-publish_own.R` passes | true |
| 89 | `scripts/wb_score_md5.R` | the branch stales the shipped fit | `R/wet_hydat.R` is not in its list, nor any file the branch changed | true: it does not |
| 90 | the publish list | the segment table (84e71f1b) reads as current | 14 files changed since under `R/` and `scripts/`; the one outside the list is `segment_daily_output.R`, which the daily check holds | true |
| 91 | the publish list | the daily table (4270ff77) reads as current | 13 changed, all in the list | true |
| 92 | `scripts/vignette_data_lib.R` | the live line of the new report is read | its pattern takes any address; the line is there, with the live digest | true |
| 93 | `helper-hydat.R`, `test-wet_station_daily.R` | the base's pin works without a download | both releases are in this machine's cache | true |
| 94 | `test-wet_hydat.R` | the message's test, with 20261019 now shipped | it asks an empty temporary cache; passes | true |
| 95 | `helper-fwapg.R` | touches nothing of the branch | read | true |
| 96 | `vignettes/` | the base changed none | name list | true |
| 97 | tests | `catalog_address`, `publish_own`, `wet_hydat` | 137 pass, 0 fail, 0 skip | true |
| 98 | `planning/backlog.md`, `DESCRIPTION`, `CITATION.cff` | the base's | no difference | true |

## Findings

- **[severity: bug]** NEWS.md:4 — in the resolution: no blank line stands between the development bullet (line 3) and `# wet 0.19.0` (line 4). Both parents had one before every version heading, and this is the only heading of the file without it. pkgdown converts NEWS with pandoc's own markdown, which takes `#` as a heading only after a blank line, so the release is swallowed: pkgdown's reader (`pkgdown:::data_news()`) lists "development version", then 0.18.1, and the text "# wet 0.19.0" ends the development bullet. On the site 0.19.0 would have no entry and its text would read as unreleased. Through the same pandoc formats the file with the blank line put back gives all the headings. R's own news reader finds 0.19.0 either way, so `R CMD check` says nothing. Fix: a blank line after line 3.
  - **Rule:** none
- **[severity: fragile]** research/discharge_publish.md:105 (and :3; planning/archive/2027-01-issue-417-published-files-new-address/findings.md:79 and :37) — the time of the check of the four trees is wrong, in two ways. (a) In the resolution: :105 says the 760, 323, 247 and 15 files matched "before that day's upload", and :3 that they were "checked there before that upload". The upload was already running. The base's own record has it from 13:51 to 15:52 UTC (`progress.md` of #393, and "2 h 1 min" in its README), and line 34 of this same file says it took 2 h. The check ran from 14:02:47 to 14:05:09 UTC. What holds is narrower, and is all the argument needs: every part was checked before the upload had overwritten it, since all 760 matched the earlier manifest and the first overwritten part is stamped 14:04:40 UTC. "On 2027-01-02, before that day's upload had replaced any part" is true. (b) `findings.md:79`, in the last commit, dates that reading "13:59", from the heading at :37, "13:59 to 14:03 UTC", which is the branch's own. The output files holding the very times in that table (101.1, 57.8, 44.3 and 3.4 s) were opened at 14:02:47 and the last closed at 14:05:09 UTC, and the library they ran from was installed at 14:02. Both lines should read 14:02 to 14:05 UTC.
  - **Rule:** `code-check.md`, "One fact derived twice"

Not in the diff, for the pull request's text: its test plan says the live Buck Creek test "fails on `main` too (#430)". Since this merge it does not: the base mended that test, and #430 is closed. `findings.md:52` and :83 say the same of `main`, as dated records of a run before the merge, and stand as that.

No word either side wrote was lost in the resolution (one blank line was, finding 1), and no code the base brought meets the branch's changes badly.
