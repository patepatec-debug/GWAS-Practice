#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

GEMMA_BED_PREFIX="${1:?genotypes/<cohort>/<set>.gemma}"
OUT_DIR="${2:?genotypes/<cohort>/kinship}"
KIN_PREFIX="${3:-kinship}"

mkdir -p "$OUT_DIR" "$LOGS_DIR"
RUN_LOG="$LOGS_DIR/${KIN_PREFIX}.gemma.kinship.log"

{
  echo "# GEMMA kinship matrix"
  date
  echo "GEMMA_BED_PREFIX=$GEMMA_BED_PREFIX"
  echo "OUT_DIR=$OUT_DIR"
  echo
} > "$RUN_LOG"

gemma -bfile "$GEMMA_BED_PREFIX" -gk 1 -o "$KIN_PREFIX" -outdir "$OUT_DIR" >>"$RUN_LOG" 2>&1
