# Reload zsh and rebuild completion metadata
alias reload='rm -f "${ZDOTDIR:-$HOME}/.zcompdump" && exec zsh -l'

# cd
alias ..='cd ..'

# Listing and display aliases for interactive shells
if [[ -o interactive ]]; then
  alias ls=eza
  alias l=ls
  alias ll='ls -la'
  alias lt='ls -s modified'
  alias cat=bat
fi

alias vim='nvim'
alias cpwd='pwd | pbcopy' #copy working directory
alias cpdir=cpwd

#Processes
alias tu='top -o cpu' # processes sorted by CPU
alias tm='top -o vsize' # processes sorted by Memory

# Git
alias g='git'
alias ga='git add .'
alias gb='git branch -a'
alias gc='git commit -v'
alias gca="git commit -v -a"
alias gcb='git checkout -b'
alias gd='git branch -d'
alias gD='git branch -D'
alias gf='git fetch'
alias gl='git log --graph --decorate --all'
alias gm="git mergetool"
alias gp='git push'
alias gs='git status'
alias gwip='git add -A && git commit --no-verify -m "--wip-- [skip ci]"'

# Lazygit and Lazydocker
alias lzd='lazydocker'

# Codex
alias cx='codex --yolo'

# Claude Code
alias ccx='claude --dangerously-skip-permissions'

alias ff='fastfetch'

# Simulators

## Directory
alias sim='cd ~/Library/Developer/CoreSimulator'

## List
alias sim-list='xcrun simctl list --json'

# Recursively delete `.DS_Store` files
alias cleanup="find . -name '*.DS_Store' -type f -ls -delete"

# macOS
alias o='open .'
alias speedtest='networkquality'

# Python is managed globally by mise.
alias py='python'

## SSH
alias ssha='find ~/.ssh/ -type f -exec grep -l "PRIVATE" {} \; | xargs ssh-add &> /dev/null'

# Update commands
alias sysup='sudo softwareupdate -i -a'

# Homebrew
# Casks installed once by macos/brew.sh and then updated manually or in-app.
BU_SKIP_CASKS=(ghostty@tip hopper-disassembler t3-code@nightly)

bu() {
  echo "⬆️ Updating Homebrew and upgrading packages..."
  brew update &&
    brew upgrade --formula --yes || return

  local -a casks=(${(f)"$(brew outdated --cask --quiet)"})
  casks=(${casks:|BU_SKIP_CASKS})
  if (( ${#casks} )); then
    brew upgrade --cask --yes "${casks[@]}" || return
  fi

  brew cleanup
}

# mise
mu() {
  echo "⬆️ Updating mise-managed tools..."
  mise install &&
    mise upgrade --yes
}

# GitHub CLI extensions
alias ghd='gh dash'
alias ghu='gh extension upgrade --all'

# Update Homebrew, mise-managed tools, and GitHub CLI extensions.
alias u='bu && mu && ghu'

# npm
alias nu='echo "⬆️ Updating global packages (including npm)..." && npm update -g && npm install -g npm'

# Caffeinate
alias caffe='caffeinate'

# JSON::PP
alias jsonpp='json_pp -json_opt pretty,utf8'
