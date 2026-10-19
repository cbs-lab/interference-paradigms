#!/bin/bash

#SBATCH --ntasks=1
#SBATCH --cpus-per-task=60
#SBATCH --mem-per-cpu=4G
#SBATCH --time=300:00:00
#SBATCH --job-name="model_flanker_full2"
#SBATCH --output="output_model_flanker_full2.out"
#SBATCH --error="error_model_flanker_full2.err"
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
Rscript model_flanker_full2_script.R
