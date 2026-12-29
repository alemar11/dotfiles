# AGENTS.md

Guidance for coding agents working in this repository.

This repository sets up its owner's Macs. The scripts and `mise.toml` do the work;
an agent runs them, handles what they cannot do, and verifies the result.

- **Asked to set up or repair a Mac:** follow [Set up a Mac](#set-up-a-mac).
- **Asked to add, remove, or change something:** follow [Change the setup](#change-the-setup).

## Quick rules
- Apple Silicon only (M1/M2/M3+). Do not assume Intel support.
- Default clone path is `~/Developer/dotfiles`. Keep paths relative or update all references together.
- Do not run `./bootstrap.sh`, `mise bootstrap`, or `mise dot apply`/`unapply` without `--dry-run` unless explicitly requested—they change system settings and install software. A request to set up this Mac counts as that request. `mise bootstrap status` and `--dry-run` are safe.
- Do not edit the macOS preferences in `mise.toml` without explicit user approval for each individual change and each new key/value proposal.
- Never ask for a password, token, or passphrase in chat, and never store one in this repository.
- Write all code comments in English.
- Manage symlinks via `[dotfiles]` in `mise.toml` rather than ad hoc commands.
- When a binary is no longer installed or managed by this repository, remove its associated configuration files and `[dotfiles]` entries in the same change; tracked configs must correspond to software still handled here.
- Keep edits macOS/zsh-friendly and avoid introducing secrets or machine-specific values.

## Where things are

| File | Role |
|---|---|
| `bootstrap.sh` | Entry point. Installs Homebrew, `mise`, and the third-party tap formulae, then runs `mise bootstrap`. Safe to run again. |
| `mise.toml` | The whole setup: Homebrew packages and casks, symlinks, Xcode files, macOS preferences, and hooks. Applies only from the repository root. |
| `mise/config.toml` | Global mise config with development tools only (Go, Node, Python...). |
| `app-store.md` | Mac App Store apps, with links and a command that lists the missing ones. |
| `README.md` | Short instructions for people. Keep technical details in this file. |

## Set up a Mac

Work through the steps in order. Every step can be repeated, so after an
interruption check the state and continue. Tell the user early which steps need
them: the administrator password, GitHub login, App Store login, and app permissions.

### 1. Check the starting point

```sh
uname -m                            # Must be arm64
xcode-select -p                     # Command Line Tools; if missing, run `xcode-select --install`
sudo -n true && echo "sudo ready"   # Usually fails: see step 2
```

If the repository is not cloned yet, clone it to `~/Developer/dotfiles` over HTTPS;
no login is needed. On a Mac already in use, run
`MISE_TRUSTED_CONFIG_PATHS="$PWD" mise bootstrap status` first (if `mise` is
installed) and tell the user which preferences would change.

### 2. Run the script

`./bootstrap.sh` needs an administrator password for Homebrew and for the
`sf-symbols` and `tailscale-app` casks. An agent shell usually cannot provide it,
and `sudo -v` in another terminal does not carry over. So:

- **If `sudo -n true` fails**, ask the user to run this in Terminal, and wait for them to finish:

  ```sh
  cd ~/Developer/dotfiles && ./bootstrap.sh --yes
  ```

- **If it works**, run `./bootstrap.sh --yes` yourself, in the background because it downloads many gigabytes.

`--yes` only skips mise's confirmations. The script continues after a failed
package and ends with a list of what failed and a nonzero exit code.

### 3. Fix what failed

Read the errors, fix the cause, and run the script again. Once Homebrew is
installed, you can do this without a password, except for the two casks above.

| Problem | What to do |
|---|---|
| A link conflicts with an existing file, such as a `~/.zshrc` written by another installer | mise stops at links, before preferences and tools. Read the file, show the user anything worth keeping, and with their approval run `mise dot apply --force --yes`, which keeps backups. Then run the script again. |
| One package fails in mise | Try `brew install <name>` or `brew install --cask <name>`; mise accepts packages installed by Homebrew. |
| Safari preferences fail | The app that runs the command needs Full Disk Access (System Settings > Privacy & Security). Ask the user to grant it, restart the app, and run the script again. |
| `/Volumes` is skipped | Optional: `sudo` would have asked for a password. The user can run `sudo chflags nohidden /Volumes`. |

### 4. Complete what the script does not cover

1. **GitHub:** have the user complete `gh auth login --git-protocol ssh --skip-ssh-key --web`, then run `./bootstrap.sh --yes` again to install the GitHub CLI extensions. `gitconfig` already uses `gh` for HTTPS credentials.
2. **SSH:** follow [SSH](#ssh), then switch the clone with `git remote set-url origin git@github.com:alemar11/dotfiles.git`.
3. **Yazi plugins:** run `ya pkg install`, which restores the versions locked in `yazi/package.toml`.
4. **App Store apps:** make sure the user is signed in to the App Store. Find the missing apps with the command in `app-store.md` and open each page with `open "macappstore://apps.apple.com/app/id<ID>"`. If you can control the screen, press the download or "Get" button yourself; otherwise ask the user to press it. Install only listed apps, never buy a paid app or subscription, and leave sign-in, passwords, and Touch ID to the user. Do not use `mas`: it can hang on macOS 27.4.
5. **Apps without a package:** [Rex](https://www.superlogical.com/rex) and [T3 Code](https://t3.codes). Claude Code, Codex, and Antigravity use their official installers in `~/.local/bin`, which T3 Code offers; do not add them to Homebrew or mise.
6. **Xcode:** the user installs it with the Xcodes app and their Apple Account, and opens it once. Then have them select `xcode/behaviors/open-terminal.sh` in Settings > Behaviors > Run. For shell completion, see [Swift completion](#swift-completion).
7. **Restart apps:** some preferences appear only after a restart. With the user's approval, run `killall Dock Finder SystemUIServer` and suggest logging out.

### 5. Verify

Run these from the repository root and report the real results, including anything
skipped or left to the user:

```sh
mise bootstrap status | grep -E ' (missing|differs|skipped|error)' # Expect no output
mise bootstrap status --missing >/dev/null; echo $?                # Expect 0
zsh -ic 'echo "$DOTFILES"; command -v node starship'               # Expect the clone path and two paths
gh extension list                                                  # gh-pr-artifact and gh-stack
ssh -T git@github.com                                              # Greets the user; its exit code is always 1
git status -sb                                                     # Expect a clean tree
```

Also run the command in `app-store.md`. A changed file in `git status` usually means
an app or installer wrote through a symlink: show the user the diff instead of
committing or discarding it.

## Change the setup

- **Add a package:** add `"brew:<name>"` or `"brew-cask:<name>"` to `mise.toml`, in alphabetical order. Use default Homebrew names when they resolve from default taps, and `brew:owner/tap/formula` for third-party taps; `bootstrap.sh` installs those with Homebrew, which taps and trusts them.
- **Remove a package:** delete its entry, uninstall it with `brew uninstall` if the user wants, and remove its configuration, aliases, and documentation. Deleting the entry alone does not uninstall it.
- **Add an App Store app:** add its name and link to `app-store.md`.
- **Add a development tool:** edit `mise/config.toml`. Keep machine setup out of it, or it would apply when bootstrapping any other project.
- **Add a dotfile:** add it to `[dotfiles]` in `mise.toml`. Use `copy` only for files that their app rewrites. Apply only links and copies with `mise dot apply`. Before deleting an entry, run `mise dot unapply <target>`.
- **Change a preference:** get approval first. Document it next to its key with the intended value and the settings path when available. Read the current value with `defaults read <domain> <key>`.
- **Change a hook:** hooks run on every bootstrap, so keep them safe to repeat, and do not let an optional step fail the run.
- **Upgrades:** `bu` (Homebrew), `mu` (mise tools), `ghu` (GitHub CLI extensions), or `u` for all. Homebrew upgrades casks installed by mise because of `homebrew_metadata = true`.

Check every change with `./bootstrap.sh --dry-run` and `mise bootstrap status`, and
run `shellcheck bootstrap.sh` when you edit the script. Keep README.md and this
file in step with the change.

## Component notes

### SSH
Nothing in this repository creates `~/.ssh/config`. Without it, `git push` over SSH
can fail with `Permission denied (publickey)` even when the key is registered on
GitHub, because SSH cannot unlock the private key. This mostly affects sessions that
cannot ask for the passphrase, such as coding agents, and shows up as no identities in
`ssh-add -l`.

1. Ask the user whether to restore an existing key or [create a new one](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent) and add it to GitHub.
2. Add this to `~/.ssh/config` without replacing existing content, and run `chmod 600 ~/.ssh/config`:

   ```
   Host github.com
     UseKeychain yes
     AddKeysToAgent yes
     IdentityFile ~/.ssh/id_ed25519
   ```

3. The user runs this in a terminal and types the passphrase, which macOS keeps in the keychain:

   ```sh
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519
   ```

4. Check with `ssh -T git@github.com`.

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
- `starship.toml` defines the prompt layout and custom modules; `prompt.zsh` only starts Starship.

### Other configurations
- `gitconfig` - Git configuration
- `gitignore_global` - global gitignore patterns
- `lldbinit`, `lldbinit-Xcode` - LLDB debugger configuration
- `ghostty/`, `fastfetch/`, `bat/`, `mactop/` - app configuration, linked as listed in `mise.toml`
- `yazi/` - Yazi config with the official [Git plugin](https://github.com/yazi-rs/plugins/tree/main/git.yazi). Plugins are ignored by Git and locked in `yazi/package.toml`; `ya pkg upgrade` updates them, so review the manifest diff. Restart Yazi afterwards.
- `rex/` - Rex Lua config (`init.lua`): a floating lazygit for the current directory (`cmd+g`) and clear terminal (`cmd+r`). Rex keeps themes, fonts, and sidebar settings in macOS defaults, which are not tracked. Rex has no Homebrew cask and is installed manually, a documented exception to the tracked-config rule

## Architecture notes
- Uses symlinks to map repo files to expected home directory locations.
- `zshrc` derives `DOTFILES` from the `~/.zshrc` symlink target, with fallback to `~/Developer/dotfiles`, and adds `$DOTFILES/bin` to `PATH`. The repository can therefore live elsewhere as long as `~/.zshrc` is linked.

## Maintenance notes
- For terminal theming in this repo, Starship's palette is the source of truth; keep Ghostty's ANSI palette, `eza`/`LS_COLORS`/`EZA_COLORS`, and custom prompt helpers aligned to it rather than the reverse.
