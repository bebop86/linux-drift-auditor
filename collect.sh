#!/usr/bin/env bash
set -euo pipefail
umask 077

PASSWD_FILE="${PASSWD_FILE:-/etc/passwd}"
SEARCH_ROOT="${SEARCH_ROOT:-/}"
OUTPUT_DIR="${OUTPUT_DIR:-output}"

collect_uid0() { awk -F: '$3 == 0 {print $1}' "$PASSWD_FILE" | sort; }
collect_suid() { { find "$SEARCH_ROOT" -xdev -type f -perm -4000 2>/dev/null || true; } | sort; }
collect_sgid() { { find "$SEARCH_ROOT" -xdev -type f -perm -2000 2>/dev/null || true; } | sort; }
collect_ports() { ss -H -tln | awk '{print $4}' | sort -u; }

collect_ssh() {
    if command -v sshd >/dev/null; then
        sshd -T 2>/dev/null | sort || echo "UNAVAILABLE"
    else
        echo "NOT INSTALLED"
    fi
}

collect_packages() { dpkg-query -W -f='${binary:Package} ${Version}\n' | sort; }

collect_sudoers() {
    { grep -r '' /etc/sudoers /etc/sudoers.d 2>/dev/null || true; } | sort
}

collect_cron() {
    { grep -r '' /etc/crontab /etc/cron.* /var/spool/cron/crontabs 2>/dev/null || true; } | sort
}

collect_services() {
    systemctl list-unit-files --type=service --state=enabled --no-legend |
        awk '{print $1}' | sort
}

if (( EUID != 0 )); then
    echo "WARNING: not root, results will be incomplete" >&2
fi

mkdir -p "$OUTPUT_DIR"
for fact in uid0 suid sgid ports ssh packages sudoers cron services; do
    "collect_$fact" > "$OUTPUT_DIR/$fact.txt"
done
echo "Saved results in: $OUTPUT_DIR/"
