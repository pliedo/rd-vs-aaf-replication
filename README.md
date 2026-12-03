# RD vs AAF replication

Public inputs for a comparison of specialized renewable diesel and flexible alternative aviation fuel production.

- `data/` contains the fuel-price, feedstock, and refinery inputs. [SOURCES.txt](data/SOURCES.txt) gives their provenance and units.
- `code/` contains the base R input loader.
- `output/figure/` and `output/table/` are reserved for generated results.

From the repository root, run `Rscript code/load_hysys.R` to load and validate the public refinery inputs. The public joint refinery has four digitized operating settings with hydrogen consumption estimated from the published operating line. The optional private comparison reads an external HYSYS file via `RD_AAF_PRIVATE_HYSYS`. Keep that file outside the repository.

The experiment runner and generated results are pending.
