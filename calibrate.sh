#!/bin/bash
#SBATCH --job-name=ergmpow-calibrate
#SBATCH --output=logs/calibrate-%j.out
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=28
#SBATCH --mem=28G
#SBATCH --time=12:00:00
# Generated using AI (Claude). Not yet reviewed by a human.
#
# Calibrates the edges coefficient of every analytic condition (which include
# all the empirical ones) into results/calibration/, before the arrays start,
# so that their tasks do not compute the same calibration at once. Uses the
# installed ergmpow. From the repository root: `sbatch -p ... calibrate.sh`; then submit the
# arrays with `--dependency=afterok:<this job>`.
module load R/4.4.2
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
Rscript --vanilla -e '
library(ergmpow)
source("design.R")
conds <- design$analytic_conditions
conds <- conds[order(-conds$size, -conds$mean_degree), ]
res <- parallel::mclapply(seq_len(nrow(conds)), function(i) {
  t0 <- proc.time()[["elapsed"]]
  cal <- tryCatch(design$calibration(conds[i, ]), error = function(e) e)
  msg <- if (inherits(cal, "error")) paste("FAILED:", conditionMessage(cal)) else
    sprintf("edges = %.3f, mean degree %.2f", cal$edges, cal$mean_degree)
  cat(sprintf("%s %s (%.0f s)\n", conds$id[i], msg, proc.time()[["elapsed"]] - t0))
  !inherits(cal, "error")
}, mc.cores = 28, mc.preschedule = FALSE)
cat(sum(unlist(res) %in% TRUE), "of", nrow(conds), "calibrated\n")
'
