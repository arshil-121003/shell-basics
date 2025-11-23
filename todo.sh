#!/usr/bin/env bash
# todo.sh - main CLI for shell JSON DB
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT_DIR/utils.sh"

cmd="${1:-help}"
shift || true

list_todos() {
  $JQ_BIN -r '.todos[] | "\(.id)|\(.title)|\(.done)"' "$DB_FILE" | pretty_table
}

add_todo() {
  local title="$1"
  local description="$2"

  # Ensure DB exists
  [ ! -f "$DB_FILE" ] && echo "[]" > "$DB_FILE"

  # Append new todo
  jq \
    --arg title "$title" \
    --arg desc "$description" \
    '. += [{"title": $title, "description": $desc, "done": false}]' \
    "$DB_FILE" > "$DB_FILE.tmp" && mv "$DB_FILE.tmp" "$DB_FILE"

  echo "✅ Todo added: $title"
}

toggle_todo() {
  local id="$1"
  safe_write_json \
    --argjson id "$id" \
    '(.todos[] | select(.id == $id) | .done) |= (if . then false else true end)'
  echo "Todo #$id toggled."
}

delete_todo() {
  local id="$1"
  safe_write_json \
    --argjson id "$id" \
    '.todos |= map(select(.id != $id))'
  echo "Todo #$id deleted."
}

list_blogs() {
  $JQ_BIN -r '.blogs[] | "\(.id)|\(.title)"' "$DB_FILE" | pretty_table
}

view_blog() {
  local id="$1"
  $JQ_BIN --argjson id "$id" '.blogs[] | select(.id == $id)' "$DB_FILE" | pretty_json
}

add_blog() {
  local title="$1"
  local content="$2"
  local id
  id=$(generate_next_id "blogs")
  safe_write_json \
    --arg title "$title" \
    --arg content "$content" \
    --argjson id "$id" \
    '.blogs += [{"id": $id, "title": $title, "content": $content, "created_at": now | todate}]'
  echo "Blog #$id added."
}

help_menu() {
  cat <<EOF
Usage: $0 <command> [args...]

Todos:
  list                  List todos
  add <title> [desc]    Add a new todo
  toggle <id>           Toggle done/undone
  delete <id>           Delete a todo

Blogs:
  blogs                 List blogs
  blog:view <id>        View a blog in JSON
  blog:add <title> <content> Add a new blog

Other:
  help                  Show this help
EOF
}

case "$cmd" in
  list) list_todos ;;
  add) add_todo "$@" ;;
  toggle) toggle_todo "$@" ;;
  delete) delete_todo "$@" ;;
  blogs) list_blogs ;;
  blog:view) view_blog "$@" ;;
  blog:add) add_blog "$@" ;;
  help|*) help_menu ;;
esac
