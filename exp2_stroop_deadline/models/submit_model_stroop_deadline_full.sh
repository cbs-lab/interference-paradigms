#!/bin/bash

#SBATCH --ntasks=1
#SBATCH --cpus-per-task=120
#SBATCH --mem-per-cpu=2G
#SBATCH --time=100:00:00
#SBATCH --job-name="model_stroop_deadline_full"
#SBATCH --output="output_model_stroop_deadline_full.out"
#SBATCH --error="error_model_stroop_deadline_full.err"
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=sven.panis@gmail.com

# Load R module if needed
module load stack/2024-06 r/4.4.0

#change directory
#cd /cluster/home/spanis

# Create and use local temp dir
#mkdir -p /cluster/scratch/spanis/tmp
#export TMPDIR=/cluster/scratch/spanis/tmp

# Run your R script
Rscript model_stroop_deadline_full_script.R
