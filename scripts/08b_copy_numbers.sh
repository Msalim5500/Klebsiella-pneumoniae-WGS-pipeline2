#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
require_cmd bwa; require_cmd samtools
while IFS=$'\t' read -r S R1 R2; do
  A="${OUTPUT_DIR}/assemblies/${S}.fa"; D="${OUTPUT_DIR}/copy_number/${S}"; mkdir -p "$D"
  bwa index "$A" 2>/dev/null
  bwa mem -t "$THREADS" "$A" "${OUTPUT_DIR}/trimmed/${S}_R1.paired.fastq.gz" "${OUTPUT_DIR}/trimmed/${S}_R2.paired.fastq.gz" | samtools sort -@ "$THREADS" -o "${D}/${S}.bam" -
  samtools index "${D}/${S}.bam"; samtools coverage "${D}/${S}.bam" > "${D}/${S}.coverage.tsv"
  python3 "$(dirname "$0")/10_plasmid_copy_number.py" "${D}/${S}.coverage.tsv" "${OUTPUT_DIR}/mob_suite/${S}/contig_report.txt" > "${D}/${S}.copy_numbers.tsv"
done < <(read_samples)
