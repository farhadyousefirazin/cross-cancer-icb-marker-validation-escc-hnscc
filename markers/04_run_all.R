# 04_run_all.R
# The runner. The one chunk in the .Rmd loads the data (data_path) and then calls this file.
# It loads the other files of this folder, checks the experiment list, runs every experiment of
# 00_EDIT_paper_info.R one after the other (one Word page and four CSV tables each), and prints one
# summary table at the end. One failed experiment does not stop the others; failures are listed at the end.
#
# Needs: a Seurat object called `obj` already loaded in the R session (the chunk in the .Rmd loads it from data_path).
# Optional: set run_only <- c("zhao2026_gp1") BEFORE running this file to run only the experiments with those ids.
#           run_only <- NULL (or not set) runs all of them.
#
# Folder layout (the project folder holds all three):
#   markers/          these files
#   results_markers/  reports and tables, written here
#   notebooks/        the .Rmd (R runs its chunks inside this folder)

# 1. Find the pipeline folder and the project folder ----
# From the notebooks folder the pipeline folder is "../markers"; from the project folder it is "markers".
folders  <- c("../markers", "markers")
code_dir <- folders[file.exists(file.path(folders, "01_rules.R"))][1]
if (is.na(code_dir)) stop("Cannot find the folder 'markers' (with 01_rules.R inside). ",
                          "Set the R working directory to the notebooks folder or to the project folder.")
project_root <- normalizePath(dirname(code_dir), winslash = "/")

# 2. Packages and files ----
suppressPackageStartupMessages({
  library(Seurat)
  library(UCell)
  library(pROC)
})
source(file.path(code_dir, "00_EDIT_paper_info.R"))
source(file.path(code_dir, "01_rules.R"))
source(file.path(code_dir, "02_report_writer.R"))
source(file.path(code_dir, "03_engine.R"))

# 3. Checks before anything runs ----
if (!exists("obj")) stop("No Seurat object called `obj` in this session. Run the chunk of the .Rmd: it loads the data from data_path first.")
if (length(experiments) == 0) stop("No experiments found. Add at least one add_experiment(...) in 00_EDIT_paper_info.R.")

ids <- vapply(experiments, function(e) as.character(e$id)[1], "")
if (anyDuplicated(ids)) stop("Two experiments have the same id: ", paste(unique(ids[duplicated(ids)]), collapse = ", "),
                             ". The id names the output files, so it must be different for every experiment.")
bad_id <- is.na(ids) | !grepl("^[A-Za-z0-9_.-]+$", ids)
if (any(bad_id)) stop("An id may contain only letters, numbers, _ . and -. Check: ", paste(ids[bad_id], collapse = ", "))

if (!exists("run_only")) run_only <- NULL
if (!is.null(run_only)) {
  unknown <- setdiff(run_only, ids)
  if (length(unknown) > 0) stop("run_only has ids that are not in the experiment list: ", paste(unknown, collapse = ", "),
                                "\nIds available: ", paste(ids, collapse = ", "))
  experiments <- experiments[ids %in% run_only]
}

# 4. Run every experiment ----
cat("\nDataset: ", dataset_name, "\nPaper:   ", paper_name, "\nRunning ", length(experiments), " experiment(s): ",
    paste(vapply(experiments, function(e) e$id, ""), collapse = ", "), "\n", sep = "")
results <- list()
failed  <- character(0)
for (ex in experiments) {
  out <- tryCatch(run_experiment(ex), error = function(err) err)
  if (inherits(out, "error")) {
    failed[ex$id] <- conditionMessage(out)
    message("\nFAILED: ", ex$id, "\n", conditionMessage(out))
  } else {
    results[[ex$id]] <- out$result
  }
}

# 5. Summary ----
cat("\n==== SUMMARY ====\n")
if (length(results) > 0) {
  summary_tab <- do.call(rbind, results)[, c("marker", "cell_type", "responders", "non_responders",
                                             "AUC", "CI_low", "CI_high", "label")]
  summary_tab[c("AUC", "CI_low", "CI_high")] <- lapply(summary_tab[c("AUC", "CI_low", "CI_high")], round, 2)
  print(summary_tab, row.names = FALSE)
}

# One table with every result file of this dataset (all papers, all runs), for Table 2 and the forest plot
files <- list.files(out_dir, pattern = paste0("^", dataset_name, "_.*_results\\.csv$"), full.names = TRUE)
if (length(files) > 0) {
  all_results <- tryCatch(do.call(rbind, lapply(files, read.csv, stringsAsFactors = FALSE)),
                          error = function(err) {
                            message("Could not combine the result files: ", conditionMessage(err))
                            NULL
                          })
  if (!is.null(all_results)) {
    all_file <- file.path(out_dir, paste0("ALL_results_", dataset_name, ".csv"))
    write.csv(all_results, all_file, row.names = FALSE)
    cat("\nAll results of this dataset in one table: ", all_file, "\n", sep = "")
  }
}

cat("\nFinished: ", length(results), " of ", length(experiments), " experiment(s) done.\n", sep = "")
cat("Reports and tables are in: ", normalizePath(out_dir, winslash = "/", mustWork = FALSE), "\n", sep = "")
if (length(failed) > 0) {
  cat("\nFAILED (", length(failed), "):\n", sep = "")
  for (k in names(failed)) cat("  ", k, ": ", failed[[k]], "\n", sep = "")
}
