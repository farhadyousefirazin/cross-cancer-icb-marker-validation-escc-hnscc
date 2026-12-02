# 00_EDIT_paper_info.R
# THE ONLY FILE YOU EDIT. It says (1) which dataset the markers are tested on and (2) which paper's marker
# groups are tested. The rules, the report writer and the engine are in the other files of this folder.
#
#   NEW PAPER   -> change PART 2 (paper name and link) and PART 3 (one add_experiment() per gene group).
#   NEW DATASET -> change PART 1 (data_path, column names, labels); the .Rmd chunk loads the object from data_path.
#
# You do not run this file yourself: 04_run_all.R reads it. Run the one chunk in the .Rmd.
# Keep the text plain (no accents or special symbols) so R reads it the same on every computer.


# PART 1 - DATASET: the data the markers are tested on ----
dataset_name <- "GSE301741"                  # used in file names and report titles
data_path    <- "E:/Data/41/GSE301741_Seurat_Object_QCpass_137020cells_withMetaData.rds"   # Seurat object file; use / and not backslash

col_patient  <- "Patient"                    # names of the metadata columns in the Seurat object
col_time     <- "treatment"                  # in this object it holds pre / post (the timepoint), not the drug
col_outcome  <- "outcome"
col_celltype <- "Refined_Celltype"
col_drug     <- NULL                         # metadata column with each patient's drug, e.g. "Regimen"; NULL = none
drug_default <- "pembrolizumab (same for all patients)"   # shown in the treatment table when col_drug is NULL

baseline_label      <- "pre"                 # only cells from this timepoint are used
responder_labels    <- c("PR", "mPR")        # ASSUMPTION: check how the dataset's paper defines these
nonresponder_labels <- c("NR")               # patients with any other label are left out and written in the log


# PART 2 - PAPER: where the marker groups come from ----
paper_name <- "Zhao 2026, Nat Commun. CX3CR1+ CD8+ cytotoxic T cells drive tumor killing in esophageal squamous cell carcinoma during neoadjuvant therapy"
paper_link <- "https://pmc.ncbi.nlm.nih.gov/articles/PMC13594305/"


# PART 3 - EXPERIMENTS: one add_experiment() per gene group ----
# Fields of one experiment:
#   id         short name for the output files: letters, numbers, _ . - only, and different for every experiment
#   group      name of the gene group, as the paper calls it
#   cell_type  cell type label as written in the dataset's column col_celltype; several allowed, e.g. c("CD8", "CD4")
#   direction  "higher" or "lower" in responders, as the paper says
#   genes      the marker genes; a + or - after a gene counts it positively or negatively in the score
#   notes      what the paper says about this gene group (shown in the report, section 3)
#   paper, link  optional: write them only if this experiment comes from another paper than PART 2
# To skip an experiment, put # in front of every line of it (Ctrl+Shift+C on the selected lines).

experiments <- list()                        # DO NOT CHANGE: starts an empty list each time this file is read
add_experiment <- function(id, group, cell_type, direction, genes, notes = "",
                           paper = paper_name, link = paper_link) {   # DO NOT CHANGE
  experiments[[length(experiments) + 1]] <<- list(id = id, group = group, paper = paper, link = link,
                                                  cell_type = cell_type, direction = direction,
                                                  genes = genes, notes = notes)
}

# Experiment 1: Cytotoxicity genes in CD8 cells
add_experiment(
  id        = "zhao2026_cytotoxicity",
  group     = "Cytotoxicity",
  cell_type = "CD8",
  direction = "higher",
  genes     = c("CST7","GZMA","GZMB","IFNG","NKG7","PRF1","TNFSF10","KLRG1",
                "FASLG","CCL3","GNLY","KLRB1","GZMM","GZMK","NCR3","CTSW"),
  notes     = paste0(
    "Zhao 2026 took this 16-gene cytotoxicity list from earlier published studies of tumor T cells. ",
    "It is not a response signature made by the paper. The paper used it, together with an exhaustion list, ",
    "to name T/NK cell clusters. What went with response was cell numbers: cytotoxic CD8 clusters ",
    "(CD8_GZMK, CD8_CCL5, CD8_ANXA1) rose after treatment in responders. ",
    "Higher in responders is our reading of that. It is a change during treatment, and we test before treatment.")
)

# Experiment 2: Exhaustion genes in CD8 cells
add_experiment(
  id        = "zhao2026_exhaustion",
  group     = "Exhaustion",
  cell_type = "CD8",
  direction = "lower",
  genes     = c("PDCD1","HAVCR2","LAG3","ENTPD1","CD109","TNFRSF9","TNFRSF18","CXCL13"),
  notes     = paste0(
    "Same origin as the cytotoxicity list: 8 genes from earlier published T-cell studies, used by Zhao 2026 ",
    "to name clusters. It is not a response signature made by the paper. In the paper the exhausted CD8 clusters ",
    "(CD8_CXCL13, CD8_TYMS) fell after treatment in responders, so lower in responders is our reading. ",
    "Yang 2024 (only its abstract was read) reports that CXCL13+ exhausted CD8 T cells before treatment ",
    "go with better response, so the two papers disagree.")
)

# Experiment 3: Gp1 program in cancer cells
add_experiment(
  id        = "zhao2026_gp1",
  group     = "Gp1 program",
  cell_type = "Cancer cell",
  direction = "higher",
  genes     = c("EPCAM","TP63","LY6D","KRT14","KRT15"),
  notes     = paste0(
    "Zhao 2026 found 7 tumor cell clusters and split them in two groups. Gp1 is the clusters whose share fell ",
    "during treatment in responders. Gp2 is the other tumor clusters. Gp1 had higher EPCAM, TP63, LY6D, KRT14 ",
    "and KRT15 (pseudobulk DESeq2, at least 2-fold). The paper linked Gp1-rich patients to longer survival. ",
    "Direction used here: higher in responders.")
)

# Experiment 4: Gp2 program in cancer cells
add_experiment(
  id        = "zhao2026_gp2",
  group     = "Gp2 program",
  cell_type = "Cancer cell",
  direction = "lower",
  genes     = c("TGFB1","CD74","HLA-E","MUC1","PTGS2","PARP1"),
  notes     = paste0(
    "Gp2 is the second group of tumor cell clusters in Zhao 2026, the clusters that did not fall in responders ",
    "during treatment. It had higher TGFB1, CD74, HLA-E, MUC1, PTGS2 and PARP1 than Gp1. ",
    "Direction used here: lower in responders.")
)

# Experiment 5: Gp1-Gp2 balance score in cancer cells
add_experiment(
  id        = "zhao2026_gp1_gp2_balance",
  group     = "Gp1-Gp2 balance",
  cell_type = "Cancer cell",
  direction = "higher",
  genes     = c("TP63+","KRT6B+","MUC1-","TGFB1-"),
  notes     = paste0(
    "Balance score from Zhao 2026: KRT6B and TP63 mark Gp1, MUC1 and TGFB1 mark Gp2. The paper z-scored these ",
    "genes across samples. The top 20% of patients were called Gp1-enriched and the bottom 20% Gp2-enriched, ",
    "and Gp1-enriched patients lived longer. The methods line for the formula is ambiguous ",
    "(KRT6B+ TP63- MUC1- TGFB1), so TP63+ KRT6B+ MUC1- TGFB1- is our reading. ",
    "Direction used here: higher in responders.")
)
