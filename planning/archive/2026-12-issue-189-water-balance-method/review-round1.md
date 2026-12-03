# Review round 1 (#189 / #261): research/water_balance_method.md section 0 rewrite

## Checklist read

- code-check-python.md: in full (the branch's one Python file, `planning/active/numbers_check.py`, is copied unchanged and runs only git).
- code-check.md: the opening prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Documentation Staleness" under "Rules that stand alone". The other 24 stand-alone, security and spreadsheet headings were not read: no code, config or secret in the diff.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read. The diff changes no R, shell or spatial code; nothing under R/, scripts/, inst/, data/ or data-raw/ changed (`git diff --name-only origin/main...HEAD`).

What was checked:
- Anchors: `## 0.`, `## 7.` with items 1–23, "Accepting the next refit", "Reproducing #15 and #18" are all present. Section 7 is byte-identical to main. Every citer named in the brief still finds its claim. Two headings name an issue.
- Moved blocks: every line added to the 13 archive READMEs is verbatim from origin/main's file, apart from the section header and intro line (script check on stripped lines). They hold no relative links, and every table keeps its header.
- Lines removed from the research file and found in no archive README or findings: each was read. The facts are restated in the new file or held in an archive (e.g. 7.2e-11 in #76, +102/+166 % in #15/#18, MOD16's nested 16.5 % in #18, zone 27's 2025 figures in #16).
- About 150 kept figures checked against V, A, G, P, F, S, C, SS, SD, SH, R, SO, T, PP, D, O, Z. They agree except where noted below.
- Private facts: the host labels and the user name in the new file and the moved blocks were all in origin/main's file already, so nothing is newly published. The new planning files hold none.

## Findings

- **[severity: bug]** research/water_balance_method.md:22: "The pre-#15 builders (CGIAR, climr, DEM, zones raster) are still not in their keys, as #15's two new builders are (#19)." This is false. #19 is closed, and its archive README says each of the four builders "now hashes a method-version constant into its cache name, as the #15 and #18 builders do". The code agrees: `wet_cgiar_method` (R/wet_cgiar_aet.R:80, 88), `wet_dem_method` (R/wet_dem_glo90.R:31, 58), `wet_climr_method` (R/wet_climr_normals.R:48, 85) and `hz_method` (scripts/wb_inputs.R:95–98). The old file held the idea only as a pre-#19 follow-up ("keyed on content and parameters but not on their builder code, as #15's two new builders now are (#19)"). The rewrite moved it into the current-state Inputs list as a present-tense negative. The ledger row "Follow-up: pre-#15 caches | moved into Inputs" did not check it against #19.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: bug]** research/water_balance_method.md:150: "...and every AET variant's held-out annual to 5e-15". The line carries no date, and it sits under "Result: kept on the shipped fit (`data/checks/wb_share_snow_20260717.txt`)". That report (line 10) gives a worst relative difference of 8.4e-15 for cfu against the fit set aside before #16, so on the shipped fit the claim is false. 5e-15 is #16's measurement on run e675918817 (#16 archive README line 32). The `wb_upstream_identity.txt` named in the same sentence compares e675918817 with 962a9cc2c4, not with the shipped run 768876badf. Line 11 says every figure in section 0 comes from the shipped fit's reports unless a line names another source, so this needs either the shipped report's 8.4e-15 or a date to #16's run. The Table 1 row in planning/active/findings.md ("6.6e-14, 5e-15 | U; #16 | agrees") misreports its source as well: U holds only the 6.6e-14.
  - **Rule:** none

- **[severity: bug]** research/water_balance_method.md:11: "Every figure in this section is read from that fit's tracked reports ... unless a line names another source." That scope is wider than the figures it covers. Lines it misdescribes:
  - line 179: the April shares 0.096 and 0.053 at 08NM240/08NM241 are in no tracked report and no archive (Table 1: "not re-read: kept as #102 measured it"). The line names #158 only for a different clause.
  - line 245: SALR's 1,794 km² is credited to "per-gauge lines of the same report", which hold 08KC001's 4,227 km² but not SALR's area (it comes from the #1 and #28 findings).
  - line 21: "513 cells of cd's BC extent over 5,000 mm" is credited to `data/checks/wb_inputs.txt`, which gives only the 584 capped cells (Table 1: "513 from #16 (not in I)").
  - line 27: "adds no years to the window" names no source; it comes from #43, not from `stations_wb_20260717.txt`.

  A reader taking line 11 at its word would look for these in the shipped reports and not find them. Each needs its producer named in the line (as lines 94, 98 and 113 do), or line 11 needs narrowing.
  - **Rule:** none

index, diff and changed files read from file
