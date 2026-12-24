#!/usr/bin/env bash
# Compare the latest collected facts with the saved baseline
# Exit codes: 0 = no drift, 1 = drift found, 2 = check could not run
set -u
cd "$(dirname "$0")" || exit 2

base="baselines/current"
now="output"
findings=()

# How urgently a drifted file needs a look
severity() {
  case "$1" in
    cron.txt|ssh.txt|sudoers.txt|suid.txt|sgid.txt|uid0.txt|ports.txt) echo "HIGH" ;;
    packages.txt) echo "LOW" ;;
    *) echo "MEDIUM" ;;
  esac
}

# Print a finding and remember it for the reports
add_finding() {
  local level
  level=$(severity "$2")
  findings+=("$level $1 $2")
  echo "[$level] $1: $2"
}

if [[ $EUID -ne 0 ]]; then
  echo "Run with: sudo ./detect.sh"
  exit 2
fi

# Stop if the baseline fails its checksum test
( cd "$base" && sha256sum -c --quiet SHA256SUMS ) || { echo "Baseline check failed"; exit 2; }

# Files that changed or disappeared
for old in "$base"/*.txt; do
  name=$(basename "$old")
  if [[ ! -f "$now/$name" ]]; then
    add_finding MISSING "$name"
  elif ! diff "$old" "$now/$name" > /dev/null; then
    add_finding CHANGED "$name"
    diff "$old" "$now/$name"
  fi
done

# Files that were not in the baseline
for new in "$now"/*.txt; do
  [[ -e "$new" ]] || continue
  name=$(basename "$new")
  if [[ ! -f "$base/$name" ]]; then
    add_finding NEW "$name"
  fi
done

code=0
if [[ ${#findings[@]} -eq 0 ]]; then
  echo "No drift found"
else
  code=1
fi

mkdir -p reports || exit 2

# Text report
{
  echo "Drift report: $(date '+%F %T')"
  echo "Findings: ${#findings[@]}"
  for f in "${findings[@]}"; do echo "$f"; done
} > reports/report.txt || exit 2

# JSON report
{
  printf '{"date":"%s","findings":[' "$(date -Iseconds)"
  sep=""
  for f in "${findings[@]}"; do
    read -r level state name <<< "$f"
    printf '%s{"severity":"%s","status":"%s","file":"%s"}' "$sep" "$level" "$state" "$name"
    sep=","
  done
  echo ']}'
} > reports/report.json || exit 2

# HTML report
{
  echo '<!DOCTYPE html><meta charset="utf-8"><title>Drift report</title>'
  echo "<h1>Drift report</h1><p>$(date '+%F %T')</p>"
  echo '<table border="1"><tr><th>Severity</th><th>Status</th><th>File</th></tr>'
  for f in "${findings[@]}"; do
    read -r level state name <<< "$f"
    echo "<tr><td>$level</td><td>$state</td><td>$name</td></tr>"
  done
  echo '</table>'
} > reports/report.html || exit 2

exit "$code"
