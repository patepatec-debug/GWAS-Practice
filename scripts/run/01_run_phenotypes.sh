#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

LANDMARKS_TSV="${1:?phenotypes/landmarks_processed/<file>.tsv}"
OUT_TAG="${2:-shape}"

mkdir -p "$PHENO_DIR/procrustes" "$PHENO_DIR/pcs" "$LOGS_DIR"

Rscript scripts/phenotypes/02_geomorph_gpa_pca.R \
  --landmarks_tsv "$LANDMARKS_TSV" \
  --out_procrustes_rds "$PHENO_DIR/procrustes/${OUT_TAG}_gpa.rds" \
  --out_pcs_tsv "$PHENO_DIR/pcs/${OUT_TAG}_pcs.tsv" \
  --n_pcs 20
