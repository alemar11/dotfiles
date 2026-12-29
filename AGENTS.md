# AGENTS.md

Guidance for coding agents working in this repository.

## Quick rules
- Apple Silicon only (M1/M2/M3+). Do not assume Intel support.
- Default clone path is `~/Developer/dotfiles`. Keep paths relative or update all references together.
- Do not run `./bootstrap.sh`, `mise bootstrap`, or `mise dot apply`/`unapply` without `--dry-run` unless explicitly requested—they change system settings and install software. `mise bootstrap status` and `--dry-run` are safe.
- Do not edit the macOS preferences in `mise.toml` without explicit user approval for each individual change and each new key/value proposal.
- Write all code comments in English.
- Manage symlinks via `[dotfiles]` in `mise.toml` rather than ad hoc commands.
- When a binary is no longer installed or managed by this repository, remove its associated configuration files and `[dotfiles]` entries in the same change; tracked configs must correspond to software still handled here.
- Keep edits macOS/zsh-friendly and avoid introducing secrets or machine-specific values.

## Core components

### Machine setup
- `mise.toml` declares the whole setup for `mise bootstrap`: Homebrew packages and casks, symlinks, macOS preferences, and hooks. It applies only from the repository root.
- `mise/config.toml` is the global mise config and lists development tools only. Keep machine setup out of it, or it would apply when bootstrapping any other project.
- `bootstrap.sh` installs Homebrew and `mise` when missing, installs third-party tap formulae with Homebrew, then runs `mise bootstrap` with the given arguments. Packages run separately, so a failed one does not block the rest.
- `app-store.md` lists the Mac App Store apps. When asked to install them, find the missing ones with the command in that file, open each page with `open "macappstore://apps.apple.com/app/id<ID>"`, and, if you can control the screen, press the download or "Get" button yourself; otherwise ask the user to press it. Install only listed apps, never buy a paid app or subscription, and leave sign-in, passwords, and Touch ID to the user. Do not use `mas`: it can hang on macOS 27.4.
- Homebrew stays installed for upgrades (`bu`); `homebrew_metadata = true` hands casks to it.
- Use default Homebrew package/cask names when they resolve from default taps, and fully qualified names (`brew:owner/tap/formula`) for third-party taps.
- Document each preference in `mise.toml` next to its key. Include the intended value and the settings path when available.
- Hooks run on every bootstrap: keep them safe to repeat, and do not let an optional step fail the run.

### Swift completion

After updating Swift, work from the repository root.

1. Compare the first line of `swift --version` with `.cache/dotfiles-swift-completion-update/last-swift-version.txt`. If they match and `zsh/completions/_swift` exists, skip regeneration unless explicitly requested.
2. If the version changed, either file is missing, or a refresh was explicitly requested, run `swift package completion-tool generate-zsh-script` and redirect its output to a temporary file. Replace `zsh/completions/_swift` only if the command succeeds and the output is nonempty. Remove the temporary file on failure.
3. After replacing the completion, create the cache directory if needed. Save the first line of `swift --version` to `last-swift-version.txt` and the output of `date -u '+%Y-%m-%dT%H:%M:%SZ'` to `last-generated-at.txt` in that directory.

### Xcode configuration
- `xcode/` holds custom keybindings and breakpoints, which mise copies to Xcode `UserData`. Xcode rewrites these files, so bring changes made in Xcode back here. Keep breakpoints disabled by default and drop generated `<Location>` entries.
- `xcode/behaviors/open-terminal.sh` is run by an Xcode Behavior to open the project folder in Rex.

### Shell configuration
- `zshrc` sources all `zsh/*.zsh` files.
- `zsh/` contains modular configuration:
  - `aliases.zsh` - shell aliases (`ls`/`l`/`ll`/`lt` use `eza`)
  - `colors.zsh` - Starship-aligned `LS_COLORS` / `EZA_COLORS`
  - `completion.zsh` - completion settings
  - `history.zsh` - history options
  - `mise.zsh` - mise activation when installed
  - `options.zsh` - zsh options
  - `prompt.zsh` - Starship bootstrap for the shell prompt
  - `xcode.zsh` - Xcode functions
  - `zoxide.zsh` - zoxide init when installed
  - `functions/` - autoloaded zsh functions
  - `completions/` - extra completion scripts
- `starship.toml` defines the prompt layout and custom modules, and is linked to `~/.config/starship.toml`.

### Other configurations
- `gitconfig` - Git configuration
- `gitignore_global` - global gitignore patterns
- `lldbinit`, `lldbinit-Xcode` - LLDB debugger configuration
- `rex/` - Rex Lua config (`init.lua`), linked to `~/.config/rex`; Rex has no Homebrew cask and is installed manually, a documented exception to the tracked-config rule

## Common commands

```bash
./bootstrap.sh              # Set up a new Mac (run only when asked)
mise bootstrap status       # Compare this Mac with mise.toml
./bootstrap.sh --dry-run    # Preview every change
```

## Architecture notes
- Uses symlinks to map repo files to expected home directory locations.
- mise manages symlinks via `[dotfiles]` in `mise.toml`.
- `zshrc` derives `DOTFILES` from the `~/.zshrc` symlink target, with fallback to `~/Developer/dotfiles`.

## Maintenance notes
- For terminal theming in this repo, Starship's palette is the source of truth; keep Ghostty's ANSI palette, `eza`/`LS_COLORS`/`EZA_COLORS`, and custom prompt helpers aligned to it rather than the reverse.
