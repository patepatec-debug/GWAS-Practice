#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

PFILE_PREFIX="${1:?genotypes/<cohort>/<set>.plink.qc}"
OUT_PREFIX="${2:?genotypes/<cohort>/<set>.pca}"
NPCS="${3:-20}"

mkdir -p "$(dirname "$OUT_PREFIX")" "$LOGS_DIR"
RUN_LOG="$LOGS_DIR/$(basename "$OUT_PREFIX").plink.pca.log"

{
  echo "# plink2 LD prune + PCA"
  date
  echo "PFILE_PREFIX=$PFILE_PREFIX"
  echo "OUT_PREFIX=$OUT_PREFIX"
  echo "NPCS=$NPCS"
  echo
} > "$RUN_LOG"

plink2 --pfile "$PFILE_PREFIX" \
  --indep-pairwise 50 5 0.2 \
  --out "${OUT_PREFIX}.prune" >>"$RUN_LOG" 2>&1

plink2 --pfile "$PFILE_PREFIX" \
  --extract "${OUT_PREFIX}.prune.prune.in" \
  --pca "$NPCS" approx \
  --out "$OUT_PREFIX" >>"$RUN_LOG" 2>&1

echo "Wrote: ${OUT_PREFIX}.eigenvec/.eigenval" >>"$RUN_LOG"
