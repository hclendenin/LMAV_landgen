#!/bin/bash
#SBATCH --partition=acomputeq
#SBATCH --job-name=snakemake_master
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=12:00:00
#SBATCH --output=/project/hrclndnn/landgen/logs/snakemake_master_%j.out
#SBATCH --error=/project/hrclndnn/landgen/logs/snakemake_master_%j.err

module purge
source ~/miniconda3/etc/profile.d/conda.sh
conda activate /project/hrclndnn/conda_envs/snakemake_env

cd /home/hrclndnn/LMAV_landgen
snakemake --workflow-profile profiles/bigblue
