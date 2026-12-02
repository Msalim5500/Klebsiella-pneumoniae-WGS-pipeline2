#!/usr/bin/env python3
"""iTOL label file for Fig. 5: tip label = accession | ST.
Usage: 11_itol_labels.py reference_genomes.tsv study_isolates.tsv Kp_MLST_results.tsv > itol_labels.txt"""
import csv, os, sys
st = {}
for line in open(sys.argv[3]):
    f = line.rstrip("\n").split("\t")
    if len(f) > 2: st[os.path.basename(f[0]).rsplit(".", 1)[0]] = ("ST" + f[2]) if f[2] != "-" else "ST?"
print("LABELS\nSEPARATOR TAB\nDATA")
for r in csv.DictReader(open(sys.argv[1]), delimiter="\t"):
    if r["References"] != "This study": print(f"{r['Accession']}\t{r['Accession']} | {st.get(r['Accession'], 'ST?')}")
for r in csv.DictReader(open(sys.argv[2]), delimiter="\t"):
    print(f"{r['sample_id']}\t{r['accession']} | {st.get(r['sample_id'], 'ST?')}")
