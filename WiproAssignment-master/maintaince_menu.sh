#!/usr/bin/env bash
#
# maintenance_menu.sh
# Simple menu to run the suite
#
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

while true; do
  cat <<EOF

Maintenance Suite - choose an option:
1) Run backup
2) Run update & clean (requires sudo)
3) Start log monitor
4) Run disk check
5) Install daily backup cron job (optional)
6) Exit
EOF
  read -rp "Select [1-6]: " choice
  case "$choice" in
    1)
      read -rp "Source (full path): " src
      read -rp "Destination (full path): " dst
      read -rp "Keep how many backups? [7] " keep
      keep=${keep:-7}
      "$SCRIPT_DIR/backup.sh" "$src" "$dst" "$keep"
      ;;
    2)
      echo "Running update & clean..."
      sudo "$SCRIPT_DIR/update_clean.sh"
      ;;
    3)
      read -rp "Log file to monitor: [/var/log/syslog] " lf
      lf=${lf:-/var/log/syslog}
      read -rp "Pattern (eg: error|fail): " pat
      "$SCRIPT_DIR/log_monitor.sh" -f "$lf" -p "$pat"
      ;;
    4)
      read -rp "Threshold percent [85]: " th
      th=${th:-85}
      "$SCRIPT_DIR/disk_check.sh" "$th"
      ;;
    5)
      read -rp "Source to backup daily: " s
      read -rp "Destination for backups: " d
      read -rp "Keep backups: [7] " k
      k=${k:-7}
      sudo "$SCRIPT_DIR/install_cron.sh" "$s" "$d" "$k"
      ;;
    6) echo "Goodbye!"; exit 0 ;;
    *) echo "Invalid option" ;;
  esac
done

