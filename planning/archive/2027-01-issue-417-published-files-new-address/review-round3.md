# Review round 3 (#417)

Reviewed 8f31e28b..4255177f on 2027-01-02.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 headings under "Mechanisms" (table rows skipped; the longest paragraphs of the first five read to their first 900 characters, the last of "Written data outlives the fix" in part, and "Serialization loses meaning silently" and "One fact derived twice" by their headings and index lines only), and "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "\"Public bucket\" ≠ listable: GetObject vs ListBucket". 22 of 39 headings not read.
- `code-check-r.md`: "testthat's failure snapshots land in `tests/` and ride in on `git add -A`", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "A fetcher's test helper must make the network fail, not just mock the reader", "A `function(...)` mock hides arguments the real callee no longer accepts", "`expect_false(identical(x, y))` cannot fail when the two are different types". 137 of 145 not read.
- `code-check-shell.md`, `code-check-spatial.md`: headings only; the diff has no shell script and no spatial call. None of their sections read.
- When the review started, the list of changed files and two of the checklist files were missing or empty, and the index was short; all were read after they arrived, within a minute.

## The mechanism behind the earlier findings

The shared assumption: a sentence (a comment, a test's title, a reason in a list, a line of `CLAUDE.md`) is taken as true because the code beside it was written with that intention, when the code covers a smaller set, or a different one. Round 1's three findings are this. Round 2's is the same one turned round: the scan covered a larger set than its author had in mind.

Every place it reaches in this diff, each held to the code:

| place | says | holds |
|---|---|---|
| `tests/testthat/test-catalog_address.R:3-4` | which tests run where | no: finding 2 |
| `tests/testthat/test-catalog_address.R:12` | what the publish scripts do | no: finding 1 |
| `tests/testthat/test-catalog_address.R`, the scan's title and comments | direct arguments, `_problems/` left out | yes |
| `tests/testthat/test-wet_hydat.R:73` | what the made-up file holds | no: finding 4 |
| `tests/testthat/test-wet_hydat.R`, the other comments and titles | no network, the page damaged, what the default misses | yes |
| `planning/active/task_plan.md:15`, `:49` | why `R/wet_hydat.R` is on the list | no: finding 3 |
| `scripts/discharge_publish_own.R`, `tests/testthat/test-publish_own.R` | the same, as round 1 left it | yes |
| `R/wet_hydat.R`, its header and message | what each call checks and what the full check adds | yes |
| `R/wet_catalog.R`, `R/wet_pcic_years.R`, `?wet_catalog` | the two addresses, what the options take | yes |
| `scripts/discharge_publish_lib.R`, `scripts/air_publish_lib.R` | what is live and the check after an upload are read at the bucket | yes, in all four publish scripts |
| `CLAUDE.md`, "Published by wet" and the HYDAT lines | which report names which address; what the test refuses | yes |
| `research/discharge_publish.md`, `research/pcic_scenarios.md`, `research/README.md`, `NEWS.md`, the article | the addresses, counts and dates | yes, against `findings.md` and the tracked reports |
| `tests/testthat/helper-hydat.R` | skips on a missing release, stops on a wrong one | yes |
| `planning/active/findings.md` | where the defaults are compared, which code lists name `R/wet_hydat.R`, which reports name the bucket, 16 planted defects | yes |

## Findings

- **[severity: fragile]** tests/testthat/test-catalog_address.R:12 — the title "every publish script uploads to and checks the bucket itself, at wet's own tree" says more than the test sees. It reads four library files and evaluates the lines that set `<k>_bucket`, `<k>_id` and `<k>_url`. It opens none of the four publish scripts, so it cannot say which address they check an upload at. Reproduced in a scratch copy: with `scripts/air_publish.R:123` changed from `wet_catalog(air_url)` to `wet_catalog(tree = "air_temperature")`, so that the check after an upload reads the readers' address, all 8 expectations of this test pass, and so do the other two tests of the file and every test of `test-air_publish_lib.R`. That is the one thing decision 2 of the plan rests on ("That check then does not depend on a setting held outside this repo"), and a later author who trusts the title would believe it is held. The four scripts are right today; only the promise is wrong. Say what is held: each publish library's address is the bucket's own, and names wet's tree. Not one of the places earlier rounds changed: round 1 reworded the other test's title in this file.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** tests/testthat/test-catalog_address.R:3-4 — "`scripts/` is not shipped to R CMD check, so these run under `devtools::test()` only" is false for one of the file's three tests. "the search finds a comparison planted in a script or an article" (line 104) never calls `source_root()`, so it has no skip. Run from a folder with no `scripts/` above it, as in `R CMD check`: the first two skip, and the third runs its 11 expectations. It passes there, so nothing breaks; the sentence misleads whoever reads a failure of it in the hosted check. Say the first two.
  - **Rule:** code-check-r.md "A `skip_if_not()` skips only its own `test_that()` block"
- **[severity: fragile]** planning/active/task_plan.md:15 (and :49) — the claim round 1 found false in `scripts/discharge_publish_own.R` and `tests/testthat/test-publish_own.R` is still stated here: "how a missing file gets there changes no value read from it", and the two fit scripts "read the release named whichever way the file arrived". Round 1 showed the opposite on a made-up file: one damaged by the way it got there passes the check on every call and gives another sum. The fix reworded the two code comments and left both lines of the plan, which is published and is moved to the archive as the record of why the file is on the list. Decision 5 also says the entry "holds only while the function returns a path and refuses a file of another release, and its comment says so", and the comment now names a file cut short and the full check as well. This is a place the round 1 fix did not reach, not a defect inside it.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** tests/testthat/test-wet_hydat.R:73 — "a HYDAT of many pages: its VERSION, and a table with an index" is false: `paged_file()` writes `BIG` with `DBI::dbWriteTable()` and makes no index. `sqlite_master` of a file made by the same call lists one table and nothing else. It matters a little here, because the test that uses it is about what SQLite's `quick_check` finds, and a reader could take it as tried on an index, which that check does not compare with its table. Drop "with an index".
  - **Rule:** none

No defect was found in the package's code, the publish scripts or the moved defaults.

## Checked, no finding

- Every `wet_catalog()` call in `scripts/` and `data-raw/`: each publish script reads what is live, and verifies, at its own library's address; the rest read at the default or the option. `wet_db_load()` only records the address. In those folders no comparison of a manifest's address is left outside `wet_catalog_same()` but one between two addresses read in one run (`scripts/segment_group.R:546`).
- `wet_hydat()`: no caller of the three removed helpers; the message with and without another cache; a missing release is the only skip, and a damaged or wrong file is an error. Nothing in `R/`, `scripts/`, `data-raw/`, `README.md`, `research/` or `CLAUDE.md` still says wet downloads HYDAT; the older `NEWS.md` entry is a dated record.
- The 13 changed files under `R/` and `scripts/` are all in `publish_own`.
- Round 2's fix: the scan leaves `_problems/` out and still reads the files it names.
- Added lines searched for home-directory paths, loopback addresses, ports, cloud account numbers and access keys: none.
- Run: `test-catalog_address.R`, `test-wet_hydat.R`, `test-publish_own.R`, `test-wet_pcic_years.R`, `test-publish_report_live.R` and `test-wet_catalog.R`: no failure, and one warning, the known one. The whole suite, `R CMD check` and the article's render were not run, and the delivery network's setting and the live files were not read again. No request was made to ECCC.

index, diff and changed files read from file
