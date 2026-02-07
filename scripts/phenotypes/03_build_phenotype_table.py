#!/usr/bin/env python3
from __future__ import annotations

import argparse
import pandas as pd
from pathlib import Path

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--pcs_tsv", required=True)
    ap.add_argument("--covariates_tsv", required=True)
    ap.add_argument("--trait", required=True, help="PC1, PC2, ...")
    ap.add_argument("--out_tsv", required=True)
    args = ap.parse_args()

    pcs = pd.read_csv(args.pcs_tsv, sep="\t")
    cov = pd.read_csv(args.covariates_tsv, sep="\t")

    if "sample_id" not in pcs.columns or "sample_id" not in cov.columns:
        raise SystemExit("Both pcs_tsv and covariates_tsv must have sample_id.")

    if args.trait not in pcs.columns:
        raise SystemExit(f"Trait {args.trait} not found in pcs_tsv columns.")

    df = cov.merge(pcs[["sample_id", args.trait]], on="sample_id", how="inner")

    trait_col = args.trait
    cov_cols = [c for c in cov.columns if c != "sample_id"]
    df = df[["sample_id", trait_col] + cov_cols]

    out = Path(args.out_tsv)
    out.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(out, sep="\t", index=False)

if __name__ == "__main__":
    main()
