#!/bin/bash
# Claude Code Dotfiles Setup
#
# Usage:
#   bash setup.sh          Install: symlink repo config into ~/.claude/
#   bash setup.sh --merge   Merge: copy unique local ~/.claude/ files INTO the repo
#                           (for combining configs from multiple machines)

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
MODE="${1:-install}"

# --- MERGE MODE --------------------------------------------------------
# Run this on a machine that has agents/commands/skills NOT in the repo.
# It copies them into the repo so you can commit and push.

if [ "$MODE" = "--merge" ]; then
  echo "MERGE MODE: Pulling unique files from $CLAUDE_DIR into repo"
  echo ""

  added=0

  for dir in agents commands; do
    if [ -d "$CLAUDE_DIR/$dir" ] && [ ! -L "$CLAUDE_DIR/$dir" ]; then
      mkdir -p "$DOTFILES_DIR/$dir"
      for file in "$CLAUDE_DIR/$dir"/*; do
        [ -f "$file" ] || continue
        name="$(basename "$file")"
        if [ ! -f "$DOTFILES_DIR/$dir/$name" ]; then
          cp "$file" "$DOTFILES_DIR/$dir/$name"
          echo "  NEW: $dir/$name"
          added=$((added + 1))
        else
          # Check if local version is different
          if ! diff -q "$file" "$DOTFILES_DIR/$dir/$name" > /dev/null 2>&1; then
            echo "  CONFLICT: $dir/$name (local differs from repo)"
            echo "    Local:  $(wc -l < "$file" | tr -d ' ') lines"
            echo "    Repo:   $(wc -l < "$DOTFILES_DIR/$dir/$name" | tr -d ' ') lines"
            echo "    To keep local version: cp \"$file\" \"$DOTFILES_DIR/$dir/$name\""
          fi
        fi
      done
    fi
  done

  # Skills are directories, not single files
  if [ -d "$CLAUDE_DIR/skills" ] && [ ! -L "$CLAUDE_DIR/skills" ]; then
    mkdir -p "$DOTFILES_DIR/skills"
    for skill_dir in "$CLAUDE_DIR/skills"/*/; do
      [ -d "$skill_dir" ] || continue
      name="$(basename "$skill_dir")"
      if [ ! -d "$DOTFILES_DIR/skills/$name" ]; then
        cp -r "$skill_dir" "$DOTFILES_DIR/skills/$name"
        echo "  NEW: skills/$name/"
        added=$((added + 1))
      fi
    done
  fi

  echo ""
  echo "Added $added new items."
  if [ "$added" -gt 0 ]; then
    echo ""
    echo "Next steps:"
    echo "  cd $DOTFILES_DIR"
    echo "  git add -A"
    echo "  git diff --cached --stat"
    echo "  git commit -m 'Merge config from $(hostname)'"
    echo "  git push"
  else
    echo "Everything already in sync."
  fi
  exit 0
fi

# --- INSTALL MODE (default) -------------------------------------------

echo "Setting up Claude Code config from: $DOTFILES_DIR"
echo "Target: $CLAUDE_DIR"
echo ""

mkdir -p "$CLAUDE_DIR"

backup_if_exists() {
  local target="$1"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    local backup="${target}.backup.$(date +%Y%m%d%H%M%S)"
    echo "  Backing up existing $target -> $backup"
    mv "$target" "$backup"
  elif [ -L "$target" ]; then
    echo "  Removing old symlink: $target"
    rm "$target"
  fi
}

for dir in agents commands skills; do
  if [ -d "$DOTFILES_DIR/$dir" ]; then
    backup_if_exists "$CLAUDE_DIR/$dir"
    ln -s "$DOTFILES_DIR/$dir" "$CLAUDE_DIR/$dir"
    echo "Linked: $dir -> $CLAUDE_DIR/$dir"
  fi
done

if [ -f "$DOTFILES_DIR/settings.json" ]; then
  backup_if_exists "$CLAUDE_DIR/settings.json"
  ln -s "$DOTFILES_DIR/settings.json" "$CLAUDE_DIR/settings.json"
  echo "Linked: settings.json -> $CLAUDE_DIR/settings.json"
fi

echo ""
echo "Done. Your Claude Code config is now linked."
echo ""
echo "What's included:"
echo "  - $(ls "$DOTFILES_DIR/agents/" 2>/dev/null | wc -l | tr -d ' ') agents"
echo "  - $(ls "$DOTFILES_DIR/commands/" 2>/dev/null | wc -l | tr -d ' ') commands"
echo "  - $(ls -d "$DOTFILES_DIR/skills/"*/ 2>/dev/null | wc -l | tr -d ' ') skills"
echo "  - settings.json (permissions, plugins)"
echo ""
echo "Note: MCP servers in ~/.claude.json are per-machine (auth tokens,"
echo "paths differ). Configure those separately."
