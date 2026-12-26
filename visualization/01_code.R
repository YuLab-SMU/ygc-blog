
library(ggplot2)
library(ggalign)

# Ensure directory exists
dir.create("e:/YuNotebooks/09_公众号文章/ggalign/assets/01-introduction-getting-started", recursive = TRUE, showWarnings = FALSE)

# Example 1: Data-Free
p1 <- ggplot(mtcars, aes(mpg, disp)) + geom_point() + ggtitle("Scatter Plot")
p2 <- ggplot(mtcars, aes(factor(cyl), mpg)) + geom_boxplot() + ggtitle("Box Plot")
p3 <- ggplot(mtcars, aes(mpg)) + geom_histogram(bins = 15) + ggtitle("Histogram")

g1 <- align_plots(p1, p2, p3, ncol = 2)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/01-introduction-getting-started/fig1.png", g1, width = 8, height = 6)

# Example 2: Data-Aware (Heatmap)
set.seed(123)
mat <- matrix(rnorm(200), nrow = 20, ncol = 10)
rownames(mat) <- paste0("Gene", 1:20)
colnames(mat) <- paste0("Sample", 1:10)

g2 <- ggheatmap(mat) + 
    anno_top() + 
    align_dendro()

ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/01-introduction-getting-started/fig2.png", g2, width = 6, height = 6)
