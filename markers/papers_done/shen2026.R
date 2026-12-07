# ARCHIVED paper. This file is NOT read by the pipeline.
# To test this paper again: in 00_EDIT_paper_info.R replace the paper_name, paper_link and paper_about lines (PART 2)
# and every add_experiment( ... ) block of PART 3 with the lines below. Keep the other lines of that file as they are.

paper_name <- "Shen 2026, Adv Sci. PRDM1+ Malignant Cells Mediate an Immunosuppressive Landscape and Resistance to Neoadjuvant Chemoradiotherapy and Immunotherapy in Esophageal Squamous Cell Carcinoma"
paper_link <- "https://doi.org/10.1002/advs.202515207"
paper_about <- paste0(                       # optional: a few plain sentences about the paper for the paper summary; "" = leave it out
  "Phase II trial of neoadjuvant chemoradiotherapy plus immunotherapy in esophageal squamous cell carcinoma (ESCC), 22 patients. ",
  "The single-cell data cover 9 patients: 5 with a major pathological response (MPR, under 10% residual tumor cells) and 4 without (NMPR), ",
  "with 9 samples before and 8 after treatment.")

# About the trial and its patients: see paper_about in PART 2.
# The match to this dataset is loose: here responders are PR/mPR and non-responders NR (PART 1), and the paper's NMPR group would also hold some PR patients.
# Each group is tested on the time point where the paper reports it. "Higher in NMPR" is written as direction "lower" (lower in responders).
# Left out on purpose: the AKR1C3 cancer cells (they fall after treatment in NMPR, no contrast between responders and non-responders)
# and CD8 cytotoxicity (it rises from before to after in MPR only, no contrast between the groups at one time point).
# Cell type names below are written exactly as in this dataset: Treg, CD8, Cancer cell, Macrophage.

# Experiment 1: Tregs, more of them in NMPR patients before treatment
add_experiment(
  id        = "shen2026_treg_pre",
  group     = "Treg genes, higher in NMPR (before treatment)",
  cell_type = "Treg",
  timepoint = "pre",
  direction = "lower",
  genes     = c("FOXP3","TNFRSF9","LAG3","CTLA4","IKZF2"),
  notes     = paste0(
    "Shen 2026: NMPR patients had more Tregs than MPR patients both before and after treatment, and MPR patients lost nearly all their Tregs after treatment ",
    "(Figure S8A,B). The five genes are the classical Treg genes the paper names; its own 40-gene Treg signature (CD4_C2_Treg1) is in the supplement. ",
    "The claim is about how MANY Tregs there are, not about gene levels inside Tregs, so the score inside Tregs is only a rough stand-in. ",
    "Higher in NMPR means lower in responders.")
)

# Experiment 2: the same Treg genes after treatment (the paper reports the higher Treg abundance in NMPR at both time points)
add_experiment(
  id        = "shen2026_treg_post",
  group     = "Treg genes, higher in NMPR (after treatment)",
  cell_type = "Treg",
  timepoint = "post",
  direction = "lower",
  genes     = c("FOXP3","TNFRSF9","LAG3","CTLA4","IKZF2"),
  notes     = paste0(
    "Shen 2026: after treatment MPR patients had almost no Tregs left, while NMPR patients kept a higher Treg abundance (Figure S8A,B). ",
    "Same five classical Treg genes as the before-treatment experiment. After treatment this shows how the genes go with the response; it is not a prediction. ",
    "Responders may have too few Tregs left, and the log shows who is left out.")
)

# Experiment 3: stem-like CD8 T cells, more of them in MPR patients before treatment
add_experiment(
  id        = "shen2026_cd8_stem_pre",
  group     = "Stem-like CD8 genes, higher in MPR (before treatment)",
  cell_type = "CD8",
  timepoint = "pre",
  direction = "higher",
  genes     = c("STAT3","ZBTB20","FOXO1","BCL2","ZEB2","TOX","TCF7","BCL6"),
  notes     = paste0(
    "Shen 2026: the stem-like CD8 cluster (CD8_C7_Stem) had higher STAT3, ZBTB20, FOXO1, BCL2, ZEB2 and TOX; the discussion adds high TCF1 (the gene TCF7) and BCL6, ",
    "and says that the baseline abundance of these cells goes with treatment benefit. ",
    "The claim is about how MANY stem-like cells there are before treatment, so the score inside CD8 T cells is a rough stand-in. ",
    "The dataset label CD8 covers all CD8 T cells.")
)

# Experiment 4: PRDM1+ malignant cells, more of them in NMPR patients after treatment
add_experiment(
  id        = "shen2026_prdm1_malignant_post",
  group     = "PRDM1+ malignant cell genes, higher in NMPR (after treatment)",
  cell_type = "Cancer cell",
  timepoint = "post",
  direction = "lower",
  genes     = c("PRDM1","LAMC2","CCL20","IL1A","CD47","CTSB","MFSD12"),
  notes     = paste0(
    "Shen 2026: the malignant subcluster Epi_C4 (PRDM1) highly expresses LAMC2, CCL20 and PRDM1 and specifically overexpresses PRDM1, IL1A, CD47, CTSB and MFSD12. ",
    "It increased in NMPR patients after treatment (Figure 3C); higher in NMPR means lower in responders. ",
    "The paper's own 40-gene Epi_C4 signature is in the supplement. The claim is about how MANY Epi_C4 cells there are, so the score over all cancer cells is a rough stand-in. ",
    "After treatment responders have few tumor cells left, so some may be left out for too few cancer cells (the log shows who).")
)

# Experiment 5: lipid-associated macrophages (LAMs), more of them in NMPR patients after treatment
add_experiment(
  id        = "shen2026_lam_post",
  group     = "Lipid-associated macrophage genes, higher in NMPR (after treatment)",
  cell_type = "Macrophage",
  timepoint = "post",
  direction = "lower",
  genes     = c("APOE","APOC1","SPP1","TREM2","LIPA"),
  notes     = paste0(
    "Shen 2026: the macrophage subcluster Mac_C5 (TREM2) was mainly enriched in NMPR patients and still highly abundant in them after treatment (Figure S5C). ",
    "It is defined as lipid-associated macrophages by APOE, APOC1, SPP1, TREM2 and LIPA. The claim is about how MANY of these cells there are, ",
    "so the score inside macrophages is a rough stand-in. Higher in NMPR means lower in responders.")
)
