#!/usr/bin/env bash
set -euo pipefail
source scripts/configs/paths.env

BCF="${1:?input .bcf or .vcf.gz}"
LOCI_TSV="${2:?top_hits.tsv with locus column chr:pos}"
OUT_TSV="${3:?out allele freqs tsv}"

mkdir -p "$(dirname "$OUT_TSV")" "$LOGS_DIR"
RUN_LOG="$LOGS_DIR/allele_freqs.$(basename "$OUT_TSV").log"

echo "# allele frequency extraction" > "$RUN_LOG"
date >> "$RUN_LOG"
echo "BCF=$BCF" >> "$RUN_LOG"
echo "LOCI_TSV=$LOCI_TSV" >> "$RUN_LOG"

REGIONS="$(mktemp)"
python3 - <<'PY'
import pandas as pd, sys
loci = pd.read_csv(sys.argv[1], sep="\t")
if loci.empty:
    open(sys.argv[2], "w").close()
    sys.exit(0)
if "locus" not in loci.columns:
    raise SystemExit("top_hits.tsv must include locus column.")
rows=[]
for x in loci["locus"].astype(str):
    if ":" in x:
        c,p = x.split(":",1)
        rows.append((c,int(p),int(p)))
with open(sys.argv[2],"w") as f:
    for c,p1,p2 in rows:
        f.write(f"{c}\t{p1}\t{p2}\n")
PY "$LOCI_TSV" "$REGIONS"

if [[ ! -s "$REGIONS" ]]; then
  : > "$OUT_TSV"
  rm -f "$REGIONS"
  exit 0
fi

bcftools view -R "$REGIONS" "$BCF" -Ou 2>>"$RUN_LOG" \
  | bcftools +fill-tags -Ou -- -t AF 2>>"$RUN_LOG" \
  | bcftools query -f '%CHROM\t%POS\t%ID\t%REF\t%ALT\t%AF\n' > "$OUT_TSV"

rm -f "$REGIONS"
echo "Wrote $OUT_TSV" >> "$RUN_LOG"
