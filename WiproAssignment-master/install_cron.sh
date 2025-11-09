#!/usr/bin/env bash
#
# install_cron.sh
# Usage: sudo ./install_cron.sh /path/to/source /path/to/dest [keep]
# Installs a daily cron at 02:00 for the current user (or provided user via SUDO_USER)
#
set -euo pipefail
IFS=$'\n\t'

SOURCE="${1:-}"
DEST="${2:-}"
KEEP="${3:-7}"

if [[ -z "$SOURCE" || -z "$DEST" ]]; then
  echo "Usage: $0 /path/to/source /path/to/dest [keep]"
  exit 2
fi

CRON_USER="${SUDO_USER:-$USER}"
CRON_CMD="$(realpath "$(dirname "$0")")/backup.sh $SOURCE $DEST $KEEP >> ${DEST%/}/cron_backup.log 2>&1"
CRON_LINE="0 2 * * * $CRON_CMD"

# append if not already present
( crontab -u "$CRON_USER" -l 2>/dev/null || true ) | grep -Fq "$CRON_CMD" || \
  ( (crontab -u "$CRON_USER" -l 2>/dev/null || true; echo "$CRON_LINE") | crontab -u "$CRON_USER" - )

echo "Installed daily backup cron for user $CRON_USER: $CRON_LINE"
