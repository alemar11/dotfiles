# AGENTS.md

Guidance for coding agents working in this repository.

## Quick rules
- Apple Silicon only (M1/M2/M3+). Do not assume Intel support.
- Default clone path is `~/Developer/dotfiles`. Keep paths relative or update all references together.
- Do not run host-modifying scripts (`macos/install.sh`, `macos/defaults.sh`, `macos/brew.sh`) unless explicitly requested—they change system settings and install software.
- Do not edit `macos/defaults.sh` without explicit user approval for each individual change and each new key/value proposal.
- For dotfiles maintenance/update tasks, use the relevant specialized skill directly.
- Manage symlinks via `./dotfiles.sh` rather than ad hoc commands.
- When a binary is no longer installed or managed by this repository, remove its associated configuration files and `DOTFILES` entries in the same change; tracked configs must correspond to software still handled here.
- Keep edits macOS/zsh-friendly and avoid introducing secrets or machine-specific values.

## Core components

### Main installation
- `dotfiles.sh` symlinks repo files into the home directory and manages install/remove/clean flows.

### macOS setup
- `macos/install.sh` runs `brew.sh`, `mise.sh`, and `defaults.sh`, then optionally `./dotfiles.sh install` and `macos/xcode/copy.sh` (prompted, default no; `--link-dotfiles` / `--copy-xcode` opt in without prompting). A failing step does not stop later steps; failures are summarized and the script exits 1.
- `macos/brew.sh` installs Homebrew packages and casks (includes `shellcheck`).
- For Homebrew list additions, do not add a generic tap list; use default Homebrew package/cask names when they resolve from default taps, and use fully qualified third-party tokens only after verifying Homebrew can resolve them without a separate tap step.
- `macos/defaults.sh` applies macOS preferences.
- Defaults drift/audit is skill-managed via `$dotfiles-defaults-sync`.
- Defaults cache lives in `.cache/dotfiles-defaults-sync/`.
- Swift completion refresh is skill-managed via `$dotfiles-swift-completion-update`.
- Swift completion cache lives in `.cache/dotfiles-swift-completion-update/`.

### Xcode configuration
- `macos/xcode/copy.sh` copies keybindings and breakpoints to Xcode `UserData`.
- Contains custom keybindings and breakpoints.

### Shell configuration
- `zshrc` sources all `zsh/*.zsh` files.
- `zsh/` contains modular configuration:
  - `aliases.zsh` - shell aliases (`vim` → `nvim`; `ls`/`l`/`ll`/`lt` use `eza`)
  - `colors.zsh` - Starship-aligned `LS_COLORS` / `EZA_COLORS`
  - `completion.zsh` - completion settings
  - `history.zsh` - history options
  - `mise.zsh` - mise activation when installed
  - `options.zsh` - zsh options
  - `prompt.zsh` - Starship bootstrap for the shell prompt
  - `window.zsh` - terminal window title helpers
  - `xcode.zsh` - Xcode functions
  - `zoxide.zsh` - zoxide init when installed
  - `functions/` - autoloaded zsh functions
  - `completions/` - extra completion scripts
- `starship.toml` defines the prompt layout and custom modules, and is linked to `~/.config/starship.toml`.

### Other configurations
- `gitconfig` - Git configuration
- `gitignore_global` - global gitignore patterns
- `nvim/` - Neovim 0.12+ Lua config using built-in `vim.pack` with nvim-lspconfig, Mason, nvim-treesitter, mini.nvim, and friendly-snippets; individual plugin configs live under `nvim/lua/plugins/`, with mini.nvim modules under `mini/`, linked with `./dotfiles.sh install nvim`
- `lldbinit`, `lldbinit-Xcode` - LLDB debugger configuration
- `rex/` - Rex Lua config (`init.lua`, `lazygit-click.lua`), linked to `~/.config/rex` with `./dotfiles.sh install rex`; Rex has no Homebrew cask and is installed manually, a documented exception to the tracked-config rule

## Common commands

### Initial setup
```bash
./dotfiles.sh install       # Install all dotfiles (symlinks)
./macos/install.sh          # macOS setup (from repo root; run only when asked)
./macos/xcode/copy.sh       # Copy Xcode configuration
```

### Managing dotfiles
```bash
./dotfiles.sh remove --yes  # Remove all symlinks (confirmation or --yes required)
./dotfiles.sh clean --yes   # Clean broken symlinks
```

## Architecture notes
- Uses symlinks to map repo files to expected home directory locations.
- `dotfiles.sh` manages symlinks via the `DOTFILES` array.
- Repository skills live in `.agents/skills/`; `.claude/skills` is a symlink to it so Claude Code discovers the same skills.
- `zshrc` derives `DOTFILES` from the `~/.zshrc` symlink target, with fallback to `~/Developer/dotfiles`.

## Maintenance notes
- For terminal theming in this repo, Starship's palette is the source of truth; keep Ghostty's ANSI palette, any custom Neovim theme, `eza`/`LS_COLORS`/`EZA_COLORS`, and custom prompt helpers aligned to it rather than the reverse.
