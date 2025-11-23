# Shell JSON DB — Todo & Blog CLI

A small, maintainable shell-based app that uses a JSON file as a mock database and `jq` for JSON manipulation.
Designed to be simple, readable and extendable.

## Features
- Todos: list, add, edit, toggle done, delete
- Blogs: list, view, add
- Pretty terminal output (uses `column`, `bat`, and `gum` if available)
- Single-file JSON `db.json` as the datastore
- Simple install script to prepare the environment

## Requirements
- POSIX shell (bash recommended)
- `jq` (required)
- Optional but recommended:
  - `bat` (syntax highlighted viewing)
  - `gum` (fancy prompts & spinners)
  - `fzf` (fuzzy selection)
  - `column` (table formatting, usually available)
- Tools installable via `apt`, `apk`, or `brew`

## Quickstart
```bash
# make project dir and cd into it
git clone <this-repo> shell-todo-db || mkdir shell-todo-db && cd shell-todo-db

# make scripts executable
chmod +x install.sh

# run installer (creates db.json and optionally installs missing tools — uses sudo when needed)
./install.sh

# run the CLI
./todo.sh help
