#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(optparse)
  library(readr)
  library(dplyr)
  library(geomorph)
})

option_list <- list(
  make_option(c("--landmarks_tsv"), type="character", help="Wide TSV: sample_id x1 y1 ... xK yK"),
  make_option(c("--out_procrustes_rds"), type="character", help="Output RDS for GPA result"),
  make_option(c("--out_pcs_tsv"), type="character", help="Output TSV with PC scores (sample_id + PC columns)"),
  make_option(c("--k_landmarks"), type="integer", default=NA, help="Number of landmarks K (required if not inferable)"),
  make_option(c("--n_pcs"), type="integer", default=20, help="Number of PCs to export")
)

opt <- parse_args(OptionParser(option_list=option_list))

if (is.null(opt$landmarks_tsv) || is.null(opt$out_procrustes_rds) || is.null(opt$out_pcs_tsv)) {
  stop("Missing required args. See --help.")
}

lm <- read_tsv(opt$landmarks_tsv, show_col_types = FALSE)
if (!("sample_id" %in% colnames(lm))) stop("Input must include sample_id column")

num_cols <- setdiff(colnames(lm), "sample_id")
X <- as.matrix(lm[, num_cols])

if (is.na(opt$k_landmarks)) {
  if ((ncol(X) %% 2) != 0) stop("Landmark columns must be even (x/y pairs). Provide --k_landmarks.")
  K <- ncol(X) / 2
} else {
  K <- opt$k_landmarks
  if (ncol(X) != (2 * K)) stop("n landmark columns != 2K; check --k_landmarks.")
}

n <- nrow(X)
arr <- array(NA, dim=c(2, K, n))
for (i in seq_len(n)) {
  coords <- matrix(as.numeric(X[i, ]), ncol=2, byrow=TRUE) # K x 2
  arr[1, , i] <- coords[, 1]
  arr[2, , i] <- coords[, 2]
}

gpa <- gpagen(arr, print.progress = FALSE)
saveRDS(gpa, opt$out_procrustes_rds)

pca <- gm.prcomp(gpa$coords)
scores <- as.data.frame(pca$x[, seq_len(min(opt$n_pcs, ncol(pca$x))), drop=FALSE])
colnames(scores) <- paste0("PC", seq_len(ncol(scores)))

out <- tibble(sample_id = lm$sample_id) %>% bind_cols(scores)
dir.create(dirname(opt$out_pcs_tsv), recursive=TRUE, showWarnings=FALSE)
write_tsv(out, opt$out_pcs_tsv)
