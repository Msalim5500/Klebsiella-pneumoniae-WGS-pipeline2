#!/usr/bin/env bash
# Fig. 6 input: Parsnp whole-genome alignment anchored to GCF_002202195.1 (7 NOHU isolates + 13 other Table 1 genomes).
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
require_cmd parsnp; require_cmd harvesttools
[[ -s "$REFERENCE_FASTA" ]] || die "Reference FASTA not found: $REFERENCE_FASTA"
Q="${OUTPUT_DIR}/parsnp_query"; OUT="${OUTPUT_DIR}/parsnp"
rm -rf "$Q" "$OUT"; mkdir -p "$Q"
for G in $(assembly_files); do
  [[ "$(basename "$G")" == "$(basename "$REFERENCE_FASTA")" ]] && continue
  cp "$G" "$Q/"
done
parsnp -r "$REFERENCE_FASTA" -d "$Q" -p "$THREADS" -c -o "$OUT"
harvesttools -i "${OUT}/parsnp.ggr" -M "${OUT}/parsnp.core.aln"
log "Parsnp alignment: ${OUT}/parsnp.core.aln"
