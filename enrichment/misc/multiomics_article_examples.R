pkg_dir <- "e:/YuNotebooks/01_Development/source/mycran/enrichit"

suppressPackageStartupMessages({
  library(devtools)
  load_all(pkg_dir, quiet = TRUE)
})

cat("== Brown aggregation example ==\n")
set.seed(123)
omics_gene_ids <- paste0("Gene", seq_len(80))

rna_pvals <- runif(80, 0.05, 1)
prot_pvals <- runif(80, 0.05, 1)
rna_pvals[1:8] <- c(1e-4, 5e-4, 0.002, 0.004, 0.006, 0.008, 0.01, 0.02)
prot_pvals[1:8] <- c(2e-4, 8e-4, 0.003, 0.005, 0.007, 0.009, 0.015, 0.03)

omics_pmat <- cbind(RNA = rna_pvals, PROT = prot_pvals)
rownames(omics_pmat) <- omics_gene_ids

cov_mat <- matrix(c(4, 1.2, 1.2, 4), nrow = 2)

agg_brown_res <- aggregate_omics(
  x = omics_pmat,
  method = "brown",
  input = "pvalue",
  cov_matrix = cov_mat
)

print(round(head(sort(agg_brown_res$score, decreasing = TRUE), 5), 6))

cat("\n== Late fusion example ==\n")
late_fusion_pathways <- list(
  SharedPath = omics_gene_ids[1:8],
  RNAPath = omics_gene_ids[9:16],
  ProtPath = omics_gene_ids[17:24]
)

rna_sig <- c(omics_gene_ids[1:6], omics_gene_ids[9:13])
prot_sig <- c(omics_gene_ids[c(1:4, 7:8)], omics_gene_ids[17:21])

rna_ora_res <- ora(
  gene = rna_sig,
  universe = omics_gene_ids,
  gene_sets = late_fusion_pathways
)

prot_ora_res <- ora(
  gene = prot_sig,
  universe = omics_gene_ids[c(1:60)],
  gene_sets = late_fusion_pathways
)

late_fusion_res <- aggregate_enrichment(
  res_list = list(RNA = rna_ora_res, PROT = prot_ora_res),
  method = "brown"
)

print(as.data.frame(late_fusion_res)[, c("ID", "pvalue", "p.adjust", "Count")])
