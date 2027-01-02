# Review round 5 (#417)

The closing enumeration. Reviewed 6f807fde..48fec572 on 2027-01-02: what round 4's fixes changed, its sentences, the rebuilt publish-script test, and the same diff as code.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the opening part (to about 25 lines, and to about 130 of "A guard's scope, escape hatches, and remedies") of "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "One fact derived twice", "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". 29 of 39 headings not read.
- `code-check-r.md`: the opening part of "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Base name shadowing in formal args", "`paste()` with a zero-length argument returns length ONE, not zero", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`", "testthat's failure snapshots land in `tests/` and ride in on `git add -A`", "A fetcher's test helper must make the network fail, not just mock the reader" and "A `function(...)` mock hides arguments the real callee no longer accepts". 135 of 145 not read.
- `code-check-shell.md`, `code-check-spatial.md`: no heading's index line names anything this diff uses. 81 of 81 and 103 of 103 not read.
- index, diff and changed files read from file.

## Enumeration

### 1. Where the publish scripts take, build or hand on a live tree's address

Every use of the tree's address variable in the four scripts, and its definition and uses in their libraries, found by parsing the scripts and by search. Each was moved, alone, in a scratch copy, to the readers' address (wet's default by name; in a definition, the other host), and the first test of `test-catalog_address.R` run on the copy. The unedited copy passes all 24 expectations.

| # | place | what it does with the address | moved: does the test notice? |
|---|---|---|---|
| 1 | `scripts/discharge_publish.R:123` | joins the parts to it, to ask which are live | yes |
| 2 | `scripts/discharge_publish.R:136` | the same for the fit's files and the receipt | yes |
| 3 | `scripts/discharge_publish.R:158` | `wet_catalog()` after the upload | yes |
| 4 | `scripts/discharge_publish.R:164` | prints it | yes |
| 5 | `scripts/discharge_publish.R:895` | `wet_catalog()` of the live build, for the report | yes |
| 6 | `scripts/air_publish.R:62` | report line, manifest not read | yes |
| 7 | `scripts/air_publish.R:65` | report line | yes |
| 8 | `scripts/air_publish.R:102` | joins the files to it | yes |
| 9 | `scripts/air_publish.R:123` | `wet_catalog()` after the upload | yes |
| 10 | `scripts/air_publish.R:136` | prints it | yes |
| 11 | `scripts/air_publish.R:357` | `wet_catalog()` for the report | yes |
| 12 | `scripts/segment_traits.R:78` | report line, manifest not read | yes |
| 13 | `scripts/segment_traits.R:81` | report line | yes |
| 14 | `scripts/segment_traits.R:118` | joins the files to it | yes |
| 15 | `scripts/segment_traits.R:139` | `wet_catalog()` after the upload | yes |
| 16 | `scripts/segment_traits.R:152` | prints it | yes |
| 17 | `scripts/segment_traits.R:491` | `wet_catalog()` for the report | yes |
| 18 | `scripts/scenario_publish.R:83` | asks for the manifest's HTTP status | yes |
| 19 | `scripts/scenario_publish.R:85` | `wet_catalog()` for the report | yes |
| 20 | `scripts/scenario_publish.R:89` | report line, manifest not read | yes |
| 21 | `scripts/scenario_publish.R:92` | report line | yes |
| 22 | `scripts/scenario_publish.R:131` | joins the files to it | yes |
| 23 | `scripts/scenario_publish.R:152` | `wet_catalog()` after the upload | yes |
| 24 | `scripts/scenario_publish.R:164` | prints it | yes |
| 25 | `scripts/discharge_publish_lib.R:10` | makes it | yes; an error, so also yes, when it is made with `=` |
| 26 | `scripts/air_publish_lib.R:13` | makes it | yes; an error, so also yes, when it is made with `=` |
| 27 | `scripts/segment_traits_lib.R:23` | makes it | yes; an error, so also yes, when it is made with `=` |
| 28 | `scripts/scenario_publish_lib.R:18` | makes it | yes; an error, so also yes, when it is made with `=` |
| 29 | `scripts/discharge_publish_lib.R:26` | report line, written for `discharge_publish.R` | not by this test; `test-publish_report_live.R:109` fails |
| 30 | `scripts/discharge_publish_lib.R:23` | report line, manifest not read | no test fails; it names an address in a message and reads nothing |

What an edit could be written as, tried in the same way:

| # | edit | noticed? |
|---|---|---|
| 31 | a bare `wet_catalog()` | yes |
| 32 | `wet::wet_catalog(tree = "air_temperature")`, and the same without `wet::` | yes |
| 33 | `do.call("wet_catalog", list())`, and with the function itself | yes |
| 34 | `wet:::wet_catalog_tree("catchment")$manifest` | yes |
| 35 | `getOption("wet.scenario_catalog_url")`, and `options()$wet.traits_catalog_url` | yes |
| 36 | the readers' address written out, or the host swapped by `sub()` | yes |
| 37 | `wet_catalog(manifest = air_url)`, which is right | yes: refused too, loudly, and only for its spelling |
| 38 | `options(wet.traits_catalog_url = trait_url)` | **no**: an argument's name is neither a name nor a string to the walk; finding 2 |
| 39 | `catalog = cat_local` dropped from `wet_segment_traits()` (`segment_traits.R:344`, `:351`) or `wet_segment_monthly()` (`scenario_publish.R:355`) | no: the reader then starts at its own default. What is handed on there is the tree just built, not the live one, and the test's words are about the address by name and about `wet_catalog()`, so no claim is broken; a limit worth knowing |

The eight planted edits `findings.md:81` counts (the same eight replacements) were planted again: each fails this test. The `aws` calls name the bucket and no address, so they are outside the set.

### 2. Every sentence the diff wrote or changed

| # | place | claim | how checked | verdict |
|---|---|---|---|---|
| 40 | `R/wet_hydat.R:12` | every call checks the file is whole by its size | `wet_hydat_check()` runs on every return; page count times page size against the file | true |
| 41 | `R/wet_hydat.R:12-13` | and that it holds the release named | `VERSION` compared with `release` in the same call | true |
| 42 | `R/wet_hydat.R:13-14` | `integrity = TRUE` has SQLite read every page, about half a minute | `PRAGMA quick_check`; 33 s and 40 s recorded | true |
| 43 | `R/wet_hydat.R:14` | for the first use of a new file | the missing-release message gives that line, once | true |
| 44 | `R/wet_hydat.R:14-15` | it finds a broken page | the test at `test-wet_hydat.R:91`, run | true |
| 45 | `R/wet_hydat.R:15` | a changed value only the backup's md5 would show | one bit of one stored value flipped in a made-up release: the full check returns the path, the md5 differs | true |
| 46 | `test-wet_hydat.R:26` | tidyhydat's two calls that ask ECCC about or for a HYDAT | every function of tidyhydat 1.0.1 searched: only `hy_remote()` and `download_hydat()` use the HYDAT folder; `hy_src()` gets there through the second | true |
| 47 | `test-wet_hydat.R:26` | neither is made | `wet_hydat()` names neither; test passes | true |
| 48 | `test-catalog_address.R:12` | every publish script names the live tree by the bucket's own address | table 1; true of the four scripts, and held wherever a script itself names it | true |
| 49 | `test-catalog_address.R:12` | and it is wet's own tree | `wet_catalog_same()` with each tree's default | true |
| 50 | `test-catalog_address.R:20` | what the walk holds is every name and string in the code | argument names are not held: `wet.pcic_base`, in `options()` at `scenario_publish.R:55`, is not in what it returns; finding 2 | **false** |
| 51 | `test-catalog_address.R:20` | default arguments included | a default named, and one written out, in a function's arguments: both held | true |
| 52 | `test-catalog_address.R:20-21` | the arguments of every call to `wet_catalog()`, with or without its package | four calls a script, all found; any other form is caught by the count at :56 | true |
| 53 | `test-catalog_address.R:48` | the script uses that address | `%in%` names; 5, 6, 6 and 7 uses | true |
| 54 | `test-catalog_address.R:48` | it holds no default's name | 24 moves, all noticed | true |
| 55 | `test-catalog_address.R:48` | no option that overrides one | `options(wet.traits_catalog_url = ...)` added to a script passes; finding 2 | **false** |
| 56 | `test-catalog_address.R:48-49` | no address of the readers' | written out and by `sub()`, both noticed | true |
| 57 | `test-catalog_address.R:54` | `wet_catalog()` is only ever called | a handed-on name or string breaks the count | true |
| 58 | `test-catalog_address.R:54-55` | it is given that address or a tree built here, never its default or a tree's name | the arguments are held to three spellings | true |
| 59 | `findings.md:65` | nothing but `wet_hydat()` reaches its three download helpers | `git grep` at 8f31e28b: no other caller outside the file; tests only stand in for them | true |
| 60 | `findings.md:75` | two requests reached ECCC while this was built | the recorded failure and a count against stood-in answers give four; finding 1 | **false** |
| 61 | `findings.md:75` | the old code read the index, and its next request, the index again, was answered 403 | the refusal came inside the download, after a whole version check had passed; finding 1 | **false** |
| 62 | `findings.md:75` | one of the test's two cases did not stand in for the download | the recorded run: `test-wet_hydat.R:61`, whose case mocks nothing | true |
| 63 | `findings.md:75` | no file was downloaded, and the code that did it is gone | the error is raised before the file is asked for; the three helpers are not in the tree | true |
| 64 | `findings.md:81` | 24 planted defects, each in a copy of its own | 24 entries; 8 + 5 + 2 + 8 + 1 | true |
| 65 | `findings.md:81` | each failing a test | the eight new ones and the two moved addresses run again here; the other 14 were round 4's to check and were not repeated | true |
| 66 | `findings.md:81` | eight ways to take the address from a default, an option or the readers' address | six by a default, one by an option, one by the readers' address | true |
| 67 | `progress.md:6` | every check of whether an address is the live one goes through `wet_catalog_same()` | `git grep` at 8bcf59de: the eight checks in code and articles do; what compares directly tests a default, or two manifests with each other | true |
| 68 | `progress.md:6` | the defaults still on the bucket (8bcf59de) | the constant at that commit | true |
| 69 | `progress.md:9` | 24 planted defects | as above | true |
| 70 | `progress.md:10` | round 3 is 0050fcbf and 6f807fde | `git log` | true |
| 71 | `progress.md:11` | 243 claims, 204 true, 10 false (five findings), 29 not checkable | `review-round4.md`; they sum | true |
| 72 | `progress.md:11` | the test is rebuilt from every name, string and `wet_catalog()` call the scripts hold | a copy of the claim at `test-catalog_address.R:20`; finding 2 | **false** |
| 73 | `task_plan.md:13` | every check of whether an address is the live one asks it | the same search at HEAD | true |
| 74 | `task_plan.md:13` | the tests of what a default is keep `expect_identical()` | `test-wet_catalog.R:318`, `:363`, `:364`, `:393`, `:441` | true |
| 75 | `task_plan.md:46` | the four kept tests keep what they check | their assertions against 8f31e28b: none lost; the first gains one | true |
| 76 | `task_plan.md:46` | without the stand-ins for the download | `local_no_network()` is gone from each | true |

### 3. Round 4's ten false claims

Copies were searched by meaning in `CLAUDE.md`, `NEWS.md`, `research/`, `R/`, `scripts/`, `tests/`, `vignettes/`, `data-raw/` and `planning/active/`; the review files keep the old wording as the record they are.

| # | round 4's row | fix | copy left |
|---|---|---|---|
| 77 | 41, the checks make a file safe to use | right | none |
| 78 | 90, the test's title | right | none |
| 79 | 92, every call to `wet_catalog()` | right for the calls; the sentence added beside it is finding 2 | `progress.md:11`, of the added sentence |
| 80 | 94, never a default | right, but for the option; finding 2 | none |
| 81 | 120, the calls that reach ECCC | right | none |
| 82 | 145, everything that asks `identical()` | right | none |
| 83 | 177, the tests stay as they are | right | none |
| 84 | 210, the only caller | right | none |
| 85 | 219, one request | **not right**: two, where it was four; finding 1 | none |
| 86 | 228, every comparison with a default | right | none |

Size of the set: 86 rows: 39 places and edits, 37 claims (32 true, 5 false) and 10 earlier findings followed up.

## Findings

- **[severity: fragile]** planning/active/findings.md:75 — inside round 4's fix. "Two requests reached ECCC", the second "the index again", answered 403, is still too few. The run's recorded failure is raised in `hy_remote()` called from `download_hydat()`, called from `wet_hydat_fetch()`, so the old code's own version check had already passed. In tidyhydat 1.0.1 each `hy_remote()` asks for the index twice: a connection check whose refusal it swallows, then the read. Counted with the old file run against stood-in answers and no network: four requests, whether the third or only the fourth is refused, and the class of error recorded; a refusal at the second request gives another class, `wet_hydat_unavailable`, which is not what was seen. It matters because this is the public record of how often a publisher who asks scripts to stay away was asked. Say four requests, all for the index, the last one refused (the third may have been too).
  - **Rule:** none
- **[severity: fragile]** tests/testthat/test-catalog_address.R:20 and :48, and planning/active/progress.md:11 — inside round 4's fix. The comments say the walk holds "every name and string" in a script's code and that the script holds "no option that overrides" a default. The walk visits values, and keeps an argument's name only for `wet_catalog()` calls. An option is set by an argument's name: `options(wet.traits_catalog_url = trait_url)` added to `segment_traits.R` passes all 24 expectations, and `scenario_publish.R:55` already sets another option in that form, which the walk does not return. Only an option read by `getOption()` or `$` is seen. Nothing is wrong in the scripts today, and the readers' address could not come in this way unseen, since its text or the default's name would be caught; the sentence is what is false. Either keep `names(e)` of every call and pairlist too, or say that an option is not read.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No defect was found in the package's code or the publish scripts, and every place where a publish script itself names the live tree is held by the rebuilt test.

## Checked, no finding

- The diff as code: the walk (empty arguments, pairlists, a local `names` beside calls to `names()`), the count against handed-on uses, and `deparse()` of a qualified call.
- Run: `test-catalog_address.R`, `test-wet_hydat.R` and `test-publish_report_live.R`, no failure. The whole suite, `R CMD check` and lintr were not run. No request was made to ECCC.
- The planning files the diff changed, searched for home-directory paths and loopback addresses: none.
