# Findings

## The two network models and discharge (read 2026-12-15)
- Nechako (Hill et al. 2024, poissonconsulting.ca/analyses/fish-passage-22b/): weekly discharge per site from PCIC's gridded baseflow and surface runoff (ACCESS1-0 rcp85, 2019-2021) over the area upstream; air2stream's weekly change divided by (discharge / site mean)^a4.
- Skeena (Hill et al. 2025, poissonconsulting.ca/analyses/skeena-stream-temp-25/): "Discharge data were not included in this analysis because" PCIC's gridded output does not cover the Skeena.

## The baseline's figures
From `data/checks/temp_baseline.txt` (frame edfbc29809): benchmark 97.5, blocked regression 293.9 (leak-free 298.0), blocked mean 412.8 (leak-free 414.1), 209 stations, none left out. Rounded to 5: 100, 295, 415. The approved text had 413 (the blocked figure to the unit); one rounding rule over all three gives 415, which also holds for the leak-free pool (414.1).

## Errors Encountered

| Error | Resolution |
|-------|------------|
