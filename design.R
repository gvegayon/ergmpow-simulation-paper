# Generated using AI (Claude). Not yet reviewed by a human.
#
# The design of the empirical validation of ergmpow's analytic power: the
# conditions, specification, priors, sample sizes, replicates and MCMC
# settings. Sourced by analytic.R, empirical.R and collect.R, which only read
# `design`. See validation-plan.md.

# Conditions ------------------------------------------------------------------

# The empirical conditions: size x mean degree with density <= 0.5. Phase 1 is
# sizes 15-100; size 500 (phase 2) runs only after the timing pilot.
make_conditions <- function() {
  grid <- expand.grid(
    mean_degree = c(3, 5, 7, 9, 12),
    size        = c(15, 30, 50, 100, 500)
  )
  grid <- grid[grid$mean_degree / (grid$size - 1) <= 0.5, ]
  power <- data.frame(grid, arm = "power")
  # The null (type-I error) arm, on a subset of conditions.
  null <- grid[grid$size %in% c(15, 50) & grid$mean_degree %in% c(3, 7), ]
  null <- data.frame(null, arm = "null")

  out <- rbind(power, null)
  out$phase <- ifelse(out$size == 500, 2L, 1L)
  out$id <- sprintf("s%03d-k%02d-%s", out$size, out$mean_degree, out$arm)
  # `idx` enters the seed of every fit (unit_seed()); it is fixed by this
  # table's construction, so new conditions must be appended, not inserted.
  out$idx <- seq_len(nrow(out))
  rownames(out) <- NULL
  out[, c("id", "idx", "size", "mean_degree", "arm", "phase")]
}

# The analytic grid of simulations.R (5 sizes x mean degree 3:12, power arm),
# plus the empirical conditions it lacks (the null arm). analytic.R computes
# all of them; collect.R compares the empirical ones.
make_analytic_conditions <- function(conditions) {
  grid <- expand.grid(mean_degree = 3:12, size = c(15, 30, 50, 100, 500))
  grid <- data.frame(grid, arm = "power")
  grid$phase <- ifelse(grid$size == 500, 2L, 1L)
  grid$id <- sprintf("s%03d-k%02d-%s", grid$size, grid$mean_degree, grid$arm)
  out <- rbind(
    conditions[, c("id", "size", "mean_degree", "arm", "phase")],
    grid[!grid$id %in% conditions$id, c("id", "size", "mean_degree", "arm", "phase")]
  )
  out$idx <- seq_len(nrow(out))
  rownames(out) <- NULL
  out
}

# Model -----------------------------------------------------------------------

# gwdsp is negative: with the edge count free, +0.2 * gwdsp(.2) made the
# regular ERGM near-degenerate at 50-100 nodes (no edges coefficient gave
# mean degrees between about 4.6 and 8 at 50 nodes), and the calibration to
# the mean degree failed in 9 of 22 phase-1 conditions. Negative gwdsp is also
# the usual sign in fitted ERGMs.
spec <- function(arm) {
  switch(arm,
    power = ergmpow::pow_spec(
      ~ 0.5 * nodematch('gender') + 0.2 * gwesp(.3, fixed = TRUE) +
        -0.2 * gwdsp(.2, fixed = TRUE)
    ),
    null = ergmpow::pow_spec(
      ~ 0 * nodematch('gender') + 0.2 * gwesp(.3, fixed = TRUE) +
        -0.2 * gwdsp(.2, fixed = TRUE)
    ),
    stop("unknown arm ", arm)
  )
}

# A regular (unconditional) ERGM: the edges coefficient is calibrated to the
# mean degree k (see calibration() below). Sizes are constant within a
# condition, so the size adjustment (edges_logn, -1 by default) only shifts the
# edges coefficient.
prior <- function(size, k) {
  ergmpow::pow_net_prior(
    size           ~ constant(size),
    mean_degree    ~ k,
    node('gender') ~ bernoulli(p = 0.5)
  )
}

# Sample sizes ----------------------------------------------------------------

# Networks per study, pre-specified per size: a large network carries several
# times the information of a small one, so the corners where power is ~0
# (small networks, n = 5) or ~1 (large networks, n = 40) are skipped. The null
# arm adds n = 5 at size 15, where the Wald test is known to over-reject.
n_grid <- function(size, arm = "power") {
  n <- switch(as.character(size),
    "15"  = c(10, 20, 40),
    "30"  = c(5, 10, 20, 40),
    "50"  = c(5, 10, 20),
    "100" = c(5, 10),
    "500" = 5,
    stop("no n grid for size ", size)
  )
  if (arm == "null" && size == 15) n <- c(5, n)
  as.integer(n)
}

# MCMC settings ---------------------------------------------------------------

# The package defaults for simulation were tuned on 20-40 nodes with mean
# degree 3-5, about 60 edges. Burn-in and interval of the simulations grow with
# the edge count from there, with the defaults as a floor. The fits use
# ergm::ergm()'s defaults; `fit_args` only skips the log-likelihood, which the
# Wald tests do not use.
mcmc <- function(size, k, n = 10L) {
  m_edges <- k * size / 2
  scale <- max(1, m_edges / 60)
  list(
    m_edges   = m_edges,
    scale     = scale,
    # pow_sim_networks()
    sim_burnin = as.integer(ceiling(20000 * scale)),
    # pow_information() (reference curve) and pow_calibrate()
    info_burnin   = as.integer(ceiling(20000 * scale)),
    info_interval = as.integer(ceiling(1024 * scale)),
    # pow_fit(), passed on to ergm::ergm()
    fit_args = list(eval.loglik = FALSE),
    # Fit time grows with the number of networks and their size.
    timeout = max(600, ceiling(30 * n * scale))
  )
}

# Seeds -----------------------------------------------------------------------

seed <- 20261106L

# A seed per work unit, from the condition's index, n and r, so a fit does not
# depend on which task runs it. Distinct for idx < 40, n < 100 and r < 10000.
unit_seed <- function(idx, n, r) {
  as.integer(seed + 1e6 * idx + 1e4 * n + r)
}

# Calibration -----------------------------------------------------------------

# The edges coefficient of a condition, calibrated once and shared by every
# fit and by the reference analytic curve, saved in `dir`. The seed comes from
# the condition's size, mean degree and arm (not from `idx`, which differs
# between the empirical and analytic tables), so whichever script or task
# computes it gets the same value.
calibration <- function(cond, dir = "results/calibration") {
  file <- file.path(dir, paste0(cond$id, ".rds"))
  if (file.exists(file)) return(readRDS(file))
  mc <- mcmc(cond$size, cond$mean_degree)
  code <- cond$size * 100 + cond$mean_degree + if (cond$arm == "null") 50 else 0
  calibrate <- function(tol) {
    set.seed(as.integer(seed + 7919 * code))
    ergmpow::pow_calibrate(
      prior(cond$size, cond$mean_degree), spec(cond$arm),
      burnin = mc$info_burnin, interval = mc$info_interval, tol = tol
    )
  }
  # Where the mean degree rises steeply with the edges coefficient, the 2%
  # default can be out of reach (100 nodes, k = 9: 8.6 and 9.25 a thousandth
  # apart). Both sides of the comparison share the calibration, so a looser
  # target costs nothing there.
  cal <- tryCatch(calibrate(0.02), error = function(e) calibrate(0.05))
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  tmp <- tempfile(tmpdir = dir, fileext = ".tmp")
  saveRDS(cal, tmp)
  file.rename(tmp, file)
  cal
}

# The design ------------------------------------------------------------------

conditions <- make_conditions()

design <- list(
  conditions          = conditions,
  analytic_conditions = make_analytic_conditions(conditions),
  spec                = spec,
  prior               = prior,
  n_grid              = n_grid,
  mcmc                = mcmc,
  calibration         = calibration,
  unit_seed           = unit_seed,
  R                   = 1000L,
  alpha               = 0.05,
  seed                = seed,
  analytic = list(
    n_setups_ref   = 200L,  # reference curve
    n_setups_cheap = 10L,   # the user-level call of simulations.R ...
    reps_cheap     = 100L,  # ... repeated this many times
    n_curve        = 1:40,
    pow            = c(0.8, 0.95)
  )
)
