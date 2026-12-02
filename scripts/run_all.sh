#!/usr/bin/env bash
set -Eeuo pipefail
D="$(cd "$(dirname "$0")" && pwd)"
"$D/00_check_dependencies.sh"; "$D/00a_download_references.sh"; "$D/00b_check_accessions.sh"
"$D/01_qc_assembly.sh"; "$D/02_annotation_quality.sh"; "$D/03_resistome_virulence_plasmids.sh"
"$D/04_roary_core_tree.sh"              # Fig. 5: Roary + RAxML
"$D/04b_parsnp_alignment.sh"            # Fig. 6: Parsnp alignment
"$D/05_gubbins_recombination_snps.sh"   # Fig. 6: Gubbins
"$D/08b_copy_numbers.sh"
source "$D/common.sh"
python3 "$D/08_build_sankey_metadata.py" "$OUTPUT_DIR" "$SAMPLES_TSV" "${OUTPUT_DIR}/sankey_metadata.rebuilt.tsv"
python3 "$D/11_itol_labels.py" "$REFERENCE_TABLE" "${PROJECT_ROOT}/metadata/study_isolates.tsv" "${OUTPUT_DIR}/mlst/Kp_MLST_results.tsv" > "${OUTPUT_DIR}/itol_labels.txt"
echo "Done. Compare results/sankey_metadata.rebuilt.tsv with metadata/sankey_metadata.tsv; run 06_sankey.R and 07_run_heatmap.sh."
