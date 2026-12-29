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

# Trust the whole personal tap; installing a fully qualified formula adds it automatically.
echo "🔐 Trusting alemar11/tap..."
brew trust alemar11/tap

PACKAGES=(
  alemar11/tap/mangapy
  aria2
  asc
  bat
  blacktop/tap/ipsw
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
  hyperfine
  jq
  lazygit
  livekit-cli
  mactop
  mas
  mattt/tap/mdexclude
  mise
  mole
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
  watchman
  yazi
  yt-dlp
  zoxide
  wget
  xcodes
)
echo "🍺 Installing brew packages..."
brew install "${PACKAGES[@]}"

echo "🐙 Installing GitHub CLI extensions..."
gh extension install --force dlvhdr/gh-dash
gh extension install --force github/gh-pr-artifact
gh extension install --force github/gh-stack

CASKS=(
  android-cli
  appcleaner
  blender
  bruno
  font-fira-code-nerd-font
  google-chrome
  godot
  hopper-disassembler
  iina
  kiri
  ngrok
  openusage
  proxyman
  sf-symbols
  sketch
  tablepro
  tailscale-app
  tcp-viewer
  tower
  visual-studio-code
  xcodes-app
)

echo "🍺 Installing cask apps..."
FAILED_APPS=()

# Install casks individually so one broken download does not block the rest.
for cask in "${CASKS[@]}"; do
  # `--adopt` lets Homebrew take ownership of apps already present in
  # /Applications instead of failing with "there is already an App" conflicts.
  if ! brew install --cask --adopt "$cask"; then
    echo "⚠️ Failed to install cask: $cask"
    FAILED_APPS+=("$cask")
  fi
done

APP_STORE_IDS=(
  937984704  # Amphetamine
  1388020431 # DevCleaner
  1355679052 # Dropover
  732710998  # Enpass
  1433648537 # Passepartout
  1153157709 # Speedtest
  747648890  # Telegram
  899247664  # TestFlight
  425424353  # The Unarchiver
  1450874784 # Transporter
  310633997  # WhatsApp
)

echo "📦 Installing Mac App Store apps..."
# Let mas skip installed apps and continue after individual download failures.
for app_id in "${APP_STORE_IDS[@]}"; do
  if ! sudo "$(command -v mas)" install "$app_id"; then
    echo "⚠️ Failed to install App Store ID: $app_id"
    FAILED_APPS+=("App Store ID $app_id")
  fi
done

echo "🧼 Cleaning up..."
brew cleanup -s

if (( ${#FAILED_APPS[@]} > 0 )); then
  echo "❌ Some apps failed to install:"
  printf ' - %s\n' "${FAILED_APPS[@]}"
  exit 1
fi

echo "🎉 Setup complete!"
