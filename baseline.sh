#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if [[ $EUID -ne 0 ]]; then
    echo "Run with sudo" >&2
    exit 1
fi

if [[ -e baselines/current ]]; then
    echo "Baseline already exists. Not overwriting." >&2
    exit 1
fi

mkdir -p baselines
chown root:root baselines
chmod 700 baselines

tmp=$(mktemp -d baselines/tmp.XXXXXX)
trap 'rm -rf "$tmp"' EXIT

bash collect.sh
cp output/*.txt "$tmp"/
(cd "$tmp" && sha256sum -- *.txt > SHA256SUMS)

mv "$tmp" baselines/current
echo "Baseline saved in baselines/current"
