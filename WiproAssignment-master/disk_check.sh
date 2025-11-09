#!/usr/bin/env bash
#
# disk_check.sh
# Usage: ./disk_check.sh [threshold_percent]
# Example: ./disk_check.sh 85
#
set -euo pipefail
IFS=$'\n\t'

THRESHOLD="${1:-85}"

if ! [[ "$THRESHOLD" =~ ^[0-9]+$ ]]; then
  echo "Threshold must be an integer percent (e.g., 85)"
  exit 2
fi

timestamp() { date +'%F %T'; }

echo "$(timestamp) - Checking disk usage (threshold ${THRESHOLD}%)"

df -H --output=pcent,target | tail -n +2 | while read -r percent mountpoint; do
  # percent like "12%" -> strip %
  p=${percent%\%}

  # Make sure it's numeric before comparing
  if [[ "$p" =~ ^[0-9]+$ ]]; then
    if (( p >= THRESHOLD )); then
      echo "$(timestamp) - WARNING - $mountpoint at ${p}%"
    else
      echo "$(timestamp) - OK - $mountpoint at ${p}%"
    fi
  fi
done
