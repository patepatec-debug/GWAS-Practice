#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

COHORT="${1:?cohort}"
TRAIT="${2:?PC1/PC2/...}"
RUN_ID="${3:?run_id}"
SET_NAME="${4:-analysis_set}"
COVAR_COLS="${5:-site,batch}"

GEMMA_BED="$GENO_DIR/$COHORT/${SET_NAME}.gemma"
KIN="$GENO_DIR/$COHORT/kinship/output/kin_${COHORT}_${SET_NAME}.cXX.txt"
PHENO_TABLE="$PHENO_DIR/tables/${COHORT}_${TRAIT}_phenotypes_table.tsv"

bash scripts/gwas/02_run_gemma_lmm.sh \
  "$COHORT" "$TRAIT" "$RUN_ID" \
  "$GEMMA_BED" "$KIN" "$PHENO_TABLE" "$COVAR_COLS"
