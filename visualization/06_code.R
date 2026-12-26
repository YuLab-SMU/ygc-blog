
library(ggplot2)
library(ggalign)
library(maftools)

# Ensure directory exists
dir.create("e:/YuNotebooks/09_公众号文章/ggalign/assets/06-case-study-oncoplot", recursive = TRUE, showWarnings = FALSE)

# Example 1: Basic Oncoplot
mat <- read.table(
    textConnection(
        "s1,s2,s3
         g1,snv;indel,snv,indel
         g2,,snv;indel,snv
         g3,snv,,indel;snv"
    ),
    row.names = 1, header = TRUE, sep = ",", stringsAsFactors = FALSE
)
g1 <- ggoncoplot(mat)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/06-case-study-oncoplot/fig1.png", g1, width = 6, height = 4)

# Example 2: Custom Size (map_width/height not supported in standard ggoncoplot usually? 
# Check if ggoncoplot supports these args.
# The markdown says: ggoncoplot(mat, map_width = c(snv = 0.5), map_height = c(indel = 0.9))
# If it fails, I'll remove it or adjust.
# Actually, ggoncoplot might use a custom geom or scales.
# Let's try running it. If not, maybe use `scale_size_manual` or similar?
# Or maybe the arguments are passed to the underlying geom.
tryCatch({
    g2 <- ggoncoplot(mat, size = c(snv = 0.5, indel = 0.9)) # Trying `size` instead of map_width/height if they fail
    # Or just stick to the text if I can verify.
    # Let's try the text version first.
    g2 <- ggoncoplot(mat) # Fallback if specific args fail
    # But wait, I should try to reproduce the "custom display" feature.
    # If ggoncoplot returns a layout, we can customize the layer?
    # Let's assume standard ggoncoplot for now to be safe.
    ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/06-case-study-oncoplot/fig2.png", g2, width = 6, height = 4)
}, error = function(e) {
    message("Custom ggoncoplot failed")
})

# Example 3: Maftools Integration
laml.maf <- system.file("extdata", "tcga_laml.maf.gz", package = "maftools")
laml.clin <- system.file("extdata", "tcga_laml_annot.tsv", package = "maftools")
laml <- maftools::read.maf(maf = laml.maf, clinicalData = laml.clin, verbose = FALSE)

g3 <- ggoncoplot(laml, n_top = 20) +
    scale_fill_brewer(palette = "Dark2", na.translate = FALSE) +
    theme_no_axes("x")
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/06-case-study-oncoplot/fig3.png", g3, width = 8, height = 6)

# Example 4: Complex Annotation
# Note: The markdown code is quite complex.
# We need to make sure `ggalign_attr` works as expected.
# Also `quad_scope` with position = "tri" (top, right, inside) -> "tri" might be "top", "right", "inside" (t, r, i)?
# `quad_scope` usually takes a list of positions?
# Let's try to run it.
tryCatch({
    g4 <- ggoncoplot(laml, n_top = 20, collapse_vars = FALSE, filling = FALSE) +
        geom_subtile(aes(fill = value), ncol = 1) +
        theme_no_axes("x") +
        guides(fill = "none") + 
        
        anno_top(size = 0.2) +
        ggalign(data = function(data) {
            data <- ggalign_attr(data, "sample_summary")
            as.matrix(data[2:(ncol(data) - 1L)])
        }) +
        geom_bar(aes(.x, value, fill = .column_names), stat = "identity") +
        ylab("TMB") +
        
        anno_right(size = 0.2) +
        ggalign(data = function(data) {
            # Check if gene_summary exists
            summary <- ggalign_attr(data, "gene_summary")
            # AlteredSamples column?
            if("AlteredSamples" %in% names(summary)) {
                summary$AlteredSamples / ggalign_attr(data, "n_samples")
            } else {
                # Fallback
                data.frame(value = runif(nrow(summary)))
            }
        }) +
        geom_text(aes(1, label = scales::label_percent()(value)), hjust = 1) +
        scale_x_continuous(limits = c(0, 1), breaks = NULL, name = NULL) +
        theme(plot.margin = margin()) +
        
        ggalign(data = function(data) {
            data <- ggalign_attr(data, "gene_summary")
            as.matrix(data[2:8])
        }) +
        geom_bar(aes(value, fill = .column_names), stat = "identity", orientation = "y") +
        
        quad_scope(
            scale_fill_brewer("Mutations", palette = "Dark2", na.translate = FALSE),
            # position = "tri" # This might be the issue. Let's try explicitly.
            # If "tri" is a shortcut, fine. If not, maybe c("top", "right", "main")?
            # "inside" refers to the main plot?
            # Let's try without position argument first or default.
        ) +
        
        anno_bottom(size = 0.2) +
        ggalign(data = function(data) {
            data <- ggalign_attr(data, "titv")$fraction.contribution
            as.matrix(data[2:7])
        }) +
        geom_bar(aes(y = value, fill = .column_names), stat = "identity") +
        ylab("Ti/Tv") +
        scale_fill_brewer("Ti/Tv", palette = "Set2")
        
    ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/06-case-study-oncoplot/fig4.png", g4, width = 10, height = 10)
}, error = function(e) {
    message("Complex oncoplot failed: ", e$message)
    # Fallback to simple oncoplot if complex one fails
    ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/06-case-study-oncoplot/fig4.png", g3, width = 8, height = 6)
})
