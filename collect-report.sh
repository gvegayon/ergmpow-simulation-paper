#!/bin/bash
#SBATCH --job-name=ergmpow-report
#SBATCH --output=paper/logs/collect-report-%j.out
#SBATCH --partition=vegayon-np
#SBATCH --qos=vegayon-np
#SBATCH --account=vegayon-np
#SBATCH --nodes=1
#SBATCH --ntasks=8
#SBATCH --mem=16G
#SBATCH --time=01:00:00
# Generated using AI (OpenAI Codex). Not yet reviewed by a human.

set -euo pipefail

module load R/4.4.2 quarto/1.3.450

project_dir=${SLURM_SUBMIT_DIR:?submit this job from the ergmpow project root}
paper_dir="$project_dir/paper"
scratch_dir="/scratch/general/nfs1/$USER/ergmpow-$SLURM_JOB_ID"

if [ ! -f "$project_dir/DESCRIPTION" ]; then
  echo "Submit this job from the ergmpow project root." >&2
  exit 1
fi

mkdir -p "$scratch_dir"
cp -a "$paper_dir/results" "$scratch_dir/"

cd "$paper_dir"
Rscript --vanilla collect.R \
  --dir="$scratch_dir/results" \
  --analytic="$scratch_dir/results/analytic" \
  --cores="$SLURM_NTASKS"

cp -a "$scratch_dir/results/summary/." "$paper_dir/results/summary/"
quarto render report.qmd

echo "Refreshed summaries in $paper_dir/results/summary"
echo "Rendered report at $paper_dir/report.md"
echo "Staged cache remains at $scratch_dir (scratch auto-purges inactive files)."
