# Review round 6 (#417)

The close of round 5's two fixes. Reviewed 48fec572..755541a7 on 2027-01-02: five changed sentences in the planning record, one comment and one line of code in the publish-script test, and every comment of that test read again against the code.

## Checklist read

- `code-check.md`: "A guard's scope, escape hatches, and remedies", its prose to about 130 lines. 38 of 39 headings not read.
- `code-check-python.md`, `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: the index only, and that in part.
- The diff was read from file. It leaves out `review-round5.md`, which the same commit adds as the reviewer's own record; that file was read for its tables and not checked again.

## Enumeration

### 1. Every sentence the diff wrote or changed, and the test's first block

| # | place | claim | how checked | verdict |
|---|---|---|---|---|
| 1 | `findings.md:75` | the old code reached ECCC while this was built | round 5's account of the recorded run | true |
| 2 | `findings.md:75` | one of the new tests of the message was run against it first, without standing in for the download | round 5, row 62: the case mocks nothing | true |
| 3 | `findings.md:75` | it asked for ECCC's index, and the call ended in HTTP 403 | round 5, finding 1; no number of requests is stated now, so none is wrong | true |
| 4 | `findings.md:75` | no file was downloaded, and the code that did it is gone | round 5, row 63; no call of `hy_remote()` or `download_hydat()` is left in `R/` | true |
| 5 | `findings.md:81` | 25 planted defects, each in a copy of its own | the planting script has 25 entries and there are 25 copies; 8 + 5 + 2 + 9 + 1 | true |
| 6 | `findings.md:81` | each failing a test | the new one planted again here: the test fails at :53. The other 24 rest on rounds 4 and 5 | true |
| 7 | `findings.md:81` | nine ways for a publish script to take or set the address otherwise than from the bucket's | eight are; the ninth is `options(wet.traits_catalog_url = trait_url)`, and `trait_url` is the bucket's address; finding 2 | **false** |
| 8 | `progress.md:9` | 25 planted defects | as row 5 | true |
| 9 | `progress.md:11` | round 4's fixes are 48fec572 | `git log` | true |
| 10 | `progress.md:11` | the test is rebuilt from every name, string and `wet_catalog()` call those scripts hold (round 5's false row 72) | table 2: true since this diff | true |
| 11 | `progress.md:12` | round 5 was over round 4's fixes | its header | true |
| 12 | `progress.md:12` | each of the 28 places an address of a live tree is used or defined was moved in turn and noticed | round 5 moved 30, and 28 were noticed by this test; finding 1 | **false** |
| 13 | `progress.md:12` | argument names were not read, and now are | the same plant passes with the new line taken out (37 of 37) and fails with it in | true |
| 14 | `test-catalog_address.R:12` | every publish script names the live tree by the bucket's own address, and it is wet's own tree | :47, :48, :52, :53 and :58 together; round 5's rows 48 and 49 | true |
| 15 | `test-catalog_address.R:20` | what is held is every name and string in the code | table 2, and the parser's own tokens below | true |
| 16 | `test-catalog_address.R:20-21` | those of arguments and their defaults included | table 2, rows 27 to 37 | true |
| 17 | `test-catalog_address.R:21` | the arguments of every call to `wet_catalog()`, with or without its package | seven spellings of a call tried; the two not kept (`wet::"wet_catalog"()`, `(wet_catalog)(a)`) break the count at :57 | true |
| 18 | `test-catalog_address.R:40` | the lines that make the address, run on their own | the assignments of `_bucket`, `_id` and `_url` evaluated in an empty environment | true |
| 19 | `test-catalog_address.R:49` | the script uses that address | `%in%` names at :52. An argument's name would now satisfy it too; no script has an argument of that name | true |
| 20 | `test-catalog_address.R:49` | it holds no default's name | every default's name matches the pattern; as a function's argument too, planted, noticed | true |
| 21 | `test-catalog_address.R:49` | no option that overrides one | the four options all match; set by name, by quoted name, in a `list()` and through `withr`, each planted, each noticed | true |
| 22 | `test-catalog_address.R:49-50` | no address of the readers' | the host is in the pattern; strings are held after escapes are read | true |
| 23 | `test-catalog_address.R:55` | `wet_catalog()` is only ever called | the count at :57; a name handed on, and an argument called `wet_catalog`, both break it | true |
| 24 | `test-catalog_address.R:55-56` | it is given that address or a tree built here, never its default or a tree's name | three spellings at :58 | true |

### 2. What R's parser makes, and whether the walk holds its name or string

Each was parsed from a line of its own holding `zz` in that place and given to `held()`, with the source kept and not kept (the same result both ways), on R 4.5.2.

| # | kind | example | held as |
|---|---|---|---|
| 25 | name, plain or in backticks; `...` and `..1` | `zz`, `` `zz` `` | name |
| 26 | string, raw string, escaped string | `"zz"`, `r"(zz)"`, `"\x7az"` | string |
| 27 | argument's name, plain, quoted or in backticks | `f(zz = 1)`, `f("zz" = 1)` | name |
| 28 | argument's name with no value, or with NULL | `switch(x, zz = , b = 1)`, `f(zz = NULL)` | name |
| 29 | argument's name in an index, a formula or after a pipe | `x[zz = 1, ]`, `y ~ f(zz = 1)`, `1 \|> f(zz = _)` | name |
| 30 | value of an argument called `NULL` | `f(NULL = zz)` | name |
| 31 | missing argument | `f(,)`, `x[, 1]` | carries nothing; passed over without an error |
| 32 | formal without a default | `function(zz) 1`, `\(zz) 1` | name |
| 33 | formal with a default | `function(zz = 1) 1` | name |
| 34 | default that is a name | `function(a = zz) 1` | name |
| 35 | default that is a string | `function(a = "zz") 1` | string |
| 36 | default inside a default | `function(a = function(b = zz) 1) 1` | name |
| 37 | body of a function | `function(a) zz` | name |
| 38 | the source kept with a `function` | an integer, or NULL | carries nothing in code |
| 39 | call's head: a name, a string (the parser makes it a name), a call, in brackets | `zz(1)`, `"zz"(1)`, `zz(1)(2)`, `(zz)(1)` | name |
| 40 | `$`, `@`, `[[` and `_$` | `x$zz`, `x$"zz"`, `x@zz`, `x[["zz"]]`, `1 \|> _$zz` | name; string where quoted |
| 41 | `::` and `:::`, either side | `p::zz`, `p:::zz`, `p::"zz"`, `zz::p` | name; string where quoted |
| 42 | assignment, every arrow, `=`, and a quoted target | `zz <- 1`, `1 -> zz`, `zz <<- 1`, `zz = 1`, `"zz" <- 1` | name; string where quoted |
| 43 | loops, conditions, braces, brackets, unary and `%zz%` operators | `for (zz in 1) 1`, `if (a) 1 else zz`, `{ zz }` | name |
| 44 | formula, `quote()`, `bquote()`, `?` | `~ zz`, `quote(zz)`, `?zz` | name |
| 45 | pipe, either side | `zz \|> f()`, `1 \|> zz()` | name |
| 46 | code inside a string | `eval(parse(text = "zz"))` | string |
| 47 | NULL, number, complex, logical, `NA`, `NA_character_`, `Inf` | | carries nothing (`NA_character_` is held as NA and matches no pattern) |
| 48 | comment | | not code, and not held |

No kind that can carry a default's name, an option or the readers' address is missed. What the walk cannot see is a name put together when the script runs (`paste0("wet.", "catalog", "_url")`), which no comment claims.

The same question asked of the four scripts themselves, against the parser's own table of tokens, which shares no code with the walk: 9,465 tokens that are a symbol, an argument's name, a formal or a string. Every one is in what `held()` returns, but for one long string in `segment_traits.R` whose text that table leaves out.

Size of the set: 48 rows: 24 sentences (22 true, 2 false) and 24 kinds of node, none missed.

## Findings

- **[severity: fragile]** planning/active/progress.md:12 — inside round 5's fix. "Each of the 28 places an address of a live tree is used or defined was moved in turn and noticed" is not what round 5 found. Its table has 30 such places (rows 1 to 30), all moved; this test noticed 28. The other two are the report lines at `discharge_publish_lib.R:26`, which `test-publish_report_live.R` notices, and `discharge_publish_lib.R:23`, which no test does. Both were moved again here, with the same result (the second passes all 74 expectations of the two tests). The count of what was noticed is given as the count of the places. Nothing in the code is wrong. Say that 30 were moved and 28 noticed by this test, and that one of the other two, a line of a message, is held by none.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/active/findings.md:81 — inside round 5's fix. The ninth of the "nine ways for a publish script to take or set the live tree's address otherwise than from the bucket's" is `options(wet.traits_catalog_url = trait_url)`, which sets the option from the bucket's own address. Eight take the address from elsewhere, and the ninth sets an option that overrides a default. Say those two things apart.
  - **Rule:** none

No defect was found in the test's code: the new line does what its comment says, and round 5's second finding is closed.

## Checked, no finding

- Run: `test-catalog_address.R` on the tree, 37 expectations pass, none fails or is skipped. Nine runs on a scratch copy: unedited; the option set four ways, and once with the new line taken out; a default's name as a function's argument; and the two library lines.
- Added names cannot hide a handed-on `wet_catalog`: they can only raise the count at :57, which then fails.
- The whole suite, `R CMD check` and lintr were not run. No request was made to ECCC.
