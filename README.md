# LMAV_landgen
Landscape genetics analyses for LMAV bears

LMAV_landgen/
├── workflow/
│   ├── Snakefile                    # Replace all .sh wrapper scripts
│   └── scripts/
│       └── run_radish.R             # Single generalized R script
├── config/
│   └── config.yaml                  # Lists your metrics, scales, and landcovers
├── profiles/
│   └── bigblue/
│       └── config.yaml              # BigBlue Slurm settings (partition, memory, CPUs)
└── .gitignore                       # Ignores .snakemake/, logs/, and large .rds/.tif files