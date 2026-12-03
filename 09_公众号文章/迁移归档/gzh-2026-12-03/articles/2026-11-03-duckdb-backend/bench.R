#!/usr/bin/env Rscript
# Benchmark: in-memory dgCMatrix vs HDF5Array (10x sparse) vs DuckDBArray
# Serial regime, simulated single-cell-like counts, 20k genes x 50k cells.
# Writes results to bench_results.json + raw timings to stdout.

suppressPackageStartupMessages({
    library(DuckDBArray)
    library(HDF5Array)
    library(Matrix)
    library(MatrixGenerics)
    library(jsonlite)
})

set.seed(42)
dir <- "/tmp/duckdb_bench"; dir.create(dir, showWarnings = FALSE)
n_gene <- 20000L; n_cell <- 50000L

res <- list()
tmsg <- function(...) cat(sprintf("[%s] ", format(Sys.time(), "%H:%M:%S")), ...)

## ---- 1. build sparse matrix (realistic: per-cell dropout, per-gene rate) ----
tmsg("building matrix...\n")
gene_rate <- rbeta(n_gene, 0.3, 3)          # most genes rare, few hot
m <- Matrix(rpois(n_gene * n_cell, lambda = rep(gene_rate, times = n_cell)),
            nrow = n_gene, ncol = n_cell, sparse = TRUE)
rownames(m) <- paste0("Gene", seq_len(n_gene))
colnames(m) <- paste0("Cell", seq_len(n_cell))
res$dim <- paste(dim(m), collapse = "x")
res$nnz <- length(m@x)
res$ram_dgc_mb <- round(as.numeric(object.size(m)) / 1024^2, 1)
tmsg(sprintf("nnz=%s, dgCMatrix %s MB\n", format(res$nnz, big.mark=","), res$ram_dgc_mb))

## ---- 2. persist to both backends ----
tmsg("writing HDF5 (TENx)...\n")
h5 <- file.path(dir, "counts_tenx.h5")
if (file.exists(h5)) unlink(h5)
t0 <- Sys.time(); invisible(writeTENxMatrix(m, h5, group = "counts", verbose = FALSE))
res$write_h5_s <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 2)
res$size_h5_mb <- round(file.info(h5)$size / 1024^2, 1)

tmsg("writing DuckDB (coord)...\n")
db <- file.path(dir, "counts.duckdb")
if (dir.exists(db)) unlink(db, recursive = TRUE) else if (file.exists(db)) unlink(db)
t0 <- Sys.time(); writeCoordArray(m, db)
res$write_duck_s <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 2)
res$size_duck_mb <- round(sum(file.info(list.files(db, full.names = TRUE, recursive = TRUE))$size, na.rm = TRUE) / 1024^2, 1)

tmsg(sprintf("write: h5 %ss/%sMB  duck %ss/%sMB\n", res$write_h5_s, res$size_h5_mb, res$write_duck_s, res$size_duck_mb))

## ---- 3. reopen fresh (lazy backends) ----
tenx <- TENxMatrix(h5, group = "counts")
duck <- DuckDBMatrix(db, datacol = "value",
                     keycols = list(index1 = setNames(seq_len(n_gene), rownames(m)),
                                    index2 = setNames(seq_len(n_cell), colnames(m))),
                     dimtbls = createDimTables(m))

## ---- 4. timed operations, serial, best of 3 ----
bench <- function(expr, reps = 3L) {
    sub <- substitute(expr)
    times <- replicate(reps, system.time(eval(sub, parent.frame()))[["elapsed"]])
    round(min(times), 3)
}
gc(full = TRUE)

tmsg("bench: colSums\n")
res$colsums_mem  <- bench(colSums2(m))
res$colsums_h5   <- bench(colSums2(tenx))
res$colsums_duck <- bench(colSums2(duck))

tmsg("bench: slice 500 genes x all cells\n")
idx <- sample(n_gene, 500)
res$slice_mem  <- bench(sum(m[idx, ]))
res$slice_h5   <- bench(sum(tenx[idx, ]))
res$slice_duck <- bench(sum(duck[idx, ]))

tmsg("bench: rowVars\n")
res$rowvars_mem  <- bench(rowVars(m), 2L)
res$rowvars_h5   <- bench(rowVars(tenx), 2L)
res$rowvars_duck <- bench(rowVars(duck), 2L)

## ---- 5. correctness cross-check (airway, small & real) ----
tmsg("correctness on airway...\n")
library(SummarizedExperiment)
data(airway, package = "airway")
cnt <- assay(airway)
aw_h5 <- tempfile(fileext = ".h5"); aw_db <- tempfile()
writeTENxMatrix(as(cnt, "dgCMatrix"), aw_h5, group = "counts", verbose = FALSE)
writeCoordArray(as(cnt, "dgCMatrix"), aw_db)
aw_duck <- DuckDBMatrix(aw_db, datacol = "value",
                        keycols = list(index1 = seq_len(nrow(cnt)), index2 = seq_len(ncol(cnt))))
res$airway_ok <- isTRUE(all.equal(as.numeric(colSums(cnt)), as.numeric(colSums(TENxMatrix(aw_h5, group = "counts")))) &&
                        all.equal(as.numeric(colSums(cnt)), as.numeric(colSums(aw_duck))))

## ---- 6. save ----
jsonlite::write_json(res, "/home/wang/data/08_YGC/gzh/articles/2026-11-03-duckdb-backend/bench_results.json",
                     auto_unbox = TRUE, pretty = TRUE)
str(res)
tmsg("done\n")
