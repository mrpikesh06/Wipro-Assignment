#!/usr/bin/env bash
#
# update_clean.sh
# Usage: sudo ./update_clean.sh
#
set -euo pipefail
IFS=$'\n\t'

log() { echo "$(date +'%F %T') - $*"; }

if [[ $EUID -ne 0 ]]; then
  echo "This script requires root privileges. Run with sudo."
  exit 2
fi

# detect package manager
if command -v apt >/dev/null 2>&1; then
  PM="apt"
elif command -v dnf >/dev/null 2>&1; then
  PM="dnf"
elif command -v yum >/dev/null 2>&1; then
  PM="yum"
elif command -v pacman >/dev/null 2>&1; then
  PM="pacman"
else
  echo "Unsupported package manager. Supported: apt, dnf, yum, pacman."
  exit 3
fi

log "Detected package manager: $PM"

case "$PM" in
  apt)
    log "apt update && apt -y upgrade"
    apt update && apt -y upgrade
    log "apt autoremove && apt autoclean"
    apt -y autoremove && apt -y autoclean
    ;;
  dnf)
    log "dnf -y upgrade"
    dnf -y upgrade
    log "dnf -y autoremove"
    dnf -y autoremove
    ;;
  yum)
    log "yum -y update"
    yum -y update
    ;;
  pacman)
    log "pacman -Syu --noconfirm"
    pacman -Syu --noconfirm
    log "pacman -Rns $(pacman -Qtdq 2>/dev/null || true) --noconfirm (if any)"
    pacman -Rns $(pacman -Qtdq 2>/dev/null || true) --noconfirm || true
    ;;
esac

log "Package update/cleanup complete."

