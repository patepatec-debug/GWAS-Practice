#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

RAW_VCF="${1:?raw VCF/BCF path}"
COHORT_SAMPLES_TSV="${2:?cohorts/<cohort>.samples.tsv}"
OUT_PREFIX="${3:?genotypes/<cohort>/<set_name> (no extension)}"
MAF="${4:-0.01}"
MAX_MISSING_SNP="${5:-0.05}"
MAX_MISSING_SAMPLE="${6:-0.10}" # unused here; usually handled in PLINK step

mkdir -p "$(dirname "$OUT_PREFIX")" "$LOGS_DIR"

RUN_LOG="$LOGS_DIR/$(basename "$OUT_PREFIX").bcftools.filter.log"
echo "# Command log" > "$RUN_LOG"
echo "RAW_VCF=$RAW_VCF" >> "$RUN_LOG"
echo "COHORT_SAMPLES_TSV=$COHORT_SAMPLES_TSV" >> "$RUN_LOG"
echo "OUT_PREFIX=$OUT_PREFIX" >> "$RUN_LOG"
echo "MAF=$MAF MAX_MISSING_SNP=$MAX_MISSING_SNP" >> "$RUN_LOG"
date >> "$RUN_LOG"

SAMPLE_LIST="$(mktemp)"
tail -n +2 "$COHORT_SAMPLES_TSV" > "$SAMPLE_LIST" || cp "$COHORT_SAMPLES_TSV" "$SAMPLE_LIST"

bcftools view -S "$SAMPLE_LIST" -m2 -M2 -v snps "$RAW_VCF" -Ou 2>>"$RUN_LOG" \
  | bcftools +fill-tags -Ou -- -t MAF,F_MISSING 2>>"$RUN_LOG" \
  | bcftools view -i "MAF>=${MAF} && F_MISSING<=${MAX_MISSING_SNP}" -Ob -o "${OUT_PREFIX}.bcf" 2>>"$RUN_LOG"

bcftools index -f "${OUT_PREFIX}.bcf" 2>>"$RUN_LOG"
bcftools stats "${OUT_PREFIX}.bcf" > "${OUT_PREFIX}.bcf.stats.txt"

rm -f "$SAMPLE_LIST"
echo "Wrote: ${OUT_PREFIX}.bcf (+ index) and stats" >> "$RUN_LOG"
