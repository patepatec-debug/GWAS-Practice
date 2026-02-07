#!/usr/bin/env python3
from __future__ import annotations

import argparse
import pandas as pd
from pathlib import Path

def read_fam_order(fam_path: Path) -> pd.DataFrame:
    fam = pd.read_csv(fam_path, sep=r"\s+", header=None)
    fam.columns = ["FID","IID","PID","MID","SEX","PHENO"]
    return fam[["FID","IID"]]

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--fam", required=True)
    ap.add_argument("--phenotypes_table", required=True)
    ap.add_argument("--trait", required=True)
    ap.add_argument("--covariates", required=True, nargs="+")
    ap.add_argument("--out_pheno", required=True)
    ap.add_argument("--out_covar", required=True)
    args = ap.parse_args()

    fam = read_fam_order(Path(args.fam))
    df = pd.read_csv(args.phenotypes_table, sep="\t")

    if "sample_id" not in df.columns:
        raise SystemExit("phenotypes_table must include sample_id.")

    needed = ["sample_id", args.trait] + args.covariates
    missing = [c for c in needed if c not in df.columns]
    if missing:
        raise SystemExit(f"Missing columns in phenotypes_table: {missing}")

    merged = fam.merge(df, left_on="IID", right_on="sample_id", how="left")
    if merged[args.trait].isna().any():
        n_missing = int(merged[args.trait].isna().sum())
        raise SystemExit(f"{n_missing} samples missing trait values after merge. Fix IDs/cohort filtering.")

    out_pheno = Path(args.out_pheno); out_pheno.parent.mkdir(parents=True, exist_ok=True)
    merged[[args.trait]].to_csv(out_pheno, sep="\t", index=False, header=False)

    out_covar = Path(args.out_covar)
    merged[args.covariates].to_csv(out_covar, sep="\t", index=False, header=False)

if __name__ == "__main__":
    main()
