# ARCHIVED paper. This file is NOT read by the pipeline.
# To test this paper again: in 00_EDIT_paper_info.R replace the paper_name, paper_link and paper_about lines (PART 2)
# and every add_experiment( ... ) block of PART 3 with the lines below. Keep the other lines of that file as they are.

paper_name <- "Zhao 2026, Nat Commun. CX3CR1+ CD8+ cytotoxic T cells drive tumor killing in esophageal squamous cell carcinoma during neoadjuvant therapy"
paper_link <- "https://pmc.ncbi.nlm.nih.gov/articles/PMC13594305/"
paper_about <- paste0(                       # optional: a few plain sentences about the paper for the paper summary; "" = leave it out
  "Neoadjuvant treatment of esophageal squamous cell carcinoma (ESCC): 63 treatment-naive patients were enrolled and 52 of them have single-cell RNA data (81 samples, taken before and after treatment). ",
  "Of these 52 patients, 36 received chemotherapy plus camrelizumab (anti-PD-1), 11 chemotherapy alone, and the treatment is not available for 5. ",
  "Response is graded by the Mandard tumor regression grade: grades 1-2 are responders (25 patients), grades 3-5 non-responders (16), and 11 patients could not be graded.")

# About the trial and its patients: see paper_about in PART 2.
# The match to this dataset is loose: here responders are PR/mPR and non-responders NR (PART 1), while the paper's responders are Mandard grades 1-2 and its non-responders grades 3-5.
# Each group is tested on one time point only, except Gp2 and the balance score (see below). Zhao 2026 mostly reports CHANGES from before to after treatment inside responders (cytotoxic CD8 clusters rise, exhausted CD8 clusters fall).
# This pipeline scores one time point at a time, so it cannot test a change directly: the cytotoxicity and exhaustion groups are tested after treatment, where the change ends up (our reading).
# Gp1 is the one group that the paper itself links to response before treatment (a higher Gp1 share goes with response), so it is tested before treatment.
# The paper gives no response result at a time point for Gp2 or for the balance score (the balance score is linked to survival in an outside bulk cohort), so both are tested at both time points, before and after treatment (our choice).
# Cell type names below are written exactly as in this dataset: CD8, Cancer cell.

# Experiment 1: Cytotoxicity genes in CD8 cells, after treatment (the paper's cytotoxic CD8 clusters rise in responders)
add_experiment(
  id        = "zhao2026_cytotoxicity_post",
  group     = "Cytotoxicity, after treatment",
  cell_type = "CD8",
  timepoint = "post",
  direction = "higher",
  genes     = c("CST7","GZMA","GZMB","IFNG","NKG7","PRF1","TNFSF10","KLRG1",
                "FASLG","CCL3","GNLY","KLRB1","GZMM","GZMK","NCR3","CTSW"),
  notes     = paste0(
    "Zhao 2026 took this 16-gene cytotoxicity list from earlier published studies of tumor T cells. ",
    "It is not a response signature made by the paper. The paper used it, together with an exhaustion list, ",
    "to name T/NK cell clusters. What went with response was cell numbers: the cytotoxic CD8 clusters ",
    "(CD8_GZMK, CD8_CCL5, CD8_ANXA1) rose after treatment in responders but not in non-responders. ",
    "That is a change inside responders, not a difference between the two groups at one time point. ",
    "So this group is tested after treatment, where the rise ends up, and higher in responders is our reading of it. ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "The claim is about how MANY cytotoxic CD8 cells there are, so the score inside CD8 T cells is only a rough stand-in.")
)

# Experiment 2: Exhaustion genes in CD8 cells, after treatment (the paper's exhausted CD8 clusters fall in responders)
add_experiment(
  id        = "zhao2026_exhaustion_post",
  group     = "Exhaustion, after treatment",
  cell_type = "CD8",
  timepoint = "post",
  direction = "lower",
  genes     = c("PDCD1","HAVCR2","LAG3","ENTPD1","CD109","TNFRSF9","TNFRSF18","CXCL13"),
  notes     = paste0(
    "Same origin as the cytotoxicity list: 8 genes from earlier published T-cell studies, used by Zhao 2026 to name clusters. ",
    "It is not a response signature made by the paper. The exhausted CD8 clusters (CD8_CXCL13, CD8_TYMS) fell after treatment in responders but not in non-responders, ",
    "and T cells from the expanded cytotoxic-associated clones of responders lacked a prominent exhausted phenotype at both time points. ",
    "That is a change inside responders, not a difference between the two groups at one time point. ",
    "So this group is tested after treatment, where the fall ends up, and lower in responders is our reading of it. ",
    "Multiplex immunofluorescence found more CXCL13+ CD8 T cells in non-responders (4 patients per group; sampling time not checked), ",
    "and Yang 2024 also found more CXCL13+ exhausted CD8 T cells in non-responders after treatment. ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "The claim is about how MANY exhausted cells there are, so the score inside CD8 T cells is only a rough stand-in.")
)

# Experiment 3: Gp1 program in cancer cells (the paper links a higher Gp1 share before treatment to response)
add_experiment(
  id        = "zhao2026_gp1",
  group     = "Gp1 program",
  cell_type = "Cancer cell",
  timepoint = "pre",
  direction = "higher",
  genes     = c("EPCAM","TP63","LY6D","KRT14","KRT15"),
  notes     = paste0(
    "Zhao 2026 found 7 tumor cell clusters (with high copy-number variation) and split them in two groups. Gp1 is the clusters whose share fell ",
    "during treatment in responders. Gp2 is the other tumor clusters. Gp1 had higher EPCAM, TP63, LY6D, KRT14 ",
    "and KRT15 (pseudobulk DESeq2, at least 2-fold). The paper says that a higher Gp1 share before treatment goes with response ",
    "and that Gp1 is the only tumor subtype whose share before treatment is linked to response; it also linked Gp1-rich patients to longer survival. ",
    "So this group is tested before treatment, as a real prediction. The claim is about the SHARE of Gp1 cells, so the score over all cancer cells is a rough stand-in. ",
    "Direction used here: higher in responders.")
)

# Experiment 4: Gp2 program in cancer cells
add_experiment(
  id        = "zhao2026_gp2",
  group     = "Gp2 program",
  cell_type = "Cancer cell",
  timepoint = "pre",
  direction = "lower",
  genes     = c("TGFB1","CD74","HLA-E","MUC1","PTGS2","PARP1"),
  notes     = paste0(
    "Gp2 is the second group of tumor cell clusters in Zhao 2026, the clusters whose share did not fall in responders ",
    "during treatment. It had higher TGFB1, CD74, HLA-E, MUC1, PTGS2 and PARP1 than Gp1 (the paper calls such genes immune-suppressive and chemoresistance genes). ",
    "The paper gives no link between Gp2 and response before treatment, so lower in responders is our reading and testing it before treatment is our assumption. ",
    "Direction used here: lower in responders.")
)

# Experiment 5: Gp1-Gp2 balance score in cancer cells
add_experiment(
  id        = "zhao2026_gp1_gp2_balance",
  group     = "Gp1-Gp2 balance",
  cell_type = "Cancer cell",
  timepoint = "pre",
  direction = "higher",
  genes     = c("TP63+","KRT6B+","MUC1-","TGFB1-"),
  notes     = paste0(
    "Balance score from Zhao 2026: KRT6B and TP63 mark Gp1, MUC1 and TGFB1 mark Gp2. The paper z-scored these ",
    "genes across samples and applied the score to an outside bulk RNA-seq cohort (called ECGEA in the paper), not to its own single-cell samples. ",
    "The top 20% of patients were called Gp1-enriched and the bottom 20% Gp2-enriched, ",
    "and Gp1-enriched patients lived longer. The methods line for the formula is ambiguous ",
    "(KRT6B+ TP63- MUC1- TGFB1), so TP63+ KRT6B+ MUC1- TGFB1- is our reading. ",
    "The paper links the balance to survival, not to response at any time point, so higher in responders is our reading and testing it before treatment is our assumption. ",
    "Direction used here: higher in responders.")
)

# Experiment 6: Gp2 program in cancer cells, after treatment (the same group as experiment 4; the paper gives no time point for it)
add_experiment(
  id        = "zhao2026_gp2_post",
  group     = "Gp2 program, after treatment",
  cell_type = "Cancer cell",
  timepoint = "post",
  direction = "lower",
  genes     = c("TGFB1","CD74","HLA-E","MUC1","PTGS2","PARP1"),
  notes     = paste0(
    "Same genes and direction as the Gp2 experiment before treatment. The paper gives no link between Gp2 and response at any time point, ",
    "so lower in responders is our reading, and testing it at both time points is our choice. ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "Direction used here: lower in responders.")
)

# Experiment 7: Gp1-Gp2 balance score in cancer cells, after treatment (the same group as experiment 5; the paper gives no time point for it)
add_experiment(
  id        = "zhao2026_gp1_gp2_balance_post",
  group     = "Gp1-Gp2 balance, after treatment",
  cell_type = "Cancer cell",
  timepoint = "post",
  direction = "higher",
  genes     = c("TP63+","KRT6B+","MUC1-","TGFB1-"),
  notes     = paste0(
    "Same genes and direction as the Gp1-Gp2 balance experiment before treatment (TP63 and KRT6B count up, MUC1 and TGFB1 count down). ",
    "The paper links the balance to survival in an outside bulk cohort, not to response at any time point, ",
    "so higher in responders is our reading, and testing it at both time points is our choice. ",
    "After treatment this shows how the genes go with the response; it is not a prediction. ",
    "Direction used here: higher in responders.")
)
