#!/bin/bash
#
# Setup symlinks for Codex configuration.
#
# This installs the shared prompts checkout, AGENTS.md, and personal skills
# into CODEX_HOME so Codex can discover them.
# It also installs and trusts the desktop idle compaction hooks.

set -euo pipefail

PROMPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"

# shellcheck source=./setup-common.sh
source "$PROMPTS_DIR/setup-common.sh"

if ! command -v uv >/dev/null 2>&1; then
  echo "Error: uv is required to install the Codex idle compaction hooks" >&2
  exit 1
fi

mkdir -p "$CODEX_DIR"
mkdir -p "$CODEX_DIR/skills"

link_path "$PROMPTS_DIR/.gitconfig" "$HOME/.gitconfig"
setup_global_gitignore "$PROMPTS_DIR/.gitignore_global"
setup_git_commit_template "$PROMPTS_DIR/.git_commit_template"
setup_git_clone_override "$PROMPTS_DIR/bin"
ensure_mise_shims_on_zprofile
install_wt_stack "$PROMPTS_DIR"
link_path "$PROMPTS_DIR" "$CODEX_DIR/prompts"
link_path "$PROMPTS_DIR/AGENTS.md" "$CODEX_DIR/AGENTS.md"
link_path_if_present "$PROMPTS_DIR/skills" "$CODEX_DIR/skills/personal"

uv run --no-project --script "$PROMPTS_DIR/codex/idle_compaction.py" \
  --codex-dir "$CODEX_DIR" install

LEGACY_COMMANDS_DIR="$CODEX_DIR/skills/personal-commands"
if [[ -L "$LEGACY_COMMANDS_DIR" ]]; then
  rm "$LEGACY_COMMANDS_DIR"
  echo "Removed legacy symlink $LEGACY_COMMANDS_DIR"
elif [[ -e "$LEGACY_COMMANDS_DIR" ]]; then
  echo "Leaving existing $LEGACY_COMMANDS_DIR in place"
fi

echo "Symlinked Codex prompts, global AGENTS.md, and personal skills."
