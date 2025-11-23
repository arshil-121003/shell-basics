#!/usr/bin/env bash
# central config for the shell-app

# location of DB file (relative to script)
DB_FILE="${DB_FILE:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/db.json}"

# temporary file used during writes
TMP_DB="${TMP_DB:-${DB_FILE}.tmp}"

# tools (detect later; defaults are names)
JQ_BIN="${JQ_BIN:-jq}"
BAT_BIN="${BAT_BIN:-bat}"
GUM_BIN="${GUM_BIN:-gum}"
FZF_BIN="${FZF_BIN:-fzf}"
COLUMN_BIN="${COLUMN_BIN:-column}"

# backup directory
BACKUP_DIR="${BACKUP_DIR:-$(dirname "$DB_FILE")/backups}"

# ensure backup dir exists (scripts will create if needed)
