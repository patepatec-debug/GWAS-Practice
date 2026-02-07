#!/usr/bin/env python3
"""
Convert raw landmark exports into a consistent TSV.

Output format (wide):
sample_id  x1 y1 x2 y2 ... xK yK

NOTE: Template pass-through unless you customize parsing.
"""
from __future__ import annotations
import argparse
import csv
from pathlib import Path

def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--in_tsv", required=True, help="Input TSV already in wide landmark format (template use).")
    ap.add_argument("--out_tsv", required=True)
    args = ap.parse_args()

    in_path = Path(args.in_tsv)
    out_path = Path(args.out_tsv)
    out_path.parent.mkdir(parents=True, exist_ok=True)

    with in_path.open("r", newline="") as r, out_path.open("w", newline="") as w:
        reader = csv.reader(r, delimiter="\t")
        writer = csv.writer(w, delimiter="\t")
        for row in reader:
            writer.writerow(row)

if __name__ == "__main__":
    main()
