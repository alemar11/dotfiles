# Resolve the repository from the ~/.zshrc symlink.
() {
  local link="$HOME/.zshrc"
  if [[ -L $link ]]; then
    DOTFILES=${link:A:h}
  fi
}
export DOTFILES="${DOTFILES:-$HOME/Developer/dotfiles}"

# Set up command and function lookup before modules probe installed tools.
typeset -U path fpath
export ANDROID_HOME="$HOME/Library/Android/sdk"
path=("$DOTFILES/bin" /opt/homebrew/bin $path
      "$ANDROID_HOME/emulator" "$ANDROID_HOME/platform-tools")
if [[ -d $HOME/bin ]]; then
  path=("$HOME/bin" $path)
fi
path=("$HOME/.local/bin" $path)
# Kiri provides the docker CLI.
if [[ -d $HOME/.kiri/bin ]]; then
  path+=("$HOME/.kiri/bin")
fi

fpath=("$HOME/.zsh/functions" $fpath)
() {
  local -a targets=(~/.zsh/functions/*(N:t))
  if (( ${#targets} )); then
    autoload -Uz "${targets[@]}"
  fi
}

cdpath=("$HOME/Developer" "$HOME/Documents")

# Report CPU usage for commands running longer than 10 seconds.
REPORTTIME=10

for dotfiles_module in ~/.zsh/*.zsh(N); do
  source "$dotfiles_module"
done
unset dotfiles_module

# Rex supports the kitty graphics protocol, but Claude Code doesn't detect it.
if [[ $TERM_PROGRAM == rex ]]; then
  export CLAUDE_CODE_FORCE_TERMINAL_IMAGES=1
fi
