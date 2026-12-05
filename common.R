# Generated using AI (Claude). Not yet reviewed by a human.
#
# Helpers shared by analytic.R, empirical.R and collect.R: command-line
# arguments, atomic saves, and loading ergmpow. Each script sets the working
# directory to the repository root before sourcing this file.

args <- commandArgs(trailingOnly = TRUE)
flag <- function(x) any(args == x)
opt <- function(key, default) {
  pre <- paste0("--", key, "=")
  v <- sub(paste0("^", pre), "", args[startsWith(args, pre)])
  if (length(v)) v[1] else default
}

# Writes to a temporary file in the same folder, then renames, so a task killed
# mid-write never leaves a partial file that would count as done.
save_atomic <- function(x, file) {
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  tmp <- tempfile(tmpdir = dirname(file), fileext = ".tmp")
  saveRDS(x, tmp)
  file.rename(tmp, file)
}

# The installed ergmpow (see README.md for the commit to install), or a local
# checkout of the package when the environment variable ERGMPOW_PATH points to
# it. --installed forces the installed package.
load_ergmpow <- function() {
  path <- Sys.getenv("ERGMPOW_PATH")
  if (!flag("--installed") && nzchar(path) &&
      requireNamespace("pkgload", quietly = TRUE)) {
    pkgload::load_all(path, quiet = TRUE, export_all = FALSE)
  } else {
    library(ergmpow)
  }
  options(ergm.ABI.action = "silent")
  invisible(NULL)
}

# Version and commit of the code that produced a result, saved with it.
provenance <- function() {
  sha <- tryCatch(
    suppressWarnings(system2("git", c("rev-parse", "HEAD"), stdout = TRUE,
                             stderr = FALSE)),
    error = function(e) NA_character_
  )
  list(
    ergmpow = as.character(utils::packageVersion("ergmpow")),
    ergmpow_sha = {
      rs <- utils::packageDescription("ergmpow")$RemoteSha
      if (is.null(rs)) NA_character_ else rs
    },
    ergm    = as.character(utils::packageVersion("ergm")),
    sha     = if (length(sha) == 1L) sha else NA_character_,
    job     = Sys.getenv("SLURM_JOB_ID", NA_character_),
    task    = Sys.getenv("SLURM_ARRAY_TASK_ID", NA_character_),
    node    = Sys.info()[["nodename"]]
  )
}
