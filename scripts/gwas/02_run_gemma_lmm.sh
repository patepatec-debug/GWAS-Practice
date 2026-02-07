#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

COHORT="${1:?cohort}"
TRAIT="${2:?trait}"
RUN_ID="${3:?run_id}"

GEMMA_BED_PREFIX="${4:?genotypes/<cohort>/<set>.gemma}"
KINSHIP_FILE="${5:?kinship cXX file}"
PHENO_TABLE="${6:?phenotypes table tsv}"
COVAR_LIST="${7:?comma-separated covariate columns}"

RUN_DIR="$ANALYSIS_DIR/gwas/$COHORT/$TRAIT/$RUN_ID"
mkdir -p "$RUN_DIR" "$RUN_DIR/logs" "$RUN_DIR/inputs"

RUN_LOG="$RUN_DIR/logs/run.log"
echo "# GWAS run log" > "$RUN_LOG"
date >> "$RUN_LOG"
echo "COHORT=$COHORT TRAIT=$TRAIT RUN_ID=$RUN_ID" >> "$RUN_LOG"
echo "GEMMA_BED_PREFIX=$GEMMA_BED_PREFIX" >> "$RUN_LOG"
echo "KINSHIP_FILE=$KINSHIP_FILE" >> "$RUN_LOG"
echo "PHENO_TABLE=$PHENO_TABLE" >> "$RUN_LOG"
echo "COVAR_LIST=$COVAR_LIST" >> "$RUN_LOG"

cp -f "$PHENO_TABLE" "$RUN_DIR/inputs/" 2>/dev/null || true

COVARS_SPACE="${COVAR_LIST//,/ }"

python3 scripts/gwas/01_prep_gemma_inputs.py \
  --fam "${GEMMA_BED_PREFIX}.fam" \
  --phenotypes_table "$PHENO_TABLE" \
  --trait "$TRAIT" \
  --covariates $COVARS_SPACE \
  --out_pheno "$RUN_DIR/pheno.txt" \
  --out_covar "$RUN_DIR/covar.txt" >>"$RUN_LOG" 2>&1

CMD=(gemma -bfile "$GEMMA_BED_PREFIX" -k "$KINSHIP_FILE" -lmm 4 -n 1 -c "$RUN_DIR/covar.txt" -p "$RUN_DIR/pheno.txt" -o "gwas_${COHORT}_${TRAIT}_${RUN_ID}" -outdir "$RUN_DIR")
echo "COMMAND: ${CMD[*]}" >> "$RUN_LOG"
"${CMD[@]}" >>"$RUN_LOG" 2>&1

echo "DONE" >> "$RUN_LOG"
