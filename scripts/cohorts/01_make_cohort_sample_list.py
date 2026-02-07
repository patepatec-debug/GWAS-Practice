#!/usr/bin/env python3
from __future__ import annotations
import argparse
import pandas as pd
from pathlib import Path

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sample_sheet", required=True, help="metadata/samples.tsv with sample_id + cohort")
    ap.add_argument("--cohort", required=True)
    ap.add_argument("--out", required=True, help="cohorts/<cohort>.samples.tsv")
    args = ap.parse_args()

    df = pd.read_csv(args.sample_sheet, sep="\t")
    if "sample_id" not in df.columns or "cohort" not in df.columns:
        raise SystemExit("sample_sheet must include sample_id and cohort columns.")

    out_df = df.loc[df["cohort"] == args.cohort, ["sample_id"]].dropna().drop_duplicates()
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out_df.to_csv(out, sep="\t", index=False)

if __name__ == "__main__":
    main()
