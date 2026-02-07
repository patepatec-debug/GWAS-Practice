#!/usr/bin/env python3
from __future__ import annotations
import argparse
import pandas as pd
from pathlib import Path

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--af_contemporary", required=True)
    ap.add_argument("--af_historical", required=True)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()

    c = pd.read_csv(args.af_contemporary, sep="\t", header=None,
                    names=["chr","pos","id","ref","alt","af_contemporary"])
    h = pd.read_csv(args.af_historical, sep="\t", header=None,
                    names=["chr","pos","id","ref","alt","af_historical"])

    key = ["chr","pos","ref","alt"]
    m = c.merge(h, on=key, how="outer")
    m["delta_af"] = m["af_contemporary"] - m["af_historical"]

    out = Path(args.out); out.parent.mkdir(parents=True, exist_ok=True)
    m.to_csv(out, sep="\t", index=False)

if __name__ == "__main__":
    main()
