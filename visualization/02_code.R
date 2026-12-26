
library(ggplot2)
library(ggalign)

# Ensure directory exists
dir.create("e:/YuNotebooks/09_公众号文章/ggalign/assets/02-data-free-composition", recursive = TRUE, showWarnings = FALSE)

# Create base plots
p1 <- ggplot(mtcars, aes(mpg, disp)) + geom_point() + ggtitle("Plot 1")
p2 <- ggplot(mtcars, aes(factor(cyl), mpg, fill = factor(cyl))) + geom_boxplot() + ggtitle("Plot 2")
p3 <- ggplot(mtcars, aes(mpg)) + geom_histogram(bins = 15) + ggtitle("Plot 3")
p4 <- ggplot(mtcars, aes(wt, qsec)) + geom_line() + ggtitle("Plot 4")

# Example 1: Basic Grid
g1 <- align_plots(p1, p2, p3, p4, ncol = 2)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/02-data-free-composition/fig1.png", g1, width = 8, height = 6)

# Example 2: Character Layout (Using `design` parameter)
layout <- "
  AABB
  CCDD
"
g2 <- align_plots(A = p1, B = p2, C = p3, D = p4, design = layout)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/02-data-free-composition/fig2.png", g2, width = 8, height = 6)

# Example 4: NULL spacer
g4 <- align_plots(p1, NULL, p2, ncol = 3)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/02-data-free-composition/fig4.png", g4, width = 9, height = 3)

# Example 5: Guides collection
g5 <- align_plots(p1, p2, p3, guides = "r")
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/02-data-free-composition/fig5.png", g5, width = 10, height = 4)

# Example 6: Free Align
p_wide <- p1 + theme(axis.title.y = element_text(angle = 0, vjust = 0.5)) + ylab("Very Long Y Axis Label\nThat Takes Space")
p_normal <- p2

# Normal alignment (forced)
g6a <- align_plots(p_normal, p_wide, ncol = 1)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/02-data-free-composition/fig6a.png", g6a, width = 6, height = 8)

# Free alignment
g6b <- align_plots(p_normal, free_align(p_wide), ncol = 1)
ggsave("e:/YuNotebooks/09_公众号文章/ggalign/assets/02-data-free-composition/fig6b.png", g6b, width = 6, height = 8)
