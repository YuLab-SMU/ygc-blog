
library(ggplot2)
library(ggalign)

# Ensure directory exists
dir.create("e:/YuNotebooks/09_公众号文章/ggalign/assets/03-data-aware-stack-heatmap", recursive = TRUE, showWarnings = FALSE)

# Example 1: Stack Layout
set.seed(123)
mat <- matrix(rnorm(50), nrow = 10)
rownames(mat) <- paste0("Sample", 1:10)
df <- as.data.frame(mat)
df$Sample <- factor(rownames(mat), levels = rownames(mat)) # Ensure factor for correct ordering if needed

# Use explicit data in ggalign
g1 <- stack_discretev(df) +
    ggalign(data = df) + geom_point(aes(y = V1)) +
    ggalign(data = df) + geom_bar(aes(y = V1), stat = "identity")
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/03-data-aware-stack-heatmap/fig1.png", g1, width = 6, height = 8)

# Example 2: Basic Heatmap
g2 <- ggheatmap(mat) + 
    scale_fill_viridis_c()
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/03-data-aware-stack-heatmap/fig2.png", g2, width = 6, height = 6)

# Example 3: Heatmap + Dendro
g3 <- ggheatmap(mat) +
    anno_top() +
    align_dendro()
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/03-data-aware-stack-heatmap/fig3.png", g3, width = 6, height = 6)

# Example 4: Heatmap + Annotation
# Explicitly create annotation data
row_meta <- data.frame(mean_val = rowMeans(mat))
# We rely on ggalign's mechanism to map .y to the axis
g4 <- ggheatmap(mat) +
    anno_right() +
    ggalign(data = row_meta) +
    geom_point(aes(x = mean_val, y = .y))
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/03-data-aware-stack-heatmap/fig4.png", g4, width = 8, height = 6)

# Example 5: Split Heatmap
g5 <- ggheatmap(mat) +
    anno_top() +
    align_dendro(k = 3)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/03-data-aware-stack-heatmap/fig5.png", g5, width = 6, height = 6)
