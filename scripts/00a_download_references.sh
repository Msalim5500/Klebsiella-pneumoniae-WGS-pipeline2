#!/usr/bin/env bash
# Download the 14 public genomes of Table 1 (rows whose References != "This study"); files named by Table 1 accession.
# If unavailable, the GCA<->GCF counterpart is tried and logged in results/logs/accession_substitutions.tsv.
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
require_cmd datasets; require_cmd unzip
mkdir -p "$REFERENCES_DIR" "${OUTPUT_DIR}/logs"
SUBS="${OUTPUT_DIR}/logs/accession_substitutions.tsv"; : > "$SUBS"
fetch() { local acc="$1" tmp; tmp="$(mktemp -d)"
  if datasets download genome accession "$acc" --include genome --filename "${tmp}/g.zip" >/dev/null 2>&1; then
    unzip -q -o "${tmp}/g.zip" -d "$tmp"; cat "${tmp}"/ncbi_dataset/data/*/*.fna > "$2"; rm -rf "$tmp"; return 0
  fi; rm -rf "$tmp"; return 1; }
python3 - "$REFERENCE_TABLE" <<'PY' | while IFS=$'\t' read -r ACC; do
import csv, sys
for r in csv.DictReader(open(sys.argv[1]), delimiter="\t"):
    if r["References"] != "This study": print(r["Accession"])
PY
  OUT="${REFERENCES_DIR}/${ACC}.fa"; [[ -s "$OUT" ]] && continue
  if fetch "$ACC" "$OUT"; then log "Downloaded $ACC"; continue; fi
  ALT="$ACC"; case "$ACC" in GCA_*) ALT="GCF_${ACC#GCA_}";; GCF_*) ALT="GCA_${ACC#GCF_}";; esac
  if fetch "$ALT" "$OUT"; then printf '%s\t%s\n' "$ACC" "$ALT" >> "$SUBS"; log "Used $ALT for $ACC"; else die "Cannot download $ACC or $ALT"; fi
done
