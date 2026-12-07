# ARCHIVED paper. This file is NOT read by the pipeline.
# To test this paper again: in 00_EDIT_paper_info.R replace the paper_name, paper_link and paper_about lines (PART 2)
# and every add_experiment( ... ) block of PART 3 with the lines below. Keep the other lines of that file as they are.

paper_name <- "Liu 2023, Cancer Cell. Progenitor-like exhausted SPRY1+CD8+ T cells potentiate responsiveness to neoadjuvant PD-1 blockade in esophageal squamous cell carcinoma"
paper_link <- "https://doi.org/10.1016/j.ccell.2023.09.011"
paper_about <- paste0(                       # optional: a few plain sentences about the paper for the paper summary; "" = leave it out
  "Phase II trial (NICE-1) of neoadjuvant anti-PD-1 (camrelizumab) plus nab-paclitaxel and carboplatin in esophageal squamous cell carcinoma (ESCC). ",
  "The single-cell discovery data cover 7 patients with 14 paired samples before and after treatment (111,262 cells): ",
  "3 with a complete response (CR, no residual tumor cells) and 4 without (NCR, partial or poor regression).")

# About the trial and its patients: see paper_about in PART 2.
# The match to this dataset is loose: here responders are PR/mPR and non-responders NR (PART 1). CR is the strictest response grade,
# so the paper's NCR group would also hold some patients that count as responders here.
# Each group is tested on the time point where the paper reports it. Direction "higher" means higher in responders (CR).
# The gene lists follow the paper's own rule for its cluster signatures: the top 30 genes of the cluster in Table S5, ranked by fold change (avg_log2FC).
# Left out on purpose: the other M1-like macrophage subsets (Macro-CXCL1, Macro-FOLR2: no signature in Table S5), the Tex-XAF1 cluster
# (the paper links it to no response), the TLS genes (they rise after treatment but are not tied to one cell type)
# and the short bulk signature CD8, PDCD1, SPRY1 (only two usable genes, and SPRY1 is already in experiment 1).
# Cell type names below are written exactly as in this dataset: CD8, Macrophage, B-cell.

# Experiment 1: progenitor-like exhausted CD8 T cells (Tex-SPRY1), more of them in CR patients before treatment
add_experiment(
  id        = "liu2023_cd8_tex_spry1",
  group     = "CD8 Tex-SPRY1 genes, higher in CR (before treatment)",
  cell_type = "CD8",
  timepoint = "pre",
  direction = "higher",
  genes     = c("RGS1","CXCL13","SPRY1","GZMB","S100A9","CREM","KRT13","S100A8","RBPJ","CTLA4","PHLDA1","ANKRD28","ALOX5AP","DUSP4","SAMSN1","TNFAIP3","RGS2","ZFP36L2","CLEC2B","TNFRSF18","KLRB1","ID2","NR3C1","GAPDH","CTSW","SOX4","CD7","PDE4D","IFNG","KLRC2"),
  notes     = paste0(
    "Liu 2023: CD8 Tex-SPRY1 cells made up a higher proportion of the tumor in CR than in NCR patients before treatment (Figures 2H, S2G). ",
    "The 30 genes are the top markers of this cluster in Table S5 (the paper's own signature rule). The list also holds a few genes that do not look like T cell genes ",
    "(KRT13, S100A8, S100A9); they are kept because they are in the table. ",
    "The claim is about how MANY Tex-SPRY1 cells there are, so the score over all CD8 T cells is a rough stand-in. ",
    "The dataset label CD8 covers all CD8 T cells.")
)

# Experiment 2: M1-like macrophages (Macro-MMP9), more of them in CR patients before treatment
add_experiment(
  id        = "liu2023_macro_mmp9",
  group     = "Macro-MMP9 (M1-like) macrophage genes, higher in CR (before treatment)",
  cell_type = "Macrophage",
  timepoint = "pre",
  direction = "higher",
  genes     = c("CHI3L1","SPP1","FN1","MMP7","MMP9","FBP1","LPL","APOC1","CTSK","G0S2","CHIT1","CD52","APOC2","IL1RN","FABP5","CYP27A1","MARCO","APOE","MMP12","LIPA","GPNMB","ACP5","CTSD","CSTB","NUPR1","LGALS3","VIM","GCHFR","TREM2","CD9"),
  notes     = paste0(
    "Liu 2023: the M1-like macrophage subsets Macro-MMP9, Macro-CXCL1 and Macro-FOLR2 were higher in CR than in NCR tumors before treatment (Figure S5D). ",
    "Only Macro-MMP9 has a signature in Table S5, so its top 30 genes are used. ",
    "The list holds the five genes of the Shen 2026 lipid-associated macrophage group (APOE, APOC1, SPP1, TREM2, LIPA), which Shen 2026 reports as higher in non-responders. ",
    "The claim is about how MANY of these cells there are, so the score over all macrophages is a rough stand-in.")
)

# Experiment 3: follicular B cells (Bfoc-NEIL1), more of them in CR patients after treatment
add_experiment(
  id        = "liu2023_bfoc_neil1",
  group     = "Bfoc-NEIL1 follicular B cell genes, higher in CR (after treatment)",
  cell_type = "B-cell",
  timepoint = "post",
  direction = "higher",
  genes     = c("CCDC144A","LMO2","RGS13","TMEM123","LRMP","BASP1","ACTG1","LCP1","FAM3C","RGS1","GMDS","OTULIN","CD22","KLHL6","TCL1A","PRPSAP2","MAP4K4","CPNE3","PMAIP1","LPP","PAG1","HMGN1","RNGTT","FAM106A","IRF8","GPR18","TERF2IP","SERF2","MARCKSL1","METAP2"),
  notes     = paste0(
    "Liu 2023: Bfo-NEIL1 cells increased after treatment, especially in CR tumors (Figure 6C). ",
    "The 30 genes are the top markers of the cluster Bfoc-NEIL1 in Table S5 (the gene NEIL1 itself is not among them). ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "The claim is about how MANY of these cells there are, so the score over all B cells is a rough stand-in.")
)
