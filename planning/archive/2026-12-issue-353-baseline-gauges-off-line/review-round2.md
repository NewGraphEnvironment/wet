## Checklist read

- code-check-python.md: in full (no Python in this diff).
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows skipped), plus "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other 23 H3s not read.
- code-check-r.md, each to about 3,000 characters: "Postgres row order is never fixed unless the query fixes it, …", "`match()` treats NA as a matchable VALUE, …", "A database driver's value is not a base R type — and it fails twice", "`$` on a list partial-matches, …", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL …", "`data.frame()` recycles a scalar …", "`vapply(..., USE.NAMES = FALSE)` …", "`on.exit()` at a script's top level never fires", "A `skip_if_not()` skips only its own `test_that()` block", "`tryCatch(warning = )` DISCARDS the value …", "Rscript reads a script as it runs, …". 11 read, the rest not.
- code-check-spatial.md, each to about 4,500 characters: "FWA lookup area follows watershed codes, …", "FWA main flow is not edge type 1000 alone", "FWA `upstream_route_measure` misses the next segment's start", "A relation between FWA watershed codes is not a place", "A Freshwater Atlas main stem's downstream end …", "A name is not a key: …", "A point on a polygon edge …". 7 read, the rest not.
- code-check-shell.md: none read (no shell in this diff).

index, diff and changed files read from file (the changed files in the worktree at HEAD, 6da70cf6).

## Findings

- **[severity: bug]** research/station_water_temperature.md:79 — "the site sheet, the site table and the read-me give its name, point and 934 m" is false of the read-me. `ReadMe.txt` of record 15053907 (wet's cache) describes the file layout, columns and flags; a search of it for "Nadina", "01FW014" or "934" returns no line. The only sites it names are the example file names 01FW001 and 02FW002. The site sheet and `Site_Metadata.txt` do give all three. The same error is in `planning/active/findings.md` ("site table and read-me | the same name, point and elevation") and in #348's body ("The site sheet, the site table and the read-me give the site's name, its point and 934 m"). It matters because the sentence is the record of what was read before the site was left unplaced, and it counts as a third agreeing source one that says nothing of the site. The outcome is unchanged. Say the read-me does not mention the site, in all three places.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:3 — "nothing its holder has published says which stream it is in" claims more than was read. What was read is one Zenodo package and its record page (`planning/active/findings.md`'s table; `data/logs/353/holder_fetch.tsv` logs that page alone). The holder, a university research group, also publishes newsletters, annual reports and project reports on its own site, and no file or log on this branch says they were looked at. I opened six of them (2026-12-20): none names this site, so the claim is not shown false, only not supported as written. `research/station_water_temperature.md:79`, "Nothing the holder published settles it either (read 2026-12-19)", has the same width but then lists its sources; #348's outcome line repeats the wide form. Narrow it to the data package and its record page.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and holding

- The three passages round 1 changed in `research/station_temperature_fill.md`, and the NEWS score claim: the largest shift of a pool's mean score is 0.0189 °C-days; the lake-outlet figures are 407.5 at 32 and, with 08NM050's 93.49, 398.0 at 33; 08LE108 is called the one creek gauge, not the one gauge. `planning/active/findings.md`'s 278 to 279 elsewhere is right too.
- The shortened sentences there: the rule's outcome (leads of 118.9, 116.2, 104.6 and 94.4, all over 10, and still derivable from the table), "as above" for the GSDD error (defined in "The answer"), the recovery sentence, and the "can fail" sentence, whose half-broken pools are named just before it.
- The committed report equals the output of run 1 and of run 2, byte for byte.
- The script header's account of the snap, "whichever nearby stream's nearest point falls in it": at all three gauges the snapped segment's nearest point and its whole length lie in the frame's polygon (queried).
- The logger's distances, areas and elevations against the atlas; the holder's record page, read through its API, names no site and cites no report; the map's size and scale.
- The script's lake read passes the columns `wet_snap_lake()` uses, and `arrange()` follows the frame script's folds and related pairs.
