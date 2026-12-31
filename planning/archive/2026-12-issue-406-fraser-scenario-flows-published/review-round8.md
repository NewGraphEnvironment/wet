# Review round 8: round 7's two corrections, by enumeration (#406)

## Checklist read
- `code-check-python.md`: in full.
- `code-check.md`: "A proxy is not the property" (its prose), "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present" (its opening) and ""Public bucket" ≠ listable: GetObject vs ListBucket"; the other headings not read (39 of the file's 43 heading lines).
- `code-check-shell.md`: "`aws s3 cp` cannot tell a missing key from a missing bucket" and "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count"; the other 77 not read (the delta has no shell).
- `code-check-r.md`: none read in full text, its index lines only; 142 not read (the delta has no R).
- `code-check-spatial.md`: "Test HTTP range support by a 206, not by `Accept-Ranges`"; the other 102 not read.
- Index, diff and changed files read from file.

## Findings
- **[severity: fragile]** research/discharge_publish.md:98 — "A bucket lifecycle rule moves objects to Standard-IA after 30 days, whose 30-day minimum bills an IA part overwritten early for its remaining days." This sentence depends on the fact round 7 corrected, and was left as it stood when an overwrite destroyed the old bytes. With versioning on, an overwrite removes nothing: the IA part becomes the replaced version and is kept 30 days more, as the sentences just before it now say, so it has always been in IA for at least 30 days when the lifecycle rule removes it, and the minimum's early charge never applies. What an overwritten part costs is its 30 days as a replaced version, whether it was overwritten early or late. The bullet now gives a reader planning a republish two costs, and the second is not charged. Say: a lifecycle rule moves objects to Standard-IA after 30 days; a part replaced there stays its 30 days as a replaced version, which covers that class's 30-day minimum. The first half (objects move after 30 days) is right: 51 of the discharge tree's 760 files answer as Standard-IA.
  - **Rule:** code-check.md "Documentation Staleness"

Both of round 7's corrections are themselves right. No other stale copy was found, the accepted comment aside.

## Checked
The set is 36 items: 11 claims in the two corrected passages (A) and 25 other places that state either fact or depend on it (B). 34 right, 1 not (A9), 1 stale and accepted (B17).

Read-only calls, 2026-12-31 13:47 UTC and after: the bucket's versioning and lifecycle settings; unsigned HEADs of the four trees' manifests, and of every file the two flow trees' manifests list; unsigned HEADs of each manifest by its version id.

### A. The two corrected passages (11)

| # | place | claim | measured against | verdict |
|---|---|---|---|---|
| 1 | pcic_scenarios.md:108 | every file's size and md5 were checked against the manifest | PUBLISH runs `wet_catalog_verify()` over `wet_catalog_files()`, the 14 parts and the receipt, and stops on any that fails; it compares the length and the ETag, and a single PUT under SSE-S3 has its md5 as ETag. Repeated here: 15 of 15 match | right |
| 2 | pcic_scenarios.md:108 | by anonymous requests, which download none of it | `R/wet_catalog.R:441-449`: an unsigned request with `nobody = TRUE`, a HEAD | right |
| 3 | discharge_publish.md:98 | versioning is on, read 2026-12-31 | the bucket's setting: `Enabled`; the four manifests each carry a version id | right |
| 4 | discharge_publish.md:98 | it was suspended when read on 2026-10-24 | the commit that wrote the line, f4351217, 2026-10-24 | right |
| 5 | discharge_publish.md:98 | a lifecycle rule on each published tree's prefix | one enabled rule for each of `discharge/`, `discharge_scenario/`, `air_temperature/` and `catchment/` | right, 4 of 4 |
| 6 | discharge_publish.md:98 | it removes a replaced version after 30 days | `NoncurrentDays` 30 in all four, with no number of versions kept back | right |
| 7 | discharge_publish.md:98 | a republish keeps the bytes it replaces, and their storage, for that long | follows from rows 3, 5 and 6; an unchanged part is skipped and replaces nothing | right |
| 8 | discharge_publish.md:98 | an anonymous reader gets the current version alone | unsigned HEAD by version id: 403 on all four manifests; without one, 200 | right |
| 9 | discharge_publish.md:98 | objects move to Standard-IA after 30 days, and its 30-day minimum bills a part overwritten early for its remaining days | the transition rule (30 days, every prefix) is there; the early charge needs the bytes gone within 30 days, which rows 3 and 6 rule out | **the second half stale (finding 1)** |
| 10 | discharge_publish.md:98 | every file is rebuilt from code and inputs | the publishing script builds the tree locally from both; not rerun here | right, by reading |
| 11 | discharge_publish.md:98 | the manifest records the wet commit, fit release and routed-table fingerprint | the live discharge manifest's `provenance` and its two sources' | right |

### B. Every other place that states or rests on either fact (25)

| # | place | what it says | measured against | verdict |
|---|---|---|---|---|
| 1 | discharge_publish.md:3 | the bucket's access verified 2026-12-31; its settings not re-read on 2026-11-27 | the settings' line now carries its own read date | right |
| 2 | discharge_publish.md:7 | every file was checked through an anonymous read of the public manifest | `scripts/discharge_publish.R:158-162`: the manifest is what is read | right |
| 3 | discharge_publish.md:26 | a PUBLISH uploads only parts whose live ETag is not their md5 | `scripts/discharge_publish.R:119-126` | right |
| 4 | discharge_publish.md:28 | all 760 files matched size and md5 by anonymous `wet_catalog_verify()` | the function's HEADs; 760 files in the live manifest | right |
| 5 | discharge_publish.md:47 | data are overwritten in place within a version | "version" is the schema's, in the key; the key's current object is replaced | right |
| 6 | discharge_publish.md:80 | a single PUT is what lets a part's ETag be its md5 | as row A1 | right |
| 7 | discharge_publish.md:96 | anonymous GetObject and no listing | as row A8; round 7's requests | right |
| 8 | discharge_publish.md:104 | the manifest's md5s are the ETags the check compares | `wet_catalog_verify()` | right |
| 9 | discharge_publish.md:133 | the live-build line is written from the verified manifest after an upload | the PUBLISH section's order | right |
| 10 | discharge_publish.md:225 | SSE-S3, so a single-PUT part's ETag is its md5 | the HEADs answer AES256 | right |
| 11 | discharge_publish.md:226 | all 760 files match the manifest's sizes and md5s, unsigned | repeated here: 760 of 760 | right |
| 12 | pcic_scenarios.md:3 | the tree's section verified against the live tree | rows A1 and A2 | right |
| 13 | R/wet_catalog.R:4-5 and its help page | four trees, read anonymously | four manifests answer 200 unsigned | right |
| 14 | R/wet_catalog.R:48-51 and its help page | files are overwritten in place; a read during a publish can meet a part that no longer matches | an unsigned reader gets the current object alone | right |
| 15 | R/wet_catalog.R:385-396 and its help page | overwritten in place; an anonymous HEAD, size and ETag; nothing is downloaded | the function's body | right |
| 16 | scripts/discharge_publish.R:22-28 | single PUTs, then the manifest read anonymously and every part's size and ETag checked | its PUBLISH section | right |
| 17 | scripts/discharge_publish.R:31-32 | the bucket has no versioning, an overwrite is final | row A3 | stale, accepted: left for that tree's next build, recorded in `findings.md` |
| 18 | scripts/scenario_publish.R:25-30 | single PUTs, skips, the manifest read anonymously, every file verified | its lines 97-166 | right |
| 19 | scripts/air_publish.R:20-26 | the same for the air tree | its calls at lines 98-126 | right |
| 20 | scripts/segment_traits.R:31-37 | the same for the catchment tree | its calls at lines 114-142 | right |
| 21 | scripts/temp_flow_lib.R:186 | the discharge build is overwritten in place | as B14 | right |
| 22 | tests/testthat/test-wet_catalog.R:137 | verify reads a URL part's size and ETag from an anonymous HEAD | the function's body | right |
| 23 | CLAUDE.md:63 | the upload is verified anonymously; a part whose live ETag is its md5 is skipped | as B16 | right |
| 24 | CLAUDE.md:133 | anonymous GetObject only, no listing, overwritten in place within `v1` | as B7 and B14 | right |
| 25 | NEWS.md:256 | the live-build line is rewritten once the anonymous verify passes | as B9; a released version's entry | right |

Searched and holding neither fact: README.md, `vignettes/`, `inst/receipt/`, `data-raw/` (its uploads are backups, not the published trees), `data/checks/`, and the research files on air temperature, catchment traits and the network model, which give publication dates alone. The conventions copied into CLAUDE.md are generated text and are not counted.
