# 🛡️ Linux Drift Auditor

[![ci](https://github.com/bebop86/linux-drift-auditor/actions/workflows/ci.yml/badge.svg)](https://github.com/bebop86/linux-drift-auditor/actions/workflows/ci.yml)
![Bash](https://img.shields.io/badge/Bash-script-4EAA25?logo=gnubash&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-Mint-87CF3E?logo=linuxmint&logoColor=white)

**Find out what changed on your Linux system since you last trusted it.**

```mermaid
flowchart LR
    A[collect.sh] --> C[detect.sh]
    B[(Protected baseline)] --> C
    C --> D[Text / JSON / HTML reports]
```

## 🔍 What it checks
| Severity | Items |
|---|---|
| 🔴 HIGH | UID 0 users, SUID/SGID files, ports, SSH, sudoers, cron |
| 🟠 MEDIUM | Enabled services |
| 🟢 LOW | Packages |

## 🚀 Quick start
```bash
git clone https://github.com/bebop86/linux-drift-auditor.git
cd linux-drift-auditor
sudo env LC_ALL=C ./baseline.sh   # once, on a trusted system
sudo env LC_ALL=C ./collect.sh
sudo env LC_ALL=C ./detect.sh
```

## 📋 Sample result
```text
MEDIUM MISSING services.txt
HIGH   CHANGED uid0.txt
LOW    NEW     packages.txt
```
More in [`samples/`](samples/).

## 🚦 Exit codes
| Code | Meaning |
|---|---|
| 0 | No drift |
| 1 | Drift found |
| 2 | Baseline check failed or not root |

## ⏰ Daily timer
The timer runs a root-owned copy, so a normal user cannot edit it.
```bash
sudo install -d -m 700 /opt/linux-drift-auditor
sudo install -m 700 collect.sh baseline.sh detect.sh /opt/linux-drift-auditor/
sudo env LC_ALL=C /opt/linux-drift-auditor/baseline.sh
sudo install -m 644 systemd/drift-audit.* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now drift-audit.timer
```

## ✅ Tests
```bash
shellcheck *.sh && sudo bats tests/
```

## ⚠️ Limitations
Drift is a reason to investigate, not proof of an attack. If `collect.sh`
fails, treat it as a failed check, not as drift.
