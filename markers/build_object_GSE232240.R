# build_object_GSE232240.R
# Builds ONE Seurat object for GSE232240 (van der Leun 2023, HNSCC, IMCISION trial; sorted CD45+ immune cells only) from the
# two files in E:/Data/GSE232240/extracted and saves it as an .rds in E:/Data/GSE232240/built/. The files in extracted/ are not
# changed. The pipeline (04_run_all.R) does not read this file: run it once from a cell of notebooks/04_explore_GSE232240.Rmd.
#
# The object follows the objects of GSE301741 and GSE286827, so the papers in papers_done/ can run on it with the same names:
#   Patient            the patient
#   treatment          the time point: pre / post   (the column timepoint of the authors)
#   outcome            the response: R / NR         (RE of the authors becomes R; in PART 1 of 00_EDIT_paper_info.R:
#                                                    responder_labels <- c("R"), nonresponder_labels <- c("NR"))
#   Refined_Celltype   the cell type, written with the names that the papers use (made from the column mc_group, see map below)
# The labels of the authors stay in the columns cell_type (5 broad types) and mc_group (22 fine groups), their column orig.ident
# is kept as orig_ident_authors, and the original columns timepoint and response are kept too.
#
# What this dataset does NOT have: cancer cells, fibroblasts, endothelial cells (immune cells only). The groups of the papers that
# need them cannot be tested on this object.
#
# Order of the work: the metadata and the cell type names come first (a few seconds, the tables are printed), then the count
# file is read (a dense text table, about 3 minutes; it is read line by line into a sparse matrix) and saved.
# Nothing is filtered or normalized. Needs the packages Matrix and Seurat.

build_gse232240 <- function(root = "E:/Data/GSE232240", min_cells = 20) {
  suppressPackageStartupMessages({ library(Matrix); library(Seurat) })
  tar_file <- file.path(root, "GSE232240_RAW.tar")
  in_dir   <- file.path(root, "extracted")
  out_dir  <- file.path(root, "built")
  dir.create(out_dir, showWarnings = FALSE)
  f_count <- "GSM7324294_Count_data_IMCISION.txt.gz"
  f_meta  <- "GSM7324295_Meta_data_IMCISION.txt.gz"

  # The two files are unpacked from the tar only if they are not there yet
  if (!all(file.exists(file.path(in_dir, c(f_count, f_meta))))) {
    dir.create(in_dir, showWarnings = FALSE)
    untar(tar_file, files = c(f_count, f_meta), exdir = in_dir, tar = "internal")
  }

  # CELL TYPE NAMES ----
  # mc_group of the authors -> the name that the papers use. A group that is not listed keeps its own name
  # (Granulocyte, Non-classical T cell). "Non-classical T cell" is in the NK file of the authors but is NOT counted as NK-cell.
  type_map <- c("Cytotoxic" = "CD8", "Dysf GZMB" = "CD8", "Dysf ZNF683" = "CD8", "Naive-like CD8" = "CD8", "Transitional" = "CD8",
                "Treg GIMAP" = "Treg", "Treg TNFRSF9" = "Treg",
                "Naive-like CD4" = "Th", "Tfh LAG3" = "Th", "Tfh NR3C1" = "Th",
                "B cell CD27" = "B-cell", "B cell CD69" = "B-cell", "Plasma cell" = "Plasma cell",
                "Mono-macro" = "Macrophage",
                "cDC CD1C" = "cDC", "cDC CLEC9A" = "cDC", "cDC LAMP3" = "cDC", "pDC" = "pDC",
                "NK FGFBP2" = "NK-cell", "NK KLRC1" = "NK-cell")

  # 1. METADATA ----
  cat("Reading metadata...\n")
  meta <- read.delim(gzfile(file.path(in_dir, f_meta)), stringsAsFactors = FALSE)
  stopifnot(all(c("cell_id", "orig.ident", "patient", "timepoint", "response", "mc_group", "cell_type") %in% colnames(meta)),
            !anyDuplicated(meta$cell_id))
  rownames(meta) <- meta$cell_id
  stopifnot("a timepoint is not pre or post" = all(meta$timepoint %in% c("pre", "post")),
            "a response is not RE or NR"     = all(meta$response %in% c("RE", "NR")))
  cat("  cells:", nrow(meta), "| patients:", length(unique(meta$patient)), "\n")

  # 2. CELL TYPE NAMES ----
  refined <- unname(type_map[meta$mc_group])
  refined[is.na(refined)] <- meta$mc_group[is.na(refined)]
  meta$orig_ident_authors <- meta$orig.ident
  meta$orig.ident         <- NULL
  meta$Patient            <- meta$patient
  meta$treatment          <- meta$timepoint
  meta$outcome            <- ifelse(meta$response == "RE", "R", "NR")
  meta$Refined_Celltype   <- refined
  first <- c("Patient", "treatment", "outcome", "Refined_Celltype")
  meta  <- meta[, c(first, setdiff(colnames(meta), first))]

  # 3. THE CELL TYPE NAMES, PRINTED BEFORE THE BIG FILE IS READ ----
  cat("\nHOW THE CELL TYPE NAMES WERE MADE (Refined_Celltype <- mc_group):\n")
  mp <- as.data.frame(table(Refined_Celltype = meta$Refined_Celltype, mc_group = meta$mc_group, cell_type = meta$cell_type), stringsAsFactors = FALSE)
  mp <- mp[mp$Freq > 0, ]
  mp <- mp[order(mp$Refined_Celltype, -mp$Freq), ]
  rownames(mp) <- NULL
  print(mp)
  write.csv(mp, file.path(out_dir, "GSE232240_label_mapping.csv"), row.names = FALSE)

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
  write.csv(tab, file.path(out_dir, "GSE232240_label_patient_summary.csv"))

  # 4. COUNTS ----
  # The count file is a dense text table: genes in rows, cells in columns, and a header line with only the cell names
  # (one field fewer than the other lines; the first field of every other line is the gene name).
  read_dense_text <- function(f, block = 500) {
    con <- gzfile(f, "rt"); on.exit(close(con))
    cells <- strsplit(readLines(con, n = 1), "\t", fixed = TRUE)[[1]]
    genes <- character(0); I <- list(); J <- list(); X <- list(); r <- 0L
    repeat {
      ln <- readLines(con, n = block)
      if (length(ln) == 0) break
      for (l in ln) {
        p <- strsplit(l, "\t", fixed = TRUE)[[1]]
        if (length(p) - 1L != length(cells)) stop("Row ", r + 1L, " has ", length(p) - 1L, " values for ", length(cells), " cells")
        v <- as.numeric(p[-1])
        if (anyNA(v)) stop("Row ", r + 1L, " has a value that is not a number")
        nz <- which(v != 0)
        r <- r + 1L
        genes[r] <- p[1]
        I[[r]] <- rep.int(r, length(nz)); J[[r]] <- nz; X[[r]] <- v[nz]
      }
      cat("  rows read:", r, "\n")
    }
    sparseMatrix(i = unlist(I), j = unlist(J), x = unlist(X), dims = c(r, length(cells)), dimnames = list(genes, cells))
  }
  cat("\nReading counts (a dense text table; this takes about 3 minutes)...\n")
  counts <- read_dense_text(file.path(in_dir, f_count))
  stopifnot(inherits(counts, "dgCMatrix"),
            "gene names are duplicated"                      = !anyDuplicated(rownames(counts)),
            "cell names of the counts and metadata differ"   = identical(colnames(counts), rownames(meta)),
            "the counts are not whole numbers"               = all(counts@x == round(counts@x)))
  cat("  counts:", nrow(counts), "genes x", ncol(counts), "cells\n")
  if (any(grepl("_", rownames(counts), fixed = TRUE))) cat("  NOTE: Seurat changes an underscore in a gene name to a dash\n")
  n_count <- Matrix::colSums(counts)
  n_feat  <- diff(counts@p)
  mt      <- grepl("^MT-", rownames(counts))
  meta$percent.mt <- unname(100 * Matrix::colSums(counts[mt, , drop = FALSE]) / n_count)

  obj <- CreateSeuratObject(counts = counts, meta.data = meta, project = "GSE232240", min.cells = 0, min.features = 0)
  rm(counts); invisible(gc())

  cat("\nQUALITY PER CELL (nothing was filtered here)\n")
  print(summary(data.frame(nCount = n_count, nFeature = n_feat, percent_mt = meta$percent.mt)))

  # 5. SAVE ----
  out_file <- file.path(out_dir, paste0("GSE232240_Seurat_Object_", ncol(obj), "cells_withMetaData.rds"))
  cat("\nSaving", out_file, "...\n")
  saveRDS(obj, out_file)
  cat("Saved. File size:", round(file.size(out_file) / 1024^2), "MB\n")
  cat("Columns of the metadata:", paste(colnames(obj@meta.data), collapse = ", "), "\n")
  invisible(out_file)
}

built_file <- build_gse232240()
