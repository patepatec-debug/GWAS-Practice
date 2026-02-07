#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

BCF="${1:?genotypes/<cohort>/<set>.bcf}"
OUT_PREFIX="${2:?genotypes/<cohort>/<set>.plink}"
MIND="${3:-0.10}"
HWE="${4:-1e-6}"   # set to 0 to skip

mkdir -p "$(dirname "$OUT_PREFIX")" "$LOGS_DIR"
RUN_LOG="$LOGS_DIR/$(basename "$OUT_PREFIX").plink.make.log"

{
  echo "# plink2 conversion + sample QC"
  date
  echo "BCF=$BCF"
  echo "OUT_PREFIX=$OUT_PREFIX"
  echo "MIND=$MIND HWE=$HWE"
  echo
} > "$RUN_LOG"

plink2 --bcf "$BCF" --make-pgen --out "$OUT_PREFIX" >>"$RUN_LOG" 2>&1

if [[ "$HWE" == "0" ]]; then
  plink2 --pfile "$OUT_PREFIX" --mind "$MIND" --make-pgen --out "${OUT_PREFIX}.qc" >>"$RUN_LOG" 2>&1
else
  plink2 --pfile "$OUT_PREFIX" --mind "$MIND" --hwe "$HWE" midp --make-pgen --out "${OUT_PREFIX}.qc" >>"$RUN_LOG" 2>&1
fi

echo "Wrote: ${OUT_PREFIX}.qc.pgen/.pvar/.psam" >>"$RUN_LOG"
