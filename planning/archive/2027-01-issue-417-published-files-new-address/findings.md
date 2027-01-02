# Findings — Backlog move 57: The published files at their new address, and where a new HYDAT release comes from (#417)

## Measured while planning (2027-01-01, 16:28 to 16:45 UTC)

**The new address keeps no copy of anything.**

- Its one behaviour uses the managed cache policy "CachingDisabled": minimum, default and maximum time to live are all 0. Its one origin is the bucket, compression is off, and GET, HEAD and OPTIONS are allowed over HTTPS only.
- Three range reads in a row of one part of each of the four trees, and three whole reads of three of those parts, each answered `x-cache: Miss`, with the bucket's ETag; the whole reads gave the manifest's md5. One PCIC year file, read twice by range, the same.
- The manifests carry `Cache-Control: no-cache`; the parts carry no cache header at either address.
- A receipt asked for with `Accept-Encoding: gzip, br` came back uncompressed with its plain ETag, so `wet_catalog_verify()`'s comparison of ETag and md5 holds.

How each was read, with the account the uploads use:

```bash
aws cloudfront list-distributions --query "DistributionList.Items[?contains(Aliases.Items || \`[]\`, 'fresh-bc.data.a11s.one')].DefaultCacheBehavior.CachePolicyId"
aws cloudfront get-cache-policy --id <that id> --query 'CachePolicy.CachePolicyConfig.[Name,DefaultTTL,MaxTTL,MinTTL]'
curl -A wet -s -r 0-99 -D - -o /dev/null https://fresh-bc.data.a11s.one/<tree>/<part key> | grep -iE '^(HTTP|etag|x-cache|age)'
```

No part was overwritten to try it: this rests on the setting. Requests that arrive together can share one answer, and an error answer can be kept for some seconds, so the claim is that no copy is kept between requests.

Read again on 2027-01-02 at 13:40 UTC, before the default moved: the same policy, "Managed-CachingDisabled", its three times to live 0, and three range reads in a row of the first part of each of the four trees, all twelve `x-cache: Miss` with the manifest's md5 as their ETag.

**wet's readers work there**, with the four options set to the new address:

| tree | parts | files verified | parts digest | time |
|---|---|---|---|---|
| `discharge` | 512 | 760 of 760 | `1ae9e6578a21b2d680434107c9f72024` | 37.9 s |
| `air_temperature` | 322 | 323 of 323 | `5d56e3b1b68c172b8528c44e2063d323` | 13.8 s |
| `catchment` | 246 | 247 of 247 | `9e1dbd86c6d8a9e4d032401185249c1e` | 11 s |
| `discharge_scenario` | 14 | 15 of 15 | `4f88e376ab5cdfda8d2044c4e1d20103` | 0.6 s |

`wet_segment_monthly(NULL, 17076630, groups = "BULK")` returned its rows through duckdb.

A first probe asked for a part without its tree's prefix and got 403: manifest keys are relative to the tree.

## After the defaults moved (2027-01-02, 14:02 to 14:05 UTC, from the branch installed in a scratch library, no option set)

Every file of the four trees verified at the new address (size and ETag against the manifest), the digests those of the table above. Times are on a busy machine.

| tree | files verified | time | read, and compared with the same read at the bucket's address |
|---|---|---|---|
| `discharge` | 760 of 760 | 101 s | `wet_segment_monthly()` 26 rows, `wet_segment_daily()` 730 rows: identical |
| `air_temperature` | 323 of 323 | 58 s | `wet_air_daily()` 31 days: identical |
| `catchment` | 247 of 247 | 44 s | `wet_segment_traits()` 1 segment, 17 values: identical |
| `discharge_scenario` | 15 of 15 | 3 s | `wet_segment_monthly(scenario = "rcp45")` 13 rows: identical |

One PCIC year (1960) answers a HEAD at both addresses with the same size, 147,013,079 bytes, and the same ETag.

The article's three anonymous recipes (`read`, `read-daily`, `read-group`) ran as written, in 11, 3 and 6 s. Its render before and after differs in one piece of text of 721 and one link of 181, both the manifest's address.

**A live test fails on main too, for another reason.** `test-wet_station_daily.R`'s Buck Creek test asks the real-time feed for the days from the archive's last day to yesterday; the archive's January update already reaches yesterday, so the range is empty and the request stops ("start_date is after end_date"). It is skipped in the hosted checks.

## Where the defaults are compared (read at 8f31e28b)

- Publish side, held to the default: `scripts/discharge_publish_lib.R:9`, `scripts/air_publish_lib.R:12`; by test, `test-scenario_publish_lib.R:84` and `test-wet_segment_traits.R:72`.
- "Is this the live build": `scripts/segment_group.R:79` and `:545`, `scripts/segment_lut_area.R:57`, `scripts/wb_run_published.R:60`, `scripts/vignette_data_lib.R:69`.
- Stored addresses: `vignettes/segment-discharge.Rmd:52` and `:61`, `test-vignette_data.R:75` and `:182`. The article prints the stored one at `:1043`.
- `test-publish_report_live.R:108` expects the default in a line the publish library writes.
- `scripts/segment_point_trees.R` reads both trees at the publish libraries' addresses, and `scripts/discharge_network_join.R` prints a loaded table's comment; neither compares.
- Tracked reports that name the bucket's address, left as they are: the air, scenario, discharge and catchment publish reports, three `segment_group` reports and the network join's.

## HYDAT

- Nothing but `wet_hydat()` reaches its three download helpers. `scripts/wb_output.R` reaches it for the river mouths it sets beside HYDAT in its report, `scripts/wb_stations.R` for the stations file, and `scripts/wb_shape_daily.R:144` for the daily shape.
- A downloaded release gets SQLite's `quick_check` before it lands in the cache; a file put there by hand gets the page count and `VERSION` alone. `quick_check` on the 2026-07-17 file took 33 s (2027-01-01).
- `tidyhydat::download_hydat()` unzips the file and copies whatever `.sqlite3` it holds to `Hydat.sqlite3`.
- No report's code list but those of `scripts/temp_flow_lib.R` and `scripts/temp_trait_candidates_lib.R` names `R/wet_hydat.R`.
- The 2026-10-19 release was downloaded by hand for move 53, and is backed up.
- The publisher's former page on canada.ca for the national archive answers with its 404 page (2027-01-01), so the message names the download page.

## wet_hydat() after the change (2027-01-02)

- On the 2026-07-17 file in the cache (1.3 GB), the full check took 40 s and the check on every call 0.2 s; both pass.
- **The old code reached ECCC while this was built.** One of the new tests of the message was run against it first, to see it fail, without standing in for the download: it asked for ECCC's index, and the call ended in HTTP 403. No file was downloaded, and the code that did it is gone.

## After the flow tables' upload (2027-01-02, 16:34 UTC)

Move 53's upload ended at 15:52 UTC, the manifest's own time. 42 minutes later the two addresses gave one manifest (build e482b727, parts digest `fad0752471d0bd5c933b0f5a55744492`), and the 303 of 512 parts that differ from the build read from 14:02 to 14:05 all matched the new manifest at the new address by size and ETag. The smallest of them, downloaded there, has the new md5, not the earlier one, and the same ETag at both addresses. So an overwritten part is not answered from an old copy.

## Checks on the branch (2027-01-02)

- **Whole suite**, on a frozen copy at 35673927: 7,238 expectations pass, and one test errors, the live Buck Creek one that errors on main too (#430).
- **`devtools::check()`** on the same copy: that test, and one note on example lines over 100 characters in three help pages this branch does not touch.
- **Planted defects:** 25, each in a copy of its own, each failing a test: eight comparisons put back to `identical()` or `expect_identical()`, each of the five defaults left on the bucket, two publish addresses moved off it, eight ways for a publish script to take the live tree's address from a default, an option or the readers' address, one that sets such an option, and the HYDAT message without its page.

## Move 53, building beside this (read at a400bbd7)

It edits `scripts/discharge_publish_own.R`, `tests/testthat/helper-hydat.R`, `CLAUDE.md`, `NEWS.md` and `research/README.md`, which this move edits too, and none of the five files with a default. Its tables are built and its BUILD and upload are still to come, from its own branch, with no merge of `main` in between. So either may merge first, as long as it has uploaded before it takes this in.

## Issue context

**If we do it:** reading the published trees costs their publisher nothing up to 1 TB a month, and a new HYDAT release is fetched in a way we have decided on. **If we never do:** each full download of the flow tree is billed, and each new release fails partway or is taken from a folder scripts are asked to leave alone.

Order: `planning/backlog.md`, move 57. Run `/planning-init <this issue>`: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 57, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

**Waits on:** no other move.

## Batch 71: The published files read at their new address

**Why here:** five defaults and what is held to them; a publish must go on checking the bucket itself

#409 points wet's five default addresses at `https://fresh-bc.data.a11s.one/`, where the same files are served with a free monthly
allowance. Keys, sizes and ETags are the bucket's: read on 2027-01-01 for the four manifests, each answering a range request. The
bucket's own address keeps working, and each option still takes it.

What the change meets, read for this pass.

- **The publish scripts use the same constants to check an upload.** `scripts/discharge_publish_lib.R` and
  `scripts/air_publish_lib.R` stop unless their address is wet's default, and tests hold the catchment and scenario ones to it. Each
  script asks that address which parts are live already, and verifies the upload there. A part is overwritten in place and carries no
  cache header, so a copy kept by the network between could answer for the old bytes. Three requests for one part on 2027-01-01
  were each passed to the bucket, which does not show what happens after an overwrite. So the publish libraries keep the bucket's address, and
  what holds them to wet's default is rewritten to say that the two name one tree.
- **How long a part is kept is measured before the default moves.** A reader just after an upload could get a new manifest beside an old
  part, and the segment readers do not check parts. Move 53's upload overwrites the flow tables' parts, so the default also waits until that
  upload is done, or until the measurement shows nothing is kept. If a part is kept, the default does not move until parts carry a
  cache header or the copies are cleared after each upload.
- **Stored addresses.** `segment_values.rds`, `segment_map.rds` and `monthly_values.rds` hold the bucket's address, and
  `tests/testthat/test-vignette_data.R` and two checks in `vignettes/segment-discharge.Rmd` compare it with the default. `scripts/segment_group.R`,
  `scripts/segment_lut_area.R`, `scripts/wb_run_published.R` and `scripts/vignette_data_lib.R` ask whether the live build is being read by the
  same comparison, so they would refuse, or file their report as a local tree's, for someone who sets the option to the bucket. One internal comparison that
  takes either address as the same source serves all of them, and no bundle is rebuilt for this.
- **Tracked reports stay as they are.** They name the bucket's address, and the guard that reads the publish report's line takes any
  address in it. `tests/testthat/test-publish_report_live.R` expects wet's default there, so its expected line takes the publish one.
- **Code lists.** `R/wet_catalog.R` is in the air, catchment and scenario trees' lists, and each of the other four files
  in at least one, so each tree is built again before its next upload. None of these three is waiting to be uploaded. The five files are all on
  the discharge build's list of files that no flow table reads.
- **A move that is building may hold an older copy.** Move 53 uploads from its own branch. Its publish report will name the bucket's
  address, which the comparison above accepts.

A table loaded by `wet_db_load()` after this names the new address in its comment. The one program known to compare that comment
has taken both since 2026-12-31 (#409). The release note says the default is new and the old address still works. Members: #409.

**Touches:** `R/wet_catalog.R`, `R/wet_segment_monthly.R`, `R/wet_air_daily.R`, `R/wet_segment_traits.R`, `R/wet_pcic_years.R`, `man/wet_catalog.Rd`, `scripts/discharge_publish_lib.R`, `scripts/air_publish_lib.R`, `scripts/segment_group.R`, `scripts/segment_lut_area.R`, `scripts/wb_run_published.R`, `scripts/vignette_data_lib.R`, `tests/testthat/test-wet_pcic_years.R`, `tests/testthat/test-wet_segment_traits.R`, `tests/testthat/test-scenario_publish_lib.R`, `tests/testthat/test-wet_catalog.R`, `tests/testthat/test-vignette_data.R`, `tests/testthat/test-publish_report_live.R`, `vignettes/segment-discharge.Rmd`, `research/discharge_publish.md`, `research/pcic_scenarios.md`, `research/README.md`, `CLAUDE.md`; only if parts are kept and take a cache header, `scripts/discharge_publish.R`, `scripts/air_publish.R`, `scripts/segment_traits.R`, `scripts/scenario_publish.R`

Gate (the owner's), only if the measurement shows that parts are kept:

- May the default move with a remedy in place, or does it stay on the bucket? Without one, a read just after an upload can mix old and new files. A move
  is undone by pointing the default back.

**Gate:** the owner's, only if an uploaded part is still answered from an old copy: the default moves with a remedy, or stays

| issue | title |
|---|---|
| #409 | Read the published fresh-bc files at their new address, fresh-bc.data.a11s.one |

## Batch 72: Where a new HYDAT release comes from

**Why here:** like batch 71 it changes where wet fetches a published file from, and it is too small for a move of its own

#405: `wet_hydat()` fetches a missing release by script from a folder the host's `robots.txt` asks every agent to leave alone, in about six requests, and on
2026-12-29 that was refused twice. One plain request on 2026-12-31 was served. Every release wet pins has a backup, so only the
first fetch of a new one is affected.

- **Stopping the download** leaves the checks as they are: the file is whole, and its `VERSION` is the release asked for. The error names
  the file, the page to get it from and the cache path. The helpers that reach ECCC go, and with them the message that says which
  release it serves now.
- **Keeping one request** means wet's own request for the named file, since tidyhydat's function reads the index again. A release
  ECCC no longer serves then shows as a missing file.
- **Tests skip on one class of error** (`tests/testthat/helper-hydat.R`), which either answer keeps; its comment says a release still served is downloaded.
- **`R/wet_hydat.R` is not on the discharge build's list of files that no flow table reads,** so a publish build over tables made before the edit
  refuses. The list's test refuses the file as it stands, because `scripts/wb_output.R` and `scripts/wb_stations.R` open HYDAT through it. Either
  `own_reached` and `fit_reached` in `tests/testthat/test-publish_own.R` both gain it, one with the reason an edit moves no table and the
  other with the reason it changes neither the run nor the fit, or the tables are made again before the next build. Move 53 does not meet this while its branch takes no merge between its tables and its upload.
- **No report goes out of date by this.** The file is in the code lists of `scripts/temp_flow_lib.R` and
  `scripts/temp_trait_candidates_lib.R`, as files of batch 71 are. The reports made under those lists, `data/checks/temp_holdout_sensitivity.txt`
  among them, already name earlier code than main's (read 2027-01-01), and none is made again for this.

Found by move 53, so it joins a move other than that one. Members: #405.

**Touches:** `R/wet_hydat.R`, `tests/testthat/test-wet_hydat.R`, `tests/testthat/helper-hydat.R`, `tests/testthat/test-publish_own.R`, `scripts/discharge_publish_own.R`, `CLAUDE.md`

Gate (the owner's):

- Does wet stop downloading HYDAT, so that a person fetches each new release in a browser and wet checks it? Or does it keep one request
  for the file, sent when a person asks for a release, from a folder the publisher asks scripts not to read? Stopping costs a few
  minutes at each new release. Either can be changed later.

| issue | title |
|---|---|
| #405 | wet_hydat() downloads new releases from a folder ECCC's robots.txt disallows, and gets HTTP 403 |

