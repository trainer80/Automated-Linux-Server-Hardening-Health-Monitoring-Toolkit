#!/usr/bin/env bash
# Usage: sudo ./harden.sh <non-root-user>   (test on a lab VM first)
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run with sudo"; exit 1; }
USER_NAME="${1:?give a non-root sudo user}"
[[ $USER_NAME != root ]] || { echo "Use a non-root user"; exit 1; }
HOME_DIR=$(getent passwd "$USER_NAME" | cut -d: -f6)
# Safety: never disable passwords before a key exists
[[ -s "$HOME_DIR/.ssh/authorized_keys" ]] || { echo "No SSH key for $USER_NAME, stopping"; exit 1; }
printf 'PermitRootLogin no\nPasswordAuthentication no\n' > /etc/ssh/sshd_config.d/00-hardening.conf
sshd -t
systemctl reload ssh 2>/dev/null || systemctl reload sshd
apt-get update && apt-get install -y ufw unattended-upgrades
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp && ufw allow 80/tcp && ufw allow 443/tcp
ufw --force enable
dpkg-reconfigure -f noninteractive unattended-upgrades
echo "Done. Keep this session open and test a new SSH login."
