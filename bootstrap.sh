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
selected_parts=false
for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) dry_run=true ;;
    --only|--only=*|--skip|--skip=*) selected_parts=true ;;
  esac
done

failures=()

if [[ -x "$BREW_BIN" ]]; then
  eval "$("$BREW_BIN" shellenv)"
fi

if [[ "$dry_run" == true ]]; then
  if ! command -v mise >/dev/null; then
    echo "❌ A preview needs mise. Install it with 'brew install mise', or run without --dry-run." >&2
    exit 1
  fi
else
  # `bu` and the third-party formulae below need Homebrew itself.
  if [[ ! -x "$BREW_BIN" ]]; then
    if [[ ! -t 0 ]] && ! sudo -n true 2>/dev/null; then
      echo "❌ Installing Homebrew needs an administrator password. Run this script in a terminal app." >&2
      exit 1
    fi
    echo "🍺 Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$("$BREW_BIN" shellenv)"
  fi

  if ! command -v mise >/dev/null; then
    echo "🍺 Installing mise..."
    brew install mise
  fi

  # Install third-party formulae with Homebrew, so that it taps and trusts their
  # repositories for later upgrades and can use bottles that mise would rebuild.
  if [[ "$selected_parts" == false ]]; then
    brew trust alemar11/tap || failures+=("trust alemar11/tap")
    installed="$(brew list --formula --full-name)"
    while IFS= read -r formula; do
      grep -qxF "$formula" <<<"$installed" && continue
      echo "🍺 Installing $formula..."
      brew install "$formula" </dev/null || failures+=("$formula")
    done < <(sed -nE 's|^"brew:([^"/]+/[^"/]+/[^"/]+)".*|\1|p' "$SCRIPT_DIR/mise.toml")
  fi

  # Keep mise from warning about this repository in later shells.
  mise trust "$SCRIPT_DIR/mise.toml"
fi

cd "$SCRIPT_DIR"
export MISE_TRUSTED_CONFIG_PATHS="$SCRIPT_DIR"

if [[ "$dry_run" == true || "$selected_parts" == true ]]; then
  exec mise bootstrap "$@"
fi

# mise stops at the first part that fails. Run packages separately, so that one
# broken download does not block links, preferences, and tools.
mise bootstrap --only packages "$@" || failures+=("packages (see the errors above)")
mise bootstrap --skip packages "$@" || failures+=("links, preferences, or tools (see the errors above)")

if (( ${#failures[@]} > 0 )); then
  echo "⚠️ Setup finished with errors:" >&2
  printf '  - %s\n' "${failures[@]}" >&2
  echo "Fix them and run ./bootstrap.sh again." >&2
  exit 1
fi
echo "✅ Setup complete. Install the App Store apps listed in app-store.md."
