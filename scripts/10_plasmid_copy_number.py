#!/usr/bin/env python3
"""Plasmid copy number = length-weighted plasmid depth / length-weighted chromosomal depth.
Usage: 10_plasmid_copy_number.py samtools_coverage.tsv contig_report.txt"""
import sys
import pandas as pd
cov = pd.read_csv(sys.argv[1], sep="\t").rename(columns={"#rname": "contig_id"})
cr = pd.read_csv(sys.argv[2], sep="\t"); cr["contig_id"] = cr["contig_id"].astype(str).str.split().str[0]
d = cov.merge(cr[["contig_id","molecule_type","primary_cluster_id"]], on="contig_id", how="left")
d["len"] = d["endpos"] - d["startpos"] + 1
wm = lambda x: (x["meandepth"] * x["len"]).sum() / x["len"].sum()
chrom = d[d["molecule_type"] == "chromosome"]
if chrom.empty: sys.exit("No chromosomal contigs")
base = wm(chrom)
print("plasmid_cluster\tn_contigs\ttotal_bp\tmean_depth\tchromosome_depth\tcopy_number")
for cl, g in d[d["molecule_type"] == "plasmid"].groupby("primary_cluster_id"):
    print(f"{cl}\t{len(g)}\t{int(g['len'].sum())}\t{wm(g):.2f}\t{base:.2f}\t{wm(g)/base:.2f}")
