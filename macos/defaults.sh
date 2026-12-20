#!/bin/bash

# Exit on error, undefined variables, and pipe failures
set -euo pipefail

SAFARI_ACCESS_HINT_SHOWN=false

safari_defaults_write() {
  local key="$1"
  shift

  local err
  if err="$(defaults write com.apple.Safari "$key" "$@" 2>&1)"; then
    return 0
  fi

  if [[ "$err" == *"Could not write domain"*com.apple.Safari* ]]; then
    if [[ "$SAFARI_ACCESS_HINT_SHOWN" == "false" ]]; then
      echo "⚠️ Safari preferences are not writable from this shell."
      echo "   Suggestions:"
      echo "   1) Run this script as your regular user (not sudo/root)."
      echo "   2) Grant Full Disk Access to your terminal app."
      echo "   3) Open Safari once, then quit it and rerun."
      SAFARI_ACCESS_HINT_SHOWN=true
    fi
    echo "⚠️ Skipping Safari key '$key'."
    return 0
  fi

  echo "error: failed to write Safari key '$key'" >&2
  echo "$err" >&2
  return 1
}

# Credits:
# https://github.com/bramus/freshinstall/blob/master/steps/1.macos-settings.sh
# https://github.com/keith/dotfiles/blob/master/osx/defaults.sh
# https://github.com/herrbischoff/awesome-macos-command-line
# https://github.com/ctreffs/xcode-defaults
# https://macos-defaults.com/xcode/showbuildoperationduration.html

# Some preferences require Full Disk Access for the terminal app.
# Inspect a saved value with `defaults read DOMAIN KEY`.

### Preparation

# Quit System Settings so it cannot overwrite these changes.
osascript -e 'tell application "System Settings" to quit' 2>/dev/null \
  || osascript -e 'tell application "System Preferences" to quit' 2>/dev/null \
  || true

### General Preferences

# System Settings → Menu Bar → Battery → Battery Options → Show Percentage — On
defaults write com.apple.menuextra.battery ShowPercent -bool true
# System Settings → Appearance → Dark
defaults write NSGlobalDomain AppleInterfaceStyle -string "Dark"
# Repeat held keys instead of opening the accent menu.
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
# System Settings → Appearance → Liquid Glass — set the tint amount to 0.5 (macOS 27+).
defaults write NSGlobalDomain NSGlassTintAmount -float 0.5

### Finder

# Show hidden files by default. Toggle visibility with Command-Shift-Period.
defaults write com.apple.finder AppleShowAllFiles -bool true
# Finder → Settings → Advanced → Show all filename extensions — On
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
# Finder → View → Show Path Bar
defaults write com.apple.finder ShowPathbar -bool true
# Finder → Settings → General → Show these items on the desktop → Hard disks — Off
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
# Use Columns as the default view (Finder → View → as Columns).
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"
# Finder → Settings → General → New Finder windows show → Desktop
defaults write com.apple.finder NewWindowTarget -string "PfDe"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/Desktop/"
# Finder → Settings → Advanced → Show warning before changing an extension — Off
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true
# Show the ~/Library folder
chflags nohidden ~/Library
# Show the /Volumes folder
if [[ $EUID -eq 0 ]]; then
  chflags nohidden /Volumes
elif sudo -n true 2>/dev/null; then
  sudo chflags nohidden /Volumes
else
  echo "⚠️ Skipping /Volumes visibility change (sudo requires password)."
fi

### System Settings → Mouse and Trackpad
# Mouse → Point & Click → Tracking speed — 1.2
defaults write -g com.apple.mouse.scaling 1.2
# Trackpad → Point & Click → Tracking speed — 1.2
defaults write -g com.apple.trackpad.scaling 1.2
# Trackpad → Point & Click → Tap to click — On for built-in and Bluetooth trackpads
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
# Mouse → Natural scrolling — Off (shared with Trackpad → Scroll & Zoom)
defaults write -g com.apple.swipescrolldirection -bool false
# Mouse → Point & Click → Secondary click → Click Right Side
defaults write com.apple.driver.AppleBluetoothMultitouch.mouse MouseButtonMode TwoButton

### Safari & WebKit

# Safari → Settings → Advanced → Show full website address — On
safari_defaults_write ShowFullURLInSmartSearchField -bool true
# Safari → Settings → General → Homepage — about:blank
safari_defaults_write HomePage -string "about:blank"
# Safari → Settings → Advanced → Show features for web developers — On
safari_defaults_write IncludeDevelopMenu -bool true
safari_defaults_write WebKitDeveloperExtrasEnabledPreferenceKey -bool true
safari_defaults_write com.apple.Safari.ContentPageGroupIdentifier.WebKit2DeveloperExtrasEnabled -bool true

### Xcode → Settings

# Text Editing → Indentation — set tab width and indent width to 2 spaces.
defaults write com.apple.dt.Xcode DVTTextIndentTabWidth -int 2
defaults write com.apple.dt.Xcode DVTTextIndentWidth -int 2
# Text Editing → Display — place the page guide at column 120.
defaults write com.apple.dt.Xcode DVTTextPageGuideLocation -int 120
# Show the elapsed build time in the activity viewer.
defaults write com.apple.dt.Xcode ShowBuildOperationDuration -bool true
# Text Editing → Editing — trim trailing whitespace.
defaults write com.apple.dt.Xcode DVTTextEditorTrimTrailingWhitespace -bool true
# Text Editing → Editing — include whitespace-only lines when trimming.
defaults write com.apple.dt.Xcode DVTTextEditorTrimWhitespaceOnlyLines -bool true
# Text Editing → Display → Line numbers — On
defaults write com.apple.dt.Xcode DVTTextShowLineNumbers -bool true
# Text Editing → Editing → Vim key bindings — On
defaults write com.apple.dt.Xcode KeyBindingsMode -string "Vi"
# Text Editing → Display — show all scope guides.
defaults write com.apple.dt.Xcode DVTTextScopeGuidesDisplayStyle -string "All"
# Themes — use Default (Light) and Default (Dark) for the corresponding appearances.
defaults write com.apple.dt.Xcode XCFontAndColorCurrentTheme -string "Default (Light).xccolortheme"
defaults write com.apple.dt.Xcode XCFontAndColorCurrentDarkTheme -string "Default (Dark).xccolortheme"
# Prevent CoreSimulator from creating the default set of simulated devices.
defaults write com.apple.CoreSimulator EnableDefaultSetCreation -bool false

### System Settings → Desktop & Dock → Dock

# Size — 36
defaults write com.apple.dock tilesize -int 36
# Magnification — On, up to 72
defaults write com.apple.dock largesize -int 72
defaults write com.apple.dock magnification -bool true
# Position on screen → Bottom
defaults write com.apple.dock orientation -string "bottom"
# Automatically hide and show the Dock — On
defaults write com.apple.dock autohide -bool true
# Show indicators for open applications — On
defaults write com.apple.dock show-process-indicators -bool true
# Make Dock icons of hidden applications translucent
defaults write com.apple.dock showhidden -bool true
# Show suggested and recent apps in Dock — Off
defaults write com.apple.dock show-recents -bool false

### System Settings → Desktop & Dock → Windows

# Tiled windows have margins — Off
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

### System Settings → Desktop & Dock → Mission Control

# Group windows by application — On
defaults write com.apple.dock "expose-group-apps" -bool true

# System Settings → Desktop & Dock → Hot Corners (no modifier keys required)
# Bottom left → Put Display to Sleep
defaults write com.apple.dock wvous-bl-corner -int 10
defaults write com.apple.dock wvous-bl-modifier -int 0
# Bottom right → Quick Note
defaults write com.apple.dock wvous-br-corner -int 14
defaults write com.apple.dock wvous-br-modifier -int 0

### System Settings → Desktop & Dock → Desktop & Stage Manager
# https://gist.github.com/GreyAsteroid/c73028e447d716b02063b0870c12c6be

# Stage Manager — Off
defaults write com.apple.WindowManager GloballyEnabled -bool false
# Keep recent apps visible when Stage Manager is enabled.
defaults write com.apple.WindowManager AutoHide -bool false
# Show Desktop → Always by Clicking Wallpaper
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool true
# Show Items → On Desktop — On
defaults write com.apple.WindowManager StandardHideDesktopIcons -bool false

### TextEdit

# Start TextEdit with a blank document instead of the default file picker
defaults write com.apple.TextEdit NSShowAppCentricOpenPanelInsteadOfUntitledFile -bool false

### Crash reports

# Request notifications for crash reports instead of modal alerts.
defaults write com.apple.CrashReporter UseUNC -int 1
