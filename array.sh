#!/bin/bash
#SBATCH --job-name=ergmpow-array
#SBATCH --output=logs/array-%x-%A_%a.out
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=7G
#SBATCH --time=12:00:00
# Generated using AI (Claude). Not yet reviewed by a human.
#
# One array task of a run, without the slurmR controller, so the run can be
# spread over several clusters and partitions (slurmR only submits to and polls
# the local cluster). Task i runs slice SLURM_ARRAY_TASK_ID of NTASKS slices;
# all arrays share the cache, so the same slice gives the same fits wherever it
# runs, and resubmitting refits only what is missing. From the repository root:
#
#   # 68,000 phase-1 fits as 400 slices (170 fits each), over four partitions:
#   export SCRIPT=empirical.R NTASKS=400 ARGS=
#   sbatch --export=ALL --array=1-100   -p notchpeak-guest -A owner-guest --qos=notchpeak-guest array.sh
#   sbatch --export=ALL --array=101-200 -p notchpeak-freecycle -A vegayon --qos=notchpeak-freecycle array.sh
#   sbatch --export=ALL --array=201-300 -M kingspeak -p kingspeak-guest -A owner-guest --qos=kingspeak-guest array.sh
#   sbatch --export=ALL --array=301-400 -M granite -p granite-guest -A vegayon --qos=granite-guest array.sh
#
# A task's slice is fixed by NTASKS, so every array of a run must use the same
# NTASKS. Then summarize on a compute node: `Rscript --vanilla empirical.R
# --summarize --dir=results`. Settings (environment): SCRIPT (empirical.R or
# analytic.R), NTASKS, DIR (default results), PHASE (default 1), R, TIMEOUT,
# ARGS (extra arguments, e.g. --pilot). CORES defaults to the CPUs of the task.
# Don't reinstall ergmpow while tasks run.
module load R/4.4.2
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
: "${SCRIPT:=empirical.R}" "${DIR:=results}" "${PHASE:=1}"
: "${CORES:=${SLURM_CPUS_PER_TASK:-1}}"
if [ -z "$NTASKS" ]; then echo "set NTASKS"; exit 1; fi
Rscript --vanilla "$SCRIPT" --installed --phase="$PHASE" --dir="$PWD/$DIR" \
  ${R:+--R=$R} ${TIMEOUT:+--timeout=$TIMEOUT} $ARGS \
  --cores="$CORES" --task="$SLURM_ARRAY_TASK_ID" --ntasks="$NTASKS"
