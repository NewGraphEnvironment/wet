## Outcome

Move 26's second pull request (batch 30). For #227, a same-flow rule was registered alone at `d09d7c72` before any value was read (`scripts/station_hydat_join_rule.R`, the owner's answers 1a and 2a): each record's complete months as a ratio to the nearest BC HYDAT gauge flagged natural that spans both eras, a pair joining where the provincial years' median lies inside the HYDAT years' range. `scripts/station_hydat_join.R` applied it to the only two candidates, and both joined: 08JC0002 continues 08JC017 (Corkscrew Creek) and 08NH0001 continues 08NJ168 (Five Mile Creek). `wet_station_daily()` now returns the provincial days after a joined gauge's last federal day under the HYDAT number when `sources` holds both `"hydat"` and `"bcenv"`, from the shipped table `inst/extdata/station_sources/hydat_join_20261028.csv`, which is refused for a joined number when the registry, the stored days, the read-time day rules or the regulation status it was built from differ. `wet_station_list()` gains `continues_hydat`. No tracked report moved; the departure scripts reading the joined record is #316 (answer 3a). For #277, the live Buck Creek test now checks chaining with `expect_chained()` and skips its real-time expectations only on ECCC's "No data exists for this station query", with an offline stand-in chain that fails on a repeated, early or skipped day. Findings: `research/station_sources.md`, "A HYDAT gauge continued by the provincial station at its site".

What was learned: the branch review ran ten rounds, and from round 2 every round found a defect inside the previous round's fix, all in the join script's guard against running on code it does not hold. The mechanism (named in round 3): the guard's coverage was listed by hand from what the author had in mind, not derived from what the run reads. It went from untracked files to git config to exclude rules, then test helpers, NAMESPACE and DESCRIPTION, then R's startup files, its launch options and its own decoding of the script path. It ended only when the covered set was built from the sources themselves: pkgload 1.5.2's `load_all()` reads, `?Startup`, `R --help`, and a closed set of R arguments in place of R's grammar.

## Measurement

- 08JC0002 → 08JC017, reference 08JB003 (33.72 km): provincial median ratio 0.0140 in a HYDAT range of 0.0093–0.0242 over 11 HYDAT and 5 provincial years: joined.
- 08NH0001 → 08NJ168, reference 08NJ130 (4.10 km): median 13.15 in 7.08–18.47 over 33 and 10 years: joined. Its provincial 2021 (35.9) and 2022 (54.8) lie far above every HYDAT year; the median does not see them, and why is unresolved.
- The join table and report are byte-identical on every rerun (each review round's fixes reran it).
- Mutation tables, each mutation red: 14 of the rule, 5 of the chaining helper and reader, 10 of the reader's join.
- The live Buck Creek test passed on 2026-12-14 with real-time rows; the live Five Mile Creek test passed.
- Full suite at the reviewed tree: 5,197 passed, 0 failed, 5 skipped (snap tests waiting on fwapg#41's migration here).
- Review: 10 rounds, 9 with findings inside a previous fix; the last finding (an object planted in an interactive session's own global environment) was accepted as the user-environment class, with `base::quit(..., runLast = FALSE)` left as optional hardening.

## Evidence

`data/logs/242/station_hydat_join_20261214*` and `data/logs/242/test_20261214*` in the main checkout.

Closed by: the pull request for branch 242-backlog-move-26-a-newer-provincial-pin-h
