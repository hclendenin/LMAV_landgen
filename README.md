# LMAV_landgen
Landscape genetics analyses for LMAV bears

LMAV_landgen/
├── workflow/
│   ├── Snakefile #Replaces .sh wrapper scripts
│   └── scripts/
│       └── fit_radish.R #Single generalized R script for any/all single or multi-raster radish model
│       └── compile_results.R #Compares AIC/loglik across models
├── config/
│   └── config.yaml #Base paths, points, and FST matrix
│   └── models.tsv #Every candidate model & its raster inputs
├── profiles/
│   └── bigblue/
│       └── config.yaml #BigBlue Slurm settings
├── archive_2026/ #Old scripts
└── .gitignore #Ignore .snakemake/, archive_2026/, logs/, & .rds/.tif files