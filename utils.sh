#!/usr/bin/env bash
# utils.sh - shared functions for the shell JSON DB

set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/config.sh"

# Ensure DB exists
if [ ! -f "$DB_FILE" ]; then
  echo "Database file not found: $DB_FILE" >&2
  exit 1
fi

# Make backups dir if missing
mkdir -p "$BACKUP_DIR"

backup_db() {
  local ts
  ts=$(date +"%Y%m%d-%H%M%S")
  cp "$DB_FILE" "$BACKUP_DIR/db-$ts.json"
}

safe_write_json() {
  local jq_filter="$1"
  backup_db
  $JQ_BIN "$jq_filter" "$DB_FILE" > "$TMP_DB" && mv "$TMP_DB" "$DB_FILE"
}

generate_next_id() {
  local key="$1"
  local max_id
  max_id=$($JQ_BIN -r --arg key "$key" '.[$key] | map(.id) | max // 0' "$DB_FILE")
  echo $((max_id + 1))
}

pretty_table() {
  # input: newline-delimited "col1|col2|col3"
  $COLUMN_BIN -t -s "|"
}

pretty_json() {
  if command -v "$BAT_BIN" >/dev/null 2>&1; then
    $BAT_BIN -l json
  else
    $JQ_BIN .
  fi
}
