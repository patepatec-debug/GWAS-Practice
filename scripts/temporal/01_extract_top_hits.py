#!/usr/bin/env python3
from __future__ import annotations
import argparse
import pandas as pd
from pathlib import Path

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--assoc", required=True)
    ap.add_argument("--p_col", default="p_wald")
    ap.add_argument("--chr_col", default="chr")
    ap.add_argument("--pos_col", default="ps")
    ap.add_argument("--id_col", default=None)
    ap.add_argument("--pthresh", type=float, default=5e-8)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()

    df = pd.read_csv(args.assoc, sep=None, engine="python")
    pcol = args.p_col if args.p_col in df.columns else ("p" if "p" in df.columns else None)
    if pcol is None:
        raise SystemExit("No p-value column found.")

    hits = df.loc[df[pcol] <= args.pthresh].copy()

    if hits.empty:
        out = Path(args.out); out.parent.mkdir(parents=True, exist_ok=True)
        hits.to_csv(out, sep="\t", index=False)
        return

    if args.id_col and args.id_col in hits.columns:
        hits["locus"] = hits[args.id_col].astype(str)
    else:
        hits["locus"] = hits[args.chr_col].astype(str) + ":" + hits[args.pos_col].astype(str)

    out = Path(args.out); out.parent.mkdir(parents=True, exist_ok=True)
    hits[[args.chr_col, args.pos_col, pcol, "locus"]].to_csv(out, sep="\t", index=False)

if __name__ == "__main__":
    main()
