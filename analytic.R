#!/usr/bin/env Rscript
# Generated using AI (Claude). Not yet reviewed by a human.
#
# Usage: Rscript paper/analytic.R [--phase=1|2|1,2] [--cores=1] [--dir=results]
#          [--reps=100] [--ids=<id>,<id>] [--task=1 --ntasks=1] [--installed]
#          [--summarize]
#
# Analytic power for every condition of design.R's analytic grid (the 50
# conditions of simulations.R plus the null arm), in two parts:
#
# 1. The reference curve: pow_information() with 200 setups, the MCMC
#    settings of design.R and the condition's shared calibration (design.R's
#    calibration(), the one the empirical fits use), then pow_curve() for
#    n = 1:40 and pow_calc() for power 0.8 and 0.95. This is what the
#    empirical power is compared against.
# 2. The spread of the cheap estimate: what simulations.R did, the user-level
#    call with 10 setups and the package's default settings (so calibrating
#    on its own each time), repeated 100 times (--reps).
#
# Each condition is saved to <dir>/analytic/<id>.rds and skipped when that file
# exists. --ids restricts the run to some conditions. --task/--ntasks run one
# slice of the conditions (a Slurm array task); --summarize runs collect.R on
# <dir> instead.
f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(f)) setwd(dirname(normalizePath(f)))
source("common.R")

dir <- opt("dir", "results")
if (flag("--summarize")) {
  system2(file.path(R.home("bin"), "Rscript"),
          c("--vanilla", "collect.R", paste0("--dir=", dir),
            if (flag("--installed")) "--installed"))
  quit(save = "no")
}

load_ergmpow()
source("design.R")

phase  <- as.integer(strsplit(opt("phase", "1"), ",")[[1]])
cores  <- as.integer(opt("cores", 1L))
task   <- as.integer(opt("task", 1L))
ntasks <- as.integer(opt("ntasks", 1L))
a      <- design$analytic
reps   <- as.integer(opt("reps", a$reps_cheap))
alpha  <- design$alpha
out_dir <- file.path(dir, "analytic")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Large networks first: they take longest.
conds <- design$analytic_conditions
conds <- conds[conds$phase %in% phase, ]
ids <- opt("ids", NA)
if (!is.na(ids)) conds <- conds[conds$id %in% strsplit(ids, ",")[[1]], ]
conds <- conds[order(-conds$size, -conds$mean_degree), ]
conds <- conds[(seq_len(nrow(conds)) - 1L) %% ntasks == task - 1L, ]
conds <- conds[!file.exists(file.path(out_dir, paste0(conds$id, ".rds"))), ]
cat(nrow(conds), "conditions to compute\n")

# The information-based results of one call, without the information object.
power_of <- function(info) {
  curve <- pow_curve(info, n = a$n_curve, alpha = alpha)
  req <- pow_calc(info, pow = a$pow, alpha = alpha)
  attr(req, "information") <- NULL
  list(curve = curve, req = req)
}

run_condition <- function(i) {
  cond <- conds[i, ]
  pr <- design$prior(cond$size, cond$mean_degree)
  sp <- design$spec(cond$arm)
  mc <- design$mcmc(cond$size, cond$mean_degree)
  t0 <- proc.time()[["elapsed"]]

  cal <- design$calibration(cond)
  set.seed(design$seed + 1000L * cond$idx)
  info <- pow_information(pr, sp, n_setups = a$n_setups_ref,
                          burnin = mc$info_burnin, interval = mc$info_interval,
                          calibration = cal)
  ref <- power_of(info)
  time_ref <- proc.time()[["elapsed"]] - t0

  # A user-level call calibrates on its own, at the default tolerance, which
  # can be out of reach where the mean degree rises steeply with the edges
  # coefficient. A replicate that fails is recorded, not fatal: how often the
  # cheap call fails is part of what it is measured for.
  cheap <- lapply(seq_len(reps), function(j) {
    set.seed(design$seed + 1000L * cond$idx + j)
    out <- tryCatch(
      power_of(pow_information(pr, sp, n_setups = a$n_setups_cheap)),
      error = function(e) conditionMessage(e)
    )
    if (is.character(out)) return(list(error = out))
    out$curve$rep <- j
    out$req$rep <- j
    out
  })
  cheap_errors <- unlist(lapply(cheap, `[[`, "error"))

  list(
    condition   = cond,
    info        = info$info,
    theta       = info$theta,
    failed      = info$failed,
    calibration = c(edges = cal$edges, edges_logn = cal$edges_logn,
                    mean_degree = cal$mean_degree),
    mean_degree = info$mean_degree,
    ref_curve   = ref$curve,
    ref_n       = ref$req,
    cheap_curve = do.call(rbind, lapply(cheap, `[[`, "curve")),
    cheap_n     = do.call(rbind, lapply(cheap, `[[`, "req")),
    cheap_failed = length(cheap_errors),
    cheap_errors = cheap_errors,
    settings    = list(mcmc = mc, analytic = a, reps = reps, alpha = alpha),
    time_ref    = time_ref,
    time        = proc.time()[["elapsed"]] - t0,
    provenance  = provenance()
  )
}

done <- parallel::mclapply(seq_len(nrow(conds)), function(i) {
  res <- tryCatch(run_condition(i), error = function(e) e)
  if (inherits(res, "error")) {
    # Not cached, so the next run retries it.
    cat(conds$id[i], "failed:", conditionMessage(res), "\n")
    return(FALSE)
  }
  save_atomic(res, file.path(out_dir, paste0(conds$id[i], ".rds")))
  cat(sprintf("%s done in %.0f s\n", conds$id[i], res$time))
  TRUE
}, mc.cores = cores, mc.preschedule = FALSE)

failed <- sum(!vapply(done, isTRUE, TRUE))
if (failed) {
  message(failed, " conditions failed; rerun to retry them")
  quit(save = "no", status = 1)
}
