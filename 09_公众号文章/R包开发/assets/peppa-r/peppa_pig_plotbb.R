# 小猪佩奇 · plotbb 版（bb_polygon）
# 海龟只负责记录路径，画全部交给图形语法：一个 polygon 层 + 三个 line 层。
# 需要含 bb_polygon 的开发版 plotbb。

devtools::load_all("/home/wang/data/source/visualization/plotbb", quiet = TRUE)
setwd("/home/wang/data/YuNotebooks/09_公众号文章/R包开发/assets/peppa-r")
source("peppa_pig.R")   # 海龟 + 绘制函数，source 时不出图

d <- t$paths()                              # x, y, id, type, fill, border, lwd
dp <- d[d$type == "poly", ]
dl <- d[d$type == "line", ]
cols <- unique(c(dp$fill, dp$border, dl$fill))
cols <- setNames(cols, cols)

xr <- range(d$x); yr <- range(d$y); pad <- .03

p <- bbplot(d, bb_aes(x, y), auto_legend = FALSE) +
  bb_polygon(data = dp, mapping = bb_aes(x, y, group = id),
             fill = dp$fill, col = dp$border, lwd = dp$lwd) +
  bb_line(data = subset(dl, lwd == 4),
          mapping = bb_aes(x, y, group = id, col = fill), lwd = 4) +
  bb_line(data = subset(dl, lwd == 10),
          mapping = bb_aes(x, y, group = id, col = fill), lwd = 10) +
  bb_line(data = subset(dl, lwd == 15),
          mapping = bb_aes(x, y, group = id, col = fill), lwd = 15) +
  bb_scale_col_manual(cols) +
  bb_scale_x_continuous(limits = xr + c(-pad, pad) * diff(xr)) +
  bb_scale_y_continuous(limits = yr + c(-pad, pad) * diff(yr)) +
  bb_title("Peppa Pig") + bb_xlab("") + bb_ylab("") +
  bb_theme_expand(xaxt = "n", yaxt = "n", bty = "n")

bb_save(p, "peppa_plotbb.png",
        width = 7.5, height = round(7.5 * diff(yr) / diff(xr), 2),
        res = 120, overwrite = TRUE)
