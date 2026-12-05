#!/bin/sh
#SBATCH --job-name=ergmpow-ctl
#SBATCH --output=logs/ergmpow-ctl-%j.out
#SBATCH --account=vegayon
#SBATCH --partition=notchpeak-freecycle
#SBATCH --qos=notchpeak-freecycle
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=3-00:00:00

# Generated using AI (Claude). Not yet reviewed by a human.
#
# Controller of the validation runs: submits the array (see slurm.R), waits,
# and summarizes. From the repository root:
#
#   mkdir -p logs
#   sbatch --export=ALL slurm.sh
#   ARGS=--pilot sbatch --export=ALL slurm.sh
#
# The controller only waits, on one CPU. It sits on a preemptable partition
# rather than vegayon-np, which a pilot can fill (or a drain can close) and
# leave it waiting: a preempted controller loses only the final summary, since
# its array keeps running (rerun it with `Rscript empirical.R --summarize`).
# Override with sbatch flags, e.g. `-p vegayon-np -A vegayon-np --qos=vegayon-np`.
# The array tasks go where PARTITION says.
module load R/4.4.2
Rscript --vanilla slurm.R
