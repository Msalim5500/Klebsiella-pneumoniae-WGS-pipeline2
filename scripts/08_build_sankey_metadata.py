#!/usr/bin/env python3
"""Build Sankey metadata (Fig. 4) from AMRFinderPlus + MOB-suite outputs.
contig >=56 kb and not in a plasmid cluster -> Chromosomal (intrinsic); rep_cluster_1195 -> Plasmid AC129;
otherwise Putative mobile (unconfirmed contig).
Usage: 08_build_sankey_metadata.py results samples.tsv out.tsv"""
import sys
from pathlib import Path
import pandas as pd
results, samples_tsv, out = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
CHROM_MIN, CLUSTER, NAME = 56000, "rep_cluster_1195", "Plasmid AC129 (rep_cluster_1195)"
def lengths(fa):
    n, L = None, {}
    for line in open(fa):
        if line.startswith(">"): n = line[1:].split()[0]; L[n] = 0
        else: L[n] += len(line.strip())
    return L
rows = []
for s in pd.read_csv(samples_tsv, sep="\t")["sample_id"]:
    am = pd.read_csv(results/"amrfinder"/f"{s}_AMRFinderPlus.tsv", sep="\t"); am = am[am["Type"] == "AMR"]
    L = lengths(results/"assemblies"/f"{s}.fa")
    cr = pd.read_csv(results/"mob_suite"/s/"contig_report.txt", sep="\t")
    cmap = dict(zip(cr["contig_id"].astype(str).str.split().str[0], cr["primary_cluster_id"].astype(str)))
    for _, h in am.iterrows():
        c = str(h["Contig id"]).split()[0]; cl = cmap.get(c, "-")
        comp = NAME if cl == CLUSTER else ("Chromosomal (intrinsic)" if L.get(c, 0) >= CHROM_MIN and cl in ("-", "nan") else "Putative mobile (unconfirmed contig)")
        rows.append((s, s, comp, str(h["Class"]).upper()))
df = pd.DataFrame(rows, columns=["isolate_id","stage1","stage2","stage3"])
df = df.groupby(list(df.columns)).size().reset_index(name="value"); df.to_csv(out, sep="\t", index=False)
print(f"Wrote {out}: {int(df.value.sum())} AMR hits")
