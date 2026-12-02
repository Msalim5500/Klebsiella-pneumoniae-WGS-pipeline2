#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
cp "${OUTPUT_DIR}/mlst/Kp_MLST_results.tsv" mlst_results.tsv
abricate --summary "${OUTPUT_DIR}/abricate/vfdb_all_genomes.tsv" > summary_vfdb.txt
Rscript "$(dirname "$0")/07_mlst_virulence_heatmap.R"
