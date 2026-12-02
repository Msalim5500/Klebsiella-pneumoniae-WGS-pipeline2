#!/usr/bin/env bash
# Fig. 6: Gubbins on the Parsnp alignment; masking; SNP distances; % recombinant sites per genome.
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
require_cmd run_gubbins.py; require_cmd mask_gubbins_aln.py; require_cmd snp-dists
ALIGNMENT="${ALIGNMENT:-${OUTPUT_DIR}/parsnp/parsnp.core.aln}"
[[ -s "$ALIGNMENT" ]] || die "Alignment not found: $ALIGNMENT (run 04b_parsnp_alignment.sh)"
G="${OUTPUT_DIR}/gubbins"; mkdir -p "$G"; cp "$ALIGNMENT" "${G}/alignment.aln"
(
  cd "$G"
  run_gubbins.py --prefix KP_Gubbins --threads "$THREADS" --first-tree-builder rapidnj --first-model JC \
    --tree-builder "$GUBBINS_TREE_BUILDER" --model "$GUBBINS_MODEL" --bootstrap "$GUBBINS_BOOTSTRAPS" alignment.aln
  mask_gubbins_aln.py --aln alignment.aln --gff KP_Gubbins.recombination_predictions.gff --out KP_recombination_masked_alignment.aln
  snp-dists -b -j "$THREADS" KP_recombination_masked_alignment.aln > KP_pairwise_SNP_distances.tsv
)
python3 "$(dirname "$0")/09_recombination_summary.py" "${G}/alignment.aln" "${G}/KP_Gubbins.recombination_predictions.gff" > "${G}/pct_alignment_recombinant.tsv"
log "Gubbins finished: ${G}"
