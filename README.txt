# LMAV_landgen
Landscape genetics analyses for LMAV bears

In /home/hrclndnn:
LMAV_landgen/
├── run_pipeline.sh #Wrapper script to start tmux & Snakemake from login node
│   #launch the pipeline with ./run_pipelin.sh
│   #check live progress with tmux attach -t landgen
│   #close the tmux session completely after run: 
│        tmux kill-session -t landgen
│
├── submit_pipeline.sh #SLURM job; has errors & not a    
│   #recommended practice to submit via slurm,
│   #retaining just in case 
│
├── workflow/
│   ├── Snakefile #Replaces .sh wrapper scripts 
│   │   #stores workflow rules
│   └── scripts/
│       └── fit_radish.R #Single generalized R script for all radish models
│       └── compile_results.R #Compares AIC/loglik across models
├── config/
│   └── config.yaml #Base paths, points, and FST matrix
│   └── models.tsv #Every candidate model & its raster inputs
├── profiles/
│   └── bigblue/
│       └── config.yaml #BigBlue Slurm settings
├── archive_2026/ #Old scripts
└── .gitignore #Ignore .snakemake/, archive_2026/, logs/, 
        #& .rds/.tif files


Need to run the following to test snakemake pipeline:
#module purge
conda activate /project/hrclndnn/conda_envs/snakemake_env

Cheat sheet:
To add, rename, or remove models, edit /home/hrclndnn/LMAV_landgen/config/models.tsv
To change the base data folder, points file, or \(F_{ST}\) matrix, edit /home/hrclndnn/LMAV_landgen/config/config.yaml.
To change output subfolder names, memory (mem_mb), or runtime, edit /home/hrclndnn/LMAV_landgen/workflow/Snakefile.
To change the BigBlue Slurm partition (acomputeq) or max simultaneous jobs (jobs: 10), edit /home/hrclndnn/LMAV_landgen/profiles/bigblue/config.yaml.

All input paths are constructed by combining base_dir (/project/hrclndnn/landgen) from config/config.yaml with the relative paths in config/config.yaml and config/models.tsv. 
Shared Inputs (defined in config/config.yaml, wired in workflow/Snakefile lines 16–17).
Model-Specific Raster Inputs (defined in config/models.tsv, wired in workflow/Snakefile line 18).

All output paths are defined inside workflow/Snakefile under the output: and log: blocks of fit_radish_model and compile_results. For every {model} listed in column 1 of config/models.tsv, Snakemake produces: 
Fitted MLPE Models (workflow/Snakefile line 20)
Conductance Surfaces (workflow/Snakefile line 21)
Fitted 95% Conductance Rasters (workflow/Snakefile line 22)
Per-Model Execution Logs (workflow/Snakefile line 24)
Final Ranked AIC Summary Table (workflow/Snakefile line 40)

(More details below)



Input files: 
All input paths are constructed by combining base_dir (/project/hrclndnn/landgen) from config/config.yaml with the relative paths in config/config.yaml and config/models.tsv. 

Shared Inputs (defined in config/config.yaml, wired in workflow/Snakefile lines 16–17):
	    /project/hrclndnn/landgen/LMAV_points_aea.rds
	    /project/hrclndnn/landgen/LMAV_fst.rds
Model-Specific Raster Inputs (defined in config/models.tsv, wired in workflow/Snakefile line 18). 
    shape_5km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/shape/shape_mn_5km_{water,dev,forest,herb,crop,wetland}_NAcorrected.tif
    shape_25km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/shape/shape_mn_25km_{water,dev,forest,herb,crop,wetland}_NAcorrected.tif
    shape_50km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/shape/shape_mn_50km_{water,dev,forest,herb,crop,wetland}_NAcorrected.tif
    clumpy_5km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/clumpy_5km_{water_fixed,dev,forest_fixed,herb_fixed,crop_fixed,wetland}_NAcorrected.tif
    clumpy_25km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/25km/clumpy_25km_{water,dev,forest,herb,crop,wetland}_NAcorrected.tif
    clumpy_50km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/50km/clumpy_50km_{water,dev,forest,herb,crop,wetland}_NAcorrected.tif
    pland_5km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/pland_5km_{water,dev,forest,herb,crop,wetland}_NAcorrected.tif
    pland_25km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/25km/pland_25km_{water,dev,forest,herb,crop,wetland}_NAcorrected.tif
    pland_50km (6 rasters): /project/hrclndnn/landgen/fragstats_rasters/50km/pland_50km_{water,dev,forest,herb,crop,wetland}_NAcorrected.tif
    clumpy_water_5km: /project/hrclndnn/landgen/fragstats_rasters/clumpy_5km_water_NAcorrected_fixed.tif
    clumpy_water_25km: /project/hrclndnn/landgen/fragstats_rasters/clumpy_25km_water_NAcorrected_fixed.tif
    clumpy_water_50km: /project/hrclndnn/landgen/fragstats_rasters/clumpy_50km_water_NAcorrected_fixed.tif
    riparian_binary: /project/hrclndnn/landgen/fragstats_rasters/riparian_binary_500m.tif
    riparian_dist: /project/hrclndnn/landgen/fragstats_rasters/dist_to_riparian.tif


Outfiles: 
/project/hrclndnn/landgen/radish_out/
├── fits/                           # Fitted MLPE model objects (<model_name>_mlpe.rds)
├── surfaces/                       # Conductance surface objects (<model_name>_surface.rds)
├── conductance/                    # Fitted 95% conductance rasters (<model_name>_conductance.rds)
└── model_comparison_summary.tsv    # Final ranked AIC table across all models

All output paths are defined inside workflow/Snakefile under the output: and log: blocks of fit_radish_model and compile_results. For every {model} listed in column 1 of config/models.tsv, Snakemake produces:
• Fitted MLPE Models (workflow/Snakefile line 20):
	• /project/hrclndnn/landgen/radish_out/fits/{model}_mlpe.rds
	• (Example: /project/hrclndnn/landgen/radish_out/fits/shape_5km_mlpe.rds)
• Conductance Surfaces (workflow/Snakefile line 21):
	• /project/hrclndnn/landgen/radish_out/surfaces/{model}_surface.rds
• Fitted 95% Conductance Rasters (workflow/Snakefile line 22):
	• /project/hrclndnn/landgen/radish_out/conductance/{model}_conductance.rds
• Per-Model Execution Logs (workflow/Snakefile line 24):
	• /project/hrclndnn/landgen/logs/{model}.log
• Final Ranked AIC Summary Table (workflow/Snakefile line 40):
	• /project/hrclndnn/landgen/radish_out/model_comparison_summary.tsv
