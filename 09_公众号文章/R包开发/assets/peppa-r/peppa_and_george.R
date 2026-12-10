# 佩奇 + 乔治 · plotbb 合图
# 两只都只负责记录路径，bb_polygon + bb_line 负责画。

devtools::load_all("/home/wang/data/source/visualization/plotbb", quiet = TRUE)
setwd("/home/wang/data/YuNotebooks/09_公众号文章/R包开发/assets/peppa-r")
source("peppa_pig.R")
source("george_pig.R")

pd <- t$paths()
gd <- g$paths()
pd$id <- paste0("p", pd$id)
gd$id <- paste0("g", gd$id)
## 乔治的腿是前两笔（draw_leg 先调用），应压在靴子下面
legs <- gd[gd$type == "line" & gd$id %in% c("g1", "g2"), ]
gd <- gd[!(gd$type == "line" & gd$id %in% c("g1", "g2")), ]
legs$x <- legs$x - min(g$paths()$x) + max(pd$x) + 80
gd$x <- gd$x - min(gd$x) + max(pd$x) + 80   # 乔治挪到佩奇右边

d <- rbind(pd, gd)
dp <- d[d$type == "poly", ]
dl <- d[d$type == "line", ]
cols <- unique(c(dp$fill, dp$border, dl$fill))
cols <- setNames(cols, cols)

p <- bbplot(d, bb_aes(x, y), auto_legend = FALSE) +
  bb_line(data = legs, mapping = bb_aes(x, y, group = id, col = fill), lwd = 6) +
  bb_polygon(data = dp, mapping = bb_aes(x, y, group = id),
             fill = dp$fill, col = dp$border, lwd = dp$lwd)

for (w in unique(dl$lwd)) {
  p <- p + bb_line(data = dl[dl$lwd == w, ],
                   mapping = bb_aes(x, y, group = id, col = fill), lwd = w)
}

p <- p +
  bb_scale_col_manual(cols) +
  bb_xlab("") + bb_ylab("") +
  bb_theme_expand(xaxt = "n", yaxt = "n", bty = "n")

bb_save(p, "peppa_george.png", width = 12, height = 8, res = 120,
        overwrite = TRUE)
