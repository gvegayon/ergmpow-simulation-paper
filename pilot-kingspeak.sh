#!/bin/bash
#SBATCH --job-name=ergmpow-pilot-kp
#SBATCH --output=logs/pilot-kp-%A_%a.out
#SBATCH --account=owner-guest
#SBATCH --partition=kingspeak-guest
#SBATCH --qos=kingspeak-guest
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=7G
#SBATCH --time=12:00:00
# Generated using AI (Claude). Not yet reviewed by a human.
# Pilot tasks 2-34 of slurm.R's 34-task split, on kingspeak while notchpeak is
# drained. Same cache as the notchpeak array, so results are identical.
module load R/4.4.2
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
Rscript --vanilla empirical.R --installed --pilot --dir=$PWD/results-pilot \
  --cores=8 --task=$SLURM_ARRAY_TASK_ID --ntasks=34
