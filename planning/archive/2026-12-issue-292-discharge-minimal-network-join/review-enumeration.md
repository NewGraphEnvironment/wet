# /code-check enumeration after round 3 (#292)

Rounds 2 and 3 each found a defect inside a previous round's fix, so the loop ends on an enumeration, not a quiet round. The set, by construction: every sentence the branch added (`git diff ee38c4e1...HEAD` over `research/discharge_publish.md`, `CLAUDE.md` and `scripts/discharge_network_join.R`, its `+` lines split into sentences: 33 prose sentences, plus the script's header comments), read at 3d41d637 beside its source. The mechanism round 3 named (a sentence written from a picture of the peer code rather than the cited line) reaches every sentence that states what fresh, link or the FWA does, so each of those was re-read at its line, not recalled.

| # | sentence (short) | source read | verdict |
|---|---|---|---|
| 1–2 | CLAUDE.md Scripts line | script: `pick_rows` stop, comment/`wet_load` read, `src`, `et`, `seam`, part 2 under `WET_MINIMAL_SCHEMA` | holds |
| 3–5 | header Verified / Issues / Produced by | report; the local load's table comment | holds |
| 7 | italic Verified: 2026-10-24 b4bbc50, older than live 2026-11-15 a0318b7 | report table comment; this file line 7 | holds |
| 8 | link cuts both networks with `segment_id = "id_segment"` | link `R/lnk_pipeline_break.R:130–133` (its only call) | holds |
| 9 | shortens in place, inserts the pieces above with the row's key copied | fresh `R/frs_break.R` origin/main: `sql_shorten` keeps the row from its downstream measure to the first break (`UPDATE … SET geom`); step 3 inserts with writable carried columns; report `key_not_fwa` 0 shows link's key is carried | holds |
| 10 | link 0.78.1, `cut-min`, fresh 0.52.0, 4,987,761, 241 | report part 2 | holds |
| 11–12 | key an FWA line, own blue line, within measures ± 1 mm | report totals `key_null`, `key_not_fwa`, `other_blue_line`, `below_start`, `above_end` all 0; none can be NULL | holds |
| 13–14 | top = higher of the two; 3,124,152 seams, 136,746 > 1 mm, one > 10 mm, 35.65 m above the upstream measure | report seams line (largest over 0.0093 m, largest short 35.6501 m, > 10 mm: 1) | holds |
| 15 | `cut-min` retired at 0.93.0 for `cut-min-2` | link `inst/extdata/vocabulary.csv` `cut-min` and `cut-min-2` rows | holds |
| 16 | nothing published per minimal segment | the owner's decision 1a | holds |
| 17–20 | 4,907,441 lines, 374,598 no row; construction lines most (320,138 of them); 1400, 1450, 1350, 1100, 1000 counts | report edge-type table | holds |
| 21 | 4,979,466 with a row, 8,295 without | report part 2 | holds |
| 22 | zeros 7,042 / 3,154,131, 22,453 / 1,378,712, minimal 31,027, older build; `nullif` | report; link `R/lnk_discharge.R` `.lnk_discharge_sources()` | holds |
| 23–27 | fill is link's: since 0.58.0, edge 1250, `q-wet-fill` at 0.70.0, only groups reading discharge, link#598 | link NEWS, `R/lnk_discharge.R` `.lnk_discharge_fill_applied()`, vocabulary row; link#598 open | holds |
| 28 | `discharge.wet_load` names the build, else the comment | `R/wet_db_load.R` 30–38; report | holds |
| 29 | blended build moves the pick at 10,656 | `data/checks/wb_refit_changes_20260717.txt` | holds |
| 30 | rerun a tuning after the upload | follows from 29 | holds |
| 31–33 | whole network: `wet_db_load(months = 0, pick_only = TRUE)`; `wet_segment_monthly()` reads nearly the whole tree without a group; warns on a subset load | `R/wet_db_load.R:67`; this section's 2026-10-14 timing; `R/wet_segment_monthly.R:200` | holds |
| header | script header comments (parts 1 and 2, ordering, outputs) | the script's queries: one-row seam and pick queries, `order by` on group or edge type, run log ordered on every grouped column | holds |

Nothing sits above its source. Two passages were cut in round 3 rather than reworded a third time: the fresh release the carry dates from, and what `frs_break_apply()` does under its default `segment_id`.
