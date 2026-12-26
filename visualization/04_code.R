
library(ggplot2)
library(ggalign)

# Ensure directory exists
dir.create("e:/YuNotebooks/09_公众号文章/ggalign/assets/04-advanced-layouts", recursive = TRUE, showWarnings = FALSE)

# Example 1: Circle Layout
set.seed(123)
mat <- matrix(rnorm(100), nrow = 20)
rownames(mat) <- paste0("Row", 1:20)
colnames(mat) <- paste0("Col", 1:5)

# circle_discrete aligns rows (n=20) around the circle.
g1 <- circle_discrete(mat) + 
    ggalign() + geom_tile(aes(y = .column_index, fill = value)) +
    ggalign() + geom_point(aes(y = 1))
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/04-advanced-layouts/fig1.png", g1, width = 6, height = 6)

# Example 2: Circle + Dendro
g2 <- circle_discrete(mat) +
    align_dendro(aes(color = branch), k = 3) +
    ggalign() + geom_tile(aes(y = .column_index, fill = value))
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/04-advanced-layouts/fig2.png", g2, width = 6, height = 6)

# Example 3: Quad Layout (ggside)
g3 <- ggside(mtcars, aes(x = wt, y = mpg, color = factor(cyl))) +
    geom_point() +
    anno_top() + 
    ggalign() + geom_density(aes(x = wt, fill = factor(cyl)), alpha = 0.5) +
    anno_right() +
    ggalign() + geom_density(aes(x = mpg, fill = factor(cyl)), alpha = 0.5)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/04-advanced-layouts/fig3.png", g3, width = 8, height = 6)

# Example 4: Stacked Heatmaps (Simulated)
g4 <- stack_discretev(mat) +
    ggalign() + geom_tile(aes(y = .column_index, fill = value)) +
    ggalign() + geom_tile(aes(y = .column_index, fill = value))
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/04-advanced-layouts/fig4.png", g4, width = 6, height = 8)
