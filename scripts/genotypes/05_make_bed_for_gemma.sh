#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

PFILE_PREFIX="${1:?genotypes/<cohort>/<set>.plink.qc}"
OUT_PREFIX="${2:?genotypes/<cohort>/<set>.gemma}"

mkdir -p "$(dirname "$OUT_PREFIX")" "$LOGS_DIR"
RUN_LOG="$LOGS_DIR/$(basename "$OUT_PREFIX").makebed.log"

{
  echo "# plink2 BED for GEMMA"
  date
  echo "PFILE_PREFIX=$PFILE_PREFIX"
  echo "OUT_PREFIX=$OUT_PREFIX"
  echo
} > "$RUN_LOG"

plink2 --pfile "$PFILE_PREFIX" --make-bed --out "$OUT_PREFIX" >>"$RUN_LOG" 2>&1
echo "Wrote: ${OUT_PREFIX}.bed/.bim/.fam" >>"$RUN_LOG"
