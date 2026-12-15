# build_object_GSE286827.R
# Builds ONE Seurat object for GSE286827 (Cha 2025, HNSCC) from the files in E:/Data/27 and saves it as an .rds
# in E:/Data/27/built/. The files in E:/Data/27 are not changed. The pipeline (04_run_all.R) does not read this file:
# run it once from the notebook notebooks/02_explore_GSE286827.Rmd.
#
# The object follows the object of GSE301741, so the papers in papers_done/ can run on it with the same cell type names:
#   Patient            the patient
#   treatment          the time point: pre / post (patient P8 also has post2, which no experiment uses)
#   outcome            the response: R / NR   (in PART 1 of 00_EDIT_paper_info.R: responder_labels <- c("R"), nonresponder_labels <- c("NR"))
#   Refined_Celltype   the cell type, written with the names that the papers use: CD8, Treg, Th, NK-cell, Macrophage, B-cell,
#                      Plasma cell, Cancer cell, Fibroblast, Endothelial, cDC, pDC, Mast cell
# The labels of the authors stay in the columns celltype_broad (file immunecells_broad), celltype_fine (sub-cluster files)
# and tpex_subcluster (file TumorSpecific_CD8T). The original columns Time and response_final are kept too.
#
# How a cell gets its Refined_Celltype (in this order):
#   1. cell in the Malignant file (also when it is in the immune file too)   -> Cancer cell
#   2. cell in exactly one of the sub-cluster files CD4T, CD8T, TAMs         -> the name of its sub-cluster (sub_map below)
#   3. every other cell (also cells in the Bcells file, or in several sub-cluster files) -> its broad label (broad_map below)
#   Broad labels with no equivalent name (Neutrophils, prolif Neu, prolif T, Tstr) keep their own name.
#
# Order of the work: the metadata and the cell type names come first (a few seconds, the tables are printed), then the big
# count files are read, joined and saved. Nothing is filtered or normalized.
# Needs the packages Matrix and Seurat and a lot of free memory (my estimate: 15-20 GB at the peak). Close other programs first.

build_gse286827 <- function(root = "E:/Data/27", min_cells = 20) {
  suppressPackageStartupMessages({ library(Matrix); library(Seurat) })
  out_dir <- file.path(root, "built")
  dir.create(out_dir, showWarnings = FALSE)

  # The files are gzip-packed twice (an .rds.gz that holds a gzipped .rds), so readRDS needs a second unpacking step.
  rd  <- function(f) tryCatch(readRDS(f), error = function(e) readRDS(gzcon(gzfile(f, "rb"))))
  chr <- function(df) { df[] <- lapply(df, function(x) if (is.factor(x)) as.character(x) else x); df }
  f_meta  <- function(folder, name) file.path(root, folder, paste0("GSE286827_metadata_", name, ".rds.gz"))
  f_count <- function(folder, name) file.path(root, folder, paste0("GSE286827_countdata_", name, ".rds.gz"))

  # CELL TYPE NAMES ----
  broad_map <- c("B cells" = "B-cell", "GCB" = "B-cell", "plasma B" = "Plasma cell",
                 "CD4+T" = "Th", "CD8+T" = "CD8", "NK" = "NK-cell", "TAMs" = "Macrophage",
                 "mDC" = "cDC", "pDC" = "pDC", "Mast" = "Mast cell", "Endo" = "Endothelial", "CAFs" = "Fibroblast")
  sub_map <- c("4-1BB+ Treg" = "Treg", "HLA-DR+ Treg" = "Treg", "LAG3+ Treg" = "Treg", "Prolif Treg" = "Treg",
               "Tn/Tmem" = "Th", "CXCL13+ CD4T" = "Th", "IFN-stim CD4T" = "Th",
               "CXCL13+Tex" = "CD8", "GZMK+T" = "CD8", "Tmem" = "CD8", "Tdys" = "CD8", "Tstr" = "CD8", "Tprolif" = "CD8",
               "LA_TAMs" = "Macrophage", "Angio_TAMs" = "Macrophage", "Inflm_TAMs" = "Macrophage",
               "HSP+TAM" = "Macrophage", "unknown_TAMs" = "Macrophage", "DCs" = "cDC", "cDC1" = "cDC",
               "Neutrophils" = "Neutrophils")
  # sub-cluster files: folder, name of the metadata file, column with the sub-cluster label.
  # The Bcells file only gives sub-labels (celltype_fine): B-cell versus Plasma cell follows the broad label.
  specs <- list(B   = c("Bcells", "Bcells", "b_subcluster"),
                CD4 = c("CD4T", "CD4T_TCR", "cd4t_subcluster"),
                CD8 = c("CD8T", "CD8T_TCR", "cd8t_subcluster"),
                TAM = c("TAMs", "TAMs", "tams_subcluster"))

  # 1. METADATA ----
  cat("Reading metadata...\n")
  meta_b <- chr(rd(f_meta("immunecells_broad", "immunecells_broad")))
  meta_m <- chr(rd(f_meta("Malignant", "Malignant")))
  cols <- c("Patient", "Time", "Cancer", "Platform", "batch", "primary_site", "HPV_p16", "Neoadj_type",
            "Tumor_regression", "response_final")
  stopifnot(all(cols %in% colnames(meta_b)), all(cols %in% colnames(meta_m)), "manual_celltype_broad" %in% colnames(meta_b))
  names_b <- rownames(meta_b)
  names_m <- rownames(meta_m)
  ov <- intersect(names_b, names_m)                                           # cells that are in BOTH files
  cat("  immune file:", length(names_b), "cells | malignant file:", length(names_m), "cells | in both files:", length(ov), "\n")

  # 2. CELL TYPE NAMES ----
  broad_lab <- setNames(as.character(meta_b$manual_celltype_broad), names_b)
  refined <- unname(broad_map[broad_lab])
  refined[is.na(refined)] <- broad_lab[is.na(refined)]
  names(refined) <- names(broad_lab)
  fine <- broad_lab

  n_claim   <- setNames(integer(length(broad_lab)), names(broad_lab))          # in how many sub-cluster files is the cell
  sub_label <- setNames(rep(NA_character_, length(broad_lab)), names(broad_lab))
  sub_file  <- setNames(rep(NA_character_, length(broad_lab)), names(broad_lab))
  for (k in names(specs)) {
    md  <- chr(rd(f_meta(specs[[k]][1], specs[[k]][2])))
    ids <- intersect(rownames(md), names(broad_lab))
    n_claim[ids]   <- n_claim[ids] + 1L
    sub_label[ids] <- as.character(md[ids, specs[[k]][3]])
    sub_file[ids]  <- k
  }
  one  <- n_claim == 1L                                                       # a cell in two or more files keeps its broad label
  fine[one] <- sub_label[one]
  from_sub <- one & sub_file != "B"
  refined[from_sub] <- unname(sub_map[sub_label[from_sub]])
  stopifnot("a sub-cluster label has no name in sub_map" = !anyNA(refined[from_sub]))
  cat("  cells found in more than one sub-cluster file (they keep the broad label):", sum(n_claim > 1L), "\n")

  is_ov <- names(broad_lab) %in% ov
  refined[is_ov] <- "Cancer cell"
  fine[is_ov]    <- "Cancer"

  ts   <- chr(rd(f_meta("TumorSpecific_CD8T", "TumorSpecific_CD8T")))
  tpex <- setNames(rep(NA_character_, length(broad_lab)), names(broad_lab))
  ids  <- intersect(rownames(ts), names(broad_lab))
  tpex[ids] <- as.character(ts[ids, "tpex_subcluster"])

  # 3. METADATA OF THE JOINED OBJECT ----
  mi <- meta_b[, cols]
  mi$source_file      <- ifelse(is_ov, "both files", "immunecells_broad")
  mi$celltype_broad   <- unname(broad_lab)
  mi$Refined_Celltype <- unname(refined)
  mi$celltype_fine    <- unname(fine)
  mi$tpex_subcluster  <- unname(tpex)
  keep_m <- setdiff(names_m, ov)                                              # malignant cells that are not in the immune file
  mm <- meta_m[keep_m, cols]
  mm$source_file      <- "Malignant"
  mm$celltype_broad   <- "Cancer"
  mm$Refined_Celltype <- "Cancer cell"
  mm$celltype_fine    <- "Cancer"
  mm$tpex_subcluster  <- NA_character_
  meta <- rbind(mi, mm)
  meta$treatment <- meta$Time
  meta$outcome   <- meta$response_final
  first <- c("Patient", "treatment", "outcome", "Refined_Celltype")
  meta  <- meta[, c(first, setdiff(colnames(meta), first))]
  rm(mi, mm, meta_b, meta_m, ts); invisible(gc())
  cat("  cells of the joined object:", nrow(meta), "\n")

  # 4. THE CELL TYPE NAMES, PRINTED BEFORE THE BIG FILES ARE READ ----
  cat("\nHOW THE CELL TYPE NAMES WERE MADE (Refined_Celltype <- celltype_broad):\n")
  mp <- as.data.frame(table(Refined_Celltype = meta$Refined_Celltype, celltype_broad = meta$celltype_broad), stringsAsFactors = FALSE)
  mp <- mp[mp$Freq > 0, ]
  mp <- mp[order(mp$Refined_Celltype, -mp$Freq), ]
  rownames(mp) <- NULL
  print(mp)
  write.csv(mp, file.path(out_dir, "GSE286827_label_mapping.csv"), row.names = FALSE)

  lv <- sort(unique(meta$Refined_Celltype))
  sumtab <- function(tp) {
    s    <- meta[meta$treatment == tp, ]
    k    <- unclass(table(factor(s$Refined_Celltype, levels = lv), s$Patient))
    resp <- tapply(s$outcome, s$Patient, function(x) x[1])
    ok   <- k >= min_cells
    out  <- sapply(c("R", "NR"), function(g) rowSums(ok[, names(resp)[resp == g], drop = FALSE]))
    colnames(out) <- paste0(tp, "_", colnames(out))
    out
  }
  tab <- cbind(sumtab("pre"), sumtab("post"), cells = as.integer(table(factor(meta$Refined_Celltype, levels = lv))))
  tab <- tab[order(-tab[, "cells"]), ]
  cat("\nPATIENTS WITH AT LEAST", min_cells, "CELLS OF EACH Refined_Celltype, by time point and response (R / NR):\n")
  print(tab)
  write.csv(tab, file.path(out_dir, "GSE286827_label_patient_summary.csv"))

  # 5. COUNTS ----
  cat("\nReading counts (the immune file is big; this takes several minutes)...\n")
  cnt_m <- rd(f_count("Malignant", "Malignant"))
  cnt_b <- rd(f_count("immunecells_broad", "immunecells_broad"))
  stopifnot(inherits(cnt_b, "dgCMatrix"), inherits(cnt_m, "dgCMatrix"))
  stopifnot("cell names of the immune counts and metadata differ"     = identical(colnames(cnt_b), names_b),
            "cell names of the malignant counts and metadata differ" = identical(colnames(cnt_m), names_m))
  if (!identical(rownames(cnt_b), rownames(cnt_m))) {
    genes <- intersect(rownames(cnt_b), rownames(cnt_m))
    cat("  the two files have different genes; using the", length(genes), "genes found in both\n")
    cnt_b <- cnt_b[genes, , drop = FALSE]
    cnt_m <- cnt_m[genes, , drop = FALSE]
  }
  cat("  genes:", nrow(cnt_b), "| cells in BOTH files:", length(ov), "\n")
  if (length(ov) > 0) {
    d <- sum(abs(cnt_b[, ov, drop = FALSE] - cnt_m[, ov, drop = FALSE]))
    cat("  count difference of the shared cells between the two files (0 = identical):", d, "\n")
    if (d != 0) cat("  WARNING: the shared cells have different counts in the two files. The counts of the immune file are used for them.\n")
  }
  cnt_m  <- cnt_m[, keep_m, drop = FALSE]
  cat("Joining the counts...\n")
  counts <- cbind(cnt_b, cnt_m)
  rm(cnt_b, cnt_m); invisible(gc())
  stopifnot(identical(colnames(counts), rownames(meta)), !anyDuplicated(colnames(counts)))
  cat("  joined:", nrow(counts), "genes x", ncol(counts), "cells\n")
  n_count <- Matrix::colSums(counts)
  n_feat  <- diff(counts@p)
  mt      <- grepl("^MT-", rownames(counts))
  meta$percent.mt <- unname(100 * Matrix::colSums(counts[mt, , drop = FALSE]) / n_count)

  obj <- CreateSeuratObject(counts = counts, meta.data = meta, project = "GSE286827", min.cells = 0, min.features = 0)
  rm(counts); invisible(gc())

  cat("\nQUALITY PER CELL (made by the authors; nothing was filtered here)\n")
  print(summary(data.frame(nCount = n_count, nFeature = n_feat, percent_mt = meta$percent.mt)))

  # 6. SAVE ----
  out_file <- file.path(out_dir, paste0("GSE286827_Seurat_Object_", ncol(obj), "cells_withMetaData.rds"))
  cat("\nSaving", out_file, "(this takes several minutes)...\n")
  saveRDS(obj, out_file)
  cat("Saved. File size:", round(file.size(out_file) / 1024^3, 2), "GB\n")
  cat("Columns of the metadata:", paste(colnames(obj@meta.data), collapse = ", "), "\n")
  invisible(out_file)
}

built_file <- build_gse286827()
