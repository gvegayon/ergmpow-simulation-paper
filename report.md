# Empirical validation of ergmpow’s analytic power

<!-- Generated using AI (Claude). Not yet reviewed by a human. -->

Results from `results`. Empirical power is the share of converged fits
whose Wald test rejects with the correct sign; intervals are
Clopper–Pearson 95%. The analytic value is the reference curve
(`pow_information()` with 200 setups) at the same number of networks.

## Analytic vs empirical power

<img src="report_files/figure-commonmark/fig-power-1.png" id="fig-power"
alt="Figure 1: Empirical vs analytic power, one point per condition, n and term. Bars are 95% intervals; the dashed line is equality." />

<img src="report_files/figure-commonmark/fig-residuals-1.png"
id="fig-residuals"
alt="Figure 2: Empirical minus analytic power by number of networks, one panel per mean degree." />

| term               | size |   mae |   bias |
|:-------------------|-----:|------:|-------:|
| nodematch (gender) |   15 | 0.002 | -0.001 |
| gwesp (0.3)        |   15 | 0.029 | -0.004 |
| gwdsp (0.2)        |   15 | 0.067 | -0.067 |
| nodematch (gender) |   30 | 0.000 |  0.000 |
| gwesp (0.3)        |   30 | 0.014 | -0.006 |
| gwdsp (0.2)        |   30 | 0.043 | -0.043 |
| nodematch (gender) |   50 | 0.000 |  0.000 |
| gwesp (0.3)        |   50 | 0.014 | -0.014 |
| gwdsp (0.2)        |   50 | 0.003 |  0.003 |
| nodematch (gender) |  100 | 0.000 |  0.000 |
| gwesp (0.3)        |  100 | 0.010 | -0.010 |
| gwdsp (0.2)        |  100 | 0.000 |  0.000 |
| nodematch (gender) |  500 | 0.000 |  0.000 |
| gwesp (0.3)        |  500 | 0.008 | -0.008 |
| gwdsp (0.2)        |  500 | 0.000 |  0.000 |

Mean absolute and signed error of the analytic power, by term and size.

## Standard-error calibration

<img src="report_files/figure-commonmark/fig-se-1.png" id="fig-se"
alt="Figure 3: Analytic standard error vs the empirical SD of the estimates (points) and the mean estimated SE (open circles). Log scales; the dashed line is equality." />

## Coverage

| term             | arm   | size | coverage |
|:-----------------|:------|-----:|---------:|
| gwdsp.fixed.0.2  | null  |   15 |    0.956 |
| gwesp.fixed.0.3  | null  |   15 |    0.955 |
| nodematch.gender | null  |   15 |    0.951 |
| gwdsp.fixed.0.2  | power |   15 |    0.955 |
| gwesp.fixed.0.3  | power |   15 |    0.949 |
| nodematch.gender | power |   15 |    0.955 |
| gwdsp.fixed.0.2  | power |   30 |    0.953 |
| gwesp.fixed.0.3  | power |   30 |    0.952 |
| nodematch.gender | power |   30 |    0.952 |
| gwdsp.fixed.0.2  | null  |   50 |    0.946 |
| gwesp.fixed.0.3  | null  |   50 |    0.955 |
| nodematch.gender | null  |   50 |    0.955 |
| gwdsp.fixed.0.2  | power |   50 |    0.949 |
| gwesp.fixed.0.3  | power |   50 |    0.947 |
| nodematch.gender | power |   50 |    0.952 |
| gwdsp.fixed.0.2  | power |  100 |    0.943 |
| gwesp.fixed.0.3  | power |  100 |    0.947 |
| nodematch.gender | power |  100 |    0.946 |
| gwdsp.fixed.0.2  | power |  500 |    0.953 |
| gwesp.fixed.0.3  | power |  500 |    0.947 |
| nodematch.gender | power |  500 |    0.955 |

Mean coverage of the 95% Wald interval (should be near 0.95).

## Type-I error (null arm)

<img src="report_files/figure-commonmark/fig-null-1.png" id="fig-null"
alt="Figure 4: Rejection rate of the nodematch test when its true value is zero. The dashed line is the nominal 0.05." />

## Failures and fit times

| id             |   n | R_total | E_eff | fail_rate | median_time_fit |
|:---------------|----:|--------:|------:|----------:|----------------:|
| s015-k03-null  |   5 |    1000 |   994 |     0.006 |           4.833 |
| s015-k03-null  |  10 |    1000 |  1000 |     0.000 |           6.526 |
| s015-k03-null  |  20 |    1000 |  1000 |     0.000 |           8.928 |
| s015-k03-null  |  40 |    1000 |  1000 |     0.000 |          11.882 |
| s015-k07-null  |   5 |    1000 |   990 |     0.010 |           7.558 |
| s015-k07-null  |  10 |    1000 |   999 |     0.001 |          10.008 |
| s015-k07-null  |  20 |    1000 |  1000 |     0.000 |          13.163 |
| s015-k07-null  |  40 |    1000 |  1000 |     0.000 |          18.725 |
| s050-k03-null  |   5 |    1000 |  1000 |     0.000 |           7.355 |
| s050-k03-null  |  10 |    1000 |  1000 |     0.000 |           9.778 |
| s050-k03-null  |  20 |    1000 |  1000 |     0.000 |          13.699 |
| s015-k03-power |  10 |    1000 |  1000 |     0.000 |           6.534 |
| s015-k03-power |  20 |    1000 |  1000 |     0.000 |           8.847 |
| s015-k03-power |  40 |    1000 |  1000 |     0.000 |          11.796 |
| s015-k05-power |  10 |    1000 |  1000 |     0.000 |          10.005 |
| s015-k05-power |  20 |    1000 |  1000 |     0.000 |          13.429 |
| s015-k05-power |  40 |    1000 |  1000 |     0.000 |          19.349 |
| s015-k07-power |  10 |    1000 |  1000 |     0.000 |          10.200 |
| s015-k07-power |  20 |    1000 |  1000 |     0.000 |          13.421 |
| s015-k07-power |  40 |    1000 |  1000 |     0.000 |          19.272 |
| s030-k03-power |   5 |    1000 |  1000 |     0.000 |           5.706 |
| s030-k03-power |  10 |    1000 |  1000 |     0.000 |           8.585 |
| s030-k03-power |  20 |    1000 |  1000 |     0.000 |          11.169 |
| s030-k03-power |  40 |    1000 |  1000 |     0.000 |          16.134 |
| s030-k05-power |   5 |    1000 |   964 |     0.036 |          11.951 |
| s030-k05-power |  10 |    1000 |   995 |     0.005 |          17.212 |
| s030-k05-power |  20 |    1000 |  1000 |     0.000 |          28.201 |
| s030-k05-power |  40 |    1000 |  1000 |     0.000 |          49.091 |
| s030-k07-power |   5 |    1000 |   956 |     0.044 |          23.190 |
| s030-k07-power |  10 |    1000 |  1000 |     0.000 |          41.294 |
| s030-k07-power |  20 |    1000 |   999 |     0.001 |          82.185 |
| s030-k07-power |  40 |    1000 |  1000 |     0.000 |         164.450 |
| s030-k09-power |   5 |    1000 |   953 |     0.047 |          24.348 |
| s030-k09-power |  10 |    1000 |   998 |     0.002 |          45.237 |
| s030-k09-power |  20 |    1000 |  1000 |     0.000 |          84.554 |
| s030-k09-power |  40 |    1000 |  1000 |     0.000 |         182.775 |
| s030-k12-power |   5 |    1000 |   793 |     0.207 |          15.637 |
| s030-k12-power |  10 |    1000 |   906 |     0.094 |          24.392 |
| s030-k12-power |  20 |    1000 |   976 |     0.024 |          43.668 |
| s030-k12-power |  40 |    1000 |  1000 |     0.000 |          82.897 |
| s050-k03-power |   5 |    1000 |  1000 |     0.000 |           7.647 |
| s050-k03-power |  10 |    1000 |  1000 |     0.000 |          10.488 |
| s050-k03-power |  20 |    1000 |  1000 |     0.000 |          14.642 |
| s050-k05-power |   5 |    1000 |   984 |     0.016 |          12.940 |
| s050-k05-power |  10 |    1000 |   996 |     0.004 |          19.222 |
| s050-k05-power |  20 |    1000 |  1000 |     0.000 |          32.007 |
| s100-k03-power |   5 |    1000 |  1000 |     0.000 |          10.229 |
| s100-k03-power |  10 |    1000 |  1000 |     0.000 |          14.703 |
| s100-k05-power |   5 |    1000 |  1000 |     0.000 |          17.775 |
| s100-k05-power |  10 |    1000 |  1000 |     0.000 |          28.584 |
| s100-k07-power |   5 |    1000 |   997 |     0.003 |          31.343 |
| s100-k07-power |  10 |    1000 |   999 |     0.001 |          57.036 |
| s100-k12-power |   5 |    1000 |   981 |     0.019 |          70.205 |
| s100-k12-power |  10 |    1000 |   998 |     0.002 |         149.142 |
| s500-k03-power |   5 |    1000 |  1000 |     0.000 |          26.005 |
| s500-k05-power |   5 |    1000 |  1000 |     0.000 |          51.566 |
| s500-k07-power |   5 |    1000 |  1000 |     0.000 |          94.711 |
| s500-k09-power |   5 |    1000 |  1000 |     0.000 |         174.662 |
| s500-k12-power |   5 |    1000 |  1000 |     0.000 |         429.407 |

Failure rate and median fit time (seconds) by condition and n.

| id             |   n | message                                                                                                                                                                                      | units |
|:---------------|----:|:---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------:|
| s030-k07-power |  20 | fit exceeded the 1050 second time limit                                                                                                                                                      |     1 |
| s100-k12-power |   5 | fit exceeded the 1500 second time limit                                                                                                                                                      |    16 |
| s100-k07-power |  10 | fit exceeded the 1750 second time limit                                                                                                                                                      |     1 |
| s030-k12-power |  20 | fit exceeded the 1800 second time limit                                                                                                                                                      |     9 |
| s100-k12-power |  10 | fit exceeded the 3000 second time limit                                                                                                                                                      |     2 |
| s030-k05-power |   5 | fit exceeded the 600 second time limit                                                                                                                                                       |     3 |
| s030-k07-power |   5 | fit exceeded the 600 second time limit                                                                                                                                                       |     1 |
| s030-k09-power |   5 | fit exceeded the 600 second time limit                                                                                                                                                       |     8 |
| s030-k12-power |   5 | fit exceeded the 600 second time limit                                                                                                                                                       |    19 |
| s050-k05-power |   5 | fit exceeded the 600 second time limit                                                                                                                                                       |     6 |
| s050-k05-power |  10 | fit exceeded the 625 second time limit                                                                                                                                                       |     4 |
| s030-k09-power |  10 | fit exceeded the 675 second time limit                                                                                                                                                       |     2 |
| s100-k07-power |   5 | fit exceeded the 875 second time limit                                                                                                                                                       |     3 |
| s030-k12-power |  10 | fit exceeded the 900 second time limit                                                                                                                                                       |    24 |
| s015-k07-null  |   5 | Matrix ‘a’ assumed symmetric and non-negative-definite has negative elements on the diagonal.                                                                                                |     1 |
| s030-k05-power |   5 | MCMLE estimation stuck. There may be excessive correlation between model terms, suggesting a poor model for the observed data. If target.stats are specified, try increasing SAN parameters. |     1 |
| s030-k07-power |   5 | MCMLE estimation stuck. There may be excessive correlation between model terms, suggesting a poor model for the observed data. If target.stats are specified, try increasing SAN parameters. |     1 |
| s030-k12-power |   5 | MCMLE estimation stuck. There may be excessive correlation between model terms, suggesting a poor model for the observed data. If target.stats are specified, try increasing SAN parameters. |     4 |
| s050-k05-power |   5 | MCMLE estimation stuck. There may be excessive correlation between model terms, suggesting a poor model for the observed data. If target.stats are specified, try increasing SAN parameters. |     1 |
| s100-k12-power |   5 | MCMLE estimation stuck. There may be excessive correlation between model terms, suggesting a poor model for the observed data. If target.stats are specified, try increasing SAN parameters. |     1 |
| s030-k12-power |  10 | MCMLE estimation stuck. There may be excessive correlation between model terms, suggesting a poor model for the observed data. If target.stats are specified, try increasing SAN parameters. |     3 |
| s030-k12-power |  20 | MCMLE estimation stuck. There may be excessive correlation between model terms, suggesting a poor model for the observed data. If target.stats are specified, try increasing SAN parameters. |     1 |
| s030-k09-power |   5 | no complete element pairs                                                                                                                                                                    |     1 |
| s030-k12-power |   5 | no complete element pairs                                                                                                                                                                    |     2 |
| s015-k03-null  |   5 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |     6 |
| s015-k07-null  |   5 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |     9 |
| s030-k05-power |   5 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |    32 |
| s030-k07-power |   5 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |    42 |
| s030-k09-power |   5 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |    38 |
| s030-k12-power |   5 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |   182 |
| s050-k05-power |   5 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |     9 |
| s100-k12-power |   5 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |     2 |
| s015-k07-null  |  10 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |     1 |
| s030-k05-power |  10 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |     5 |
| s030-k12-power |  10 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |    67 |
| s030-k12-power |  20 | Unconstrained MCMC sampling did not mix at all. Optimization cannot continue.                                                                                                                |    14 |

Units that did not converge, by reason.

## The cheap analytic estimate

<img src="report_files/figure-commonmark/fig-cheap-1.png" id="fig-cheap"
alt="Figure 5: Spread of the user-level analytic estimate (10 setups, package defaults; 100 replicates, 2.5–97.5% range as bars, median as open circle) against the empirical power (filled point)." />

## Data

| id             |   n | term             | E_eff | power | ci_low | ci_high | power_analytic | coverage |
|:---------------|----:|:-----------------|------:|------:|-------:|--------:|---------------:|---------:|
| s015-k03-null  |   5 | gwdsp.fixed.0.2  |   994 | 0.312 |  0.283 |   0.342 |          0.347 |    0.946 |
| s015-k03-null  |  10 | gwdsp.fixed.0.2  |  1000 | 0.570 |  0.539 |   0.601 |          0.602 |    0.961 |
| s015-k03-null  |  20 | gwdsp.fixed.0.2  |  1000 | 0.852 |  0.828 |   0.873 |          0.880 |    0.947 |
| s015-k03-null  |  40 | gwdsp.fixed.0.2  |  1000 | 0.993 |  0.986 |   0.997 |          0.993 |    0.951 |
| s015-k03-null  |   5 | gwesp.fixed.0.3  |   994 | 0.360 |  0.330 |   0.391 |          0.389 |    0.951 |
| s015-k03-null  |  10 | gwesp.fixed.0.3  |  1000 | 0.642 |  0.611 |   0.672 |          0.660 |    0.943 |
| s015-k03-null  |  20 | gwesp.fixed.0.3  |  1000 | 0.909 |  0.889 |   0.926 |          0.919 |    0.958 |
| s015-k03-null  |  40 | gwesp.fixed.0.3  |  1000 | 0.996 |  0.990 |   0.999 |          0.997 |    0.967 |
| s015-k03-null  |   5 | nodematch.gender |   994 | 0.056 |  0.043 |   0.073 |          0.050 |    0.944 |
| s015-k03-null  |  10 | nodematch.gender |  1000 | 0.052 |  0.039 |   0.068 |          0.050 |    0.948 |
| s015-k03-null  |  20 | nodematch.gender |  1000 | 0.037 |  0.026 |   0.051 |          0.050 |    0.963 |
| s015-k03-null  |  40 | nodematch.gender |  1000 | 0.043 |  0.031 |   0.057 |          0.050 |    0.957 |
| s015-k07-null  |   5 | gwdsp.fixed.0.2  |   990 | 0.271 |  0.243 |   0.300 |          0.342 |    0.958 |
| s015-k07-null  |  10 | gwdsp.fixed.0.2  |   999 | 0.447 |  0.416 |   0.479 |          0.594 |    0.960 |
| s015-k07-null  |  20 | gwdsp.fixed.0.2  |  1000 | 0.695 |  0.665 |   0.723 |          0.874 |    0.967 |
| s015-k07-null  |  40 | gwdsp.fixed.0.2  |  1000 | 0.931 |  0.913 |   0.946 |          0.993 |    0.958 |
| s015-k07-null  |   5 | gwesp.fixed.0.3  |   990 | 0.067 |  0.052 |   0.084 |          0.117 |    0.958 |
| s015-k07-null  |  10 | gwesp.fixed.0.3  |   999 | 0.136 |  0.115 |   0.159 |          0.192 |    0.956 |
| s015-k07-null  |  20 | gwesp.fixed.0.3  |  1000 | 0.275 |  0.248 |   0.304 |          0.338 |    0.959 |
| s015-k07-null  |  40 | gwesp.fixed.0.3  |  1000 | 0.545 |  0.514 |   0.576 |          0.587 |    0.947 |
| s015-k07-null  |   5 | nodematch.gender |   990 | 0.052 |  0.039 |   0.067 |          0.050 |    0.948 |
| s015-k07-null  |  10 | nodematch.gender |   999 | 0.041 |  0.030 |   0.055 |          0.050 |    0.959 |
| s015-k07-null  |  20 | nodematch.gender |  1000 | 0.058 |  0.044 |   0.074 |          0.050 |    0.942 |
| s015-k07-null  |  40 | nodematch.gender |  1000 | 0.050 |  0.037 |   0.065 |          0.050 |    0.950 |
| s050-k03-null  |   5 | gwdsp.fixed.0.2  |  1000 | 0.988 |  0.979 |   0.994 |          0.971 |    0.942 |
| s050-k03-null  |  10 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.944 |
| s050-k03-null  |  20 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.953 |
| s050-k03-null  |   5 | gwesp.fixed.0.3  |  1000 | 0.701 |  0.672 |   0.729 |          0.723 |    0.957 |
| s050-k03-null  |  10 | gwesp.fixed.0.3  |  1000 | 0.938 |  0.921 |   0.952 |          0.951 |    0.960 |
| s050-k03-null  |  20 | gwesp.fixed.0.3  |  1000 | 0.999 |  0.994 |   1.000 |          0.999 |    0.947 |
| s050-k03-null  |   5 | nodematch.gender |  1000 | 0.039 |  0.028 |   0.053 |          0.050 |    0.961 |
| s050-k03-null  |  10 | nodematch.gender |  1000 | 0.054 |  0.041 |   0.070 |          0.050 |    0.946 |
| s050-k03-null  |  20 | nodematch.gender |  1000 | 0.043 |  0.031 |   0.057 |          0.050 |    0.957 |
| s015-k03-power |  10 | gwdsp.fixed.0.2  |  1000 | 0.551 |  0.520 |   0.582 |          0.591 |    0.948 |
| s015-k03-power |  20 | gwdsp.fixed.0.2  |  1000 | 0.848 |  0.824 |   0.870 |          0.872 |    0.955 |
| s015-k03-power |  40 | gwdsp.fixed.0.2  |  1000 | 0.984 |  0.974 |   0.991 |          0.992 |    0.940 |
| s015-k03-power |  10 | gwesp.fixed.0.3  |  1000 | 0.605 |  0.574 |   0.635 |          0.665 |    0.942 |
| s015-k03-power |  20 | gwesp.fixed.0.3  |  1000 | 0.888 |  0.867 |   0.907 |          0.921 |    0.944 |
| s015-k03-power |  40 | gwesp.fixed.0.3  |  1000 | 0.998 |  0.993 |   1.000 |          0.998 |    0.951 |
| s015-k03-power |  10 | nodematch.gender |  1000 | 0.919 |  0.900 |   0.935 |          0.922 |    0.952 |
| s015-k03-power |  20 | nodematch.gender |  1000 | 0.995 |  0.988 |   0.998 |          0.998 |    0.955 |
| s015-k03-power |  40 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.955 |
| s015-k05-power |  10 | gwdsp.fixed.0.2  |  1000 | 0.780 |  0.753 |   0.805 |          0.920 |    0.957 |
| s015-k05-power |  20 | gwdsp.fixed.0.2  |  1000 | 0.983 |  0.973 |   0.990 |          0.997 |    0.963 |
| s015-k05-power |  40 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.953 |
| s015-k05-power |  10 | gwesp.fixed.0.3  |  1000 | 0.568 |  0.537 |   0.599 |          0.531 |    0.945 |
| s015-k05-power |  20 | gwesp.fixed.0.3  |  1000 | 0.857 |  0.834 |   0.878 |          0.822 |    0.953 |
| s015-k05-power |  40 | gwesp.fixed.0.3  |  1000 | 0.996 |  0.990 |   0.999 |          0.983 |    0.972 |
| s015-k05-power |  10 | nodematch.gender |  1000 | 0.976 |  0.964 |   0.985 |          0.983 |    0.952 |
| s015-k05-power |  20 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.953 |
| s015-k05-power |  40 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.952 |
| s015-k07-power |  10 | gwdsp.fixed.0.2  |  1000 | 0.444 |  0.413 |   0.475 |          0.572 |    0.973 |
| s015-k07-power |  20 | gwdsp.fixed.0.2  |  1000 | 0.674 |  0.644 |   0.703 |          0.857 |    0.965 |
| s015-k07-power |  40 | gwdsp.fixed.0.2  |  1000 | 0.920 |  0.901 |   0.936 |          0.990 |    0.943 |
| s015-k07-power |  10 | gwesp.fixed.0.3  |  1000 | 0.138 |  0.117 |   0.161 |          0.179 |    0.945 |
| s015-k07-power |  20 | gwesp.fixed.0.3  |  1000 | 0.300 |  0.272 |   0.329 |          0.314 |    0.958 |
| s015-k07-power |  40 | gwesp.fixed.0.3  |  1000 | 0.580 |  0.549 |   0.611 |          0.550 |    0.932 |
| s015-k07-power |  10 | nodematch.gender |  1000 | 0.985 |  0.975 |   0.992 |          0.982 |    0.957 |
| s015-k07-power |  20 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.965 |
| s015-k07-power |  40 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.958 |
| s030-k03-power |   5 | gwdsp.fixed.0.2  |  1000 | 0.788 |  0.761 |   0.813 |          0.789 |    0.948 |
| s030-k03-power |  10 | gwdsp.fixed.0.2  |  1000 | 0.978 |  0.967 |   0.986 |          0.974 |    0.952 |
| s030-k03-power |  20 | gwdsp.fixed.0.2  |  1000 | 0.999 |  0.994 |   1.000 |          1.000 |    0.950 |
| s030-k03-power |  40 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.950 |
| s030-k03-power |   5 | gwesp.fixed.0.3  |  1000 | 0.612 |  0.581 |   0.642 |          0.620 |    0.954 |
| s030-k03-power |  10 | gwesp.fixed.0.3  |  1000 | 0.870 |  0.848 |   0.890 |          0.893 |    0.954 |
| s030-k03-power |  20 | gwesp.fixed.0.3  |  1000 | 0.988 |  0.979 |   0.994 |          0.995 |    0.956 |
| s030-k03-power |  40 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.954 |
| s030-k03-power |   5 | nodematch.gender |  1000 | 0.947 |  0.931 |   0.960 |          0.948 |    0.950 |
| s030-k03-power |  10 | nodematch.gender |  1000 | 0.999 |  0.994 |   1.000 |          0.999 |    0.963 |
| s030-k03-power |  20 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.950 |
| s030-k03-power |  40 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.947 |
| s030-k05-power |   5 | gwdsp.fixed.0.2  |   964 | 0.935 |  0.917 |   0.949 |          0.975 |    0.962 |
| s030-k05-power |  10 | gwdsp.fixed.0.2  |   995 | 1.000 |  0.996 |   1.000 |          1.000 |    0.957 |
| s030-k05-power |  20 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.943 |
| s030-k05-power |  40 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.946 |
| s030-k05-power |   5 | gwesp.fixed.0.3  |   964 | 0.883 |  0.861 |   0.902 |          0.894 |    0.953 |
| s030-k05-power |  10 | gwesp.fixed.0.3  |   995 | 0.993 |  0.986 |   0.997 |          0.995 |    0.956 |
| s030-k05-power |  20 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.953 |
| s030-k05-power |  40 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.950 |
| s030-k05-power |   5 | nodematch.gender |   964 | 0.995 |  0.988 |   0.998 |          0.997 |    0.955 |
| s030-k05-power |  10 | nodematch.gender |   995 | 1.000 |  0.996 |   1.000 |          1.000 |    0.950 |
| s030-k05-power |  20 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.948 |
| s030-k05-power |  40 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.964 |
| s030-k07-power |   5 | gwdsp.fixed.0.2  |   956 | 0.991 |  0.982 |   0.996 |          1.000 |    0.946 |
| s030-k07-power |  10 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.948 |
| s030-k07-power |  20 | gwdsp.fixed.0.2  |   999 | 1.000 |  0.996 |   1.000 |          1.000 |    0.957 |
| s030-k07-power |  40 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.952 |
| s030-k07-power |   5 | gwesp.fixed.0.3  |   956 | 0.801 |  0.775 |   0.826 |          0.757 |    0.960 |
| s030-k07-power |  10 | gwesp.fixed.0.3  |  1000 | 0.982 |  0.972 |   0.989 |          0.964 |    0.961 |
| s030-k07-power |  20 | gwesp.fixed.0.3  |   999 | 1.000 |  0.996 |   1.000 |          1.000 |    0.940 |
| s030-k07-power |  40 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.947 |
| s030-k07-power |   5 | nodematch.gender |   956 | 0.999 |  0.994 |   1.000 |          1.000 |    0.948 |
| s030-k07-power |  10 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.946 |
| s030-k07-power |  20 | nodematch.gender |   999 | 1.000 |  0.996 |   1.000 |          1.000 |    0.945 |
| s030-k07-power |  40 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.954 |
| s030-k09-power |   5 | gwdsp.fixed.0.2  |   953 | 0.957 |  0.942 |   0.969 |          1.000 |    0.939 |
| s030-k09-power |  10 | gwdsp.fixed.0.2  |   998 | 0.999 |  0.994 |   1.000 |          1.000 |    0.954 |
| s030-k09-power |  20 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.942 |
| s030-k09-power |  40 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.954 |
| s030-k09-power |   5 | gwesp.fixed.0.3  |   953 | 0.505 |  0.472 |   0.537 |          0.525 |    0.952 |
| s030-k09-power |  10 | gwesp.fixed.0.3  |   998 | 0.830 |  0.805 |   0.852 |          0.816 |    0.944 |
| s030-k09-power |  20 | gwesp.fixed.0.3  |  1000 | 0.982 |  0.972 |   0.989 |          0.982 |    0.945 |
| s030-k09-power |  40 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.952 |
| s030-k09-power |   5 | nodematch.gender |   953 | 1.000 |  0.996 |   1.000 |          1.000 |    0.955 |
| s030-k09-power |  10 | nodematch.gender |   998 | 1.000 |  0.996 |   1.000 |          1.000 |    0.949 |
| s030-k09-power |  20 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.956 |
| s030-k09-power |  40 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.962 |
| s030-k12-power |   5 | gwdsp.fixed.0.2  |   793 | 0.282 |  0.251 |   0.315 |          0.559 |    0.972 |
| s030-k12-power |  10 | gwdsp.fixed.0.2  |   906 | 0.549 |  0.515 |   0.581 |          0.846 |    0.957 |
| s030-k12-power |  20 | gwdsp.fixed.0.2  |   976 | 0.827 |  0.802 |   0.850 |          0.988 |    0.957 |
| s030-k12-power |  40 | gwdsp.fixed.0.2  |  1000 | 0.968 |  0.955 |   0.978 |          1.000 |    0.965 |
| s030-k12-power |   5 | gwesp.fixed.0.3  |   793 | 0.055 |  0.041 |   0.074 |          0.111 |    0.955 |
| s030-k12-power |  10 | gwesp.fixed.0.3  |   906 | 0.130 |  0.109 |   0.154 |          0.180 |    0.954 |
| s030-k12-power |  20 | gwesp.fixed.0.3  |   976 | 0.305 |  0.277 |   0.335 |          0.315 |    0.950 |
| s030-k12-power |  40 | gwesp.fixed.0.3  |  1000 | 0.540 |  0.509 |   0.571 |          0.552 |    0.954 |
| s030-k12-power |   5 | nodematch.gender |   793 | 1.000 |  0.995 |   1.000 |          1.000 |    0.950 |
| s030-k12-power |  10 | nodematch.gender |   906 | 1.000 |  0.996 |   1.000 |          1.000 |    0.948 |
| s030-k12-power |  20 | nodematch.gender |   976 | 1.000 |  0.996 |   1.000 |          1.000 |    0.962 |
| s030-k12-power |  40 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.947 |
| s050-k03-power |   5 | gwdsp.fixed.0.2  |  1000 | 0.985 |  0.975 |   0.992 |          0.969 |    0.952 |
| s050-k03-power |  10 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.945 |
| s050-k03-power |  20 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.956 |
| s050-k03-power |   5 | gwesp.fixed.0.3  |  1000 | 0.690 |  0.660 |   0.719 |          0.735 |    0.951 |
| s050-k03-power |  10 | gwesp.fixed.0.3  |  1000 | 0.927 |  0.909 |   0.942 |          0.956 |    0.940 |
| s050-k03-power |  20 | gwesp.fixed.0.3  |  1000 | 0.998 |  0.993 |   1.000 |          0.999 |    0.945 |
| s050-k03-power |   5 | nodematch.gender |  1000 | 0.996 |  0.990 |   0.999 |          0.996 |    0.953 |
| s050-k03-power |  10 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.955 |
| s050-k03-power |  20 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.951 |
| s050-k05-power |   5 | gwdsp.fixed.0.2  |   984 | 1.000 |  0.996 |   1.000 |          1.000 |    0.948 |
| s050-k05-power |  10 | gwdsp.fixed.0.2  |   996 | 1.000 |  0.996 |   1.000 |          1.000 |    0.946 |
| s050-k05-power |  20 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.948 |
| s050-k05-power |   5 | gwesp.fixed.0.3  |   984 | 0.985 |  0.975 |   0.991 |          0.993 |    0.954 |
| s050-k05-power |  10 | gwesp.fixed.0.3  |   996 | 1.000 |  0.996 |   1.000 |          1.000 |    0.943 |
| s050-k05-power |  20 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.949 |
| s050-k05-power |   5 | nodematch.gender |   984 | 1.000 |  0.996 |   1.000 |          1.000 |    0.947 |
| s050-k05-power |  10 | nodematch.gender |   996 | 1.000 |  0.996 |   1.000 |          1.000 |    0.963 |
| s050-k05-power |  20 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.945 |
| s100-k03-power |   5 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.958 |
| s100-k03-power |  10 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.957 |
| s100-k03-power |   5 | gwesp.fixed.0.3  |  1000 | 0.758 |  0.730 |   0.784 |          0.806 |    0.955 |
| s100-k03-power |  10 | gwesp.fixed.0.3  |  1000 | 0.958 |  0.944 |   0.970 |          0.979 |    0.948 |
| s100-k03-power |   5 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.945 |
| s100-k03-power |  10 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.949 |
| s100-k05-power |   5 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.948 |
| s100-k05-power |  10 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.952 |
| s100-k05-power |   5 | gwesp.fixed.0.3  |  1000 | 0.998 |  0.993 |   1.000 |          1.000 |    0.956 |
| s100-k05-power |  10 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.947 |
| s100-k05-power |   5 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.951 |
| s100-k05-power |  10 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.953 |
| s100-k07-power |   5 | gwdsp.fixed.0.2  |   997 | 1.000 |  0.996 |   1.000 |          1.000 |    0.966 |
| s100-k07-power |  10 | gwdsp.fixed.0.2  |   999 | 1.000 |  0.996 |   1.000 |          1.000 |    0.954 |
| s100-k07-power |   5 | gwesp.fixed.0.3  |   997 | 1.000 |  0.996 |   1.000 |          1.000 |    0.952 |
| s100-k07-power |  10 | gwesp.fixed.0.3  |   999 | 1.000 |  0.996 |   1.000 |          1.000 |    0.941 |
| s100-k07-power |   5 | nodematch.gender |   997 | 1.000 |  0.996 |   1.000 |          1.000 |    0.942 |
| s100-k07-power |  10 | nodematch.gender |   999 | 1.000 |  0.996 |   1.000 |          1.000 |    0.944 |
| s100-k12-power |   5 | gwdsp.fixed.0.2  |   981 | 1.000 |  0.996 |   1.000 |          1.000 |    0.905 |
| s100-k12-power |  10 | gwdsp.fixed.0.2  |   998 | 1.000 |  0.996 |   1.000 |          1.000 |    0.905 |
| s100-k12-power |   5 | gwesp.fixed.0.3  |   981 | 0.995 |  0.988 |   0.998 |          1.000 |    0.934 |
| s100-k12-power |  10 | gwesp.fixed.0.3  |   998 | 0.998 |  0.993 |   1.000 |          1.000 |    0.940 |
| s100-k12-power |   5 | nodematch.gender |   981 | 1.000 |  0.996 |   1.000 |          1.000 |    0.945 |
| s100-k12-power |  10 | nodematch.gender |   998 | 1.000 |  0.996 |   1.000 |          1.000 |    0.943 |
| s500-k03-power |   5 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.944 |
| s500-k03-power |   5 | gwesp.fixed.0.3  |  1000 | 0.844 |  0.820 |   0.866 |          0.884 |    0.948 |
| s500-k03-power |   5 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.955 |
| s500-k05-power |   5 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.962 |
| s500-k05-power |   5 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.948 |
| s500-k05-power |   5 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.945 |
| s500-k07-power |   5 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.942 |
| s500-k07-power |   5 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.941 |
| s500-k07-power |   5 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.959 |
| s500-k09-power |   5 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.963 |
| s500-k09-power |   5 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.952 |
| s500-k09-power |   5 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.961 |
| s500-k12-power |   5 | gwdsp.fixed.0.2  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.953 |
| s500-k12-power |   5 | gwesp.fixed.0.3  |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.948 |
| s500-k12-power |   5 | nodematch.gender |  1000 | 1.000 |  0.996 |   1.000 |          1.000 |    0.957 |
