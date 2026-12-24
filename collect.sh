#!/usr/bin/bash

set -euo pipefail
PASSWD_FILE="${PASSWD_FILE:-/etc/passwd}"
OUTPUT_DIR="${OUTPUT_DIR:-OUTPUT}"

collect_uid0() {
	awk -F: '$3==0 {print $1}'  "$PASSWD_FILE" | sort
}

mkdir -p "$OUTPUT_DIR"
collect_uid0 > "$OUTPUT_DIR/uid0.txt"
echo "Saved: $OUTPUT_DIR/uid0.txt"
