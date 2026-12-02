#!/usr/bin/env python3
"""Per-genome % of alignment columns in Gubbins recombination blocks.
Usage: 09_recombination_summary.py alignment.aln recombination_predictions.gff"""
import re, sys
from collections import defaultdict
def read_fasta(p):
    seqs, name = {}, None
    for line in open(p):
        line = line.strip()
        if line.startswith(">"):
            name = line[1:].split()[0]; seqs[name] = []
        elif name:
            seqs[name].append(line)
    return {k: "".join(v) for k, v in seqs.items()}
aln = read_fasta(sys.argv[1]); L = len(next(iter(aln.values()))); cols = defaultdict(set)
for line in open(sys.argv[2]):
    if line.startswith("#") or not line.strip(): continue
    f = line.rstrip("\n").split("\t")
    if len(f) < 9 or f[2] != "misc_feature": continue
    m = re.search(r'taxa="([^"]*)"', f[8])
    if m:
        for t in m.group(1).split(): cols[t].update(range(int(f[3]), int(f[4]) + 1))
print("genome\tpct_alignment_recombinant")
for g in aln: print(f"{g}\t{100*len(cols.get(g, ())) / L:.3f}")
