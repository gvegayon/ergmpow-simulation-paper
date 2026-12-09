# Generated using AI (Claude). Not yet reviewed by a human.
#
# Empirical validation of ergmpow's analytic power. Run from the repository root; on CHPC,
# `module load R/4.4.2` first. See README.md.

RSCRIPT ?= Rscript --vanilla
CORES   ?= 4

.PHONY: help analytic smoke pilot run slurm collect published report clean

help:
	@echo "Targets (run from the repository root):"
	@echo "  analytic  Analytic power for every condition (results/analytic)"
	@echo "  smoke     Tiny empirical run, locally (results-smoke)"
	@echo "  pilot     Submit the pilot to Slurm, R = 10 (results-pilot)"
	@echo "  run       Phase-1 empirical run, locally (results)"
	@echo "  slurm     Submit the phase-1 empirical run to Slurm (results)"
	@echo "  collect   Summarize results/ into results/summary/*.csv"
	@echo "  published Power of the published null results (results/summary/published_studies.csv)"
	@echo "  report    Render report.qmd"
	@echo "  clean     Remove the smoke results and rendered report"
	@echo "Variables: CORES (local workers, default $(CORES)); slurm.R reads"
	@echo "  SCRIPT, PHASE, R, NJOBS, CORES, CPUS, MEM, TIMEOUT, PARTITION, ..."

analytic:
	$(RSCRIPT) analytic.R --cores=$(CORES)

smoke:
	$(RSCRIPT) empirical.R --smoke --cores=$(CORES)

pilot: | logs
	ARGS=--pilot PHASE=1,2 sbatch --export=ALL slurm.sh

run:
	$(RSCRIPT) empirical.R --cores=$(CORES)

slurm: | logs
	sbatch --export=ALL slurm.sh

collect:
	$(RSCRIPT) collect.R --cores=$(CORES)

published:
	$(RSCRIPT) published-studies.R

report:
	quarto render report.qmd

logs:
	mkdir -p logs

clean:
	rm -rf results-smoke report.md report_files
