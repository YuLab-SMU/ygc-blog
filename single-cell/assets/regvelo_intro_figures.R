#!/usr/bin/env Rscript

script_args <- commandArgs(FALSE)
file_arg <- grep("^--file=", script_args, value = TRUE)
script_dir <- if (length(file_arg)) {
    dirname(normalizePath(sub("^--file=", "", file_arg[[1]]), mustWork = TRUE))
} else {
    normalizePath("RegVelo-intro", mustWork = TRUE)
}
repo_root <- normalizePath(file.path(script_dir, ".."), mustWork = TRUE)
figure_dir <- file.path(script_dir, "figures")
dir.create(figure_dir, showWarnings = FALSE, recursive = TRUE)

if (!requireNamespace("devtools", quietly = TRUE)) {
    stop("Package 'devtools' is required to load sclet from source.")
}
if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Package 'ggplot2' is required to save figures.")
}

devtools::load_all(repo_root, quiet = TRUE)

rds_file <- file.path(repo_root, "bookdown", "data", "regvelo-smoke-cellrank.rds")
if (!file.exists(rds_file)) {
    stop("Cannot find cached RegVelo result: ", rds_file)
}

sce <- readRDS(rds_file)
velocity_id <- "regvelo_smoke"
trajectory_id <- "cellrank_regvelo_smoke"

diagnostics <- CellRankSummary(sce, id = trajectory_id)
utils::write.csv(
    diagnostics$summary,
    file.path(script_dir, "cellrank-summary.csv"),
    row.names = FALSE
)
utils::write.csv(
    diagnostics$terminal_states,
    file.path(script_dir, "terminal-state-counts.csv"),
    row.names = FALSE
)
utils::write.csv(
    diagnostics$fate_probabilities,
    file.path(script_dir, "fate-probability-summary.csv"),
    row.names = FALSE
)

top_genes <- TopVelocityGenes(sce, id = velocity_id, n = 15)
utils::write.csv(
    top_genes,
    file.path(script_dir, "top-velocity-genes.csv"),
    row.names = FALSE
)

velocity_fate <- VelocityFateCorrelation(
    sce,
    velocity_id = velocity_id,
    trajectory_id = trajectory_id
)
utils::write.csv(
    velocity_fate,
    file.path(script_dir, "velocity-fate-correlation.csv"),
    row.names = FALSE
)

p_velocity <- plot_velocity_magnitude(
    sce,
    id = velocity_id,
    reduction = "PCA",
    point_size = 1.2,
    low = "grey92",
    high = "#2A6FBB"
)
ggplot2::ggsave(
    file.path(figure_dir, "01-velocity-magnitude.png"),
    p_velocity,
    width = 6,
    height = 5,
    dpi = 180
)

p_top <- plot_top_velocity_genes(
    sce,
    id = velocity_id,
    n = 15,
    fill = "#3B7A57"
)
ggplot2::ggsave(
    file.path(figure_dir, "02-top-velocity-genes.png"),
    p_top,
    width = 6,
    height = 5,
    dpi = 180
)

p_terminal <- plot_fate_terminal_states(
    sce,
    id = trajectory_id,
    reduction = "PCA",
    point_size = 1.2
)
ggplot2::ggsave(
    file.path(figure_dir, "03-cellrank-terminal-states.png"),
    p_terminal,
    width = 6,
    height = 5,
    dpi = 180
)

p_fate <- plot_fate_probability(
    sce,
    id = trajectory_id,
    fate = 1,
    reduction = "PCA",
    point_size = 1.2
)
ggplot2::ggsave(
    file.path(figure_dir, "04-cellrank-fate-probability.png"),
    p_fate,
    width = 6,
    height = 5,
    dpi = 180
)

p_correlation <- plot_velocity_fate_correlation(
    sce,
    fate = 1,
    velocity_id = velocity_id,
    trajectory_id = trajectory_id,
    point_size = 1.2
)
ggplot2::ggsave(
    file.path(figure_dir, "05-velocity-fate-correlation.png"),
    p_correlation,
    width = 6,
    height = 5,
    dpi = 180
)

message("Wrote figures to: ", figure_dir)
message("Wrote diagnostic CSV files to: ", script_dir)
