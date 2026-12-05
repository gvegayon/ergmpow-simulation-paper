# Generated using AI (Claude). Not yet reviewed by a human.
#
# Controller of the validation runs (adapted from ergm-cond-consistency's
# slurm.R): submits SCRIPT (empirical.R or analytic.R) as a Slurm job array
# with slurmR::Slurm_lapply(), waits, and summarizes. Task i runs
# `SCRIPT --task=i --ntasks=NJOBS --cores=CORES` with the host's R and the
# installed ergmpow. Without Slurm, one local task runs everything. Submit it
# with slurm.sh, from the repository root:
#
#   sbatch --export=ALL slurm.sh                        # phase 1, empirical
#   ARGS=--pilot sbatch --export=ALL slurm.sh           # pilot (results-pilot)
#   SCRIPT=analytic.R PHASE=2 NJOBS=5 sbatch --export=ALL slurm.sh
#
# One run can be split into two arrays, each under its partition's limit of
# 1,000 jobs, by giving both the same NJOBS (the number of slices) and each its
# own TASKS range:
#
#   NJOBS=1000 TASKS=1-500 sbatch --export=ALL slurm.sh
#   NJOBS=1000 TASKS=501-1000 PARTITION=notchpeak-guest ACCOUNT=owner-guest \
#     sbatch --export=ALL slurm.sh
#
# Settings come from environment variables: SCRIPT, PHASE, R (replicates;
# design.R's when empty), NJOBS (number of slices of the work), TASKS (the
# slices this array runs, "a-b"; all of them by default), CORES (workers per task), CPUS and
# MEM (requested per task), TIMEOUT (seconds per fit; design.R's when empty),
# PARTITION, ACCOUNT, QOS, TIME (walltime of a task), EXCLUDE (nodes to avoid),
# DIR (output root; by default results, or results-smoke/results-pilot with
# --smoke/--pilot in ARGS) and ARGS (extra arguments, e.g. "--pilot").
# Preempted tasks are cancelled; resubmitting refits only what is missing.
# Don't reinstall ergmpow while tasks run: they load it when they start.
env <- function(x, default) Sys.getenv(x, default)
script  <- env("SCRIPT", "empirical.R")
phase   <- env("PHASE", "1")
R       <- env("R", "")
njobs   <- as.integer(env("NJOBS", 100))
tasks   <- as.integer(strsplit(env("TASKS", paste0("1-", njobs)), "-")[[1]])
tasks   <- seq(tasks[1], tasks[length(tasks)])
stopifnot(all(tasks >= 1L & tasks <= njobs))
cores   <- as.integer(env("CORES", 8))
# Each pow_fit() runs in a callr child while its parent waits, so a worker
# keeps one CPU busy: CORES = CPUS.
cpus    <- as.integer(env("CPUS", cores))
mem     <- env("MEM", "7G")
timeout <- env("TIMEOUT", "")
part    <- env("PARTITION", "notchpeak-freecycle")
account <- env("ACCOUNT", "vegayon")
qos     <- env("QOS", part)
time    <- env("TIME", "12:00:00")
exclude <- env("EXCLUDE", "notch031")
extra   <- strsplit(env("ARGS", ""), " +")[[1]]
extra   <- extra[nzchar(extra)]
dir     <- env("DIR", if ("--smoke" %in% extra) "results-smoke" else
                 if ("--pilot" %in% extra) "results-pilot" else "results")

stopifnot(script %in% c("empirical.R", "analytic.R"), file.exists(script))
dir.create(dir, showWarnings = FALSE, recursive = TRUE)
root <- normalizePath(".")
cmd  <- file.path(R.home("bin"), "Rscript")
args <- c(
  "--vanilla",
  file.path(root, script),
  "--installed",
  paste0("--phase=", phase),
  paste0("--dir=", normalizePath(dir)),
  if (nzchar(R)) paste0("--R=", R),
  if (nzchar(timeout)) paste0("--timeout=", timeout),
  extra
)
cat("Running:", cmd, args, "\n")

run_task <- function(i, cmd, args, ntasks, cores) {
  # One BLAS thread per worker.
  Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1")
  system2(cmd, c(args, paste0("--cores=", cores), paste0("--task=", i),
                 paste0("--ntasks=", ntasks)))
}

if (requireNamespace("slurmR", quietly = TRUE) && slurmR::slurm_available()) {
  dir.create("logs", showWarnings = FALSE)
  opts <- list(
    account         = account,
    partition       = part,
    qos             = qos,
    nodes           = 1,
    ntasks          = 1,
    `cpus-per-task` = cpus,
    mem             = mem,
    time            = time
  )
  if (nzchar(exclude)) opts$exclude <- exclude
  status <- slurmR::Slurm_lapply(
    as.list(tasks),
    run_task,
    cmd        = cmd,
    args       = args,
    ntasks     = njobs,
    cores      = cores,
    njobs      = length(tasks),
    mc.cores   = 1,
    # slurmR keeps (and clears) its files in logs/<job_name>, so each script
    # and output folder gets its own.
    job_name   = paste0("ergmpow-", sub("\\.R$", "", script), "-",
                        basename(dir), "-", tasks[1]),
    tmp_path   = file.path(root, "logs"),
    sbatch_opt = opts
  )
} else {
  tasks  <- 1L
  status <- list(run_task(1L, cmd, args, 1L, cores))
}
failed <- which(!vapply(status, identical, TRUE, 0L))
if (length(failed)) message(
  length(failed), " of ", length(tasks), " tasks failed (",
  paste(tasks[failed], collapse = ", "), "); resubmit to rerun what is missing"
)

system2(cmd, c(args, "--summarize"))
