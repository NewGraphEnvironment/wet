# Task: Temperature article: what is built, the baseline's result, and discharge as an input (#326)

`vignettes/articles/segment-temperature.Rmd` was written on 2026-11-25 (#220), before small-stream loggers (#215), air temperature and catchment traits at every segment (#216, #249), the baseline's result (#213) and discharge at every segment (a 1981–2010 normal on each day of the year) landed. The owner approved the replacement text (opening, logger sentence, chain diagram, traits and network-model bullets, the "What is still uncertain?" section).

## Phase 1: Article, chain and bundle
- [x] Opening, logger sentence, traits and network-model bullets, heading and its two bullets as approved
- [x] Chain: traits, air temperature at every reach and the baseline in place; discharge at every reach feeding the network model; the unused "being built" class dropped from the registry, caption and legend
- [x] Nechako and Skeena use of discharge read from the two reports
- [x] Data script reads the baseline's scores from `data/checks/temp_baseline.txt`; bundle rebuilt, every other value identical
- [x] Word cap raised from 1,200 to 1,350 for the approved text; CLAUDE.md's article paragraph updated
- [x] Rendered locally and the chain figure read

## Phase 2: Validation
- [x] `/code-check branch`: five rounds, ended on round 5's enumeration (56 rows, none wrong)
- [ ] Open the PR (Closes #326)
