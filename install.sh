#!/usr/bin/env bash
set -euo pipefail
# install.sh - checks for required tools and seeds db.json if missing

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_FILE="$ROOT_DIR/db.json"

detect_pkg_manager() {
  if command -v apt >/dev/null 2>&1; then
    echo "apt"
  elif command -v apk >/dev/null 2>&1; then
    echo "apk"
  elif command -v brew >/dev/null 2>&1; then
    echo "brew"
  else
    echo "unknown"
  fi
}

check_or_install() {
  local cmd="$1"
  local pkg="$2"
  local pm=$(detect_pkg_manager)

  if command -v "$cmd" >/dev/null 2>&1; then
    printf "%s exists\n" "$cmd"
    return 0
  fi

  printf "%s not found.\n" "$cmd"
  if [ "$pm" = "unknown" ]; then
    printf "Package manager not detected; please install '%s' manually.\n" "$pkg"
    return 1
  fi

  read -r -p "Install $pkg using $pm? [y/N] " ans
  if [ "${ans,,}" = "y" ]; then
    case "$pm" in
      apt) sudo apt update && sudo apt install -y "$pkg" ;;
      apk) sudo apk add "$pkg" ;;
      brew) brew install "$pkg" ;;
    esac
  else
    printf "Skipping installation of %s.\n" "$pkg"
    return 1
  fi
}

echo "Checking required tool: jq"
check_or_install jq jq || { echo "jq required. Aborting."; exit 1; }

# optional tools
echo "Optional tools (press y to attempt auto-install):"
check_or_install bat bat || true
check_or_install fzf fzf || true

# create db.json if missing
if [ ! -f "$DB_FILE" ]; then
  echo "Creating seed db at $DB_FILE"
  cat > "$DB_FILE" <<'JSON'
{
  "todos": [],
  "blogs": [],
  "meta": { "version": "0.1.0" }
}
JSON
  echo "Seed DB created."
else
  echo "DB already exists at $DB_FILE"
fi

echo "All done. You can run ./todo.sh help (todo.sh will be provided in next chunk)."
