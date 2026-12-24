#!/usr/bin/bash
set -euo pipefail

PASSWD_FILE="${PASSWD_FILE:-/etc/passwd}"
SEARCH_ROOT="${SEARCH_ROOT:-/}"
OUTPUT_DIR="${OUTPUT_DIR:-output}"

collect_uid0() {
    awk -F: '$3 == 0 {print $1}' "$PASSWD_FILE" | sort
}

collect_suid() {
    { find "$SEARCH_ROOT" -xdev -type f -perm -4000 2>/dev/null || true; } | sort
}

collect_sgid() {
    { find "$SEARCH_ROOT" -xdev -type f -perm -2000 2>/dev/null || true; } | sort
}

collect_ports() {
    ss -H -tln | awk '{print $4}' | sort -u
}

mkdir -p "$OUTPUT_DIR"
collect_uid0 > "$OUTPUT_DIR/uid0.txt"
collect_suid > "$OUTPUT_DIR/suid.txt"
collect_sgid > "$OUTPUT_DIR/sgid.txt"
collect_ports > "$OUTPUT_DIR/ports.txt"
echo "Saved results in: $OUTPUT_DIR/"
