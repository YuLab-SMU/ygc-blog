# 生成 plotbb 介绍文章的全部配图
setwd("/home/wang/data/YuNotebooks/09_公众号文章/R包开发")
out <- "assets/plotbb-intro"
dir.create(out, showWarnings = FALSE, recursive = TRUE)

suppressPackageStartupMessages(library(plotbb))

## plotbb 就是 base 图形，拼图用 par(mfrow) 就行，不必请 aplot
panel <- function(file, width, height, mfrow, plots, mar = c(4, 4, 2, 1)) {
  png(file, width = width, height = height, units = "in", res = 120)
  par(mfrow = mfrow, mar = mar)
  for (p in plots) print(p)
  dev.off()
}

## 1. 最小示例
p1 <- bbplot(mtcars, bb_aes(mpg, disp, col = factor(cyl))) +
  bb_point(pch = 19, cex = 1.3) +
  bb_smooth(method = "lm", se = FALSE, lwd = 1.5) +
  bb_legend(aesthetic = "col", title = "cyl") +
  bb_labs(title = "three lines", xlab = "mpg", ylab = "disp")
bb_save(p1, file.path(out, "01-minimal.png"), width = 6, height = 5,
        res = 120, overwrite = TRUE)

## 2. 三条规则
panel(file.path(out, "02-three-rules.png"), 12, 4.8, c(1, 3), list(
  bbplot(mtcars, bb_aes(mpg, disp)) +
    bb_point(pch = 19, col = "grey55", cex = 1.5) +
    bb_lm(col = "firebrick", lwd = 4, se = FALSE) +
    bb_title("points, then model"),
  bbplot(mtcars, bb_aes(mpg, disp)) +
    bb_lm(col = "firebrick", lwd = 4, se = FALSE) +
    bb_point(pch = 19, col = "grey55", cex = 1.5) +
    bb_title("model, then points"),
  bbplot(mtcars, bb_aes(mpg, disp, col = factor(cyl))) +
    bb_point(pch = 19, cex = 1.5) +
    bb_legend(aesthetic = "col", title = "cyl") +
    bb_title("mapped colour")
))

## 3/4. 佩奇：base 版与语法版，直接用仓库里的成品
file.copy("/tmp/peppa-clone/images/peppa-george-base.png",
          file.path(out, "03-peppa-base.png"), overwrite = TRUE)
file.copy("/tmp/peppa-clone/images/peppa-george-plotbb.png",
          file.path(out, "04-peppa-plotbb.png"), overwrite = TRUE)

## 5. 图层全家福
panel(file.path(out, "05-layers.png"), 9.5, 8, c(2, 2), list(
  bbplot(mtcars, bb_aes(factor(cyl), mpg)) +
    bb_boxplot(col = "grey92", border = "grey30") +
    bb_signif(comparisons = list(c("4", "6"), c("4", "8"))),
  bbplot(mtcars, bb_aes(mpg)) + bb_hist(col = "grey80", border = "white"),
  bbplot(mtcars, bb_aes(mpg, fill = factor(cyl))) +
    bb_density(alpha = 0.5) +
    bb_legend(aesthetic = "fill", title = "cyl", position = "topright"),
  bbplot(mtcars, bb_aes(factor(cyl), mpg)) +
    bb_violin(fill = "steelblue", alpha = 0.6)
))

## 6. 连续 scale：颜色条 + outside legend
bb_save(bbplot(mtcars, bb_aes(mpg, disp, col = hp)) +
          bb_point(pch = 19, cex = 1.4) +
          bb_scale_col_gradient(low = "grey85", high = "firebrick",
                                breaks = c(100, 200, 300),
                                labels = c("low", "mid", "high")) +
          bb_legend(title = "horsepower", outside = TRUE),
        file.path(out, "06-scale-gradient.png"), width = 5.5, height = 4.8,
        res = 120, overwrite = TRUE)

## 7. fill 是独立的一套 scale
bb_save(bbplot(mtcars, bb_aes(factor(cyl), mpg, fill = factor(cyl))) +
          bb_density(alpha = 0.5) +
          bb_scale_fill_manual(c(`4` = "#1b9e77", `6` = "#d95f02", `8` = "#7570b3")) +
          bb_legend(aesthetic = "fill", title = "cyl", outside = TRUE),
        file.path(out, "07-fill-scale.png"), width = 5.5, height = 4.8,
        res = 120, overwrite = TRUE)

## 8. facet_wrap
bb_save(bbplot(mtcars, bb_aes(mpg, disp, col = factor(cyl))) +
          bb_point(pch = 19) +
          bb_facet_wrap(~gear, ncol = 3) +
          bb_legend(aesthetic = "col", title = "cyl", outside = TRUE),
        file.path(out, "08-facet.png"), width = 9, height = 4.2,
        res = 120, overwrite = TRUE)

## 9. coord_flip
bb_save(bbplot(mtcars, bb_aes(factor(cyl), mpg, fill = factor(cyl))) +
          bb_boxplot() +
          bb_coord_flip() +
          bb_legend(aesthetic = "fill", title = "cyl", outside = TRUE),
        file.path(out, "09-flip.png"), width = 6, height = 4.8,
        res = 120, overwrite = TRUE)

## 8. 用语法表达参考线
set.seed(1)
df <- data.frame(x = 1:20, y = cumsum(rnorm(20)))
bb_save(bbplot(df, bb_aes(x, y)) +
          bb_hline(0, col = "grey40", lty = "dashed") +
          bb_line(col = "steelblue", lwd = 2) +
          bb_point(pch = 19, cex = 1.2) +
          bb_theme_expand(),
        file.path(out, "10-escape.png"), width = 7, height = 4.8,
        res = 120, overwrite = TRUE)

cat("figures done\n")
