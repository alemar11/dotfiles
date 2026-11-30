#!/bin/bash

# Exit on error, undefined variables, and pipe failures
set -euo pipefail

usage() {
  echo "Usage: $0 [--link-dotfiles] [--copy-xcode]"
  echo
  echo "Optional steps run only when chosen: pass a flag, or answer the prompt."
  echo "Without a terminal and without flags, optional steps are skipped."
  echo "  --link-dotfiles  - Run './dotfiles.sh install' to symlink the dotfiles"
  echo "  --copy-xcode     - Run './macos/xcode/copy.sh' to copy Xcode key bindings and breakpoints"
}

link_dotfiles=false
copy_xcode=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --link-dotfiles) link_dotfiles=true ;;
    --copy-xcode) copy_xcode=true ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

if [ ! -d macos ]; then
  echo "Must be run from root of dotfiles"
  exit 1
fi

# Ask a yes/no question, defaulting to no. Returns 1 without a terminal.
confirm() {
  local answer
  [[ -t 0 ]] || return 1
  read -r -p "$1 [y/N] " answer || return 1
  [[ "$answer" =~ ^[Yy]([Ee][Ss])?$ ]]
}

echo "Installing software"
bash "./macos/brew.sh"
bash "./macos/mise.sh"
echo "Done."

echo "Configuring macOS defaults."
bash "./macos/defaults.sh"
echo "Done. Note that some of these changes require a logout/restart to take effect."

if [[ "$link_dotfiles" == true ]] || confirm "Symlink dotfiles into your home directory (./dotfiles.sh install)?"; then
  ./dotfiles.sh install
else
  echo "Skipped dotfiles symlinks. Run './dotfiles.sh install' later if needed."
fi

if [[ "$copy_xcode" == true ]] || confirm "Copy Xcode key bindings and breakpoints (./macos/xcode/copy.sh)?"; then
  bash "./macos/xcode/copy.sh"
else
  echo "Skipped Xcode configuration. Run './macos/xcode/copy.sh' later if needed."
fi
