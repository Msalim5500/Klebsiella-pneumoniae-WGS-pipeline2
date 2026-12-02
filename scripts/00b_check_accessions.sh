#!/usr/bin/env bash
# Verify every Table 1 accession against NCBI (organism, strain, length, level, release date).
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
require_cmd datasets; require_cmd dataformat
mkdir -p "${OUTPUT_DIR}/logs"
OUT="${OUTPUT_DIR}/logs/accession_check.tsv"
printf 'accession\torganism\tstrain\tlength\tlevel\trelease_date\n' > "$OUT"
tail -n +2 "$REFERENCE_TABLE" | awk -F'\t' '{print $8}' | while read -r A; do
  datasets summary genome accession "$A" --as-json-lines 2>/dev/null \
    | dataformat tsv genome --fields accession,organism-name,organism-infraspecific-names-strain,assmstats-total-sequence-len,assminfo-level,assminfo-release-date --elide-header \
    >> "$OUT" || printf '%s\tNOT_FOUND\n' "$A" >> "$OUT"
done
log "Accession check written to $OUT"
