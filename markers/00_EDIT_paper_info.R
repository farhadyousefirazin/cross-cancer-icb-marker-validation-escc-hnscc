# 00_EDIT_paper_info.R
# THE ONLY FILE YOU EDIT. It says (1) which dataset the markers are tested on and (2) which paper's marker
# groups are tested, each on its own time point (pre or post). The rules, the report writer and the engine
# are in the other files of this folder.
#
#   NEW PAPER   -> replace PART 2 (paper name and link) and PART 3 (one add_experiment() per gene group). Only ONE paper lives here at a time.
#   NEW DATASET -> change PART 1 (data_path, column names, labels); the .Rmd chunk loads the object from data_path.
#   Finished papers are saved in the folder papers_done/ (not read by the pipeline); paste one back here to test it again.
#
# You do not run this file yourself: 04_run_all.R reads it. Run the one chunk in the .Rmd.
# Keep the text plain (no accents or special symbols) so R reads it the same on every computer.


# PART 1 - DATASET: the data the markers are tested on ----
dataset_name <- "GSE314906"                  # used in file names and report titles
data_path    <- "E:/Data/GSE314906/built"    # folder with one Seurat object per cell type (made by 07_run_GSE314906.Rmd); use / and not backslash

col_patient  <- "Patient"                    # names of the metadata columns in the Seurat object
col_time     <- "timepoint"                  # holds pre / post (Baseline / Treat)
col_outcome  <- "outcome"                    # R / NR from the Mandard grade
col_celltype <- "Refined_Celltype"
col_drug     <- "Regimen"                    # metadata column with each patient's drug; NULL = none
drug_default <- "PD-1 antibody plus chemotherapy"   # shown in the treatment table when col_drug is NULL

baseline_label      <- "pre"                 # value of col_time for before treatment; an experiment without its own timepoint uses it
responder_labels    <- c("R")                # Mandard grade 1-2 (Zhao 2026)
nonresponder_labels <- c("NR")               # Mandard grade 3-5; patients with any other label are left out and written in the log


# PART 2 - PAPER: where the marker groups come from ----
# Start paper_name with "Author Year," as below: the text before the first comma names the results folder (Shen 2026 -> results_markers/shen2026).
paper_name <- "Zhang 2024, EBioMedicine. Genomic profiling and associated B cell lineages delineate the efficacy of neoadjuvant anti-PD-1-based therapy in oesophageal squamous cell carcinoma"
paper_link <- "https://doi.org/10.1016/j.ebiom.2024.104971"
paper_about <- paste0(                       # optional: a few plain sentences about the paper for the paper summary; "" = leave it out
  "Study of 24 patients with locally advanced esophageal squamous cell carcinoma (ESCC) who received neoadjuvant anti-PD-1 therapy plus paclitaxel-platinum chemotherapy (2 to 4 cycles) before surgery. ",
  "Responders had a Mandard tumor regression grade of 1-2 (12 patients) and non-responders a grade of 3-5 (12 patients). ",
  "The single-cell data come from the tumors of 10 patients removed at surgery, so after treatment, and hold only CD45+ immune cells (32,429 cells).")


# PART 3 - EXPERIMENTS: one add_experiment() per gene group ----
# Fields of one experiment:
#   id         short name for the output files: letters, numbers, _ . - only, and different for every experiment
#   group      name of the gene group, as the paper calls it
#   cell_type  cell type label as written in the dataset's column col_celltype; several allowed, e.g. c("CD8", "CD4")
#   timepoint  "pre" or "post": which samples are scored (a value of the column col_time). Write the time point where the paper
#              reports the gene group; left out = baseline_label. Pre = before treatment (a prediction test); post = after
#              treatment (shows how the gene group goes with the response, it is not a prediction).
#   direction  "higher" or "lower" in responders, as the paper says. It does not depend on timepoint: all four combinations are allowed.
#   genes      the marker genes; a + or - after a gene counts it positively or negatively in the score
#   notes      what the paper says about this gene group (shown in the report, section 3)
#   paper, link  optional: write them only if this experiment comes from another paper than PART 2
# To test the same gene group at the other time point: copy the experiment, change timepoint and give it a new id (for example ending in _post).
# To skip an experiment, put # in front of every line of it (Ctrl+Shift+C on the selected lines).

experiments <- list()                        # DO NOT CHANGE: starts an empty list each time this file is read
add_experiment <- function(id, group, cell_type, direction, genes, notes = "",
                           timepoint = baseline_label, paper = paper_name, link = paper_link) {   # DO NOT CHANGE
  experiments[[length(experiments) + 1]] <<- list(id = id, group = group, paper = paper, link = link,
                                                  cell_type = cell_type, timepoint = timepoint,
                                                  direction = direction, genes = genes, notes = notes)
}

# About the trial and its patients: see paper_about in PART 2.
# The match to this dataset is loose: here responders are PR/mPR and non-responders NR (PART 1); the paper's groups are Mandard grade 1-2 against 3-5.
# All single-cell data of the paper are from after treatment, so both groups are tested after treatment only: the test shows how the genes go with the response, it is not a prediction.
# The gene lists are the two signatures printed in Table S4a (made from the top genes of the Bm_CD55 and GCB_LMO2 subsets), used as printed.
# Left out on purpose: the differential expression lists of Tables S6 and S8 (the paper names a few genes there but sets no gene list or cut-off)
# and the other signatures of Table S4a (TLS, B cell activation, GC initiation, MHC II, memory B), which come from other papers.
# Cell type names below are written exactly as in this dataset: B-cell.

# Experiment 1: LMO2+ germinal center B cells, signature higher in B cells of responders after treatment
add_experiment(
  id        = "zhang2024_lmo2_gcb",
  group     = "LMO2+ germinal center B cell signature, higher in responders (after treatment)",
  cell_type = "B-cell",
  timepoint = "post",
  direction = "higher",
  genes     = c("IRF4","MEF2C","MYC","IRF8","CCDC88A","TCF3","RGS13","SPIB","DOCK8","BCL6","LMO2","MARCKSL1","CPNE3","BACH2","SYNE2","EBF1"),
  notes     = paste0(
    "Zhang 2024: the signature of the LMO2+ germinal center B cell subset (GCB_LMO2) showed a dominance of B cells from responders (Figure 4j). ",
    "The 16 genes are the signature as printed in Table S4a. The paper's own test is of the same kind: a signature score in B cells, responders against non-responders, ",
    "in tumors taken after treatment. The dataset has one B-cell label, so germinal center B cells are not separated from the other B cells. ",
    "Five genes (LMO2, RGS13, CPNE3, IRF8, MARCKSL1) are also in the Liu 2023 Bfoc-NEIL1 list, so the two experiments are partly the same test.")
)

# Experiment 2: CD55+ memory B cells, signature higher in B cells of non-responders after treatment
add_experiment(
  id        = "zhang2024_cd55_bm",
  group     = "CD55+ memory B cell signature, higher in non-responders (after treatment)",
  cell_type = "B-cell",
  timepoint = "post",
  direction = "lower",
  genes     = c("LMNA","EGR3","CDKN1A","NR4A3","KDM6B","MIR155HG","NR4A2","NFKBID","CD55","AHNAK","NPM1","NME2","DDX21","APEX1","SERBP1","ELL2"),
  notes     = paste0(
    "Zhang 2024: the gene set of the CD55+ memory B cells (Bm_CD55) was increased among B cells from non-responders (Figure 5a); ",
    "higher in non-responders means lower in responders. The 16 genes are the signature as printed in Table S4a. ",
    "The paper's own test is of the same kind: a signature score in B cells, responders against non-responders, in tumors taken after treatment. ",
    "The dataset has one B-cell label, so memory B cells are not separated from the other B cells.")
)
