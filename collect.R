#!/usr/bin/env Rscript
# Generated using AI (Claude). Not yet reviewed by a human.
#
# Usage: Rscript paper/collect.R [--dir=results] [--analytic=results/analytic]
#          [--cores=$SLURM_CPUS_PER_TASK]
#
# Turns the caches into tidy CSVs in <dir>/summary/:
#
# - empirical.csv: per (condition, n, term), the empirical power among
#   converged fits (as pow_empirical()), with failures counted as
#   non-rejections (power_all), its Monte Carlo SE and Clopper-Pearson
#   interval, coverage, mean SE, SD of the estimates, bias and fit time.
# - failures.csv: units by condition, n and reason they did not converge.
# - analytic.csv: per (condition, term, n = 1:40), the reference analytic
#   power and SE, and the 2.5/50/97.5% quantiles of the cheap replicates.
# - analytic_n.csv: required n for power 0.8 and 0.95, reference and cheap.
# - comparison.csv: empirical.csv joined with analytic.csv at the same n.
#
# Needs base R only (not ergmpow). Either cache may be missing.
f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(f)) setwd(dirname(normalizePath(f)))
source("common.R")

dir      <- opt("dir", "results")
analytic <- opt("analytic", file.path("results", "analytic"))
cores    <- as.integer(opt("cores", Sys.getenv("SLURM_CPUS_PER_TASK", "1")))
out_dir  <- file.path(dir, "summary")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

read_all <- function(files) {
  parallel::mclapply(files, readRDS, mc.cores = cores)
}
q <- function(x, p) stats::quantile(x, p, names = FALSE, na.rm = TRUE)
`%||%` <- function(x, y) if (is.null(x)) y else x
write <- function(x, name) {
  utils::write.csv(x, file.path(out_dir, name), row.names = FALSE)
  cat("Wrote", file.path(out_dir, name), "(", nrow(x), "rows )\n")
}

# Empirical -------------------------------------------------------------------

files <- list.files(file.path(dir, "cache"), "^r[0-9]+\\.rds$",
                    recursive = TRUE, full.names = TRUE)
emp <- NULL
if (length(files)) {
  x <- read_all(files)

  units <- do.call(rbind, lapply(x, function(z) data.frame(
    id = z$id, size = z$size, mean_degree = z$mean_degree, arm = z$arm,
    n = z$n, r = z$r, converged = z$converged,
    message = if (is.na(z$message)) "" else z$message,
    time_sim = z$time_sim, time_fit = z$time_fit
  )))
  ok <- vapply(x, function(z) isTRUE(z$converged) && !is.null(z$fit) &&
                 nrow(z$fit) > 0L, TRUE)
  units$converged <- ok

  fails <- units[!units$converged, ]
  if (nrow(fails)) {
    fails$message[!nzchar(fails$message)] <- "not converged"
    fails <- stats::aggregate(r ~ id + n + message, data = fails, FUN = length)
    names(fails)[names(fails) == "r"] <- "units"
  } else {
    fails <- data.frame(id = character(0), n = integer(0),
                        message = character(0), units = integer(0))
  }
  write(fails, "failures.csv")

  totals <- stats::aggregate(
    cbind(R_total = 1, E_eff = converged) ~ id + n, data = units, FUN = sum
  )
  fit_time <- stats::aggregate(
    time_fit ~ id + n, data = units, FUN = stats::median, na.action = na.pass,
    na.rm = TRUE
  )
  names(fit_time)[3] <- "median_time_fit"

  long <- do.call(rbind, lapply(x[ok], function(z) data.frame(
    id = z$id, n = z$n, r = z$r, z$fit[, c("term", "estimate", "se", "truth",
                                           "reject", "covered")]
  )))
  if (!is.null(long)) {
    emp <- do.call(rbind, lapply(
      split(long, list(long$id, long$n, long$term), drop = TRUE),
      function(d) {
        k <- sum(d$reject)
        m <- nrow(d)
        ci <- stats::binom.test(k, m)$conf.int
        data.frame(
          id = d$id[1], n = d$n[1], term = d$term[1], truth = d$truth[1],
          rejects = k, power = k / m,
          mcse = sqrt(k / m * (1 - k / m) / m),
          ci_low = ci[1], ci_high = ci[2],
          coverage = mean(d$covered), mean_se = mean(d$se),
          sd_est = if (m > 1) stats::sd(d$estimate) else NA_real_,
          bias = mean(d$estimate - d$truth)
        )
      }
    ))
    emp <- merge(totals, emp, by = c("id", "n"))
    emp <- merge(emp, fit_time, by = c("id", "n"), all.x = TRUE)
    emp <- merge(unique(units[, c("id", "size", "mean_degree", "arm")]), emp,
                 by = "id")
    emp$fail_rate <- 1 - emp$E_eff / emp$R_total
    emp$power_all <- emp$rejects / emp$R_total
    emp <- emp[order(emp$arm, emp$size, emp$mean_degree, emp$term, emp$n), c(
      "id", "size", "mean_degree", "arm", "n", "term", "truth", "R_total",
      "E_eff", "fail_rate", "rejects", "power", "power_all", "mcse", "ci_low",
      "ci_high", "coverage", "mean_se", "sd_est", "bias", "median_time_fit"
    )]
    rownames(emp) <- NULL
    write(emp, "empirical.csv")
  }
}

# Analytic --------------------------------------------------------------------

files <- list.files(analytic, "\\.rds$", full.names = TRUE)
ana <- NULL
if (length(files)) {
  x <- read_all(files)

  ana <- do.call(rbind, lapply(x, function(z) {
    cond <- z$condition
    ref <- z$ref_curve
    if (is.null(z$cheap_curve)) {
      z$cheap_curve <- data.frame(term = character(0), n = integer(0),
                                  power = numeric(0), se = numeric(0))
    }
    cheap <- split(z$cheap_curve, list(z$cheap_curve$term, z$cheap_curve$n),
                   drop = TRUE)
    cheap <- do.call(rbind, lapply(cheap, function(d) data.frame(
      term = d$term[1], n = d$n[1],
      cheap_q025 = q(d$power, 0.025), cheap_q50 = q(d$power, 0.5),
      cheap_q975 = q(d$power, 0.975), cheap_se_q50 = q(d$se, 0.5)
    )))
    ref <- data.frame(term = ref$term, n = ref$n, power_analytic = ref$power,
                      se_analytic = ref$se,
                      cheap_failed = z$cheap_failed %||% 0L)
    out <- if (is.null(cheap)) {
      transform(ref, cheap_q025 = NA_real_, cheap_q50 = NA_real_,
                cheap_q975 = NA_real_, cheap_se_q50 = NA_real_)
    } else merge(ref, cheap, by = c("term", "n"), all.x = TRUE)
    data.frame(id = cond$id, size = cond$size, mean_degree = cond$mean_degree,
               arm = cond$arm, out)
  }))
  ana <- ana[order(ana$arm, ana$size, ana$mean_degree, ana$term, ana$n), ]
  rownames(ana) <- NULL
  write(ana, "analytic.csv")

  req <- do.call(rbind, lapply(x, function(z) {
    cond <- z$condition
    if (is.null(z$cheap_n)) {
      z$cheap_n <- data.frame(term = character(0), power = numeric(0),
                              n = numeric(0))
    }
    cheap <- split(z$cheap_n, list(z$cheap_n$term, z$cheap_n$power),
                   drop = TRUE)
    cheap <- do.call(rbind, lapply(cheap, function(d) {
      n <- d$n[is.finite(d$n)]
      data.frame(
        term = d$term[1], power = d$power[1],
        cheap_q025 = q(n, 0.025), cheap_q50 = q(n, 0.5),
        cheap_q975 = q(n, 0.975)
      )
    }))
    ref_n <- z$ref_n[, c("term", "theta", "power", "n", "n_mcse", "binding")]
    out <- if (is.null(cheap)) {
      transform(ref_n, cheap_q025 = NA_real_, cheap_q50 = NA_real_,
                cheap_q975 = NA_real_)
    } else merge(ref_n, cheap, by = c("term", "power"), all.x = TRUE)
    data.frame(id = cond$id, size = cond$size, mean_degree = cond$mean_degree,
               arm = cond$arm, out)
  }))
  req <- req[order(req$arm, req$size, req$mean_degree, req$term, req$power), ]
  rownames(req) <- NULL
  write(req, "analytic_n.csv")
}

# Comparison ------------------------------------------------------------------

if (!is.null(emp) && !is.null(ana)) {
  cmp <- merge(
    emp,
    ana[, c("id", "term", "n", "power_analytic", "se_analytic", "cheap_q025",
            "cheap_q50", "cheap_q975")],
    by = c("id", "term", "n"), all.x = TRUE
  )
  cmp <- cmp[order(cmp$arm, cmp$size, cmp$mean_degree, cmp$term, cmp$n),
             c(names(emp), setdiff(names(cmp), names(emp)))]
  rownames(cmp) <- NULL
  write(cmp, "comparison.csv")

  cat("\nEmpirical vs analytic power\n")
  print(cmp[, c("id", "n", "term", "E_eff", "power", "power_analytic",
                "coverage")], digits = 3, row.names = FALSE)
}
