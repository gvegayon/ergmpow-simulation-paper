#!/usr/bin/env Rscript
# Generated using AI (Claude). Not yet reviewed by a human.
#
# Usage: Rscript paper/empirical.R [--phase=1|2|1,2] [--smoke|--pilot]
#          [--R=1000] [--timeout=<seconds>] [--cores=1] [--dir=results]
#          [--ids=<id>,<id>] [--skip=<id>,<id>]
#          [--task=1 --ntasks=1] [--installed] [--summarize]
#
# Empirical power: for each condition and sample size n of design.R, simulate
# R samples of n networks from the regular ERGM, fit it to each with
# pow_fit() (ergm::ergm() with its defaults), and record whether each term's
# Wald test rejects with the correct sign. The edges coefficient of each
# condition is calibrated once (design.R's calibration()) and shared by all
# fits. One work unit is
# one (condition, n, r) and is cached in <dir>/cache/<id>/n<NN>/r<RRRR>.rds,
# failures included, so rerunning fits only what is missing.
#
# --task/--ntasks run one slice of the units (a Slurm array task) with --cores
# workers. Without --task, the summary (collect.R) runs at the end; with
# --summarize, only the summary runs.
#
# --smoke: two small conditions, n = 5 and 10, R = 2, into results-smoke/.
# --pilot: every condition (both phases and arms) at its largest n, R = 10,
#          into results-pilot/; gives fit times for the compute projection.
# --timeout overrides design.R's per-fit time limit. --ids runs only the
# conditions named, --skip leaves those named out. Every array of one run must
# be given the same arguments, since they decide how the units are sliced.
f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(f)) setwd(dirname(normalizePath(f)))
source("common.R")

smoke <- flag("--smoke")
pilot <- flag("--pilot")
dir <- opt("dir", if (smoke) "results-smoke" else if (pilot) "results-pilot"
               else "results")

summarize <- function() {
  status <- system2(file.path(R.home("bin"), "Rscript"),
                    c("--vanilla", "collect.R", paste0("--dir=", dir),
                      if (flag("--installed")) "--installed"))
  invisible(status)
}
if (flag("--summarize")) {
  summarize()
  quit(save = "no")
}

load_ergmpow()
source("design.R")

phase  <- as.integer(strsplit(opt("phase", "1"), ",")[[1]])
cores  <- as.integer(opt("cores", 1L))
task   <- as.integer(opt("task", 1L))
ntasks <- as.integer(opt("ntasks", 1L))
R      <- as.integer(opt("R", if (smoke) 2L else if (pilot) 10L else design$R))
timeout <- as.numeric(opt("timeout", NA))
alpha  <- design$alpha
prov   <- provenance()

# Work units ------------------------------------------------------------------

conds <- design$conditions
if (smoke) {
  conds <- conds[conds$id %in% c("s015-k03-power", "s030-k03-power"), ]
} else if (!pilot) {
  conds <- conds[conds$phase %in% phase, ]
}
id_list <- function(x) strsplit(x, ",")[[1]]
if (!is.na(opt("ids", NA))) conds <- conds[conds$id %in% id_list(opt("ids", NA)), ]
if (!is.na(opt("skip", NA))) conds <- conds[!conds$id %in% id_list(opt("skip", NA)), ]
units <- do.call(rbind, lapply(seq_len(nrow(conds)), function(i) {
  n <- design$n_grid(conds$size[i], conds$arm[i])
  if (smoke) n <- c(5L, 10L)
  if (pilot) n <- max(n)
  expand.grid(id = conds$id[i], n = n, r = seq_len(R),
              stringsAsFactors = FALSE)
}))
units <- merge(units, conds, by = "id", sort = FALSE)

# Long jobs first: cost grows with n and with the edge count.
cost <- units$n * units$size * units$mean_degree
units <- units[order(-cost, units$id, units$r), ]
units <- units[(seq_len(nrow(units)) - 1L) %% ntasks == task - 1L, ]

unit_path <- function(id, n, r) {
  file.path(dir, "cache", id, sprintf("n%02d", n), sprintf("r%04d.rds", r))
}
units$file <- unit_path(units$id, units$n, units$r)
units <- units[!file.exists(units$file), ]
rownames(units) <- NULL
cat(sprintf("Task %d of %d: %d units to fit in %s with %d cores\n",
            task, ntasks, nrow(units), dir, cores))

# The calibrations these units need, computed before the workers start so that
# they do not compute the same one at once (in parallel over conditions).
need <- conds[conds$id %in% units$id, ]
cals <- parallel::mclapply(seq_len(nrow(need)), function(i) {
  design$calibration(need[i, ])
}, mc.cores = cores, mc.preschedule = FALSE)
names(cals) <- need$id
bad <- !vapply(cals, inherits, TRUE, "pow_calibration")
if (any(bad)) {
  stop("calibration failed for ", paste(need$id[bad], collapse = ", "), ": ",
       paste(vapply(cals[bad], function(e) paste(as.character(e), collapse = " "),
                    ""), collapse = "; "))
}

# One unit --------------------------------------------------------------------

run_unit <- function(u) {
  pr <- design$prior(u$size, u$mean_degree)
  sp <- design$spec(u$arm)
  mc <- design$mcmc(u$size, u$mean_degree, u$n)
  tmax <- if (is.na(timeout)) mc$timeout else timeout

  cal <- cals[[u$id]]

  out <- list(
    id = u$id, n = u$n, r = u$r, size = u$size, mean_degree = u$mean_degree,
    arm = u$arm, converged = FALSE, message = NA_character_, fit = NULL,
    edges = NULL, time_sim = NA_real_, time_fit = NA_real_, sizes = NULL,
    realized_degree = NULL, density = NULL, degenerate = NULL,
    seed = design$unit_seed(u$idx, u$n, u$r), sim_burnin = mc$sim_burnin,
    calibration = c(edges = cal$edges, edges_logn = cal$edges_logn),
    fit_args = mc$fit_args, timeout = tmax, alpha = alpha,
    provenance = prov
  )

  tryCatch({
    set.seed(out$seed)
    t0 <- proc.time()[["elapsed"]]
    nets <- suppressWarnings(
      pow_sim_networks(pr, sp, u$n, burnin = mc$sim_burnin, calibration = cal)
    )
    out$time_sim <- proc.time()[["elapsed"]] - t0
    out$sizes <- attr(nets, "sizes")
    out$realized_degree <- attr(nets, "mean_degree")
    out$density <- attr(nets, "density")
    out$degenerate <- attr(nets, "degenerate")

    # A degenerate sample carries no information about the parameters and is
    # costly to fit (see pow_empirical()); it is recorded as a failure.
    if (any(out$degenerate)) {
      out$message <- "degenerate simulated sample"
    } else {
      t0 <- proc.time()[["elapsed"]]
      fit <- do.call(pow_fit, c(list(nets, sp, alpha = alpha, timeout = tmax),
                                mc$fit_args))
      out$time_fit <- proc.time()[["elapsed"]] - t0
      out$converged <- isTRUE(attr(fit, "converged"))
      out$message <- attr(fit, "message")
      out$fit <- data.frame(fit)
      out$edges <- attr(fit, "edges")
    }
  }, error = function(e) {
    out$message <<- conditionMessage(e)
  })
  out
}

done <- parallel::mclapply(seq_len(nrow(units)), function(i) {
  u <- units[i, ]
  res <- run_unit(u)
  save_atomic(res, u$file)
  cat(sprintf("%s n = %d r = %d: %s (%.0f s)\n", u$id, u$n, u$r,
              if (res$converged) "converged" else
                paste("not converged:", res$message),
              sum(res$time_sim, res$time_fit, na.rm = TRUE)))
  TRUE
}, mc.cores = cores, mc.preschedule = FALSE)

# A worker that died (out of memory, say) returns an error, not TRUE; its unit
# has no cache file and is refit on the next run.
lost <- sum(!vapply(done, isTRUE, TRUE))
if (lost) message(lost, " units were lost; rerun to refit them")

if (is.na(opt("task", NA))) summarize()
if (lost) quit(save = "no", status = 1)
