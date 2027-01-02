# Review round 8 (#417)

How the branch took its base in (b863c7ad, 10f5f525) and the fixes round 7 led to (703f2b8f). Reviewed on 2027-01-02.

## Checklist read

- `code-check.md`: "A fix lands in one of two callers that share a harness", "Documentation Staleness" and "One fact derived twice" (its rules; not its table of instances). The other headings were not read.
- `code-check-python.md`, `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: not read.
- The resolution was read, and the seven files both sides changed were compared word by word and line by line with each parent. The whole suite was not run here.

## Enumeration

66 rows: 64 true, 2 not checked here. Live reads were anonymous, at 17:12 UTC and after: a HEAD of all 760 files of the flow tree at both addresses, its manifest and smallest overwritten part fetched, the other three manifests fetched at the new address. "Run output" is what the scripts behind the notes printed, and when.

### 1. The fixes (703f2b8f)

| # | place | claim or change | evidence | verdict |
|---|---|---|---|---|
| 1 | `NEWS.md:4` | the blank line is back | pkgdown's reader lists "development version", 0.19.0, 0.18.1, 0.18.0 | true |
| 2 | `NEWS.md` | no other version is swallowed | 96 headings in the file, 96 versions read; no heading lacks a blank line before it | true |
| 3 | `NEWS.md` | nothing else moved | from line 5 on, byte for byte the base's file | true |
| 4 | `research/discharge_publish.md:3` | the four trees were checked there "before that upload had replaced any part" | the four runs began 14:02:47 UTC; the flow tree's took 101.1 s and found the earlier digest on 760 of 760; the earliest stamp on a replaced file is 14:04:40 | true |
| 5 | `:3` | "and the parts it overwrote after it" | row 41; the added comma keeps the two checks apart | true |
| 6 | `:105` | the same, "had replaced any part" | as row 4 | true |
| 7 | `findings.md:37` | 14:02 to 14:05 UTC, for the whole section | reads 14:02:47 to 14:05:09, the article's second render done 14:03:26, the PCIC year 14:02:50, the three recipes done 14:05:53 | true |
| 8 | `findings.md:37` | from the branch installed in a scratch library, no option set | the script loads that library and stops if one of the five options is set | true |
| 9 | `findings.md:79` | "the build read from 14:02 to 14:05" | that run's digest is the earlier build's, `1ae9e657...` | true |
| 10 | `progress.md:14` | round 7: a blank line lost, and a time put before the upload that was during it, both corrected | rows 1, 4 and 6; the upload ran 13:51 to 15:52 UTC by #393's `progress.md` | true |

### 2. Other copies of the two corrected facts

| # | place | question | evidence | verdict |
|---|---|---|---|---|
| 11 | tracked tree | "13:59" or "14:03" left | searched: only in the review files | true: none |
| 12 | tracked tree | the check said to be before the upload | every "before ... upload" line read: `research/` has the two corrected, and the rest are about other uploads or the order of a build | true: none |
| 13 | tracked tree | "no part was overwritten" still standing | `findings.md:20` alone, under the reading made before the upload and followed by the section on the overwrite | true |
| 14 | archive `README.md:9`, `task_plan.md` | a time or order that disagrees | they say "then overwrote" and "earlier that day", which hold | true |
| 15 | bodies of #409 and #417, the pull request's | the old order or time | read: none has it | true |

### 3. `CLAUDE.md`, "Data Sources"

| # | place | claim or value | evidence | verdict |
|---|---|---|---|---|
| 16 | whole file | only one line is in neither parent (:146), and it joins the two | line sets of the three versions | true |
| 17 | :141 | the line is the branch's, and the base's is contained in it | word diff | true |
| 18 | :141 | defaults at the new address, each option takes the bucket's | the constant in `R/wet_catalog.R`; both addresses answer 200 for every manifest | true |
| 19 | :141 | publish reports name the bucket's address | `discharge_publish_20261019.txt:74`; no tracked report or bundle names the new one | true |
| 20 | :141 | `wet_catalog_same()` takes either as one tree | its code; its callers in `scripts/`, `vignettes/` and `tests/` | true |
| 21 | :142 | 20261019 since #393, 20260717 before | `scripts/wb_fit_lib.R:22` | true |
| 22 | :143 | the base's line | identical to it | true |
| 23 | :144 | it downloads nothing; names the file, page, place and checking line | `wet_hydat()` and `wet_hydat_missing()`; nothing names the removed helpers | true |
| 24 | :144 | a live test skips; a short file or another release is refused | `helper-hydat.R` catches the one class; `wet_hydat_check()` | true |
| 25 | :146 | a person downloads, in a browser | the message's words, and decision 9 | true |
| 26 | :146 | backups "since #46, 2026-10-19 since #393" | the base's words, its clause on wet's own download dropped as #405 ended it; the store was not listed again | true |
| 27 | :147 | three edits move the pin | all three read 20261019: `wb_fit_lib.R:22`, `helper-hydat.R:5`, `test-wet_station_daily.R:435` | true |
| 28 | :147 | tests still name 20260717 | `test-wet_station_daily.R:778`, `test-wet_station_doy.R:77`, `test-wet_station_snap.R:147` | true |

### 4. The other merged files

| # | place | claim or value | evidence | verdict |
|---|---|---|---|---|
| 29 | merge | the twelve files unlike both parents are the seven merged and five notes | every blob compared; every file one side alone changed is that side's | true |
| 30 | `NEWS.md:3` | the branch's bullet, under a development heading and above the release | identical to the branch's; row 1 | true |
| 31 | `research/README.md:22` | HYDAT 2026-10-19, uploaded 2027-01-02, what it moved, the two addresses | rows 35 to 38; the file has each section | true |
| 32 | `research/pcic_scenarios.md` | the scenario manifest at either address | 200 at both | true |
| 33 | `scripts/discharge_publish_own.R` | both lists kept | parses; 119 names, no repeat, every file exists; no line is in neither parent | true |
| 34 | `helper-hydat.R:1-5` | nothing is downloaded; another release is an error; default 20261019 | the code; no line is in neither parent | true |

### 5. `research/discharge_publish.md`

| # | place | claim or value | evidence | verdict |
|---|---|---|---|---|
| 35 | :7 | one manifest at both addresses | 259,106 bytes, equal, one ETag | true |
| 36 | :7 | build of 2027-01-01 (UTC), uploaded 2027-01-02 | `built` 2027-01-01T14:28:32Z; stamped 15:52:13 UTC on 2027-01-02 | true |
| 37 | :7 | wet e482b727, tables 84e71f1b and 4270ff77 | the manifest's `provenance` | true |
| 38 | :7 | fit 20261019, run `47d09f623f`, its scoring code, crate 0.29.0, arrow 25.0.1, duckdb 1.5.6 | the build report's lines 3, 4 and 12 | true |
| 39 | :7 | 303 of 512 parts changed | md5s against the earlier build's, as bundled with the article: 303 | true |
| 40 | :105 | keys, sizes and ETags are the same | 760 of 760 match the manifest's size and md5 at each address | true |
| 41 | :106 | each overwritten part matches the new manifest there, within an hour | the check was run at 16:34:11, 42 minutes after 15:52:13; all match again now | true |
| 42 | :105 | 760, 323, 247 and 15 | files listed in the four manifests, counted | true |
| 43 | :105 | matched size and md5 | run output: each count of itself | true |
| 44 | :105 | the bucket's address still answers | 200 | true |
| 45 | :106 | the cache setting, all 0 | the setting was not read again; `findings.md` has the reading | not checked here |
| 46 | :106 | reads in a row are each passed to the bucket | three range reads of one overwritten part, three misses; all 760 HEADs were misses | true |
| 47 | :106 | all 303 had been asked for there earlier that day | the run from 14:02:47 asked for all 760 | true |
| 48 | :106 | what a kept copy could do, and the remedy | the branch's sentence, unchanged | true |
| 49 | :107 | the publish scripts stay on the bucket | the four libraries; `test-catalog_address.R` holds them | true |
| 50 | :3 | issues #393, #398 and #409 | each is cited in the text | true |
| 51 | :3 | the "Produced by" list | the base's, and each report is tracked | true |
| 52 | :3 | the base's clause on all 760 files, #393 | the base's words | true |

### 6. The notes (10f5f525)

| # | place | claim or value | evidence | verdict |
|---|---|---|---|---|
| 53 | `README.md:9` | 303 overwritten, all matched within an hour, all asked for earlier | rows 39, 41 and 47 | true |
| 54 | `README.md:9` | the default did not wait for an upload | 442e2806 is of 14:19 UTC, the upload ended 15:52 | true |
| 55 | `README.md`, Owed | the overwritten part is no longer owed; three trees still are | row 59; files in their code lists are among those the branch changed | true |
| 56 | `findings.md:77` | 16:34 UTC | the check's script is stamped 16:34:11 | true |
| 57 | `findings.md:79` | ended 15:52 UTC by the manifest, 42 minutes later, build e482b727 | rows 36, 37 and 41 | true |
| 58 | `findings.md:79` | parts digest `fad0752471d0bd5c933b0f5a55744492` | the report's lines 11 and 74; every part matches the manifest | true |
| 59 | `findings.md:79` | the smallest has the new md5, not the earlier, one ETag at both | fetched: 29,513 bytes, `fb9461ec...`; the earlier is `1330b26c...` | true |
| 60 | `findings.md:79` | no overwritten part is answered from an old copy | rows 41, 46 and 47 | true |
| 61 | `progress.md:14` | v0.19.0 merged after the archive, its upload done, five conflicts | the remerge diff; row 36 | true |
| 62 | `task_plan.md:66` | ticked | row 59 | true |

### 7. The branch's rules against what the base brought

| # | place | question | evidence | verdict |
|---|---|---|---|---|
| 63 | whole tree | a call to a removed HYDAT helper | searched outside `planning/` | true: none |
| 64 | whole tree | text that says wet downloads HYDAT | every line with both words read; `README.md:24` is a person running tidyhydat | true: none |
| 65 | `test-wet_station_daily.R` | the base's edit works with no download | it asks the cache for 20261019, and skips where the feed has no day to add | true |
| 66 | pull request | hosted checks on the merged branch | those shown, both passing, are of 8a5676cd, the branch before the merge: nothing after it is pushed yet | not checked here |

## Findings

No issues found.

Both round 7 fixes are right, and neither disturbs the text beside it.

Not in the tree: the pull request's test plan still says the live Buck Creek test "fails on `main` too (#430)". Round 7 noted it. #430 is closed, and the base's edit mended the test, so that line describes `main` before this merge.
