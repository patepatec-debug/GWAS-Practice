#!/usr/bin/env python3
from __future__ import annotations
import argparse
from pathlib import Path
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

def qqplot(pvals: np.ndarray, out_png: Path, title: str) -> None:
    pvals = pvals[np.isfinite(pvals)]
    pvals = pvals[(pvals > 0) & (pvals <= 1)]
    pvals = np.sort(pvals)
    exp = -np.log10(np.linspace(1/(len(pvals)+1), len(pvals)/(len(pvals)+1), len(pvals)))
    obs = -np.log10(pvals)

    plt.figure()
    plt.scatter(exp, obs, s=6)
    mx = max(exp.max(), obs.max())
    plt.plot([0, mx], [0, mx], linewidth=1)
    plt.title(title)
    plt.xlabel("Expected -log10(p)")
    plt.ylabel("Observed -log10(p)")
    out_png.parent.mkdir(parents=True, exist_ok=True)
    plt.savefig(out_png, dpi=200, bbox_inches="tight")
    plt.close()

def manhattan(df: pd.DataFrame, out_png: Path, title: str) -> None:
    d = df.copy().dropna(subset=["chr", "ps", "p"])
    d["chr"] = d["chr"].astype(str)
    d["ps"] = d["ps"].astype(int)
    d["mlogp"] = -np.log10(d["p"].astype(float))

    def chr_key(x: str):
        try:
            return (0, int(x))
        except:
            return (1, x)

    chroms = sorted(d["chr"].unique(), key=chr_key)

    offsets = {}
    current = 0
    for c in chroms:
        maxpos = d.loc[d["chr"] == c, "ps"].max()
        offsets[c] = current
        current += maxpos + 1_000_000

    d["x"] = d.apply(lambda r: r["ps"] + offsets[r["chr"]], axis=1)

    plt.figure(figsize=(12, 4))
    plt.scatter(d["x"], d["mlogp"], s=4)
    plt.title(title)
    plt.xlabel("Genomic position (concatenated)")
    plt.ylabel("-log10(p)")
    out_png.parent.mkdir(parents=True, exist_ok=True)
    plt.savefig(out_png, dpi=200, bbox_inches="tight")
    plt.close()

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--assoc", required=True)
    ap.add_argument("--chr_col", default="chr")
    ap.add_argument("--pos_col", default="ps")
    ap.add_argument("--p_col", default="p_wald")
    ap.add_argument("--out_dir", required=True)
    ap.add_argument("--title", required=True)
    args = ap.parse_args()

    assoc = Path(args.assoc)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    df = pd.read_csv(assoc, sep=None, engine="python")
    pcol = args.p_col if args.p_col in df.columns else ("p" if "p" in df.columns else None)
    if pcol is None:
        raise SystemExit(f"Could not find p-value column {args.p_col} or 'p'.")

    d = pd.DataFrame({"chr": df[args.chr_col], "ps": df[args.pos_col], "p": df[pcol]})
    manhattan(d, out_dir / "manhattan.png", args.title)
    qqplot(d["p"].to_numpy(dtype=float), out_dir / "qq.png", args.title)

if __name__ == "__main__":
    main()
