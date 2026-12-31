# Review round 7: the report and the published texts, by enumeration (#406)

## Checklist read
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen headings under "Mechanisms", table rows skipped; and "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present" and ""Public bucket" ≠ listable: GetObject vs ListBucket". The other 22 not read.
- `code-check-shell.md`: "`aws s3 cp` cannot tell a missing key from a missing bucket" and "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count"; the other 77 not read (the delta has no shell).
- `code-check-r.md`: "`identical()` on two reader results tests the reader, not the file"; the other 141 not read (the delta has no R).
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's" and "Test HTTP range support by a 206, not by `Accept-Ranges`"; the other 101 not read.
- Index, diff and changed files read from file.

## Findings
- **[severity: fragile]** research/pcic_scenarios.md:108 — "Every file was checked through an anonymous read of it." No file was read in that check. PUBLISH verifies with `wet_catalog_verify()`, which for a URL sends an anonymous HEAD and compares the size and the ETag with the manifest (`R/wet_catalog.R:441-449`; its help page says "Nothing is downloaded"). The check is sound, since each part went up as a single PUT and its ETag is its md5, but the sentence tells a reader that 5.71 GB was fetched back anonymously. The same sentence in `research/discharge_publish.md:7` says the check went through an anonymous read of the public *manifest*, which is what happened. Say: every file's size and md5 were checked against the manifest by anonymous requests.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** research/discharge_publish.md:98 — "Bucket versioning is suspended, so an overwrite is final and a republish replaces bytes rather than adding storage". This is no longer true. All four trees' live manifests answer an anonymous HEAD with a non-null `x-amz-version-id` (last modified 2026-12-15, 12-25, 12-27 and 12-31), which S3 gives only to an object written while versioning is enabled; a suspended bucket writes the version `null`. So a republish keeps the replaced bytes until something expires them, and an overwrite is not final. The line is older than this delta (2026-10-24), but the delta's new header entry says the bucket's access was verified on 2026-12-31, and this bullet sits two below the Access bullet it changed. Whoever plans the next republish reads the wrong storage cost and the wrong answer on recovery. A second copy is in the header comment of `scripts/discharge_publish.R:31` ("The bucket has no versioning: an overwrite is final"); correcting that file changes code the discharge build is held to, so it can wait for that tree's next build.
  - **Rule:** code-check.md "Documentation Staleness"

No false number, no stale "not published" and no private text was found. Kinds searched for in the added lines: home and scratch paths, host names, network and tunnel details, credentials, private repository names.

## Checked
The set is 70 items: 48 claims the delta wrote or changed (A), 22 other places that state a fact the delta changed (B). 68 right, 2 not (A33, B22).

### A. Claims in the delta (48)

| # | place | claim | measured against | verdict |
|---|---|---|---|---|
| 1 | CLAUDE.md:133 | the Fraser's flow per segment under RCP 4.5 and 8.5 is at `discharge_scenario/fwa/v1/` | live manifest: 200, id, 14 parts over `rcp45` and `rcp85` | right |
| 2 | CLAUDE.md:133 | anonymous GetObject only, no listing, for the new tree too | exact keys 200; the listing request 403 | right |
| 3 | CLAUDE.md:133 | opening a tree's prefix is a policy change made outside this repo | no policy code here; `scripts/scenario_publish.R` header | right |
| 4 | NEWS.md:3 | the flows are published at that address | live manifest and 14 HEADs | right |
| 5 | README.md:10 | for the Fraser, what each month's flow could become through this century is published | months 0 to 12, periods to 2099, live | right |
| 6 | README.md:10 | six climate models, two emissions pathways | parts: six models and `ensemble` under each of two | right |
| 7 | report: head | wet commit f758cece, crate 0.29.0, fwapg 5d50cc1 | live manifest's provenance; the schema file answers 200 at crate v0.29.0 | right |
| 8 | report: head | tree, lookup, segments, polygons md5s | the scenario report's four lines, and the manifest's | right |
| 9 | report: head | 48 accumulations and their md5 | 12 runs by 4 periods in the scenario report; md5 in the manifest | right |
| 10 | report: Segments | 1,012,101; 12,248 off line; 102 without a value | the scenario report (1,011,999 with a value) | right |
| 11 | report: Segments | 999,751 published in 69 watershed groups | own query: distinct segments and groups, every part | right |
| 12 | report: Segments | 11,806 over the main-flow tree's area | own query: `area_source` 11,806 and 987,945 | right |
| 13 | report: Parts | 727,818,728 rows; 51,987,052 a part | 999,751 × 13 × 4 × 14; the manifest's rows summed | right |
| 14 | report: Parts | 14 lines of key, rows, bytes, md5 | each line equal to the manifest's; the local files' md5s; the live size and ETag by HEAD | right, 14 of 14 |
| 15 | report: models read back | the 11 checks' compared counts | 12 × 51,987,052 = 623,844,624; × 12/13 = 575,856,576; × 1/13 = 47,988,048 | right |
| 16 | report: models read back | differing 0 on each | build 2 and build 3 reports, byte-identical | right |
| 17 | report: ensemble read back | the 9 checks' counts, differing 0 | 2 × 51,987,052 = 103,974,104; the build reports; the default on every ensemble year row and on no model's, own query | right |
| 18 | report: readers | 438, 584 and 292 compared; 73 gauges in 43 groups | 73 × 6, 73 × 4 × 2, 73 × 4; the build reports | right |
| 19 | report: readers | 3,999,004 annual default rows loaded | 999,751 × 4; own query's count | right |
| 20 | report: tree | parts md5 4f88e376… | `wet_catalog_digest()` of the local and the live catalogue, both equal | right |
| 21 | report: live build | 14 of 14 here, 14 published, build f758cece, live md5 | live manifest, byte-identical to the local one | right |
| 22 | report: whole | what was uploaded is what the report describes | it differs from build 3's report in the live-build line alone | right |
| 23 | research/README.md:9 | the tree they are published in, with its counts, its edge and its checks | the section holds each | right |
| 24 | pcic_scenarios.md:3 | the tree's section verified against the build and the live tree, 2026-12-31 | the section, and rows 30 to 41 | right but for row 33 |
| 25 | pcic_scenarios.md:3 | the report made twice at f758cece, byte-identical, before the upload | `data/logs/406/build_2_report.txt` and `build_3_report.txt` equal, 03:50 and 06:05; the upload began 06:29 | right |
| 26 | pcic_scenarios.md:3 | run logs in `data/logs/406/` | present | right |
| 27 | pcic_scenarios.md:3 | status: built, checked and published; the rest not built | live tree; #399 open in the text | right |
| 28 | pcic_scenarios.md:12 | 1981–2010 and three later periods, for each model and the six together | own query: four periods in every part, six models and `ensemble` | right |
| 29 | pcic_scenarios.md:76 | the per-segment table is the published tree | live tree | right |
| 30 | pcic_scenarios.md:108 | published 2026-12-31, from f758cece with crate 0.29.0 | live manifest, last modified 13:40 UTC | right |
| 31 | pcic_scenarios.md:108 | 14 parts, 5.71 GB, the digest | bytes sum to 5,714,196,805 | right |
| 32 | pcic_scenarios.md:108 | no listing; a missing file answers 403 | a listing, a missing key and the bare prefix each 403 | right |
| 33 | pcic_scenarios.md:108 | every file checked through an anonymous read of it | `R/wet_catalog.R:432-454`, `data/logs/406/publish.log` | **not so: a HEAD of each (finding 1)** |
| 34 | pcic_scenarios.md, form table | "(below)" points to the medians | "Two medians" follows | right |
| 35 | Two medians | the ensemble's difference is not the median of the models' changes, which the table of changes uses | the scenario report's definition ("the six models' median change") | right |
| 36 | Two medians | over 999,751 segments | own query, each with six models and the ensemble, no zero base | right |
| 37 | Two medians | median difference 1.9 and 2.4 points | own query: 1.934, 2.442 | right |
| 38 | Two medians | more than 5.9 and 8.4 at one segment in twenty | own query, 95th percentile: 5.865, 8.431 | right |
| 39 | Two medians | 20 and 24 at most | own query: 20.42, 23.87 | right |
| 40 | Two medians | opposite signs at 34,618 and 23,118 | own query: the same, with no zero change | right |
| 41 | Two medians | for a change, read the models and take the median last | the reader's help page and the manifest's description | right |
| 42 | discharge_publish.md:3 | "Scenarios: a tree of their own" verified 2026-12-31 | the heading exists; its claims hold on the live tree | right |
| 43 | discharge_publish.md:3 | the keys' values verified 2026-12-31 | live keys: `rcp45`, `rcp85`, `ensemble`, `pcic_gridded` | right |
| 44 | discharge_publish.md:3 | the bucket's access verified 2026-12-31 | exact keys 200, listing 403 (the bullet two below it is B22) | right |
| 45 | discharge_publish.md:3 | #398 among the issues | the section it names | right |
| 46 | discharge_publish.md:90 | published on 2026-12-31 | live manifest | right |
| 47 | discharge_publish.md:96 | anonymous GetObject on `discharge/*` and `discharge_scenario/*` | both manifests and receipts answer unsigned GETs | right |
| 48 | discharge_publish.md:96 | no `s3:ListBucket` | listing 403 | right |

### B. Other places that state a changed fact (22)

| # | place | what it says | verdict |
|---|---|---|---|
| 1 | CLAUDE.md:29 | `scripts/scenario_output.R` writes no per-segment table; `scripts/scenario_publish.R` stores them | right |
| 2 | CLAUDE.md:30 | the publishing script, its tree, readers and report | right |
| 3 | CLAUDE.md:63 | the four names `wet_catalog(tree =)` takes | right |
| 4 | CLAUDE.md:121 | the Fraser built and stored; the routed rest is #399 | right |
| 5 | NEWS.md:15 | 0.17.1: "not published yet" | history of a released version, stays |
| 6 | README.md, the rest | nothing on scenarios or on how many trees there are | right |
| 7 | DESCRIPTION | flow "published openly per stream segment from two sources" | right of the historical flow; claims no total |
| 8 | R/wet_catalog.R:4-19 and its help page | wet publishes four trees, read anonymously, and where each is | right: all four manifests answer 200 unsigned |
| 9 | R/wet_segment_monthly.R:47-73, 143-146 and its help page | the scenario tree, its address, models and periods | right |
| 10 | R/wet_db_load.R:38-47 and its help page | one part a model; a pathway about 364 million rows, the default about 52 million | right (363,909,364 and 51,987,052) |
| 11 | inst/receipt/discharge_scenario_fwa_v1.yaml | the receipt's tree and address | right |
| 12 | research/README.md:22 | the published discharge, and why pathways are a tree of their own | right |
| 13 | research/README.md:21, research/catchment_traits_segments.md, research/air_temperature_segments.md, scripts/segment_point_trees.R | "the two published trees'" points | right: names the air and catchment pair, not a total |
| 14 | research/temperature_network_model.md:43 | "Three trees show the shape", each named | right: examples, not a total |
| 15 | research/discharge_publish.md:5-19 | what the `discharge` tree holds: `historical` alone | right |
| 16 | research/discharge_publish.md:63-77 | keys, values, periods and `pick` in the scenario tree | right |
| 17 | research/discharge_publish.md:84 | projections as partitions of the historical tree were planned; none was published | right |
| 18 | research/discharge_publish.md:225 | the policy as read on 2026-10-12, and `discharge/*` added the next day | right: dated evidence, no claim on today |
| 19 | research/water_balance_method.md:282, research/pcic_channel_scale.md:18-24, 90-94 | no CMIP6 run is built; what the scenarios build on | right: about the CMIP6 runs |
| 20 | scripts/scenario_output.R:3, scripts/scenario_output_lib.R:24, data/checks/scenario_output_20260717.txt | nothing is published there, no per-segment table is written there | right: what that script does and its own report |
| 21 | scripts/scenario_publish.R:25-30, vignettes/, tests/, data-raw/, _pkgdown.yml | the script's own upload and its need of an open prefix; the others say nothing of the tree's publication | right |
| 22 | research/discharge_publish.md:98, with scripts/discharge_publish.R:31 | versioning suspended, an overwrite final | **stale (finding 2)** |
