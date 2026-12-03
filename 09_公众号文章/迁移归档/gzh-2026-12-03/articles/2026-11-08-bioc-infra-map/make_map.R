suppressPackageStartupMessages(library(ggplot2))
quad <- data.frame(
  x     = c(1, 2, 1, 2),
  y     = c(2, 2, 1, 1),
  group = c("矩阵", "空间 / 表格 / 区间", "云与组学格式", "质谱"),
  pkgs = c(
    "DuckDBArray\nZarrArray\n（DelayedArray 接口）",
    "DuckDBGRanges\nDuckDBSpatial\nDuckDBDataFrame\ndbSequence",
    "gdscloud（S3/GCS/Azure）\nspatialdataR（scverse）\nRBedMethyl（ONT）",
    "MsBackendParquet\nMsBackendMassIVE\nMsBackendMetabolomicsWorkbench"),
  stringsAsFactors = FALSE)
quad$group <- factor(quad$group, levels = quad$group)
quad$fill  <- c("#0d9488", "#64748b", "#ea580c", "#0d9488")

p <- ggplot(quad, aes(x, y)) +
  geom_rect(aes(xmin = 0.5, xmax = 2.5, ymin = 0.5, ymax = 2.5),
            fill = "#fbfaf7", color = "#e7e1d7", linewidth = 0.6) +
  geom_segment(x = 1.5, y = 0.5, xend = 1.5, yend = 2.5, color = "#e7e1d7", linewidth = 0.6) +
  geom_segment(x = 0.5, y = 1.5, xend = 2.5, yend = 1.5, color = "#e7e1d7", linewidth = 0.6) +
  geom_label(aes(x, y + 0.38, label = group, fill = group), color = "white",
             fontface = "bold", size = 4.3, linewidth = 0, label.padding = unit(0.22, "lines"),
             show.legend = FALSE) +
  scale_fill_manual(values = setNames(quad$fill, as.character(quad$group))) +
  geom_text(aes(x, y - 0.12, label = pkgs), size = 3.2, color = "#333333", lineheight = 1.3) +
  ggtitle("Bioc 3.24 数据基建地图 · 2026-11-02 快照") +
  scale_x_continuous(limits = c(0.5, 2.5)) + scale_y_continuous(limits = c(0.5, 2.5)) +
  theme_void() +
  theme(plot.title = element_text(face = "bold", size = 13.5, hjust = 0.5,
                                  margin = margin(b = 10)),
        plot.margin = margin(10, 14, 10, 14))
ggsave("assets/map.png", p, width = 7.6, height = 5.6, dpi = 200, bg = "white")
cat("map saved:", file.info("assets/map.png")$size, "bytes\n")
