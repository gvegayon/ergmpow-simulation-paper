#!/usr/bin/env Rscript
# Generated using AI (Claude). Not yet reviewed by a human.
#
# Usage: Rscript published-studies.R [--out=results/summary/published_studies.csv]
#
# Power of the published null results in the paper's section "Application on
# published studies" (the table `tab:results`). For each effect it reports the
# power at the study's own number of networks, the number of networks a pooled
# ERGM needs for 80% power, the jackknife Monte Carlo standard error of that
# number, and a 95% interval for it.
#
# The studies come from ergmpow's `pow_studies` dataset, and the power from
# `pow_studies_power`. This script reruns each study's simulation exactly as
# ergmpow's data-raw/pow_studies_power.R did (set.seed(2810), the stored MCMC
# burn-in, pow_information()'s other defaults), so the jackknife standard error
# belongs to the same simulation as the published power. It stops if the power
# or the required number of networks differ from the stored ones.
#
# Needs the ergmpow commit given in README.md, or ERGMPOW_PATH set to a checkout
# of it. Takes about a minute, most of it for the large school.
f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(f)) setwd(dirname(normalizePath(f)))
source("common.R")
load_ergmpow()

out   <- opt("out", file.path("results", "summary", "published_studies.csv"))
pow   <- 0.8
alpha <- 0.05

# The effects of the table: the entry of `pow_studies` and the statistic.
effects <- data.frame(
  id   = c(
    "lubbers2007_girls",
    "goodreau2009_large",
    "goodreau2009_small",
    "delahaye2010_m3"
  ),
  term = c(
    "nodematch.minority",
    "nodematch.race.3",
    "nodematch.race.3",
    "absdiff.food"
  ),
  stringsAsFactors = FALSE
)

one_effect <- function(id, term) {
  study  <- pow_studies[[id]]
  stored <- pow_studies_power[
    pow_studies_power$id == id & pow_studies_power$term == term, ,
    drop = FALSE
  ]
  if (nrow(stored) != 1L) {
    stop("Expected one row of pow_studies_power for ", id, " / ", term, ".")
  }

  set.seed(2810)
  info <- pow_information(study$prior, study$spec, burnin = stored$burnin)
  req  <- pow_calc(info, pow = pow, alpha = alpha)
  req  <- req[req$term == term, ]
  curv <- pow_curve(info, n = stored$n, alpha = alpha)
  curv <- curv[curv$term == term, ]

  # The unrounded number of networks, as pow_calc() computes it.
  v      <- diag(solve(info$info))[[term]]
  z      <- stats::qnorm(1 - alpha / 2) + stats::qnorm(pow)
  n_star <- z^2 * v / info$theta[[term]]^2

  if (!isTRUE(all.equal(curv$power, stored$power)) ||
      req$n != stored$n_required) {
    stop(
      id, ": the simulation does not reproduce pow_studies_power (power ",
      format(curv$power), " vs ", format(stored$power), ", n ", req$n,
      " vs ", stored$n_required, "). Install the ergmpow commit in README.md."
    )
  }

  data.frame(
    id         = id,
    citation   = stored$citation,
    label      = stored$label,
    effect     = stored$effect,
    term       = term,
    observed   = stored$observed,
    n          = stored$n,
    estimate   = stored$estimate,
    se         = stored$se,
    theta      = info$theta[[term]],
    burnin     = stored$burnin,
    power      = curv$power,
    se_ergmpow = curv$se,
    n_required = req$n,
    n_star     = n_star,
    n_mcse     = req$n_mcse,
    n_low      = ceiling(n_star - stats::qnorm(0.975) * req$n_mcse),
    n_high     = ceiling(n_star + stats::qnorm(0.975) * req$n_mcse),
    stringsAsFactors = FALSE
  )
}

res <- do.call(rbind, Map(one_effect, effects$id, effects$term))
rownames(res) <- NULL

prov <- provenance()
res$ergmpow     <- prov$ergmpow
res$ergmpow_sha <- prov$ergmpow_sha
res$ergm        <- prov$ergm

dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
utils::write.csv(res, out, row.names = FALSE)

print(
  res[, c("id", "power", "n_required", "n_star", "n_mcse", "n_low", "n_high")],
  digits = 3
)
message("Wrote ", out)
