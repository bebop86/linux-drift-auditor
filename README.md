# Linux Drift Auditor

Bash tool that compares a Linux system with a saved baseline and reports
changed, new and missing items.

## Checks
UID 0 users, SUID/SGID files, listening TCP ports, SSH config, packages,
sudoers, cron and enabled services.

## Usage
~~~
sudo env LC_ALL=C ./baseline.sh   # once, on a system you trust
sudo env LC_ALL=C ./collect.sh
sudo env LC_ALL=C ./detect.sh
~~~
Exit codes: 0 no drift, 1 drift found, 2 baseline check failed or not root.
Reports (text, JSON, HTML) are saved in reports/. See samples/.

## Daily timer
Scripts run from a root-owned folder, so a normal user cannot edit them.
~~~
sudo install -d -m 700 /opt/linux-drift-auditor
sudo install -m 700 collect.sh baseline.sh detect.sh /opt/linux-drift-auditor/
sudo env LC_ALL=C /opt/linux-drift-auditor/baseline.sh
sudo install -m 644 systemd/drift-audit.* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now drift-audit.timer
~~~

## Tests
~~~
shellcheck *.sh && sudo bats tests/
~~~

## Limitations
Drift is a reason to investigate, not proof of an attack. If collect.sh
fails, treat it as a failed check, not as drift.
