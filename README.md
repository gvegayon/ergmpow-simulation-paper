<!-- Generated using AI (Claude). Not yet reviewed by a human. -->

# Empirical validation of the analytic power

This repository checks ergmpow's analytic power (`pow_calc()` / `pow_curve()`) against
brute force. For each condition and sample size n, it simulates R = 1,000 samples
of n networks, fits the ERGM to each with `pow_fit()`, and compares the share
of fits whose Wald test rejects with the correct sign (empirical power) with
the analytic curve. The plan is in [validation-plan.md](validation-plan.md).
The package itself is at <https://github.com/gvegayon/ergmpow>; this
repository holds only the simulation study. It was split out of the package's
`paper/` folder, with its history.

## Installing ergmpow

The study needs the ergmpow version it was written against, which adds to
`pow_fit()` and `pow_calibrate()` what the scripts use. Until that code is on
the package's main branch, install it from the commit the results come from:

```r
remotes::install_github("gvegayon/ergmpow@4c9bcee42a65e2e4ca9a1ca8f0a3ec2fe6f80a14")
```

To work against a local checkout of the package instead, set
`ERGMPOW_PATH=/path/to/ergmpow` and the scripts load it with `pkgload`.

| File | What it does |
|---|---|
| `design.R` | The design: conditions, spec, priors, n grid, R, MCMC settings, seeds |
| `common.R` | Shared helpers: CLI parsing, atomic saves, loading ergmpow |
| `analytic.R` | Analytic power per condition: reference curve + 100 cheap replicates |
| `empirical.R` | Empirical fits, one slice of the (condition, n, r) units per call |
| `slurm.R`, `slurm.sh` | Controller: submits a script as a Slurm job array, then summarizes |
| `array.sh` | One array task without the controller, to spread a run over several clusters and partitions |
| `collect.R` | Caches → `results/summary/*.csv` |
| `report.qmd` | Figures and tables |
| `simulations.R` | The original analytic script, kept as is (superseded by `analytic.R`) |
| `published-studies.R` | Power of the published null results in the paper's application section (table `tab:results`) |

## Design

- **Model**: the regular (unconditional) ERGM, ergmpow's default. Each
  condition's edges coefficient is calibrated once to its mean degree
  (`design.R`'s `calibration()`, saved in `results/calibration/`) and shared
  by the analytic reference curve and every empirical fit. Fits use
  `ergm::ergm()` with its defaults, through `pow_fit()`; only the
  log-likelihood, which the Wald tests don't use, is skipped
  (`eval.loglik = FALSE`).
- **Conditions** (phase 1): size {15, 30, 50, 100} × mean degree
  {3, 5, 7, 9, 12} with density ≤ 0.5, which leaves 18 conditions. Spec
  `0.5*nodematch('gender') + 0.2*gwesp(.3) - 0.2*gwdsp(.2)`. (The original
  `+0.2*gwdsp(.2)` makes the regular ERGM near-degenerate at 50-100 nodes, so
  its edges coefficient could not be calibrated there.) Phase 2 adds
  size 500 after the pilot.
- **Null arm**: the same spec with `0*nodematch('gender')`, on sizes 15 and 50 ×
  k ∈ {3, 7}.
- **n per size**: 15 → 10, 20, 40; 30 → 5, 10, 20, 40; 50 → 5, 10, 20;
  100 → 5, 10; 500 → 5. The null arm adds n = 5 at size 15.
- 54 power cells + 14 null cells = 68 cells × R = 1,000 = 68,000 fits in
  phase 1; phase 2 adds 5 cells (5,000 fits).
- The MCMC burn-in and interval of the simulations (and of the calibration
  and reference information) grow with the edge count (`design.R`'s
  `mcmc()`), with the package defaults as the floor. The pilot confirms or
  revises this.
- Every fit has its own seed (`unit_seed()`), so results don't depend on which
  task or worker runs it.

## Running locally

From the repository root, with ergmpow installed (see above).

```sh
make smoke                 # 2 conditions × n ∈ {5, 10} × R = 2, results-smoke/
make analytic CORES=8      # analytic power, phase-1 conditions, results/analytic/
make run CORES=8           # the full phase-1 empirical run (days on a laptop)
make collect               # results/summary/*.csv
make report                # report.md (needs quarto)
```

Rerunning any of them skips what is cached. A run that is killed part-way
resumes where it stopped.

## Published studies

`published-studies.R` computes the numbers of the paper's table of published null results (`tab:results`, section "Application on published studies"). For each effect it gives the power at the study's own number of networks, the number of networks a pooled ERGM needs for 80% power, the jackknife Monte Carlo standard error of that number (`n_mcse`), and a 95% interval for it, `n_star` ± 1.96 `n_mcse` rounded up to whole networks.

The effects are:

- Lubbers (2003); Lubbers & Snijders (2007), girls' networks: ethnic homophily (`nodematch.minority`).

- Goodreau, Kitts & Morris (2009), large school (`faux.magnolia.high`): Hispanic homophily (`nodematch.race.3`).

- Goodreau, Kitts & Morris (2009), small school (`faux.mesa.high`): Hispanic homophily (`nodematch.race.3`).

- de la Haye, Robins, Mohr & Wilson (2010), boys, network 3: similar high-calorie food (`absdiff.food`).

The studies, their priors and specifications are ergmpow's `pow_studies` dataset, and their power is `pow_studies_power`; see `vignette("published-studies")` in the package for how each was built. Neither is on the package's main branch yet, so this script needs a different ergmpow commit from the simulation study, the head of [PR #29](https://github.com/gvegayon/ergmpow/pull/29):

```r
remotes::install_github("gvegayon/ergmpow@cd8e3662ae37fce3aac29d3b5a237034010aa6bc")
```

`ERGMPOW_PATH` works here too. The script reruns each study's simulation exactly as the package's `data-raw/pow_studies_power.R` did (`set.seed(2810)`, the stored MCMC burn-in and `pow_information()`'s other defaults), so the standard error belongs to the same simulation as the published power. If the power or the required number of networks differ from those stored in `pow_studies_power`, it stops: the installed ergmpow is not the one the dataset was built with.

```sh
make published                    # or: Rscript published-studies.R
```

It takes about a minute, most of it for the large school, and writes `results/summary/published_studies.csv`, one row per effect:

| Column | |
|---|---|
| `id`, `citation`, `label`, `effect`, `term` | The entry of `pow_studies` and the statistic tested |
| `observed`, `n`, `estimate`, `se` | The published result, the number of networks behind it, and its estimate and SE |
| `theta` | The effect size used: the estimate on `ergm`'s scale (for Lubbers, `difethnic` with its sign flipped to `nodematch`) |
| `burnin` | MCMC burn-in of the simulation |
| `power`, `se_ergmpow` | Power and predicted SE at `n` networks, two-sided Wald test at the 5% level |
| `n_required` | Networks needed for 80% power, rounded up |
| `n_star`, `n_mcse` | The same number unrounded, and its jackknife Monte Carlo standard error |
| `n_low`, `n_high` | The 95% interval for it, `n_star` ± 1.96 `n_mcse`, rounded up |
| `ergmpow`, `ergmpow_sha`, `ergm` | Versions used (`ergmpow_sha` is empty when ergmpow is loaded from `ERGMPOW_PATH`) |

The interval reflects simulation error only, not uncertainty in the priors or the effect sizes.

## Running on CHPC

```sh
module load R/4.4.2
Rscript -e 'remotes::install_github("gvegayon/ergmpow@4c9bcee42a65e2e4ca9a1ca8f0a3ec2fe6f80a14")'
cd ergmpow-simulation-paper && mkdir -p logs

# Smoke test through Slurm
ARGS=--smoke NJOBS=2 CORES=2 sbatch --export=ALL slurm.sh

# Pilot: every condition (both phases and arms) at its largest n, R = 10
ARGS=--pilot NJOBS=50 sbatch --export=ALL slurm.sh      # or: make pilot

# Phase 1 as two arrays of 500 tasks, one per preemptable partition (each has
# its own limit of 1,000 jobs), then phase 2
NJOBS=1000 TASKS=1-500 sbatch --export=ALL slurm.sh
NJOBS=1000 TASKS=501-1000 PARTITION=notchpeak-guest ACCOUNT=owner-guest \
  sbatch --export=ALL slurm.sh
PHASE=2 R=500 sbatch --export=ALL slurm.sh

# Analytic power for the 500-node conditions
SCRIPT=analytic.R PHASE=2 NJOBS=10 sbatch --export=ALL slurm.sh
```

**Several clusters.** slurmR only submits to (and polls) the local cluster.
To spread a run over notchpeak, kingspeak and granite, submit `array.sh`
directly, one array per partition, all with the same `NTASKS` (see its header):

```sh
export SCRIPT=empirical.R NTASKS=400 ARGS=
sbatch --export=ALL --array=1-100   -p notchpeak-guest -A owner-guest --qos=notchpeak-guest array.sh
sbatch --export=ALL --array=201-300 -M kingspeak -p kingspeak-guest -A owner-guest --qos=kingspeak-guest array.sh
# ...then, on a compute node:
Rscript --vanilla empirical.R --summarize --dir=results
```

`slurm.sh` runs the controller (`slurm.R`) on one CPU of `notchpeak-freecycle`.
The controller submits the array tasks with `slurmR::Slurm_lapply()`. Each task
requests `CPUS` CPUs and `MEM` memory and runs `CORES` workers on its slice of
the units. When the tasks finish, it runs the summary. Settings are environment
variables:

| Variable | Default | |
|---|---|---|
| `SCRIPT` | `empirical.R` | or `analytic.R` |
| `PHASE` | `1` | `2`, or `1,2` |
| `R` | design (1,000) | replicates |
| `NJOBS` | 100 | number of slices of the work |
| `TASKS` | `1-NJOBS` | the slices this array runs, to split one run across partitions |
| `CORES`, `CPUS` | 8, 8 | workers and CPUs per task. Each `pow_fit()` runs in a callr child while its parent waits, so a worker keeps one CPU busy |
| `MEM` | `7G` | per task |
| `TIMEOUT` | design | seconds per fit. The design scales it with n and the edge count |
| `PARTITION`, `ACCOUNT`, `QOS` | `notchpeak-freecycle`, `vegayon`, partition | where the tasks run |
| `TIME` | `12:00:00` | walltime per task |
| `EXCLUDE` | `notch031` | nodes to avoid |
| `DIR` | `results` (`results-smoke`, `results-pilot` with those flags) | output root |
| `ARGS` | | extra arguments: `--smoke`, `--pilot` |

Check what is available with `mychpc batch`. `notchpeak-freecycle` (account
`vegayon`) and `notchpeak-guest` (account `owner-guest`) are preemptable, and
each allows 1,000 submitted jobs per user (array tasks count one by one). A
preempted task is cancelled. To recover, resubmit the same command: only the
missing units are refit. A pending job can be moved with
`scontrol update JobId=<id> Partition=... Account=... QOS=...`. `vegayon-np`
(the group's node, not preempted) suits tests and `make report`.

**Monitoring.**

```sh
squeue -u $USER
find results/cache -name 'r*.rds' | wc -l           # fits done (68,000 in phase 1)
tail logs/ergmpow-ctl-*.out
```

**Don't reinstall ergmpow while jobs run.** Each task loads the installed
package when it starts. A reinstall part-way through mixes two versions in one
cache. Every cache file records the ergmpow version and git SHA.

Changing the MCMC settings in `design.R` changes the results. Keep runs with
different settings in different `DIR`s, and delete `results/calibration/` when
the calibration settings change. The pilot already writes to its own
(`results-pilot`).

## Outputs

- `results/calibration/<id>.rds`: the condition's calibrated edges
  coefficient (`pow_calibrate()`), shared by every script and task.
- `results/analytic/<id>.rds`: reference information, curve and required n,
  plus the 100 cheap replicates.
- `results/cache/<id>/n<NN>/r<RRRR>.rds`: one fit, holding the term table,
  convergence, message, timings, realized sizes, degree and density, seed,
  settings and provenance. Networks are not saved.
- `results/summary/`: `empirical.csv`, `failures.csv`, `analytic.csv`,
  `analytic_n.csv` and `comparison.csv` (see the header of `collect.R`), and
  `published_studies.csv` (see "Published studies"). These small CSVs are the
  only results tracked by git.

## Compute

From the pilot of 2026-11-06 (regular ERGM, spec with `-0.2*gwdsp(.2)`, R = 10
per condition at its largest n; `results-pilot/`). Fit times are wall
seconds per fit, one CPU each, from both notchpeak and kingspeak nodes (the
latter older, so somewhat slower). Projected fit-hours scale the pilot median
linearly in n over the condition's n grid.

| condition | n (pilot) | median fit (s) | p95 fit (s) | not converged | projected fit-hours, all n (R = 1,000) |
|---|---|---|---|---|---|
| s015-k03-null | 40 | 11 | 17 | 0/10 | 5 |
| s015-k03-power | 40 | 10 | 15 | 0/10 | 5 |
| s015-k05-power | 40 | 19 | 32 | 0/10 | 9 |
| s015-k07-null | 40 | 14 | 20 | 0/10 | 7 |
| s015-k07-power | 40 | 16 | 24 | 0/10 | 8 |
| s030-k03-power | 40 | 16 | 25 | 0/10 | 8 |
| s030-k05-power | 40 | 58 | 77 | 0/10 | 30 |
| s030-k07-power | 40 | 165 | 302 | 0/10 | 86 |
| s030-k09-power | 40 | 156 | 294 | 0/10 | 81 |
| s030-k12-power | 40 | 90 | 143 | 0/10 | 47 |
| s050-k03-null | 20 | 10 | 19 | 0/10 | 5 |
| s050-k03-power | 20 | 14 | 23 | 0/10 | 7 |
| s050-k05-power | 20 | 23 | 34 | 0/10 | 11 |
| s050-k07-null | 20 | 1752 | 1752 | 10/10 | 852 |
| s050-k07-power | 20 | 1752 | 1753 | 9/10 | 852 |
| s050-k09-power | 20 | 2253 | 2253 | 10/10 | 1095 |
| s050-k12-power | 20 | 3004 | 3004 | 10/10 | 1460 |
| s100-k03-power | 10 | 15 | 25 | 0/10 | 6 |
| s100-k05-power | 10 | 33 | 40 | 0/10 | 14 |
| s100-k07-power | 10 | 38 | 65 | 0/10 | 16 |
| s100-k09-power | 10 | 2253 | 2253 | 7/10 | 939 |
| s100-k12-power | 10 | 143 | 205 | 0/10 | 60 |
| s500-k03-power | 5 | 22 | 38 | 0/10 | 6 |
| s500-k05-power | 5 | 45 | 62 | 0/10 | 13 |
| s500-k07-power | 5 | 97 | 125 | 0/10 | 27 |
| s500-k09-power | 5 | 142 | 260 | 0/10 | 39 |
| s500-k12-power | 5 | 450 | 715 | 0/10 | 125 |

Five dense conditions at 50-100 nodes (50 nodes with k = 7, 9, 12, and 100
nodes with k = 9; 50 nodes k = 7 in both arms) mostly hit the time limit:
their mean degree sits where it rises steeply with the edges coefficient, and
ergm's MCMLE struggles there. Their projections are mostly time spent on
timeouts. Phase 1 without them is 54 cells, about 400 fit-hours, and phase 2
about 200; they are run separately after a probe with a longer limit
(`results-probe/`, `--timeout=9000`).

Agreement in the pilot, over the 19 clean conditions with an analytic curve:
mean |empirical - analytic power| 0.017; median ratio of the mean estimated
SE to the analytic SE 1.01, and of the empirical SD of the estimates to the
analytic SE 0.99.
