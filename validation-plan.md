<!-- Generated using AI (Claude). Not yet reviewed by a human. -->

# Plan: empirical validation of ergmpow's analytic power (`paper/`)

> **Update (2026-11-06).** After the first pilot, the validation uses the
> regular (unconditional) ERGM, now ergmpow's default, instead of the
> conditional one: each condition's edges coefficient is calibrated once to its
> mean degree and shared by the analytic and empirical sides, and `pow_fit()`
> fits with `ergm::ergm()` and its defaults (arguments passed through `...`).
> The package's own conditional estimator, whose 3-SE step cap could not reach
> the truth on 500-node networks within 30 iterations, is no longer used here.
> The spec's gwdsp effect is now **-0.2** (was +0.2): with the edge count
> free, +0.2 made the model near-degenerate at 50-100 nodes and the
> calibration failed in 9 of 22 phase-1 conditions.
> References below to `pow_control()`, to conditioning on the edge count and
> to `+0.2 * gwdsp(.2)` describe the original plan.

## Context

`paper/simulations.R` computes **analytic** power (`pow_calc()` / `pow_curve()`,
from the simulated Fisher information) over 50 conditions: network size
{15, 30, 50, 100, 500} × mean degree 3:12, spec
`0.5*nodematch('gender') + 0.2*gwesp(.3) + 0.2*gwdsp(.2)`, repeated 100 times
to show the Monte Carlo spread of the analytic estimate. The paper needs
evidence that this power is right: for each condition and sample size n
(networks per study), simulate R = 1,000 samples, fit the ERGM to each, and
compare the share of fits whose Wald test rejects with the correct sign
(**empirical power**) with the analytic curve.

Everything lives in `paper/` (already in `.Rbuildignore`), runs on a laptop,
and runs on CHPC through Slurm job arrays the same way as
`~/Documents/research/ergm-cond-consistency` (branch `chpc-slurm-container`):
a slurmR controller, `--task=i --ntasks=N` slices, one atomic cache file per
fit, and resubmission that refits only what is missing.

Decisions taken: **n from {5, 10, 20, 40}, pre-specified per size**;
**5 mean degrees** {3, 5, 7, 9, 12} with density ≤ 0.5; **sizes 15–100 first**,
500 only after a timing pilot (phase 2); a **null (type-I error) arm** on a
subset of conditions.

## What already exists (reuse, don't rewrite)

- `pow_sim_networks(prior, spec, n_networks, burnin)` (`R/simulate.R:156`):
  conditional simulation, marks degenerate networks.
- `pow_fit(nets, spec, control, alpha, timeout)` (`R/simulate.R:523`):
  per-network conditional Fisher-scoring fit in a callr child with a timeout;
  returns `term, estimate, se, truth, reject, covered` and a `converged` attr.
  This is the same Wald rule (sign condition) as `pow_curve()`.
- `pow_control()` (`R/simulate.R:294`): estimator settings.
- `pow_calc()`, `pow_curve()`, `pow_information()` (`R/information.R`).
- `pow_empirical()` (`R/power.R:280`) does the whole loop, but runs all
  E replicates in one call and can't be split into array slices. The paper
  runner copies its logic (simulate → degenerate check → fit → cache) with
  the exported functions above, keyed by (condition, n, r) so slices are
  independent. Its aggregation rules (power among converged fits, failure
  rate reported) are kept.
- Controller pattern: `ergm-cond-consistency/slurm.R` and
  `experiment-loglik/slurm.R` (env-var settings, `slurmR::Slurm_lapply`,
  host R, `OMP_NUM_THREADS=1`, summary at the end). CLI parsing (`flag()`,
  `opt()`) and atomic `save_atomic()` from `experiment-loglik/run.R`.

## Layout of `paper/`

```
paper/
  README.md          how to run locally and on CHPC; compute table (filled after pilot)
  Makefile           analytic, smoke, pilot, run, slurm, collect, report, clean
  simulations.R      original script, left untouched (superseded by analytic.R)
  design.R           the design: conditions, spec, n grid, R, MCMC settings
  analytic.R         analytic power per condition (generalizes simulations.R)
  empirical.R        empirical fits: one slice of the work units (array task)
  slurm.R, slurm.sh  controller: submits empirical.R as a job array
  collect.R          cache → tidy CSVs, joins analytic and empirical
  report.qmd         figures and tables for the paper
  results/           gitignored except small CSV summaries
    analytic/        <cond>.rds
    cache/<cond>/n<NN>/r<RRRR>.rds
    summary/         empirical.csv, analytic.csv, comparison.csv
  logs/              gitignored
```

All new files carry `# Generated using AI (Claude). Not yet reviewed by a human.`
Base R only (ggplot2 in the report); function style per CLAUDE.md.
Add `paper/results/cache/`, `paper/results/analytic/`, `paper/logs/` to `.gitignore`.

## `design.R` — one source of truth

Returns a list, sourced by every script:

- `conditions`: a pre-specified table, not a full cross. `size` in
  {15, 30, 50, 100} (phase 1) and 500 (phase 2, `phase` column),
  `mean_degree` in {3, 5, 7, 9, 12}, keeping only pairs with density
  `k / (size - 1) <= 0.5` (drops size 15 with k = 9 and 12), giving 18
  phase-1 conditions. `arm` = `"power"` for all, plus `"null"` for a subset
  (sizes 15 and 50 × k ∈ {3, 7}); `id` like `s030-k07-power`.
- `spec(arm)`: `power` → the spec of `simulations.R`; `null` →
  `0 * nodematch('gender') + 0.2 * gwesp(.3) + 0.2 * gwdsp(.2)`.
- `prior(size, k)`: `pow_net_prior(size ~ constant(size), mean_degree ~ k,
  node('gender') ~ bernoulli(p = 0.5))`, as now.
- `n_grid`: pre-specified **per size**, because a large network carries
  several times the information of a small one (n = 5 at 100 nodes is roughly
  n = 35 at 15 nodes for nodematch), so the uninformative corners (power ≈ 0
  for small networks at n = 5, ≈ 1 for large ones at n = 40) are skipped:

  | size | n | power cells |
  |---|---|---|
  | 15 | 10, 20, 40 | 3 k × 3 = 9 |
  | 30 | 5, 10, 20, 40 | 5 × 4 = 20 |
  | 50 | 5, 10, 20 | 5 × 3 = 15 |
  | 100 | 5, 10 | 5 × 2 = 10 |
  | 500 (phase 2) | 5 | 5 × 1 = 5 |

  The null arm uses its size's n, plus n = 5 at size 15 (where the Wald
  test is known to over-reject).
- `R = 1000`, `alpha = 0.05`, `seed = 20261106`.
- `mcmc(size, k)`: simulation burnin, `pow_control()` (burnin, interval, m,
  max_iter) and fit `timeout`, **scaled with the edge count**
  (`m_edges = k * size / 2`), since the defaults were tuned on 20–40 nodes.
  Starting rule: burnin and interval proportional to `m_edges` with the
  package defaults as floor; confirmed or revised by the pilot (below).
- `unit_seed(id, n, r)`: deterministic integer from the condition index, n
  and r, so a fit doesn't depend on which task runs it.

## `analytic.R`

For each condition (parallel over conditions with `parallel::mclapply`):

1. **Reference curve**: `pow_information(prior, spec, n_setups = 200,
   burnin/interval from design)` → `pow_curve(info, n = 1:40)` and
   `pow_calc(info, pow = c(.8, .95))`. This is the analytic value the
   empirical power is compared against.
2. **Spread of the cheap estimate** (what `simulations.R` does): 100
   replicates of `pow_calc(..., n_setups = 10)` + `pow_curve(n = 1:40)`,
   seeded per replicate; results stacked with one `rbind` at the end
   (not inside the loop).
3. Save `results/analytic/<id>.rds`; skip if present (cache).

Cheap (seconds per condition), so it runs locally; also has a Slurm path
via the same controller (`SCRIPT=analytic.R`) for the 500-node conditions.

## `empirical.R` (one array task)

CLI: `--task=i --ntasks=N --cores=C --R= --timeout= --dir= --phase=1|2
--smoke --pilot --summarize`.

1. Build work units `(id, n, r)` from `design.R`; order large-n / large-size
   first (long jobs first, as in `condergm::run_experiment`); keep units with
   `(row - 1) %% ntasks == task - 1`; drop units whose cache file exists.
2. Run units with `parallel::mclapply(mc.cores = cores)`; each unit:
   `set.seed(unit_seed)`, `pow_sim_networks()` (suppress warnings), if any
   network is degenerate record failure without fitting, else `pow_fit()`.
   Save `list(id, n, r, fit table, converged, message, time_sim, time_fit,
   sizes, mean_degree, density, ergmpow version + git SHA, SLURM_JOB_ID,
   node)` atomically. Errors are caught and cached as failures. Networks are
   not saved.
3. `--smoke`: 2 conditions × n ∈ {5, 10} × R = 2 into `results-smoke/`.
   `--pilot`: R = 10 for every condition at its largest n (the costliest point),
   which gives fit times for the compute projection and early coverage.

## `slurm.R` / `slurm.sh`

Adapted from `ergm-cond-consistency/slurm.R`, host R and the installed
ergmpow only (no container). Env vars: `SCRIPT` (empirical.R | analytic.R),
`PHASE`, `R`, `NJOBS`, `CORES`, `CPUS`, `MEM`, `TIMEOUT`, `PARTITION`,
`ACCOUNT`, `QOS`, `TIME`, `EXCLUDE`, `DIR`, `ARGS`. Defaults:
notchpeak-freecycle / account vegayon, `CPUS = CORES = 8` (each pow_fit runs
in a callr child while its parent waits), `MEM = 7G`, `EXCLUDE = notch031`, 12 h tasks.
Without Slurm, it falls back to one local task. Ends with
`empirical.R --summarize` (runs `collect.R`). `slurm.sh` is the controller's
`#SBATCH` wrapper (`module load R/4.4.2`). README documents submission,
monitoring (`squeue`, counting cache files) and "don't reinstall ergmpow
while jobs run".

## `collect.R`

Reads every cache file (one worker per CPU) and writes
`results/summary/empirical.csv` with, per (id, n, term):
`R_total, E_eff, fail_rate, rejects, power` (among converged, as
`pow_empirical()`), `power_all` (failures counted as non-rejections),
`mcse = sqrt(p(1-p)/E_eff)`, Clopper–Pearson CI, `coverage`, `mean_se`,
`sd_est` (empirical SD of estimates), `bias`, median fit time. Then
`comparison.csv` joins the reference analytic power and se at the same n,
and the 2.5/50/97.5% quantiles of the 100 cheap analytic replicates.

## `report.qmd`

- Analytic vs empirical power per term, with binomial CIs and the 45° line,
  faceted by size; residuals vs n and mean degree.
- se calibration: analytic se vs `sd_est` vs `mean_se`.
- Type-I error of the null arm vs 0.05 by n.
- Failure rates and fit times by condition.
- Where the 100 cheap analytic replicates sit relative to the empirical power.

## Phases and compute

1. `make analytic` (local, all 50 conditions).
2. `make smoke` locally, then on CHPC `SCRIPT=empirical.R ARGS=--smoke`.
3. **Pilot** on CHPC (`ARGS=--pilot`, sizes 15–100 plus 500 at R = 10):
   check coverage ≈ 0.95 and failure rates, fix the MCMC scaling in
   `design.R`, and project core-hours (54 phase-1 power cells × 1,000 =
   54,000 fits, + 14 null cells × 1,000 = 14,000; 68,000 in all, against
   28,000 in ergm-cond-consistency, with the costliest corner, n = 40 on
   50–100 nodes, left out). Since fit time is not an outcome here, tasks use
   `CORES = CPUS` (the reference left half the CPUs idle).
   Record the table in `paper/README.md`. Changing control settings changes
   results, so the pilot's cache is kept in its own `DIR`.
4. Phase 1 full run; `make collect report`.
5. Phase 2 (size 500, n = 5, 5 cells = 5,000 fits) only if the projection is
   acceptable; R may be lowered for it (MCSE ≤ 0.016 at R = 1,000, ≤ 0.022
   at R = 500).

## Verification

- `make smoke` finishes locally in minutes and writes the expected cache
  files; rerunning it fits nothing (cache hit); killing it mid-run and
  rerunning finishes only the missing units.
- Same unit gives identical results with `--cores=1` and `--cores=4`, and with
  `--ntasks=1` vs `--ntasks=3` (seeds per unit).
- `collect.R` on the smoke cache produces the CSVs; `report.qmd` renders.
- Sanity at pilot: coverage near 0.95 for nodematch (known to behave);
  empirical power of nodematch close to the analytic curve for a
  mid-size condition (expected from the earlier small run: MAE ≈ 0.02).
- `make check` for the package is unaffected (`paper/` is build-ignored).
