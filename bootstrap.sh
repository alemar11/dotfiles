#!/bin/bash
#
# Set up a Mac from this repository: install the prerequisites, then let
# `mise bootstrap` apply mise.toml. Arguments are passed to `mise bootstrap`,
# for example `./bootstrap.sh --dry-run` or `./bootstrap.sh --only packages`.

# Exit on error, undefined variables, and pipe failures
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BREW_BIN=/opt/homebrew/bin/brew

if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  echo "❌ Only Apple Silicon Macs are supported." >&2
  exit 1
fi

dry_run=false
for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) dry_run=true ;;
  esac
done

if [[ -x "$BREW_BIN" ]]; then
  eval "$("$BREW_BIN" shellenv)"
fi

# mise skips App Store apps unless `mas` is installed before it starts.
missing=()
for tool in mise mas; do
  command -v "$tool" >/dev/null || missing+=("$tool")
done

if [[ "$dry_run" == true ]]; then
  if ! command -v mise >/dev/null; then
    echo "❌ A preview needs mise. Install it with 'brew install mise', or run without --dry-run." >&2
    exit 1
  fi
else
  # `bu` and the fallback for third-party formulae need Homebrew itself.
  if [[ ! -x "$BREW_BIN" ]]; then
    echo "🍺 Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$("$BREW_BIN" shellenv)"
  fi

  if (( ${#missing[@]} > 0 )); then
    echo "🍺 Installing ${missing[*]}..."
    brew install "${missing[@]}"
  fi

  # Keep mise from warning about this repository in later shells.
  mise trust "$SCRIPT_DIR/mise.toml"
fi

cd "$SCRIPT_DIR"
MISE_TRUSTED_CONFIG_PATHS="$SCRIPT_DIR" mise bootstrap "$@"
