#!/usr/bin/env Rscript
# ============================================================
# Script B: MLST + VFDB Virulence Heatmap
# Edits requested:
#   1. Remove main title
#   2. Shorten all assembly sample names to accession only
#      e.g. GCA_022749215.1_ASM2274921v1_genomic -> GCA_022749215.1
#   3. Remove upper tree
#   4. Keep VF genes grouped by category
# Output: FigureB_MLST_Virulence_clean.pdf
# ============================================================

suppressPackageStartupMessages({
  for (p in c("tidyverse","RColorBrewer")) {
    if (!requireNamespace(p, quietly=TRUE)) install.packages(p, repos="https://cloud.r-project.org")
    library(p, character.only=TRUE)
  }
  if (!requireNamespace("BiocManager", quietly=TRUE)) install.packages("BiocManager", repos="https://cloud.r-project.org")
  for (p in c("ComplexHeatmap","circlize")) {
    if (!requireNamespace(p, quietly=TRUE)) BiocManager::install(p, ask=FALSE, update=FALSE)
    library(p, character.only=TRUE)
  }
})

short_name <- function(x) {
  x <- basename(x)
  x <- sub("_combined\\.fasta$", "", x)
  x <- sub("\\.fna$", "", x)
  x <- sub("_ASM[0-9A-Za-z]+v[0-9]+_genomic$", "", x)
  x
}

mlst <- read_tsv("mlst_results.tsv",
  col_names = c("FILE","SCHEME","ST","gapA","infB","mdh","pgi","phoE","rpoB","tonB"),
  show_col_types = FALSE) %>%
  mutate(Sample = short_name(FILE),
         SampleType = if_else(grepl("^NOHU", Sample), "Clinical", "Reference"),
         ST_label = paste0("ST", ST))

vf_raw <- read_tsv("summary_vfdb.txt", show_col_types = FALSE) %>%
  rename(FILE = `#FILE`) %>%
  mutate(Sample = short_name(sub("_vfdb\\.tab$", "", FILE)),
         SampleType = if_else(grepl("^NOHU", Sample), "Clinical", "Reference"))

gene_cols <- setdiff(names(vf_raw), c("FILE","NUM_FOUND","Sample","SampleType"))
vf_raw[gene_cols] <- lapply(vf_raw[gene_cols], as.character)

max_id <- function(x) {
  v <- suppressWarnings(as.numeric(unlist(strsplit(as.character(x), ";"))))
  if (!length(v) || all(is.na(v))) return(0)
  max(v, na.rm = TRUE)
}

vf_category <- function(g) {
  g2 <- tolower(g)
  dplyr::case_when(
    grepl("iuc|iut|iro[bcden]|irp|fyua|ybt|fep|fes|ent[abcdefst]", g2) ~ "Iron Acquisition",
    grepl("fim|mrk|yag|ecpa|ecpb|ecpc|ecpd|ecpe|ecpr|ykgk", g2) ~ "Adhesion/Fimbriae",
    grepl("rmp|rcs", g2) ~ "Hypermucoviscosity",
    grepl("clb", g2) ~ "Colibactin",
    grepl("all[abcdrs]", g2) ~ "Allantoin Metabolism",
    grepl("tss|hcp|vgr|vip|imp|sci|dot|icm|clp|vas", g2) ~ "T6SS",
    grepl("gal|gmd|gnd|rfb|ugd|wca|wcaj", g2) ~ "Capsule/LPS",
    grepl("acr|omp|lpt|mdt|msx|fur|rpo", g2) ~ "Regulatory/Efflux",
    TRUE ~ "Other"
  )
}

long_vf <- vf_raw %>%
  pivot_longer(all_of(gene_cols), names_to = "Gene", values_to = "Raw", values_transform = list(Raw = as.character)) %>%
  mutate(Identity = vapply(Raw, max_id, numeric(1)),
         Present = as.integer(Identity > 0),
         Category = vf_category(Gene)) %>%
  filter(Present > 0)

cat_order <- c("Iron Acquisition","Adhesion/Fimbriae","Hypermucoviscosity","Colibactin","Allantoin Metabolism","T6SS","Capsule/LPS","Regulatory/Efflux","Other")
long_vf <- long_vf %>% mutate(Category = factor(Category, levels = cat_order))

gene_cat_df <- long_vf %>%
  group_by(Gene, Category) %>%
  summarise(n = sum(Present), .groups = "drop") %>%
  arrange(Category, desc(n), Gene)

mat_df <- long_vf %>%
  group_by(Sample, Gene) %>%
  summarise(Present = max(Present), .groups = "drop") %>%
  pivot_wider(names_from = Gene, values_from = Present, values_fill = 0)

mat <- as.matrix(column_to_rownames(mat_df, "Sample"))
col_order <- unique(gene_cat_df$Gene[gene_cat_df$Gene %in% colnames(mat)])
mat <- mat[, col_order, drop = FALSE]
gene_cat_df <- gene_cat_df %>% distinct(Gene, Category, .keep_all = TRUE)
gene_cat_df <- gene_cat_df[match(colnames(mat), gene_cat_df$Gene), ]

hv_markers <- c("iucA","rmpA","rmpA2","iroB")
hv_present <- intersect(hv_markers, colnames(mat))
hvkp_score <- if (length(hv_present)) rowSums(mat[, hv_present, drop = FALSE]) else rep(0, nrow(mat))
virulotype <- setNames(ifelse(hvkp_score >= 1, "hvKp-like", "cKp-like"), rownames(mat))
iuca_col <- if ("iucA" %in% colnames(mat)) mat[, "iucA"] else rep(0, nrow(mat))

anno_full <- tibble(Sample = rownames(mat)) %>%
  left_join(mlst %>% select(Sample, ST_label, SampleType) %>% distinct(Sample, .keep_all = TRUE), by = "Sample") %>%
  mutate(ST_label = if_else(is.na(ST_label), "ST?", ST_label),
         SampleType = if_else(is.na(SampleType), "Reference", SampleType),
         Virulotype = virulotype[match(Sample, names(virulotype))]) %>%
  arrange(factor(SampleType, levels = c("Clinical","Reference")), Virulotype, ST_label, Sample)

mat <- mat[anno_full$Sample, , drop = FALSE]
iuca_ann <- as.character(as.integer(iuca_col[anno_full$Sample] > 0))

st_vals <- unique(anno_full$ST_label)
st_pal <- setNames(colorRampPalette(RColorBrewer::brewer.pal(9, "Set1"))(length(st_vals)), st_vals)
type_pal <- c("Clinical" = "#C0392B", "Reference" = "#2E86AB")
hvkp_pal <- c("hvKp-like" = "#E74C3C", "cKp-like" = "#95A5A6")
iuca_pal <- c("0" = "white", "1" = "#E74C3C")
cat_pal <- c("Iron Acquisition" = "#8DD3C7","Adhesion/Fimbriae" = "#FFFFB3","Hypermucoviscosity" = "#FB8072","Colibactin" = "#80B1D3","Allantoin Metabolism" = "#FDB462","T6SS" = "#B3DE69","Capsule/LPS" = "#FCCDE5","Regulatory/Efflux" = "#BC80BD","Other" = "#D9D9D9")

ht <- Heatmap(
  mat,
  name = "Presence",
  col = circlize::colorRamp2(c(0,1), c("#F7F7F7", "#B2182B")),
  column_title = NULL,
  row_title = NULL,
  cluster_rows = FALSE,
  cluster_columns = FALSE,
  show_row_dend = FALSE,
  show_column_dend = FALSE,
  left_annotation = rowAnnotation(
    ST = anno_simple(anno_full$ST_label, col = st_pal, border = TRUE, width = unit(5, "mm")),
    Type = anno_simple(anno_full$SampleType, col = type_pal, border = TRUE, width = unit(5, "mm")),
    Virulotype = anno_simple(anno_full$Virulotype, col = hvkp_pal, border = TRUE, width = unit(5, "mm")),
    iucA = anno_simple(iuca_ann, col = iuca_pal, border = TRUE, width = unit(5, "mm")),
    `VF count` = anno_barplot(rowSums(mat), which = "row", gp = gpar(fill = "#B2182B", col = NA), border = FALSE, axis = TRUE, width = unit(20, "mm")),
    annotation_name_side = "top"
  ),
  top_annotation = HeatmapAnnotation(
    `VF category` = anno_simple(gene_cat_df$Category, col = cat_pal, border = TRUE, height = unit(5, "mm")),
    annotation_name_side = "left"
  ),
  show_row_names = TRUE,
  show_column_names = TRUE,
  row_names_gp = gpar(fontsize = 8),
  column_names_gp = gpar(fontsize = 6.5, fontface = "italic"),
  column_names_rot = 45,
  rect_gp = gpar(col = "white", lwd = 0.3),
  heatmap_legend_param = list(title = "Presence", at = c(0,1), labels = c("Absent","Present"))
)

pdf("FigureB_MLST_Virulence_clean.pdf", width = 20, height = 11, useDingbats = FALSE)
draw(ht, heatmap_legend_side = "right", annotation_legend_side = "right", merge_legend = FALSE)
dev.off()

message("Done: FigureB_MLST_Virulence_clean.pdf")
