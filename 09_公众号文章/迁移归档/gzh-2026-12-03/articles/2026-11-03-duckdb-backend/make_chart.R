suppressPackageStartupMessages({library(jsonlite); library(ggplot2)})
r <- fromJSON("bench_results.json")
ops <- data.frame(
  op = rep(c("全列求和 colSums2", "抽500基因读全细胞", "按基因方差 rowVars"), each = 3),
  backend = rep(c("内存", "HDF5", "DuckDB"), 3),
  sec = c(r$colsums_mem, r$colsums_h5, r$colsums_duck,
          r$slice_mem, r$slice_h5, r$slice_duck,
          r$rowvars_mem, r$rowvars_h5, r$rowvars_duck),
  stringsAsFactors = FALSE)
ops$op <- factor(ops$op, levels = c("全列求和 colSums2", "抽500基因读全细胞", "按基因方差 rowVars"))
ops$backend <- factor(ops$backend, levels = c("DuckDB", "HDF5", "内存"))
ops$lab <- sprintf("%.2f", ops$sec)
p <- ggplot(ops, aes(backend, sec, fill = backend)) +
  geom_col(width = 0.62) +
  geom_text(aes(label = lab), vjust = -0.42, size = 3.1, color = "#333333") +
  facet_wrap(~op, scales = "free_y", nrow = 1) +
  scale_fill_manual(values = c("DuckDB" = "#0d9488",
                               "HDF5" = "#94a3b8",
                               "内存" = "#ea580c")) +
  labs(x = NULL, y = "秒，越小越好，单线程取三次最优",
       title = "20,000 基因 × 50,000 细胞，7,800 万非零计数",
       subtitle = "同一份模拟单细胞计数，三种后端各跑一遍") +
  theme_minimal(base_size = 11.5) +
  theme(legend.position = "none",
        plot.title = element_text(face = "bold", size = 13),
        plot.subtitle = element_text(color = "#555555", size = 10.5, margin = margin(b = 6)),
        strip.text = element_text(face = "bold"),
        panel.grid.minor = element_blank(),
        axis.text.x = element_text(size = 9.5))
ggsave("assets/bench.png", p, width = 9.5, height = 3.8, dpi = 200, bg = "white")
cat("chart saved:", file.info("assets/bench.png")$size, "bytes\n")
