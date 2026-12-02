#!/usr/bin/env bash
set -Eeuo pipefail
command -v micromamba >/dev/null || { echo "micromamba not found"; exit 1; }
H="$(cd "$(dirname "$0")/.." && pwd)"
micromamba create -y -n kp-wgs -f "$H/environment.yml"
micromamba create -y -n spades4 -c conda-forge -c bioconda spades=4.0.0 python=3.11
echo "Set SPADES4_BIN to: $(micromamba run -n spades4 which spades.py)"
micromamba env export -n kp-wgs > "$H/environment.lock.yml"
micromamba env export -n spades4 > "$H/environment.spades4.lock.yml"
