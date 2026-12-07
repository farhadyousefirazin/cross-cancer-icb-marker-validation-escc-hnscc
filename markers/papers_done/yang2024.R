# ARCHIVED paper. This file is NOT read by the pipeline.
# To test this paper again: in 00_EDIT_paper_info.R replace the paper_name, paper_link and paper_about lines (PART 2)
# and every add_experiment( ... ) block of PART 3 with the lines below. Keep the other lines of that file as they are.

paper_name <- "Yang 2024, Nat Commun. Single-cell sequencing reveals immune features of treatment response to neoadjuvant immunochemotherapy in esophageal squamous cell carcinoma"
paper_link <- "https://doi.org/10.1038/s41467-024-52977-0"
paper_about <- paste0(                       # optional: a few plain sentences about the paper for the paper summary; "" = leave it out
  "Neoadjuvant immunochemotherapy followed by surgery in locally advanced esophageal squamous cell carcinoma (ESCC): 18 patients, 23 fresh tumor samples for single-cell RNA and T cell receptor sequencing ",
  "(7 biopsies before treatment and 16 surgical samples after treatment; 5 patients have both). ",
  "Responders are patients with a pathological complete response or a major pathological response, the others are non-responders (12 responder and 11 non-responder samples). ",
  "The before-treatment finding was checked in an independent retrospective cohort: bulk RNA-seq of 54 patients and multiplex staining of 96 patients.")

# About the trial and its patients: see paper_about in PART 2.
# The match to this dataset is loose: here responders are PR/mPR and non-responders NR (PART 1), while the paper's responders are patients with a pathological complete or major pathological response.
# Each group is tested on the time point where the paper reports it. The paper's before-treatment predictor is the CD8 Tex-CXCL13 cluster (more of it in responders), so it is tested before treatment (pre).
# Every other group is reported after treatment, where non-responders have more of it, so it is tested after treatment (post) with direction lower (lower in responders).
# Tex-CXCL13 is tested at both time points because the paper reports it at both, in opposite directions.
# The gene lists are the first 30 genes of each cluster in Supplementary Data 4 (the file lists 50; the paper's methods say top 30).
# Left out on purpose: Macro-EREG (its list is not in the supplement file), Tfh/Th1-CXCL13 (the paper contradicts itself on its direction),
# and the groups with no gene list (Texp, Macro-STMN1, Tn-IL7R, Tn-CCR7, B cells, iCAF clusters, Macro-SLC40A1, residual tumor cells).
# The paper tested these groups by counting cells, so a gene score inside the cell type is only a rough stand-in for each of them.
# Cell type names below are written exactly as in this dataset: CD8, Treg, Fibroblast, Myofibroblast, Macrophage.

# Experiment 1: CD8 CXCL13+ exhausted T cells, the paper's before-treatment predictor
add_experiment(
  id        = "yang2024_cd8_tex_cxcl13",
  group     = "CD8 Tex-CXCL13 (before treatment)",
  cell_type = "CD8",
  timepoint = "pre",
  direction = "higher",
  genes     = c("GNLY","GZMB","VCAM1","CD8A","CTSW","CCL5","GZMA","KLRC1","PRF1","CD8B","NKG7","HAVCR2","GZMH",
                "KLRC2","CRTAM","PLPP1","KLRC4","GALNT2","ITGAE","FAM3C","RGS2","KIR2DL4","CCL3","KLRD1","LAG3",
                "ENTPD1","CSF1","IFNG","KLRK1","HSPA6"),
  notes     = paste0(
    "Yang 2024: CD8 Tex-CXCL13 cells were higher in pre-treatment tumors of responders (pCR or MPR), and the paper calls them a predictor of response. ",
    "Its checks before treatment are bulk RNA-seq of an independent cohort (54 patients) and multiplex staining of CXCL13+ CD8 T cells (96 patients). ",
    "The gene list is the first 30 of the 50 genes of this cluster in Supplementary Data 4 (the paper's methods say top 30). ",
    "It is mostly cytotoxic and NK-type genes, so it overlaps with the cytotoxicity list of Zhao 2026. ",
    "The claim is about how MANY of these cells there are, so the score inside CD8 T cells is a rough stand-in.")
)

# Experiment 2: The same cluster after treatment, where the paper finds more of it in non-responders
add_experiment(
  id        = "yang2024_cd8_tex_cxcl13_post",
  group     = "CD8 Tex-CXCL13 (after treatment)",
  cell_type = "CD8",
  timepoint = "post",
  direction = "lower",
  genes     = c("GNLY","GZMB","VCAM1","CD8A","CTSW","CCL5","GZMA","KLRC1","PRF1","CD8B","NKG7","HAVCR2","GZMH",
                "KLRC2","CRTAM","PLPP1","KLRC4","GALNT2","ITGAE","FAM3C","RGS2","KIR2DL4","CCL3","KLRD1","LAG3",
                "ENTPD1","CSF1","IFNG","KLRK1","HSPA6"),
  notes     = paste0(
    "Same 30 genes as the before-treatment experiment. ",
    "After treatment the paper finds the opposite: more CD8 Tex-CXCL13 cells in non-responders than in responders (Figure 2d), so lower in responders. ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "The claim is about how MANY of these cells there are, so the score inside CD8 T cells is a rough stand-in.")
)

# Experiment 3: CD8 Tex-STMN1, more of it in non-responders after treatment
add_experiment(
  id        = "yang2024_cd8_tex_stmn1_post",
  group     = "CD8 Tex-STMN1 (after treatment)",
  cell_type = "CD8",
  timepoint = "post",
  direction = "lower",
  genes     = c("MKI67","STMN1","TUBB","CENPF","HIST1H1B","RRM2","TUBA1B","HIST1H1E","HIST1H4C","TOP2A","ASPM","TYMS",
                "HMGN2","HIST1H1C","UBE2C","HMGB2","HIST1H1D","TPX2","NUSAP1","HIST1H2AJ","HIST1H2AI","PCLAF","HMGB1",
                "SMC4","HIST1H3B","CCNA2","CKS1B","KIF22","HIST1H2AG","GZMB"),
  notes     = paste0(
    "Yang 2024: after treatment CD8 Tex-STMN1 cells were more frequent among CD8 T cells in non-responders than in responders (Figure 2d), so lower in responders. ",
    "The gene list is the first 30 of the 50 genes of this cluster in Supplementary Data 4 (the paper's methods say top 30). ",
    "The list is mostly cell-cycle genes and has many old-style histone names (HIST1H...) that may be missing in the dataset. ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "The claim is about how MANY of these cells there are, so the score inside CD8 T cells is a rough stand-in.")
)

# Experiment 4: CD4 Treg-TNFRSF4, more of it and more active in non-responders after treatment
add_experiment(
  id        = "yang2024_treg_tnfrsf4_post",
  group     = "CD4 Treg-TNFRSF4 (after treatment)",
  cell_type = "Treg",
  timepoint = "post",
  direction = "lower",
  genes     = c("TNFRSF4","FOXP3","IL2RA","CCR8","TNFRSF18","IL1R2","LAIR2","CD177","TNFRSF9","BATF","CTLA4",
                "LINC02099","LTB","CARD16","MAGEH1","IL32","IKZF2","SYNGR2","LAYN","LINC01943","SAT1","CTSC","GK",
                "TBC1D4","ICOS","ACP5","TNFRSF1B","CD27","RTKN2","STAM"),
  notes     = paste0(
    "Yang 2024: after treatment CD4 Treg-TNFRSF4 cells were more frequent among CD4 T cells in non-responders (Figure 2f), and more activated, so lower in responders. ",
    "The gene list is the first 30 of the 50 genes of this cluster in Supplementary Data 4 (the paper's methods say top 30). ",
    "Two names in the list (LINC02099, LINC01943) may be missing in the dataset. ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "Responders may have few Tregs left after treatment, and the log shows who is left out. ",
    "The claim is about how MANY of these cells there are, so the score inside Tregs is a rough stand-in.")
)

# Experiment 5: TCAF-MMP11 (LRRC15+ fibroblasts), more of them in non-responders after treatment
add_experiment(
  id        = "yang2024_tcaf_mmp11_post",
  group     = "tCAF-MMP11 (after treatment)",
  cell_type = c("Fibroblast","Myofibroblast"),
  timepoint = "post",
  direction = "lower",
  genes     = c("CST1","MMP11","POSTN","COL1A1","CTHRC1","MMP1","MMP3","COL3A1","COL1A2","MFAP2","COL5A1","INHBA",
                "COL12A1","MMP14","COL7A1","FN1","SPARC","COL11A1","SERPINH1","COL10A1","IGFBP3","GREM1","LGALS1",
                "COL5A2","COL6A3","THBS2","TNC","COL6A1","RARRES2","SULF1"),
  notes     = paste0(
    "Yang 2024: after treatment tCAF-MMP11 cells (LRRC15+ cancer-associated fibroblasts) were enriched in non-responders (Figure 5c), so lower in responders. ",
    "The gene list is the first 30 of the 50 genes of this cluster in Supplementary Data 4 (the paper's methods say top 30). ",
    "This dataset splits fibroblasts in two labels, Fibroblast and Myofibroblast, and both are scored together. ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "The claim is about how MANY tCAF cells there are, so the score over all fibroblasts is a rough stand-in.")
)

# Experiment 6: Macro-SPP1 macrophages, more of them in non-responders after treatment
add_experiment(
  id        = "yang2024_macro_spp1_post",
  group     = "Macro-SPP1 (after treatment)",
  cell_type = "Macrophage",
  timepoint = "post",
  direction = "lower",
  genes     = c("CXCL5","MT1G","SPP1","MT1H","MMP1","CXCL1","MUCL1","MT2A","MT1E","SERPINB2","CSF3","CXCL3","IL24",
                "MT1M","CCL20","CSTB","INHBA","MT1X","IL6","MT1F","CTSL","MMP9","CCL3","TIMP1","PTGS2","MMP10",
                "C15orf48","TM4SF1","CXCL2","FTH1"),
  notes     = paste0(
    "Yang 2024: after treatment Macro-SPP1 macrophages were enriched in non-responders compared with responders (Figure 6d), so lower in responders. ",
    "The gene list is the first 30 of the 50 genes of this cluster in Supplementary Data 4 (the paper's methods say top 30). ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "The claim is about how MANY of these cells there are, so the score inside macrophages is a rough stand-in.")
)
