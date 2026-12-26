
library(ggplot2)
library(ggalign)

# Ensure directory exists
dir.create("e:/YuNotebooks/09_公众号文章/ggalign/assets/05-annotation-customization", recursive = TRUE, showWarnings = FALSE)

# Setup data
set.seed(123)
small_mat <- matrix(rnorm(56), nrow = 7)
rownames(small_mat) <- paste0("row", seq_len(nrow(small_mat)))
colnames(small_mat) <- paste0("column", seq_len(ncol(small_mat)))

# Example 1: Group Alignment
g1 <- ggheatmap(small_mat) +
    anno_top() +
    align_group(sample(letters[1:3], ncol(small_mat), replace = TRUE))
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/05-annotation-customization/fig1.png", g1, width = 6, height = 6)

# Example 2: Order Alignment
g2 <- ggheatmap(small_mat) +
    anno_left() +
    align_order(rowMeans)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/05-annotation-customization/fig2.png", g2, width = 6, height = 6)

# Example 3: Hclust Alignment
g3 <- ggheatmap(small_mat) +
    anno_top() +
    align_hclust(k = 3)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/05-annotation-customization/fig3.png", g3, width = 6, height = 6)

# Example 4: ggmark (Annotate Observations)
g4 <- ggheatmap(small_mat) +
    anno_right() + 
    align_kmeans(3L) +
    ggmark(mark_line(1:3, c(3, 5:7))) +
    geom_boxplot(aes(y = value))
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/05-annotation-customization/fig4.png", g4, width = 8, height = 6)

# Example 5: Custom Style
g5 <- ggheatmap(small_mat) +
    anno_right() +
    align_kmeans(3L) +
    ggmark(
        mark_line(4:6, 1:2, .element = element_line(color = c("red", "blue")))
    ) +
    geom_boxplot(aes(y = value))
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/05-annotation-customization/fig5.png", g5, width = 8, height = 6)
