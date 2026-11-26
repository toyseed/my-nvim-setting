#!/usr/bin/env bash
set -euo pipefail

# Idempotent macOS bootstrap script for this Neovim IDE repository.
# Usage:
#   ./install.sh              # Full reproducible install (Brewfile + symlink + plugin restore + doctor)
#   ./install.sh --skip-brew  # Skip Homebrew bundle installation
#   ./install.sh --skip-sync  # Skip headless plugin/tool sync
#   ./install.sh --update     # Sync plugins to latest versions (updates nvim/lazy-lock.json)

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NVIM_SRC="$REPO_DIR/nvim"
CONFIG_ROOT="${XDG_CONFIG_HOME:-$HOME/.config}"
NVIM_DEST="$CONFIG_ROOT/nvim"

SKIP_BREW=false
SKIP_SYNC=false
UPDATE_MODE=false

for arg in "$@"; do
  case "$arg" in
    --skip-brew) SKIP_BREW=true ;;
    --skip-sync) SKIP_SYNC=true ;;
    --update) UPDATE_MODE=true ;;
    -h|--help)
      sed -n '3,9p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "[ERROR] Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

log()  { printf "\033[1;34m[nvim-ide]\033[0m %s\n" "$*"; }
ok()   { printf "\033[1;32m[   ok   ]\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[  warn  ]\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m[ error  ]\033[0m %s\n" "$*" >&2; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  err "This installer targets macOS (Darwin). Detected: $(uname -s)"
  exit 1
fi

if [[ ! -d "$NVIM_SRC" ]]; then
  err "Expected Neovim config directory at: $NVIM_SRC"
  exit 1
fi

# 1. Install Homebrew dependencies (idempotent)
if [[ "$SKIP_BREW" == false ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    err "Homebrew is not installed."
    echo 'Install Homebrew first:'
    echo '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
  fi
  log "Installing/verifying Homebrew packages from Brewfile..."
  brew bundle --file="$REPO_DIR/Brewfile"
  ok "Homebrew dependencies are ready."
else
  warn "Skipping Homebrew installation (--skip-brew)."
fi

# 2. Link ~/.config/nvim -> <repo>/nvim safely (idempotent)
mkdir -p "$CONFIG_ROOT"

if [[ -L "$NVIM_DEST" ]]; then
  CURRENT_TARGET="$(readlink "$NVIM_DEST")"
  if [[ "$CURRENT_TARGET" == "$NVIM_SRC" ]]; then
    ok "Symlink already configured: $NVIM_DEST -> $NVIM_SRC"
  else
    BACKUP_PATH="${NVIM_DEST}.backup.$(date +%Y%m%d-%H%M%S)"
    warn "Existing symlink points to '$CURRENT_TARGET'. Moving to '$BACKUP_PATH'."
    mv "$NVIM_DEST" "$BACKUP_PATH"
    ln -s "$NVIM_SRC" "$NVIM_DEST"
    ok "Linked $NVIM_DEST -> $NVIM_SRC"
  fi
elif [[ -e "$NVIM_DEST" ]]; then
  BACKUP_PATH="${NVIM_DEST}.backup.$(date +%Y%m%d-%H%M%S)"
  warn "Existing directory/file at $NVIM_DEST. Backing up to $BACKUP_PATH."
  mv "$NVIM_DEST" "$BACKUP_PATH"
  ln -s "$NVIM_SRC" "$NVIM_DEST"
  ok "Linked $NVIM_DEST -> $NVIM_SRC"
else
  ln -s "$NVIM_SRC" "$NVIM_DEST"
  ok "Linked $NVIM_DEST -> $NVIM_SRC"
fi

# 3. Sync plugins and tools headlessly
if [[ "$SKIP_SYNC" == false ]]; then
  if [[ "$UPDATE_MODE" == true ]]; then
    "$REPO_DIR/scripts/sync-tools.sh" --update
  else
    "$REPO_DIR/scripts/sync-tools.sh"
  fi
else
  warn "Skipping headless plugin/tool sync (--skip-sync)."
fi

# 4. Run doctor verification
log "Running environment diagnostics..."
"$REPO_DIR/scripts/doctor.sh"

echo ""
ok "Setup complete!"
echo "Next step: ensure your terminal font is set to 'JetBrainsMono Nerd Font' for icons."
echo "Then launch Neovim with: nvim"
