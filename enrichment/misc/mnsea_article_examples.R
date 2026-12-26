pkg_dir <- "e:/YuNotebooks/01_Development/source/mycran/enrichit"

suppressPackageStartupMessages({
  library(devtools)
  load_all(pkg_dir, quiet = TRUE)
})

set.seed(42)

networks <- list(
  RNA = data.frame(
    from = c("Gene1", "Gene2", "Gene3"),
    to = c("Gene2", "Gene3", "Gene4"),
    weight = c(1, 1, 1),
    stringsAsFactors = FALSE
  ),
  PROT = data.frame(
    from = c("Gene1", "Gene3", "Gene4"),
    to = c("Gene3", "Gene4", "Gene1"),
    weight = c(1, 1, 1),
    stringsAsFactors = FALSE
  )
)

couplings <- data.frame(
  from_layer = c("RNA", "RNA", "RNA"),
  from_id = c("Gene1", "Gene3", "Gene4"),
  to_layer = c("PROT", "PROT", "PROT"),
  to_id = c("Gene1", "Gene3", "Gene4"),
  weight = c(1, 1, 1),
  stringsAsFactors = FALSE
)

seed_list <- list(
  RNA = c(Gene1 = 1.5, Gene2 = 0.8, Gene4 = -0.9),
  PROT = c(Gene1 = 0.5, Gene3 = 1.2, Gene4 = -0.4)
)

ml_gene_sets <- list(
  SignalPath = c("Gene1", "Gene2", "Gene3"),
  DownPath = c("Gene4")
)

mnsea_res <- mnsea(
  seed_list = seed_list,
  networks = networks,
  couplings = couplings,
  gene_sets = ml_gene_sets,
  mode = "signed",
  collapse = "weighted_mean",
  layer_weights = c(RNA = 1, PROT = 1.5),
  minGSSize = 1,
  maxGSSize = 10,
  method = "sample",
  nPerm = 30,
  verbose = FALSE
)

cat("== MNSEA result ==\n")
print(as.data.frame(mnsea_res)[, c("ID", "enrichmentScore", "NES", "pvalue")])

pathway_tbl <- get_mnsea_contribution(mnsea_res, level = "pathway")
feature_tbl <- get_mnsea_contribution(mnsea_res, pathway_id = pathway_tbl$ID[1], level = "feature")
subnet <- extract_mnsea_subnetwork(mnsea_res, pathway_id = pathway_tbl$ID[1])

cat("\n== Pathway contribution ==\n")
print(pathway_tbl[, c("ID", "layer", "contribution", "share")])

cat("\n== Feature contribution (top rows) ==\n")
print(utils::head(feature_tbl[, c("ID", "Feature", "layer", "score", "is_core")], 4))

cat("\n== Subnetwork sizes ==\n")
print(c(nodes = nrow(subnet$nodes), edges = nrow(subnet$edges)))
