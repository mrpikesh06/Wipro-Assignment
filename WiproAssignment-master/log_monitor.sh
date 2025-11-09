#!/usr/bin/env bash
#
# log_monitor.sh
# Usage: ./log_monitor.sh -f /var/log/syslog -p "error|fail|segfault" [-a alert_file] [-i interval_seconds]
# Example: ./log_monitor.sh -f /var/log/auth.log -p "invalid user|fail" -a /tmp/alerts.log
#
set -euo pipefail
IFS=$'\n\t'

ALERT_FILE="/tmp/log_monitor_alerts.log"
INTERVAL=1
PATTERN=""
FILE=""

usage() {
  cat <<EOF
Usage: $0 -f logfile -p pattern [-a alert_file] [-i interval_seconds]
EOF
  exit 2
}

while getopts ":f:p:a:i:h" opt; do
  case $opt in
    f) FILE="$OPTARG" ;;
    p) PATTERN="$OPTARG" ;;
    a) ALERT_FILE="$OPTARG" ;;
    i) INTERVAL="$OPTARG" ;;
    h|*) usage ;;
  esac
done

if [[ -z "$FILE" || -z "$PATTERN" ]]; then usage; fi
if [[ ! -f "$FILE" ]]; then echo "Log file not found: $FILE"; exit 3; fi

echo "Starting log monitor on '$FILE' for pattern /$PATTERN/ — alerts -> $ALERT_FILE"
echo "Press Ctrl-C to quit."

# Use tail -F to follow rotated logs
tail -n0 -F "$FILE" | while read -r line; do
  if echo "$line" | grep -Eiq "$PATTERN"; then
    timestamp="$(date +'%F %T')"
    msg="$timestamp ALERT: $line"
    echo "$msg" | tee -a "$ALERT_FILE"
    # optionally add more actions here: send mail, write to syslog, call webhook, etc.
  fi
done

