#!/bin/bash
# Setup symlinks for Claude Code configuration

set -euo pipefail

PROMPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=./setup-common.sh
source "$PROMPTS_DIR/setup-common.sh"

link_path "$PROMPTS_DIR/.gitconfig" "$HOME/.gitconfig"
setup_global_gitignore "$PROMPTS_DIR/.gitignore_global"
setup_git_commit_template "$PROMPTS_DIR/.git_commit_template"
setup_git_clone_override "$PROMPTS_DIR/bin"
install_wt_stack "$PROMPTS_DIR"
link_path "$PROMPTS_DIR/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link_path "$PROMPTS_DIR/claude-settings.json" "$HOME/.claude/settings.json"
link_path_if_present "$PROMPTS_DIR/commands" "$HOME/.claude/commands"
link_path_if_present "$PROMPTS_DIR/skills" "$HOME/.claude/skills"
"$PROMPTS_DIR/bin/claude-remote-control-agent" install
