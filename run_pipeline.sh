#!/usr/bin/env bash
set -euo pipefail

SESSION="landgen"

# Prevent duplicate sessions if one is already running
if tmux has-session -t "$SESSION" 2>/dev/null; then
    echo "Session '$SESSION' is already running! Attach to it with: tmux attach -t $SESSION"
    exit 1
fi

# Launch detached tmux session and run the pipeline inside it
tmux new-session -d -s "$SESSION" "
    module purge
    source ~/miniconda3/etc/profile.d/conda.sh
    conda activate /project/hrclndnn/conda_envs/snakemake_env
    cd /home/hrclndnn/LMAV_landgen
    snakemake --workflow-profile profiles/bigblue
    exec bash
"

echo "Pipeline started in background tmux session '$SESSION'."
echo "  - Watch live progress: tmux attach -t $SESSION  (press Ctrl+B then D to detach)"
echo "  - Check Slurm queue:   squeue -u hrclndnn"