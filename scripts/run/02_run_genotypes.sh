#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

RAW_VCF="${1:?raw vcf/bcf}"
COHORT="${2:?cohort}"
SET_NAME="${3:-analysis_set}"

COHORT_TSV="$REPO_ROOT/cohorts/${COHORT}.samples.tsv"
OUT_PREFIX="$GENO_DIR/$COHORT/$SET_NAME"

bash scripts/genotypes/02_filter_vcf_bcftools.sh "$RAW_VCF" "$COHORT_TSV" "$OUT_PREFIX" 0.01 0.05 0.10
bash scripts/genotypes/03_make_plink_set.sh "${OUT_PREFIX}.bcf" "${OUT_PREFIX}.plink" 0.10 0
bash scripts/genotypes/04_pca_plink2.sh "${OUT_PREFIX}.plink.qc" "$GENO_DIR/$COHORT/${SET_NAME}.pca" 20
bash scripts/genotypes/05_make_bed_for_gemma.sh "${OUT_PREFIX}.plink.qc" "$GENO_DIR/$COHORT/${SET_NAME}.gemma"
bash scripts/genotypes/06_make_kinship_gemma.sh "$GENO_DIR/$COHORT/${SET_NAME}.gemma" "$GENO_DIR/$COHORT/kinship" "kin_${COHORT}_${SET_NAME}"
