# Review round 4 (#417)

The enumeration round. Reviewed 8f31e28b..6f807fde on 2027-01-02, and 2f020cb1..6f807fde again as code.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose, table rows and evidence left out and each section to its first 3,800 characters, of "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "The probe is broken before the world is", "Written data outlives the fix", "One fact derived twice", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it" and ""Public bucket" ≠ listable: GetObject vs ListBucket". 26 of 39 headings not read.
- `code-check-r.md`: "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "testthat's failure snapshots land in `tests/` and ride in on `git add -A`", "A fetcher's test helper must make the network fail, not just mock the reader" and "A `function(...)` mock hides arguments the real callee no longer accepts", to the same length. 139 of 145 not read.
- `code-check-shell.md`: "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count". 79 of 81 not read.
- `code-check-spatial.md`: "GDAL caches a failed `/vsicurl/` open, so an in-process retry sends no request", "Test HTTP range support by a 206, not by `Accept-Ranges`"; the diff has no spatial call. 101 of 103 not read.
- The index was read for all its headings, and for its first sentences in the Python and R parts. The diff was read from git: since 2f020cb1 whole, and before it by file, beside the file of added lines, which was read whole.

index, diff and changed files read from file

## Enumeration

The population is every sentence the branch added or changed, in the order of its added lines, then the copies elsewhere of a fact it changed. A row takes one claim; a sentence with two claims has two rows, and sentences in one list item that rest on one check share one. "Unverifiable here" is a past measurement, a setting in an account, or what an outside host says, that was not asked again.

| n | file:line | claim | checked against | verdict |
|---|---|---|---|---|
| 1 | `CLAUDE.md:139` | since #409 the defaults read the trees and the per-year files at the new address | the five constants in R/; live manifests read there | true |
| 2 | `CLAUDE.md:139` | it serves the bucket's own files and keeps no copy between requests | equal ETags and sizes for 4 manifests, 4 parts, 1 year file; `x-cache: Miss` each time; the setting rests on findings.md | true |
| 3 | `CLAUDE.md:139` | each option (catalog_url, three siblings, pcic_years_url) still takes the bucket's address | `getOption()` in R/wet_catalog.R:103, :268-272, R/wet_pcic_years.R:70; the two option tests | true |
| 4 | `CLAUDE.md:139` | publish scripts stay on the bucket for what is live and for the check after an upload | every address in the four scripts, read one by one | true |
| 5 | `CLAUDE.md:139` | so the publish reports name that one | the four publish reports; each prints `<k>_url` | true |
| 6 | `CLAUDE.md:139` | bundles and the other reports name the address they were made from, the bucket's before #409 | the 8 tracked reports holding an address; `vd_published()`; segment_group.R; the join report prints the loaded table's | true |
| 7 | `CLAUDE.md:139` | `wet_catalog_same()` takes either address as one tree | R/wet_catalog.R:250; its test | true |
| 8 | `CLAUDE.md:139` | the test refuses a default given directly to `identical()`, `==` and their like | `address_compared()`, nine functions, five folders; three tests of the default itself are named exceptions | true |
| 9 | `CLAUDE.md:141` | all go through `wet_hydat(release)` | grep of every HYDAT open in R/, scripts/, data-raw/, tests/ | true |
| 10 | `CLAUDE.md:141` | it downloads nothing | R/wet_hydat.R: no network call left | true |
| 11 | `CLAUDE.md:141` | ECCC's robots.txt asks scripts to leave the folder alone | the issue's reading; no request allowed here | unverifiable here |
| 12 | `CLAUDE.md:141` | a missing release stops, naming file, page, place and the line that checks it once in full | the message, printed | true |
| 13 | `CLAUDE.md:141` | the full check takes about half a minute | 33 s and 40 s in findings.md; not timed again | unverifiable here |
| 14 | `CLAUDE.md:141` | a live test that needs the release skips | helper-hydat.R:7; its five callers; no test opens a real release another way | true |
| 15 | `CLAUDE.md:141` | refuses a file cut short or of another release | `wet_hydat_check()`; tests | true |
| 16 | `CLAUDE.md:143` | ECCC serves only its current release, and a person downloads a new one in a browser | the message; what ECCC serves not asked | unverifiable here |
| 17 | `CLAUDE.md:143` | every pinned release has a private backup | stated before this branch; the two named; not readable anonymously | unverifiable here |
| 18 | `NEWS.md:3` | read at a new address by default | the constants | true |
| 19 | `NEWS.md:3` | a download costs the publisher nothing up to 1 TB a month | the network's terms | unverifiable here |
| 20 | `NEWS.md:3` | the files are the same and the old address still works | HEADs at both | true |
| 21 | `NEWS.md:3` | the line to stay on it, and the three other options | parsed; names match R/wet_catalog.R:268-272 | true |
| 22 | `NEWS.md:3` | `?wet_catalog` documents them | man/wet_catalog.Rd:14-21 | true |
| 23 | `NEWS.md:3` | a table `wet_db_load()` writes from now on names the new address in its comment | R/wet_db_load.R:241-248: the manifest's address, so the default's | true |
| 24 | `NEWS.md:3` | HYDAT is no longer downloaded by wet's scripts and live tests | grep for the two tidyhydat calls: none outside the test's mock | true |
| 25 | `NEWS.md:3` | for a missing release they say which file, from where, how to check it | the message; the skip carries it | true |
| 26 | `R/wet_catalog.R:21-25` | each tree is read at the new address | the four constants | true |
| 27 | `R/wet_catalog.R:21-25` | it serves the bucket's own files; the bucket answers too | HEADs at both | true |
| 28 | `R/wet_catalog.R:21-25` | the options below take the bucket's address, `<tree>` being the prefix | the `manifest` and `tree` arguments; test | true |
| 29 | `man/wet_catalog.Rd:60-64` | each tree is read at the new address | the four constants | true |
| 30 | `man/wet_catalog.Rd:60-64` | it serves the bucket's own files; the bucket answers too | HEADs at both | true |
| 31 | `man/wet_catalog.Rd:60-64` | the options below take the bucket's address, `<tree>` being the prefix | the `manifest` and `tree` arguments; test | true |
| 32 | `R/wet_catalog.R:242` | where a reader starts: the bucket's files at the address that serves them | the constant | true |
| 33 | `R/wet_catalog.R:245` | the published files answer at two addresses | HEADs | true |
| 34 | `R/wet_catalog.R:246` | the publish scripts write and check at the bucket's | put-object to the bucket; verified at `<k>_url` | true |
| 35 | `R/wet_catalog.R:247` | readers start from the other, which serves the bucket's objects | the constants; HEADs | true |
| 36 | `R/wet_catalog.R:248` | a bundle, a report or an option may name either, so a check asks this | every such check in scripts/ and the article, listed by grep | true |
| 37 | `R/wet_catalog.R:249` | anything but one address on each side is FALSE | `one()`; NULL, NA, 1, character(0), two addresses, a list tried in the test | true |
| 38 | `R/wet_hydat.R:8` | wet downloads no release | the file; grep | true |
| 39 | `R/wet_hydat.R:8-10` | robots.txt asks scripts to leave it, so a person fetches, and the error says how | the message; robots.txt not read | unverifiable here |
| 40 | `R/wet_hydat.R:10-12` | ECCC keeps only its newest; an older one comes from the backup or another copy | the message agrees; ECCC not asked | unverifiable here |
| 41 | `R/wet_hydat.R:12-13` | the checks below are what make a file put here by hand safe to use | one stored value changed in a made-up release: both checks pass and the table's sum differs; finding 2 | **false** |
| 42 | `R/wet_hydat.R:13-14` | every call checks the file is whole by its size and holds the release named | `wet_hydat_check()` | true |
| 43 | `R/wet_hydat.R:14-15` | `integrity = TRUE` also has SQLite read every page, about half a minute | `quick_check`; the time from findings.md | true |
| 44 | `R/wet_hydat.R:27` | the page is the one tidyhydat's own message names | tidyhydat 1.0.1, `network_check()` (there as http) | true |
| 45 | `R/wet_hydat.R:28` | a person opens it, no script does | the page's name occurs once in code, in this message, and in one test | true |
| 46 | `R/wet_hydat.R:32` | not in the cache, and wet does not download it | reached only where the file is absent | true |
| 47 | `R/wet_hydat.R:34-35` | the newest release is `Hydat_sqlite3_<release>.zip` at that page | `download_hydat()` builds the same name and address | true |
| 48 | `R/wet_hydat.R:36` | make the folder, unzip, put the .sqlite3 file there under this name | the path `wet_hydat()` opens | true |
| 49 | `R/wet_hydat.R:37-39` | the line to run once, with the cache where it is not wet's own | printed and evaluated, both forms | true |
| 50 | `R/wet_hydat.R:40-41` | an older one from the backup, its md5 checked, or another copy | the backup's layout as CLAUDE.md gives it | true |
| 51 | `R/wet_pcic_years.R:4-5` | in the public bucket under fwapg/extras/, read at the new address | HEAD of 1960 at both | true |
| 52 | `R/wet_pcic_years.R:5-6` | or at the address the option names, the bucket's among them | line 70; test | true |
| 53 | `R/wet_pcic_years.R:80` | the one call that reaches the published files | the file's only network call | true |
| 54 | `research/README.md:22` | the page gives the address readers start from and the bucket's own | research/discharge_publish.md:7, :97 | true |
| 55 | `research/discharge_publish.md:3` | every file of the four trees checked there on 2027-01-02 | findings.md; counts agree with the live manifests | true |
| 56 | `research/discharge_publish.md:7` | the live manifest is at the new address, or the same file at the bucket's | one ETag at both | true |
| 57 | `research/discharge_publish.md:7` | it names the build of 2026-12-27, wet 79ce4296 | the live manifest | true |
| 58 | `research/discharge_publish.md:97` | readers start there, where wet's defaults point | the constants | true |
| 59 | `research/discharge_publish.md:97` | nothing up to 1 TB a month | the network's terms | unverifiable here |
| 60 | `research/discharge_publish.md:97` | keys, sizes and ETags are the same | HEADs of 4 manifests, 4 parts, 1 year file; the rest not read again | true |
| 61 | `research/discharge_publish.md:97` | every file the manifests list (760, 323, 247, 15) matched there | counts from the live manifests; the match from findings.md | true |
| 62 | `research/discharge_publish.md:97` | the bucket's address still answers and each option takes it | HEADs; `getOption()` | true |
| 63 | `research/discharge_publish.md:98` | its setting is CachingDisabled, all three times 0 | findings.md, two readings; not read again | unverifiable here |
| 64 | `research/discharge_publish.md:98` | three reads in a row of one part of each tree passed to the bucket | findings.md; one HEAD of each today: Miss | true |
| 65 | `research/discharge_publish.md:98` | no part was overwritten to try it | stated alike in all four places | true |
| 66 | `research/discharge_publish.md:98` | if copies are kept, parts need a cache header or a clearing | no `Cache-Control` on 4 parts read today | true |
| 67 | `research/discharge_publish.md:99` | the publish scripts stay on the bucket for live parts and the check | the four scripts | true |
| 68 | `research/discharge_publish.md:99` | the publish reports name the bucket's; others the one they were made from | the 8 tracked reports | true |
| 69 | `research/discharge_publish.md:99` | `wet_catalog_same()` is how the code says the two are one tree | grep | true |
| 70 | `research/pcic_scenarios.md:108` | the scenario manifest's new address, the bucket's answers too | HEAD at both | true |
| 71 | `research/pcic_scenarios.md:108` | 14 parts, 5.71 GB, parts md5 4f88e376… | read live: 14, 5.714 GB, the same digest | true |
| 72 | `scripts/air_publish_lib.R:11-12` | the bucket's own address, not the readers' | line 13 | true |
| 73 | `scripts/air_publish_lib.R:11-12` | what is live and whether an upload arrived are read where it was written | air_publish.R:102, :123, :357 | true |
| 74 | `scripts/discharge_publish_lib.R:5-7` | the manifest at the bucket's own address | line 10 | true |
| 75 | `scripts/discharge_publish_lib.R:5-7` | readers start from another address of the same files | `wet_catalog_url` | true |
| 76 | `scripts/discharge_publish_lib.R:5-7` | what is live and whether an upload arrived are read at the bucket | discharge_publish.R:123, :136, :158, :895 | true |
| 77 | `scripts/discharge_publish_own.R:54-56` | wb_output.R opens HYDAT for the mouths in its report, wb_stations.R for the stations, wb_shape_daily.R for the daily shape | every `wb_hydat()` call; no other table or fit script has one | true |
| 78 | `scripts/discharge_publish_own.R:56-57` | it changes no value: returns a path, refuses another release or a file cut short | R/wet_hydat.R | true |
| 79 | `scripts/discharge_publish_own.R:57-58` | damage inside gets past it; the full check finds a broken page, only the md5 a changed value | both reproduced, here and in round 1 | true |
| 80 | `scripts/discharge_publish_own.R:58-59` | an edit that changes what it returns or refuses takes it off | a rule, not a fact; nothing enforces it and it does not say so | true |
| 81 | `scripts/segment_group.R:79, :545` | the option, and the manifest read, are the live one at either address | `catalog_live` decides both | true |
| 82 | `scripts/segment_lut_area.R:57` | a local tree is one that is neither address | the call | true |
| 83 | `scripts/wb_run_published.R:60-61` | the error: the option names a manifest other than the live one | the call | true |
| 84 | `tests/testthat/helper-hydat.R:1-2` | pinned through wet's cache, or a skip when it is not there; nothing is downloaded | line 7 | true |
| 85 | `tests/testthat/helper-hydat.R:2-4` | never tidyhydat's own directory | `wet_hydat()`'s path | true |
| 86 | `tests/testthat/helper-hydat.R:4` | another release is an error, not a skip | the class of the two errors; test | true |
| 87 | `tests/testthat/test-catalog_address.R:1-2` | readers start at one, the publish scripts write and check at the other | as above | true |
| 88 | `tests/testthat/test-catalog_address.R:2-3` | whatever asks whether a manifest is the live one goes through `wet_catalog_same()` | grep of every address comparison; segment_group.R:546 compares two read in one run | true |
| 89 | `tests/testthat/test-catalog_address.R:3-4` | the tests that read scripts/ run under `devtools::test()` only | `source_root()` in the first two; the third reads temporary files | true |
| 90 | `tests/testthat/test-catalog_address.R:12` | every publish script reads the live tree at the bucket itself | which parts are live is read in all four scripts through an address the test does not look at; finding 1 | **false** |
| 91 | `tests/testthat/test-catalog_address.R:12` | and it is wet's own tree | line 44, each of four | true |
| 92 | `tests/testthat/test-catalog_address.R:20` | the arguments of every call to `wet_catalog()` in a script | `wet::wet_catalog(...)` is not seen; finding 1 | **false** |
| 93 | `tests/testthat/test-catalog_address.R:36` | the lines that make the address, run on their own | `_bucket`, `_id`, `_url` only | true |
| 94 | `tests/testthat/test-catalog_address.R:45` | the script opens the tree it built and, for the live one, that address; never a default | true of the scripts today, not of what the lines below hold; finding 1 | **false** |
| 95 | `tests/testthat/test-catalog_address.R:53` | every comparison with one of the four defaults as a direct argument | nine functions; :55 leaves out every other | true |
| 96 | `tests/testthat/test-catalog_address.R:53-55` | not looked at: an argument of an argument, `c()`, another name, another function | run on planted lines in rounds 1 and 4 | true |
| 97 | `tests/testthat/test-catalog_address.R:80` | the code of a script, or of an article's R chunks | `address_code()` | true |
| 98 | `tests/testthat/test-catalog_address.R:102` | no default is given directly to a comparison | run: three allowed lines, no other | true |
| 99 | `tests/testthat/test-catalog_address.R:107` | testthat copies a failed test into `_problems/`, the allowed lines among them | round 2's case; the filter on :108 | true |
| 100 | `tests/testthat/test-catalog_address.R:110` | what the comparison replaced is among what is read | the six named files are read; so are the two publish libraries, not asserted | true |
| 101 | `tests/testthat/test-catalog_address.R:116` | the three allowed lines are the tests of what the default is | test-wet_catalog.R:363, :364, :393 | true |
| 102 | `tests/testthat/test-catalog_address.R:124` | the search finds a comparison planted in a script or an article | five lines in each kind, run | true |
| 103 | `tests/testthat/test-publish_own.R:65-66` | wb_output.R opens HYDAT through it for the mouths; it returns a path and refuses | wb_output.R:21, :87 | true |
| 104 | `tests/testthat/test-publish_own.R:75-76` | it gives wb_shape_daily.R and wb_stations.R the path of the release they name | their `wb_hydat(release)` calls | true |
| 105 | `tests/testthat/test-publish_own.R:76` | and refuses a file of another | `wet_hydat_check()` | true |
| 106 | `tests/testthat/test-publish_report_live.R:118` | `vd_published()` takes the live manifest at either address | run | true |
| 107 | `tests/testthat/test-publish_report_live.R:118` | and no other | a local path and another tree refused; any other goes through the same function | true |
| 108 | `tests/testthat/test-wet_catalog.R:406` | one tree at either address is one source, and nothing else is | four trees, both ways; 17 others each FALSE; a local path equals itself, as :435 says | true |
| 109 | `tests/testthat/test-wet_catalog.R:419` | the dots of the host are dots | the pattern; the planted host | true |
| 110 | `tests/testthat/test-wet_catalog.R:422` | the bucket's address inside another | the anchored pattern | true |
| 111 | `tests/testthat/test-wet_catalog.R:432` | no address is not the same source as no address | NULL and NA | true |
| 112 | `tests/testthat/test-wet_catalog.R:435` | a local manifest is itself | run | true |
| 113 | `tests/testthat/test-wet_catalog.R:439` | a reader starts at that address, for every tree | four written out | true |
| 114 | `tests/testthat/test-wet_catalog.R:440` | every other check takes either address, so none would see a default left behind | the other tests read the constant itself or ask the function | true |
| 115 | `tests/testthat/test-wet_catalog.R:448` | each tree's option still takes the bucket's own address | four options | true |
| 116 | `tests/testthat/test-wet_catalog.R:462` | the parts are fetched from where the manifest was read | `href` | true |
| 117 | `tests/testthat/test-wet_hydat.R:1` | it downloads nothing, so no test needs the network | the function; the file | true |
| 118 | `tests/testthat/test-wet_hydat.R:10` | a cached release is returned | both calls | true |
| 119 | `tests/testthat/test-wet_hydat.R:25` | a missing release stops and tells a person how to get it | the message | true |
| 120 | `tests/testthat/test-wet_hydat.R:26` | tidyhydat's two calls that reach ECCC | tidyhydat 1.0.1 has more: `realtime_ws()` and `realtime_stations()` among them; finding 3 | **false** |
| 121 | `tests/testthat/test-wet_hydat.R:26` | neither is made | both stop if called; the test passes | true |
| 122 | `tests/testthat/test-wet_hydat.R:34` | the file, the page, and that only the newest release is there | the three matches | true |
| 123 | `tests/testthat/test-wet_hydat.R:38` | the folder first, then the file by its name | the message's order; the matches see presence, not order | true |
| 124 | `tests/testthat/test-wet_hydat.R:42` | the copy an older release comes from | the match | true |
| 125 | `tests/testthat/test-wet_hydat.R:44` | nothing is made in the cache | `dir.exists()` of the cache | true |
| 126 | `tests/testthat/test-wet_hydat.R:46` | the line is code that runs the full check on this cache | evaluated; the arguments held | true |
| 127 | `tests/testthat/test-wet_hydat.R:58` | the line names no cache when it is wet's own | the match | true |
| 128 | `tests/testthat/test-wet_hydat.R:59` | wet's own cache, moved for this test | `R_USER_CACHE_DIR` | true |
| 129 | `tests/testthat/test-wet_hydat.R:73` | its VERSION, and a long table | `paged_file()`: two tables, 744 pages | true |
| 130 | `tests/testthat/test-wet_hydat.R:83` | a truncated cached file is refused, not read | cut to 20 pages | true |
| 131 | `tests/testthat/test-wet_hydat.R:91` | the full check finds damage inside, which the default does not | both calls | true |
| 132 | `tests/testthat/test-wet_hydat.R:95` | one page in the middle of BIG, the first row's pointer made the second's | page 201 of 744, a leaf page of rows | true |
| 133 | `tests/testthat/test-wet_hydat.R:95-96` | size, page count and VERSION stay as they were | the default call passes | true |
| 134 | `tests/testthat/test-wet_hydat.R:96` | only a read of every page sees it | of the checks here, `quick_check` alone | true |
| 135 | `tests/testthat/test-wet_hydat.R:99` | a page of a table's rows | byte 13 | true |
| 136 | `tests/testthat/test-wet_pcic_years.R:47` | the per-year option still takes the bucket's own address | run | true |
| 137 | `vignettes/segment-discharge.Rmd:1044` | the bucket allows no listing, so a reader starts from its manifest at wet's default, as `wet_catalog()` does | the constant is that function's default | true |
| 138 | `planning/active/task_plan.md:3` | each full download of the flow tree is billed; each new release fails partway or is taken from a folder scripts should leave | 33.4 GB in the manifest; the rest the issue's | unverifiable here |
| 139 | `planning/active/task_plan.md:5` | batch 71 is Phase 1, batch 72 Phase 2 | the phases | true |
| 140 | `planning/active/task_plan.md:11` | the question was to be asked only if the address keeps an uploaded part | the issue's gate | true |
| 141 | `planning/active/task_plan.md:11` | it keeps no copy between requests: setting, origin, repeated reads | findings.md; HEADs today | true |
| 142 | `planning/active/task_plan.md:11` | so no publish script gains a cache header | the four scripts are not in the diff | true |
| 143 | `planning/active/task_plan.md:12` | the publish scripts keep the bucket, so the check does not depend on that setting | the four scripts | true |
| 144 | `planning/active/task_plan.md:13` | one comparison says whether two addresses are one source | the function | true |
| 145 | `planning/active/task_plan.md:13` | everything that asks `identical(<address>, <default>)` asks it | three tests of the default still compare directly; finding 5 | **false** |
| 146 | `planning/active/task_plan.md:13` | no bundle and no tracked report is rewritten | the diff's file list | true |
| 147 | `planning/active/task_plan.md:14` | the article prints wet's default | line 1044 | true |
| 148 | `planning/active/task_plan.md:15` | the file joins the list with its reason in both vectors | the three entries | true |
| 149 | `planning/active/task_plan.md:15` | it hands over a path of the release named and changes no value | the function | true |
| 150 | `planning/active/task_plan.md:15` | damage inside passes on every call; the full check a broken page, only the md5 a changed value | reproduced | true |
| 151 | `planning/active/task_plan.md:15` | the entry holds only while it returns a path and refuses, and its comment says so | discharge_publish_own.R:58-59 | true |
| 152 | `planning/active/task_plan.md:16` | nothing is published, no table rebuilt; the other three trees need their own BUILD | the three code lists name files changed here | true |
| 153 | `planning/active/task_plan.md:17` | README keeps naming `download_hydat()`; wet's functions read the directory it fills | README.md:24; `wet_hydat_path()` | true |
| 154 | `planning/active/task_plan.md:18` | no comment in a file the tables are built from is touched | all 13 changed files under R/ and scripts/ are in `publish_own` | true |
| 155 | `planning/active/task_plan.md:18` | wb_fit_lib.R's comment stays true, pcic_routed_lib.R's says the fresh-bc bucket | both read | true |
| 156 | `planning/active/task_plan.md:19` | the owner's answer, quoted | the issue body, word for word with its cut marked | true |
| 157 | `planning/active/task_plan.md:23-24` | the members re-checked; the answers read | no record but the tick | unverifiable here |
| 158 | `planning/active/task_plan.md:25` | merge main if it moved | origin/main has nothing past 8f31e28b | true |
| 159 | `planning/active/task_plan.md:26` | the address read again before the default moved, recorded with the time | findings.md:22, 13:40 UTC; 442e2806 is 14:19 UTC | true |
| 160 | `planning/active/task_plan.md:27` | TRUE both ways for four trees; FALSE for the list named | the test holds each | true |
| 161 | `planning/active/task_plan.md:28` | the bucket's prefix replaced, then `identical()`; literals because R/wet_air_daily.R loads first | the function; no Collate field | true |
| 162 | `planning/active/task_plan.md:29` | the two libraries ask it and say why; the other two need no edit; four addresses held | diff; test lines 43-44 | true |
| 163 | `planning/active/task_plan.md:30` | the four scripts ask it | grep | true |
| 164 | `planning/active/task_plan.md:31` | the expected line takes the publish address; each address tried, a local path refused | the test | true |
| 165 | `planning/active/task_plan.md:32` | two test lines and two article checks ask it; the product line prints the default | the diff | true |
| 166 | `planning/active/task_plan.md:33` | none of the seven functions has a default as a direct argument in the four folders | run; the test now reads R/ and two more functions | true |
| 167 | `planning/active/task_plan.md:33` | exceptions are the three lines; it asserts it read the four scripts and the article | lines 111-121 | true |
| 168 | `planning/active/task_plan.md:33` | shown to fail on a planted line in each kind of file | the third test | true |
| 169 | `planning/active/task_plan.md:34` | the suite passes with the defaults still on the bucket | at 8bcf59de the constants are the bucket's; the run not repeated | unverifiable here |
| 170 | `planning/active/task_plan.md:35` | the five defaults moved, key paths unchanged; the constants written out in a test | the diff | true |
| 171 | `planning/active/task_plan.md:36` | live check: every file, one group from each reader, one year's size | findings.md; counts, digests and the year's size read again | true |
| 172 | `planning/active/task_plan.md:37` | text and hrefs differ only in the manifest's address | findings.md:50; not rendered again | unverifiable here |
| 173 | `planning/active/task_plan.md:38, :51` | tests and lintr per changed file | no lintr run here | unverifiable here |
| 174 | `planning/active/task_plan.md:42` | written for (a); the box for (b) is taken out | no such box | true |
| 175 | `planning/active/task_plan.md:44-45` | members re-checked; the answer is (a) | the answer in the issue body | true |
| 176 | `planning/active/task_plan.md:46` | the message's contents, nothing created, the full check refuses what the default takes | the tests | true |
| 177 | `planning/active/task_plan.md:46` | the cached, wrong-release, truncated and malformed-argument tests stay as they are | each was edited; finding 5 | **false** |
| 178 | `planning/active/task_plan.md:46` | the download tests go with the code they test | 8 removed | true |
| 179 | `planning/active/task_plan.md:47` | the three helpers go; size and VERSION on every call; the full check stays as an argument | the diff | true |
| 180 | `planning/active/task_plan.md:48` | the helper's comment no longer says a served release is downloaded | read | true |
| 181 | `planning/active/task_plan.md:49` | beside R/wet_station_daily.R, not at the end, where move 53 adds its own | that branch adds at the end, and once higher up | true |
| 182 | `planning/active/task_plan.md:49` | the reasons in both vectors; fails with either entry taken out | the vectors; `expect_setequal()` both ways | true |
| 183 | `planning/active/task_plan.md:50` | what still says wet downloads HYDAT is corrected or dated | grep repeated, rows below | true |
| 184 | `planning/active/task_plan.md:55` | what the two sections and the scenario page now say | read | true |
| 185 | `planning/active/task_plan.md:56-57` | CLAUDE.md and NEWS.md as listed | read; no version changed | true |
| 186 | `planning/active/task_plan.md:58` | both member issues' bodies edited | read on GitHub | true |
| 187 | `planning/active/task_plan.md:59` | document, test, pkgdown check, R CMD check | findings.md has two of the four; not repeated | unverifiable here |
| 188 | `planning/active/task_plan.md:60-61` | still to do | unticked | true |
| 189 | `planning/active/task_plan.md:65-66` | owed after the merge: three BUILDs; one overwritten part at both addresses | the code lists; the first is a plan | true |
| 190 | `planning/active/task_plan.md:75` | how each change is proved | the tests named exist; the article's comparison not repeated | true |
| 191 | `planning/active/findings.md:5` | the address keeps no copy of anything | narrowed at :20 to between requests | true |
| 192 | `planning/active/findings.md:7` | one behaviour, the policy and its three times, one origin, no compression, HTTPS only | the account's settings, not read again | unverifiable here |
| 193 | `planning/active/findings.md:8` | range and whole reads each Miss with the bucket's ETag | HEADs of one part a tree today agree; the reads themselves past | true |
| 194 | `planning/active/findings.md:9` | manifests carry `no-cache`, parts no cache header at either address | 4 manifests and 4 parts at both | true |
| 195 | `planning/active/findings.md:10` | a receipt asked for compressed came back plain with its ETag | asked again: no encoding, a plain ETag | true |
| 196 | `planning/active/findings.md:12-18` | how each was read | the third command's form run | true |
| 197 | `planning/active/findings.md:20` | no part overwritten; joint requests and error answers may share one | the network's behaviour | unverifiable here |
| 198 | `planning/active/findings.md:22` | read again at 13:40 UTC: the same policy, twelve Misses | a past reading | unverifiable here |
| 199 | `planning/active/findings.md:24-31` | 512, 322, 246, 14 parts; 760, 323, 247, 15 files; four digests | read live: all twelve agree; the times not repeated | true |
| 200 | `planning/active/findings.md:33` | one segment's rows came back through duckdb | not repeated | unverifiable here |
| 201 | `planning/active/findings.md:35` | a part without its tree's prefix answers 403 | 403 for all four | true |
| 202 | `planning/active/findings.md:39-46` | every file verified; each reader's values identical at both | not repeated; counts and digests agree | unverifiable here |
| 203 | `planning/active/findings.md:48` | 1960: 147,013,079 bytes and one ETag at both | HEADs | true |
| 204 | `planning/active/findings.md:50` | three anonymous recipes ran; the render differs in one text and one link | the three chunks exist; runs not repeated | unverifiable here |
| 205 | `planning/active/findings.md:52` | Buck Creek fails on main for another reason; skipped in the hosted checks | #430 open; `skip_on_ci()` | true |
| 206 | `planning/active/findings.md:56-58` | where each default is compared, by line, at 8f31e28b | each line printed at that commit | true |
| 207 | `planning/active/findings.md:59` | the live-line test expects the default | line 108 | true |
| 208 | `planning/active/findings.md:60` | segment_point_trees.R and the join script; neither compares | both read | true |
| 209 | `planning/active/findings.md:61` | which tracked reports name the bucket | grep: those eight and no other | true |
| 210 | `planning/active/findings.md:65` | `wet_hydat()` is the only caller of its three download helpers | `wet_hydat_download()` was called by `wet_hydat_fetch()` alone; finding 5 | **false** |
| 211 | `planning/active/findings.md:65` | the three scripts that reach it, and for what | their calls; :144 in the third | true |
| 212 | `planning/active/findings.md:66` | a download got `quick_check`, a hand copy the page count and VERSION alone | the file at 8f31e28b | true |
| 213 | `planning/active/findings.md:66` | 33 s on the 2026-07-17 file | a past timing | unverifiable here |
| 214 | `planning/active/findings.md:67` | `download_hydat()` unzips and copies whatever .sqlite3 it holds | its body | true |
| 215 | `planning/active/findings.md:68` | only two code lists name the file | grep at 8f31e28b | true |
| 216 | `planning/active/findings.md:69` | the 2026-10-19 release downloaded by hand and backed up | the backup is private | unverifiable here |
| 217 | `planning/active/findings.md:70` | the former page answers 404 | not asked | unverifiable here |
| 218 | `planning/active/findings.md:74` | 1.3 GB; 40 s and 0.2 s; both pass | 1.297 GB and 0.5 s for the every-call check; the full check not repeated | true |
| 219 | `planning/active/findings.md:75` | one request reached ECCC while this was built | its own next sentence counts two; finding 4 | **false** |
| 220 | `planning/active/findings.md:75` | run against the old code, one of two cases not mocked; no file downloaded; the code is gone | the code is gone; the rest past | true |
| 221 | `planning/active/findings.md:79` | 7,238 pass and one errors | not repeated | unverifiable here |
| 222 | `planning/active/findings.md:80` | one note: three help pages this branch does not touch | three pages with an example line over 100 characters, none in the diff; the check not repeated | true |
| 223 | `planning/active/findings.md:81` | 19 planted defects: 8, 5, 2, 3 and 1 | they add to 19; the runs not repeated | unverifiable here |
| 224 | `planning/active/findings.md:85` | move 53 edits five files this edits too, and none with a default | the two file lists compared | true |
| 225 | `planning/active/findings.md:85` | its BUILD and upload still to come, no merge of main between | that branch's own plan | unverifiable here |
| 226 | `planning/active/findings.md:85` | either may merge first if it has uploaded before it takes this in | both guards compare whole files | true |
| 227 | `planning/active/progress.md:5` | main had not moved; the answer is (a); members free | origin/main; the issue body | true |
| 228 | `planning/active/progress.md:6` | every comparison with a default goes through it, the defaults still on the bucket | the constants at 8bcf59de; three tests of the default do not; finding 5 | **false** |
| 229 | `planning/active/progress.md:7` | five moved, each tree read at both, the render's one difference, no lint added | the constants; the rest as findings.md | unverifiable here |
| 230 | `planning/active/progress.md:8` | stops with what a person does; each of three entries shown to be needed | the three entries; the showing not repeated | unverifiable here |
| 231 | `planning/active/progress.md:9` | two commits; 19 defects; both bodies edited; #430 filed | git log; GitHub | true |
| 232 | `planning/active/progress.md:10` | what rounds 1, 2 and 3 found, and their commits | the three review files; round 3's four | true |
| 233 | `planning/active/progress.md:14-17` | parked 2027-01-01 off origin/main | cca09eb6's parent is 8f31e28b | true |
| 234 | `README.md:24` | station flow needs a HYDAT database, `tidyhydat::download_hydat()` | a person running another package; `wet_hydat_path()` | true |
| 235 | `CLAUDE.md:142` | wet never writes tidyhydat's directory | no write left | true |
| 236 | `CLAUDE.md:62, :157` | `wet_catalog()` as the manifest's reader; the per-year files filled from the bucket's prefix | both name the prefix, no address | true |
| 237 | `scripts/wb_fit_lib.R:31-35` | the release comes from wet's per-user cache | `wb_hydat()` | true |
| 238 | `scripts/pcic_routed_lib.R:219-223` | a missing year is downloaded from the fresh-bc bucket | its files, at the new address | true |
| 239 | `scripts/departure_pcic.R:17-18` | the per-year cache is filled from the fresh-bc bucket | the same | true |
| 240 | `R/wet_station_doy.R:23-24` | a release pinned through wet's cache (example, not run) | `\dontrun{}`; stops with the message where missing | true |
| 241 | `R/wet_catalog.R:65, man/wet_catalog.Rd:21` | or else the one at its published address | either reading of it holds | true |
| 242 | `NEWS.md:323` | what #46 did with a missing release | a dated record of an earlier version | true |
| 243 | `planning/backlog.md:2115, :2124` | `wet_hydat()` fetches a missing release by script | the sweep's text for this move, written before it | true |

Size of the set: 243 rows, 204 true, 10 false, 29 unverifiable here.

## Findings

- **[severity: fragile]** tests/testthat/test-catalog_address.R:12, :20 and :45 — inside round 3's fix. The title says every publish script "reads the live tree at the bucket itself", and the comments say "every call to wet_catalog() in a script" and "never a default". The test holds the arguments of calls spelled `wet_catalog(...)` and nothing else. Each publish script reads the live tree a second way: it joins its parts to an address and asks which are live already (`discharge_publish.R:123` and `:136`, `air_publish.R:102`, `segment_traits.R:118`, `scenario_publish.R:131`), and a part that answers with its md5 is not uploaded. Reproduced in a scratch copy: with all five of those lines moved to the readers' default, the three tests of this file pass (29 expectations, no failure), and so do `test-publish_report_live.R`, `test-air_publish_lib.R`, `test-scenario_publish_lib.R` and `test-segment_traits_lib.R`. With `air_publish.R:123` written `wet::wet_catalog(tree = "air_temperature")`, this file passes as well; the same line without `wet::` fails it, as it should. "What is live" is half of what decision 2 of the plan keeps on the bucket, so a later author who trusts the title would believe it is held. The scripts are right today. Either hold it, by refusing any of the four defaults by name anywhere in the four scripts and counting a qualified call, or say that the test holds the script's `wet_catalog()` calls.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** R/wet_hydat.R:12-13 — "The checks below are what make a file put here by hand safe to use" is the claim round 1 found false in `scripts/discharge_publish_own.R`, in a place that fix did not reach; round 3 listed this header as holding. Reproduced on a made-up release: with one bit of one stored value changed, `wet_hydat(..., integrity = TRUE)` returns the path, and the table's sum goes from 2857157142.857 to 2857157126.857. The list's own comment now says only the backup's md5 finds such a change. Before this branch the sentence covered a copy from the backup, whose md5 a person was told to check; now it covers every file. Say what they find (a file cut short, another release and, with the full check, a broken page), and that a changed value is for the md5.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** tests/testthat/test-wet_hydat.R:26 — "tidyhydat's two calls that reach ECCC" is false: tidyhydat 1.0.1 also reaches ECCC in `realtime_ws()` and `realtime_stations()`, and wet calls the first. The two mocked are the two that fetch HYDAT, or the two wet used to make. Nothing breaks, since `wet_hydat()` makes no call at all; a reader would take the mock as covering every way to ECCC.
  - **Rule:** code-check-r.md "A fetcher's test helper must make the network fail, not just mock the reader"
- **[severity: fragile]** planning/active/findings.md:75 — "One request reached ECCC while this was built" is contradicted by its own explanation, which has one read of the index and a next request answered 403: two at least. tidyhydat 1.0.1's `hy_remote()` by itself asks for the index page twice (a connection check, then the read). It matters because this is the public record of how often a publisher who asks scripts to stay away was asked. Say at least two requests, the last one refused.
  - **Rule:** none
- **[severity: fragile]** planning/active/findings.md:65, planning/active/task_plan.md:13 and :46, planning/active/progress.md:6 — three statements of the record, in four places, that the code does not bear out. (a) "`wet_hydat()` is the only caller of its three download helpers": at 8f31e28b `wet_hydat_download()` is called by `wet_hydat_fetch()` and not by `wet_hydat()`; what holds is that nothing outside `R/wet_hydat.R` called them. (b) "the cached, wrong-release, truncated and malformed-argument tests stay as they are": each lost its network mock, the cached one was renamed and gained a call, and the truncated one was rewritten over a shared helper. (c) "Everything that now asks `identical(<address>, <default>)` asks it", and in progress.md "every comparison with a default goes through it": three tests of the default itself (test-wet_catalog.R:363, :364, :393) still compare directly, rightly, as task_plan.md:33 says.
  - **Rule:** code-check.md "Documentation Staleness"

No defect was found in the package's code, the publish scripts or the moved defaults.

## Checked, no finding

- The changes since 2f020cb1, as code: the walk over a publish script's calls, the `_problems/` filter, and the three reworded comments. The control for finding 1, a `wet_catalog()` call moved to a default, fails the test.
- Every address read or written in the four publish scripts and their libraries: all at the bucket.
- The four live manifests at both addresses, one part of each tree and one per-year file: equal ETags, and passed to the bucket each time at the readers' address. Every file was not verified again.
- Added lines searched for home-directory paths, loopback addresses, ports, cloud account numbers, access keys and host labels: none.
- Run: `test-catalog_address.R`, `test-wet_hydat.R`, `test-wet_catalog.R`, `test-wet_pcic_years.R`, `test-publish_own.R`, `test-vignette_data.R` and `test-wet_segment_traits.R`: no failure, and one block of warnings, the known one. The whole suite, `R CMD check`, lintr and the article's render were not run. No request was made to ECCC.
