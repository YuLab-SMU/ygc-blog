## Figures for the SEA-AD comparison article. Numbers come from
## /home/wang/data/seaad/out/*.csv, produced by 03_sclet.R / 04_scslide.R /
## 05_metrics.R; nothing is recomputed or invented here.
suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
})

OUT <- "assets/seaad"
dir.create(OUT, showWarnings = FALSE, recursive = TRUE)
SRC <- "/home/wang/data/seaad"

sclet <- read.csv(file.path(SRC, "out/sclet_donor.csv"), stringsAsFactors = FALSE)
scslide <- read.csv(file.path(SRC, "out/scslide_donor.csv"), stringsAsFactors = FALSE)
obs <- read.csv(file.path(SRC, "subset_obs.csv"), check.names = FALSE,
                stringsAsFactors = FALSE)
don <- obs[!duplicated(obs$donor_id), c("donor_id", "sex")]
sclet$sex <- don$sex[match(sclet$donor, don$donor_id)]

teal <- "#2B6777"; orange <- "#E07B39"; grey <- "#6B7A85"; ink <- "#1F2A33"

## 1. the four numbers that carry the argument
bars <- data.frame(
  label = factor(
    c("sclet PC2\n(用疾病标签挑轴)", "scSLIDE DC1\n(监督 PLS)",
      "sclet PC1\n(默认第一根轴)", "两条主轴曲线\n(两个方法都是)"),
    levels = c("sclet PC2\n(用疾病标签挑轴)", "scSLIDE DC1\n(监督 PLS)",
               "sclet PC1\n(默认第一根轴)", "两条主轴曲线\n(两个方法都是)")),
  value = c(0.662, 0.615, -0.122, 0.112),
  group = c("ours", "theirs", "default", "curve")
)
p1 <- ggplot(bars, aes(x = label, y = abs(value), fill = group)) +
  geom_col(width = .62) +
  geom_text(aes(label = sprintf("%.2f", abs(value))), hjust = -0.25,
            size = 5.2, colour = ink) +
  coord_flip(ylim = c(0, .80)) +
  scale_fill_manual(values = c(ours = teal, theirs = orange,
                               default = grey, curve = "#C9D6DB")) +
  labs(x = NULL, y = "和 CPS 的吻合度（0 到 1）") +
  theme_minimal(base_size = 14) +
  theme(legend.position = "none",
        panel.grid.major.y = element_blank(),
        axis.text.y = element_text(size = 12, colour = ink),
        plot.background = element_rect(fill = "white", colour = NA))
ggsave(file.path(OUT, "numbers.png"), p1, width = 10, height = 5.6, dpi = 200)

## 2. why the default axis fails: it is the sex axis
d <- rbind(
  data.frame(axis = "PC1（默认，排第一）", x = sclet$PC1, cps = sclet$cps,
             sex = sclet$sex),
  data.frame(axis = "PC2（用标签挑出来的）", x = sclet$PC2, cps = sclet$cps,
             sex = sclet$sex)
)
d$axis <- factor(d$axis, levels = unique(d$axis))
lab <- d %>% group_by(axis) %>%
  summarise(r = cor(x, cps), .groups = "drop") %>%
  mutate(txt = sprintf("r = %+.2f", r))
p2 <- ggplot(d, aes(x, cps)) +
  geom_point(aes(colour = sex), size = 2.2, alpha = .85) +
  geom_smooth(method = "lm", se = FALSE, colour = ink, linewidth = .5) +
  facet_wrap(~ axis, scales = "free_x") +
  geom_label(data = lab, aes(x = -Inf, y = Inf, label = txt), hjust = -0.1,
             vjust = 1.6, size = 5, colour = ink, fill = "white",
             alpha = .85, label.size = 0, inherit.aes = FALSE) +
  scale_colour_manual(values = c(female = orange, male = teal),
                      labels = c(female = "女", male = "男")) +
  labs(x = NULL, y = "CPS（病理进展分）", colour = NULL) +
  theme_minimal(base_size = 14) +
  theme(legend.position = "top",
        strip.text = element_text(size = 13, colour = ink),
        plot.background = element_rect(fill = "white", colour = NA))
ggsave(file.path(OUT, "sex-axis.png"), p2, width = 10, height = 5, dpi = 200)

## 3. the curve itself carries nothing, in either method
c2 <- rbind(
  data.frame(method = "sclet 的主轴曲线", pt = sclet$pseudotime, cps = sclet$cps),
  data.frame(method = "scSLIDE 的主轴曲线", pt = scslide$pseudotime, cps = scslide$cps)
)
lab2 <- c2 %>% group_by(method) %>%
  summarise(r = cor(pt, cps), .groups = "drop") %>%
  mutate(txt = sprintf("r = %+.2f", r))
p3 <- ggplot(c2, aes(pt, cps)) +
  geom_point(colour = grey, size = 2, alpha = .8) +
  geom_smooth(method = "lm", se = FALSE, colour = orange, linewidth = .6) +
  facet_wrap(~ method, scales = "free_x") +
  geom_label(data = lab2, aes(x = -Inf, y = Inf, label = txt), hjust = -0.1,
             vjust = 1.6, size = 5, colour = ink, fill = "white",
             alpha = .85, label.size = 0, inherit.aes = FALSE) +
  labs(x = "主轴曲线给出的顺序（pseudotime）", y = "CPS") +
  theme_minimal(base_size = 14) +
  theme(strip.text = element_text(size = 13, colour = ink),
        plot.background = element_rect(fill = "white", colour = NA))
ggsave(file.path(OUT, "curves.png"), p3, width = 10, height = 4.6, dpi = 200)

cat("wrote", paste(list.files(OUT, full.names = TRUE), collapse = ", "), "\n")
