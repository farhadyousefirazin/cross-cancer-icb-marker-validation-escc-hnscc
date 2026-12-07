# ARCHIVED paper. This file is NOT read by the pipeline.
# To test this paper again: in 00_EDIT_paper_info.R replace the paper_name, paper_link and paper_about lines (PART 2)
# and every add_experiment( ... ) block of PART 3 with the lines below. Keep the other lines of that file as they are.

paper_name <- "Ji 2024, Genome Med. Single-cell profiling of response to neoadjuvant chemo-immunotherapy in surgically resectable esophageal squamous cell carcinoma"
paper_link <- "https://doi.org/10.1186/s13073-024-01320-9"
paper_about <- paste0(                       # optional: a few plain sentences about the paper for the paper summary; "" = leave it out
  "Neoadjuvant chemo-immunotherapy in esophageal squamous cell carcinoma (ESCC): 22 patients with stage II-IV disease, 20 treated with tislelizumab plus chemotherapy and 2 with camrelizumab plus chemotherapy. ",
  "Single-cell data come from tumor and adjacent normal samples taken before treatment (biopsy) and after treatment (surgery): 46 samples from the 22 patients in total. ",
  "18 patients were graded by the share of viable tumor cells left: pathological complete response (pCR, 1% or less; 7 patients), major pathological response (MPR, up to 10%; 6) and incomplete response (IPR, over 10%; 5). The authors call the work exploratory.")

# About the trial and its patients: see paper_about in PART 2.
# The match to this dataset is loose: here responders are PR/mPR and non-responders NR (PART 1), while the paper's gene groups compare pCR with IPR patients.
# Every gene group of Ji 2024 was found in baseline tumors (before treatment), so each one is tested before treatment only (the prediction test).
# The paper does not report these gene groups after treatment, so there are no after-treatment runs.
# Cell type names below are written exactly as in this dataset: CD8, NK-cell, Treg, Cancer cell.

# Experiment 1: CD8 genes higher in pCR, before treatment
add_experiment(
  id        = "ji2024_cd8_up",
  group     = "CD8 genes higher in pCR, before treatment",
  cell_type = "CD8",
  timepoint = "pre",
  direction = "higher",
  genes     = c("MT2A","CCL4","B2M","S100A4","TSC22D3","HSPA8"),
  notes     = paste0(
      "Ji 2024 baseline tumors: genes higher in CD8 effector T cells of pCR than IPR patients (interferon-gamma response MT2A, CCL4, B2M; S100A4; TSC22D3; HSPA8). ",
      "The paper says the MPR vs IPR difference for MT2A was not significant. ",
      "The dataset label CD8 covers all CD8 T cells, not only effector cells.")
)

# Experiment 2: CD8 genes lower in pCR, before treatment
add_experiment(
  id        = "ji2024_cd8_down",
  group     = "CD8 genes lower in pCR, before treatment",
  cell_type = "CD8",
  timepoint = "pre",
  direction = "lower",
  genes     = c("IGHG4","IGHA1","C3AR1","FCER1G","TYROBP","APPL1","LPXN"),
  notes     = paste0(
      "Ji 2024 baseline tumors: genes lower in CD8 effector T cells of pCR than IPR patients. ",
      "IGHG4 and IGHA1 are immunoglobulin genes and may come from other cells (ambient RNA), so this group is a weak marker. ",
      "The paper writes one gene as AAPL1; APPL1 is used here.")
)

# Experiment 3: NK genes higher in pCR, before treatment
add_experiment(
  id        = "ji2024_nk_up",
  group     = "NK genes higher in pCR, before treatment",
  cell_type = "NK-cell",
  timepoint = "pre",
  direction = "higher",
  genes     = c("CCL4","CCL3","XCL2","B2M","KLRD1"),
  notes     = paste0(
      "Ji 2024 baseline tumors: genes higher in NK cells of pCR patients (lymphocyte chemotaxis CCL4, CCL3, XCL2; T cell mediated immunity B2M, KLRD1). ",
      "The paper also reports a lower NK cell proportion in pCR patients after treatment.")
)

# Experiment 4: NK genes lower in pCR, before treatment
add_experiment(
  id        = "ji2024_nk_down",
  group     = "NK genes lower in pCR, before treatment",
  cell_type = "NK-cell",
  timepoint = "pre",
  direction = "lower",
  genes     = c("CXCL1","ITGB2"),
  notes     = paste0(
      "Ji 2024 baseline tumors: genes lower in NK cells of pCR patients (neutrophil mediated immunity). ",
      "Only 2 genes, so the score is noisy.")
)

# Experiment 5: Treg genes lower in pCR, before treatment
add_experiment(
  id        = "ji2024_treg_down",
  group     = "Treg genes lower in pCR, before treatment",
  cell_type = "Treg",
  timepoint = "pre",
  direction = "lower",
  genes     = c("S100A8","S100A9","IGHG4","IGKC","IGLC3","IGHG3","IGHG1","IGHA1","RGCC","HLA-A","CXCL8","CXCL1",
                "CXCL2","A2M","KRT6A","BATF","TNFRSF4","RASGRP1","NDFIP1","ZFP36L1","TBC1D10C","CTLA4","JUN","JUNB",
                "FOS","HSPA1A","HSPA1B","ZFP36","ADAR","PIP4K2A","NFKBIA","NR4A3","GNAS"),
  notes     = paste0(
      "Ji 2024 baseline tumors: genes lower in regulatory T cells of pCR patients, joined from three groups the paper lists (humoral immune response, B cell activation, myeloid cell differentiation). ",
      "The paper also reports a lower Treg proportion in better responders. ",
      "The list mixes immunoglobulin and stress genes (JUN, FOS, HSPA1A), so it is a broad and weak marker.")
)

# Experiment 6: Cancer cell regulon TFs, before treatment
add_experiment(
  id        = "ji2024_cancer_regulons",
  group     = "Cancer cell regulon TFs, before treatment",
  cell_type = "Cancer cell",
  timepoint = "pre",
  direction = "higher",
  genes     = c("ZNF217+","MEF2A+","TFCP2L1-","ZSCAN31-","SOX2-"),
  notes     = paste0(
      "Ji 2024 baseline tumors (SCENIC): regulon activity of ZNF217 and MEF2A was higher in pCR cancer cells; TFCP2L1, ZSCAN31 and SOX2 were lower. ",
      "Regulon activity is not the same as the expression of the factor itself. ",
      "Here the expression of the five factors is used as a rough stand-in, with + for higher and - for lower in responders. ",
      "Direction used: higher score in responders.")
)
