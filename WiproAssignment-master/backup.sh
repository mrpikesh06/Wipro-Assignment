#!/usr/bin/env bash

set -euo pipefail
IFS=$'\n\t'

SOURCE="${1:-}"
DEST="${2:-}"
KEEP="${3:-7}"   # number of backups to keep (default 7)
LOGFILE="${DEST%/}/backup.log"

if [[ -z "$SOURCE" || -z "$DEST" ]]; then
  echo "Usage: $0 /path/to/source /path/to/destination [keep]"
  exit 2
fi

timestamp() { date +'%Y-%m-%d_%H-%M-%S'; }

mkdir -p "$DEST"

BACKUP_NAME="$(basename "$SOURCE")_$(timestamp).tar.gz"
BACKUP_PATH="$DEST/$BACKUP_NAME"

echo "$(timestamp) - INFO - Starting backup of '$SOURCE' to '$BACKUP_PATH'" | tee -a "$LOGFILE"

# create tar.gz, preserving permissions
if tar -czpf "$BACKUP_PATH" -C "$(dirname "$SOURCE")" "$(basename "$SOURCE")"; then
  echo "$(timestamp) - INFO - Backup successful: $BACKUP_PATH" | tee -a "$LOGFILE"
else
  echo "$(timestamp) - ERROR - Backup failed for $SOURCE" | tee -a "$LOGFILE" >&2
  exit 1
fi

# rotation: keep only $KEEP most recent backups for this source
echo "$(timestamp) - INFO - Running rotation: keep=$KEEP" | tee -a "$LOGFILE"
cd "$DEST"
ls -1t "${BACKUP_NAME%%_*}"* 2>/dev/null | sed -e "1,${KEEP}d" | while read -r old; do
  if [[ -n "$old" && -f "$old" ]]; then
    rm -f -- "$old" && echo "$(timestamp) - INFO - Removed old backup: $old" | tee -a "$LOGFILE"
  fi
done

echo "$(timestamp) - INFO - Backup finished." | tee -a "$LOGFILE"
