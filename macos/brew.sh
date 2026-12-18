#!/bin/bash

# Exit on error, undefined variables, and pipe failures
set -euo pipefail

echo "🚀 Starting setup"

# Resolve Homebrew binary, even if PATH is not initialized for this shell.
BREW_BIN="$(command -v brew || true)"
if [[ -z "$BREW_BIN" && -x /opt/homebrew/bin/brew ]]; then
  BREW_BIN=/opt/homebrew/bin/brew
fi

# Install Homebrew if not already installed.
if [[ -z "$BREW_BIN" ]]; then
  echo "🍺 Installing homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  BREW_BIN=/opt/homebrew/bin/brew
fi

# Ensure brew and brewed tools are available in this process.
eval "$("$BREW_BIN" shellenv)"

echo "🍺 Updating homebrew..."
brew update

echo "🔗 Adding alemar11/tap..."
brew tap alemar11/tap

echo "🔐 Trusting alemar11/tap..."
brew trust alemar11/tap

PACKAGES=(
  alemar11/tap/mangapy
  aria2
  asc
  bat
  blacktop/tap/ipsw
  btop
  cloc
  cmake
  cocoapods
  eza
  fastfetch
  fd
  ffmpeg
  firebase-cli
  fzf
  gh
  git
  git-lfs
  hyperfine
  jq
  lazydocker
  lazygit
  livekit-cli
  mise
  mkcert
  mole
  neovim
  nginx
  pandoc
  pi-coding-agent
  playwright-cli
  rea
  ripgrep
  rizin
  shellcheck
  starship
  swift-format
  tree
  tree-sitter-cli
  vapor
  watchman
  yazi
  yt-dlp
  zoxide
  wget
)
echo "🍺 Installing brew packages..."
brew install "${PACKAGES[@]}"

echo "🐙 Installing GitHub CLI extensions..."
gh extension install --force dlvhdr/gh-dash
gh extension install --force github/gh-stack

CASKS=(
  android-cli
  antigravity-cli
  appcleaner
  blender
  bruno
  chatgpt
  claude
  claude-code@latest
  codex
  datagrip
  font-fira-code-nerd-font
  google-chrome
  ghostty@tip
  godot
  hopper-disassembler
  iina
  ngrok
  netnewswire
  openusage
  orbstack
  proxyman
  sketch
  t3-code@nightly
  tablepro
  tailscale-app
  tcp-viewer
  tower
  visual-studio-code
  xcodes
  xcodes-app
)

echo "🍺 Installing cask apps..."
FAILED_CASKS=()

# Install casks individually so one broken download does not block the rest.
for cask in "${CASKS[@]}"; do
  # `--adopt` lets Homebrew take ownership of apps already present in
  # /Applications instead of failing with "there is already an App" conflicts.
  if ! brew install --cask --adopt "$cask"; then
    echo "⚠️ Failed to install cask: $cask"
    FAILED_CASKS+=("$cask")
  fi
done

echo "🧼 Cleaning up..."
brew cleanup -s

if (( ${#FAILED_CASKS[@]} > 0 )); then
  echo "❌ Some casks failed to install:"
  printf ' - %s\n' "${FAILED_CASKS[@]}"
  exit 1
fi

echo "🎉 Setup complete!"
