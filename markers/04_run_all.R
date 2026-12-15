# 04_run_all.R
# The runner. The one chunk in the .Rmd loads the data (data_path) and then calls this file.
# It loads the other files of this folder, checks the experiment list, runs every experiment of
# 00_EDIT_paper_info.R one after the other (one Word page and four CSV tables each), and prints one
# summary table at the end. Each experiment is run on its own time point (pre or post), set in 00_EDIT_paper_info.R.
# One failed experiment does not stop the others; failures are listed at the end.
# After every experiment the memory it used is released (forget_memory in 03_engine.R), so a long list of experiments does not fill the RAM.
# If the results table of the paper is open in Excel at the end, R waits for it to be closed (2 minutes), then saves a complete copy under another name.
#
# Needs: a Seurat object called `obj` already loaded in the R session (the chunk in the .Rmd loads it from data_path).
# Optional: set run_only <- c("zhao2026_gp1") BEFORE running this file to run only the experiments with those ids.
#           run_only <- NULL (or not set) runs all of them.
# Optional: set paper_file <- "zhao2026" BEFORE running this file to take the paper from papers_done/zhao2026.R instead of from
#           00_EDIT_paper_info.R (paper name, link, text and every add_experiment of that archive file). Only PART 1 of
#           00_EDIT_paper_info.R (the dataset) is used then. paper_file <- NULL (or not set) = the paper in 00_EDIT_paper_info.R.
#
# Folder layout (the project folder holds all three):
#   markers/          these files
#   results_markers/  one folder per dataset (dataset_name, e.g. GSE286827); in it one folder per paper (named from paper_name, e.g. shen2026)
#                     with the paper summary, a results table and four folders:
#                     pre_higher, pre_lower, post_higher, post_lower (each experiment goes in the folder of its time point and direction)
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
paper_about <- ""                            # default; 00_EDIT_paper_info.R may set it (so an old text cannot stay from the previous paper)
source(file.path(code_dir, "00_EDIT_paper_info.R"))
if (exists("paper_file") && !is.null(paper_file)) {
  # The paper comes from an archive file: its experiments replace the ones of 00_EDIT_paper_info.R
  archive_dir  <- file.path(code_dir, "papers_done")
  archive_file <- file.path(archive_dir, paste0(sub("\\.R$", "", as.character(paper_file)[1]), ".R"))
  if (!file.exists(archive_file)) stop("No archive file ", archive_file, ". Files in papers_done: ",
                                       paste(list.files(archive_dir, pattern = "\\.R$"), collapse = ", "))
  experiments <- list()                      # drop the experiments of 00_EDIT_paper_info.R (add_experiment() adds to this list)
  paper_about <- ""                          # so that an old text cannot stay
  source(archive_file)
}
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

all_experiments <- experiments               # the whole marker set of the paper, for the paper summary
if (!exists("run_only")) run_only <- NULL
if (!is.null(run_only)) {
  unknown <- setdiff(run_only, ids)
  if (length(unknown) > 0) stop("run_only has ids that are not in the experiment list: ", paste(unknown, collapse = ", "),
                                "\nIds available: ", paste(ids, collapse = ", "))
  experiments <- experiments[ids %in% run_only]
}

# 4. Run every experiment ----
tp_of <- function(e) if (is.null(e$timepoint)) baseline_label else e$timepoint
cat("\nDataset: ", dataset_name, "\nPaper:   ", paper_name, "\nRunning ", length(experiments), " experiment(s): ",
    paste(vapply(experiments, function(e) paste0(e$id, " [", paste(tp_of(e), collapse = "+"), "]"), ""), collapse = ", "),
    "\n", sep = "")

# The results folder of this paper: four folders for time point and direction, and the paper summary file
paper_dir <- paper_dir_now()
for (d in file.path(paper_dir, result_subdirs)) dir.create(d, showWarnings = FALSE, recursive = TRUE)
summary_file <- tryCatch(write_paper_summary(all_experiments, paper_dir),
                         error = function(err) {
                           message("Paper summary not made: ", conditionMessage(err))
                           NULL
                         })

# The table with all the results of this paper (one row per marker group, saved in the paper's folder) is made now and made again
# after each experiment, so it grows while the results come in and still exists if a run is stopped.
update_results_table <- function(quiet = TRUE) {
  tryCatch(write_results_summary(all_experiments, paper_dir),
           error = function(err) {
             if (!quiet) message("Results table not made: ", conditionMessage(err))
             NULL
           })
}
update_results_table()

forget_memory("before the first experiment")      # clean up what loading the data left behind, and show the starting point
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
  update_results_table()
  forget_memory(paste0("after ", ex$id))        # forget what this experiment left behind (also after a failed one)
}

# 5. Summary ----
cat("\n==== SUMMARY ====\n")
if (length(results) > 0) {
  summary_tab <- do.call(rbind, results)[, c("marker", "cell_type", "timepoint", "direction", "responders",
                                             "non_responders", "AUC", "CI_low", "CI_high", "label")]
  summary_tab[c("AUC", "CI_low", "CI_high")] <- lapply(summary_tab[c("AUC", "CI_low", "CI_high")], round, 2)
  print(summary_tab, row.names = FALSE)
}

# One table with every result file of this dataset (all papers, all runs), for Table 2 and the forest plot
files <- list.files(out_dir, pattern = paste0("^", dataset_name, "_.*_results\\.csv$"), full.names = TRUE, recursive = TRUE)
files <- files[order(file.mtime(files))]      # oldest first, so the newest copy of an experiment is the one kept below
if (length(files) > 0) {
  read_one <- function(f) {
    d <- read.csv(f, stringsAsFactors = FALSE)
    if (!"timepoint" %in% names(d)) d$timepoint <- baseline_label   # files from before the timepoint setting: baseline samples only
    d
  }
  all_results <- tryCatch({
    tabs  <- lapply(files, read_one)
    cols  <- unique(unlist(lapply(tabs, names)))
    first <- c("dataset", "experiment", "marker", "paper", "cell_type", "timepoint", "direction")
    cols  <- c(intersect(first, cols), setdiff(cols, first))
    tabs  <- lapply(tabs, function(d) {
      for (k in setdiff(cols, names(d))) d[[k]] <- NA
      d[, cols, drop = FALSE]
    })
    out <- do.call(rbind, tabs)
    out[!duplicated(out[c("dataset", "experiment", "timepoint")], fromLast = TRUE), ]
  }, error = function(err) {
    message("Could not combine the result files: ", conditionMessage(err))
    NULL
  })
  if (!is.null(all_results)) {
    all_file <- file.path(out_dir, paste0("ALL_results_", dataset_name, ".csv"))
    write.csv(all_results, all_file, row.names = FALSE)
    cat("\nAll results of this dataset in one table: ", all_file, "\n", sep = "")
  }
}

# The results table of this paper once more at the end; this time it says so if it cannot be written (for example when it is open in Excel)
results_file <- update_results_table(quiet = FALSE)
if (is.null(results_file)) {
  # The usual reason is that the table is open in Excel (or another program), which locks the file, so the last rows stay "Not run yet".
  # Wait for it to be closed: try again every 5 seconds for up to 2 minutes. If it is still locked, save the complete table under another name.
  message("\nThe results table of this paper could not be updated. Is it open in Excel or another program? Close it: R tries again every 5 seconds for 2 minutes.")
  for (tries in 1:24) {
    Sys.sleep(5)
    results_file <- update_results_table()
    if (!is.null(results_file)) break
  }
  if (is.null(results_file)) {
    copy_name    <- sub("\\.csv$", "_complete.csv", results_table_name())
    results_file <- tryCatch(write_results_summary(all_experiments, paper_dir, file_name = copy_name), error = function(err) NULL)
    message("The results table is still locked. ",
            if (!is.null(results_file)) paste0("The complete table is saved as ", copy_name, " in the paper folder. ") else "A complete copy could not be saved either. ",
            "Close the other program, then run this once in the console: write_results_summary(all_experiments, paper_dir)")
  }
}

cat("\nFinished: ", length(results), " of ", length(experiments), " experiment(s) done.\n", sep = "")
cat("Results of this paper are in: ", normalizePath(paper_dir, winslash = "/", mustWork = FALSE), "\n", sep = "")
if (!is.null(summary_file)) cat("Paper summary: ", summary_file, "\n", sep = "")
if (!is.null(results_file)) cat("Results table: ", results_file, "\n", sep = "")
if (length(failed) > 0) {
  cat("\nFAILED (", length(failed), "):\n", sep = "")
  for (k in names(failed)) cat("  ", k, ": ", failed[[k]], "\n", sep = "")
}
