#!/usr/bin/env bash
# Compare the latest collected facts with the saved baseline
# Exit codes: 0 = no drift, 1 = drift found, 2 = check could not run
set -u
cd "$(dirname "$0")" || exit 2

base="baselines/current"
now="output"

# How urgently a drifted file needs a look
severity() {
  case "$1" in
    cron.txt|ssh.txt|sudoers.txt|suid.txt|sgid.txt|uid0.txt|ports.txt) echo "HIGH" ;;
    packages.txt) echo "LOW" ;;
    *) echo "MEDIUM" ;;
  esac
}

if [[ $EUID -ne 0 ]]; then
  echo "Run with: sudo ./detect.sh"
  exit 2
fi

# Stop if the baseline fails its checksum test
( cd "$base" && sha256sum -c --quiet SHA256SUMS ) || { echo "Baseline check failed"; exit 2; }

drift=0

# Files that changed or disappeared
for old in "$base"/*.txt; do
  name=$(basename "$old")
  if [[ ! -f "$now/$name" ]]; then
    echo "[$(severity "$name")] MISSING: $name"
    drift=1
  elif ! diff "$old" "$now/$name" > /dev/null; then
    echo "[$(severity "$name")] CHANGED: $name"
    diff "$old" "$now/$name"
    drift=1
  fi
done

# Files that were not in the baseline
for new in "$now"/*.txt; do
  name=$(basename "$new")
  if [[ ! -f "$base/$name" ]]; then
    echo "[$(severity "$name")] NEW: $name"
    drift=1
  fi
done

if [[ $drift -eq 0 ]]; then
  echo "No drift found"
fi

exit "$drift"
