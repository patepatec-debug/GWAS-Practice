#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

COHORT="${1:?cohort}"
TRAIT="${2:?trait}"
RUN_ID="${3:?run_id}"
ASSOC_FILE="${4:?assoc file path}"
TITLE="${5:-GWAS ${COHORT} ${TRAIT} ${RUN_ID}}"

OUT_DIR="$FIGURES_DIR/gwas/$COHORT/$TRAIT/$RUN_ID"
mkdir -p "$OUT_DIR"

python3 scripts/figures/01_plot_manhattan_qq.py \
  --assoc "$ASSOC_FILE" \
  --out_dir "$OUT_DIR" \
  --title "$TITLE"
