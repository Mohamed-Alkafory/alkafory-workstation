#!/usr/bin/env bash
# Install and enable the Caelestia SDDM greeter config on this machine.
# Backs up /etc/sddm.conf; disables ly as the display manager.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="/var/backups/caelestia-sddm-$STAMP"

[[ ${EUID} -eq 0 ]] || { echo "Run as root (sudo)." >&2; exit 1; }

if ! pacman -Qq caelestia-sddm-locklike-git >/dev/null 2>&1; then
    echo "WARNING: caelestia-sddm-locklike-git is not installed." >&2
    echo "Install it with: paru -S caelestia-sddm-locklike-git" >&2
fi

mkdir -p "$BACKUP"
[[ -f /etc/sddm.conf ]] && cp -a /etc/sddm.conf "$BACKUP/sddm.conf"
[[ -f /etc/sddm.conf.d/10-wayland.conf ]] && cp -a /etc/sddm.conf.d/10-wayland.conf "$BACKUP/" 2>/dev/null || true
systemctl is-enabled ly@tty1.service > "$BACKUP/ly-enabled.txt" 2>&1 || true
systemctl is-enabled sddm.service > "$BACKUP/sddm-enabled.txt" 2>&1 || true

echo "Backup: $BACKUP"

install -o root -g root -m 644 "$REPO_DIR/system/sddm.conf" /etc/sddm.conf
echo "Installed /etc/sddm.conf"

# Be explicit about which greeter is active.
systemctl disable --now ly@tty1.service 2>/dev/null || true
systemctl enable sddm.service
echo "Enabled sddm.service (ly disabled)"

cat <<'EOF'

SDDM only reads this config when the daemon starts.
Reboot (not just logout) so the 2x scale and theme take effect.

Check:
  systemctl status sddm --no-pager
  cat /etc/sddm.conf
EOF
