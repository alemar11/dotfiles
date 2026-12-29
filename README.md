# Dotfiles

Setup for my Macs, declared in [mise.toml](mise.toml) and applied with
[`mise bootstrap`](https://mise.jdx.dev/bootstrap.html): Homebrew packages,
dotfile links, macOS preferences, Xcode files, and GitHub CLI extensions.

These dotfiles are intended for Apple Silicon Macs only (M1/M2/M3 and newer). They are not supported on Intel-based Macs.

## Set up a new Mac

1. Clone the repository and run the setup:

   ```sh
   git clone https://github.com/alemar11/dotfiles.git ~/Developer/dotfiles
   cd ~/Developer/dotfiles
   ./bootstrap.sh
   ```

   [bootstrap.sh](bootstrap.sh) installs Homebrew and `mise` when they are missing, installs the formulae from third-party taps with Homebrew, trusts this repository's mise configuration, and runs `mise bootstrap`. If a package fails, it continues with the rest and lists the errors at the end; run it again after fixing them. The installers may ask for an administrator password.
2. Run `gh auth login`, then `./bootstrap.sh` again to install the GitHub CLI extensions.
3. Sign in to the App Store and install the apps listed in [app-store.md](app-store.md), by hand or by asking a coding agent to open the pages of the missing ones.
4. Complete [Setup SSH](#setup-ssh): nothing here creates `~/.ssh/config`, and without it `git push` can fail.
5. In Xcode > Settings > Behaviors, set the "Run" script of the behavior that opens the terminal to [xcode/behaviors/open-terminal.sh](xcode/behaviors/open-terminal.sh).
6. Install [Rex](#rex) and T3 Code by hand. Claude Code, Codex and Antigravity CLIs are not installed here: T3 Code offers their official installers, which use `~/.local/bin`.

On a Mac that is already in use, mise stops instead of replacing existing files.
Move them away, or pass `--force-dotfiles` to replace them and keep backups.

## Everyday use

Run these from the repository root:

```sh
mise bootstrap status        # Compare this Mac with mise.toml
./bootstrap.sh --dry-run     # Preview every change
./bootstrap.sh               # Apply everything
mise dot apply               # Only links and Xcode files
mise dot unapply             # Remove the links and unmodified Xcode files
```

- `./bootstrap.sh` is safe to run again: it skips what is already in place. Prefer it to plain `mise bootstrap`, which stops at the first package that fails.
- It overwrites preferences changed in System Settings and Xcode files changed in Xcode. Copy the changes you want to keep into this repository first.
- Safari preferences need Full Disk Access for the terminal app.
- Unhiding `/Volumes` needs `sudo`: it runs only when sudo credentials are already cached (run `sudo -v` first) and is skipped with a warning otherwise.
- Installed packages are upgraded with the shell commands `bu` (Homebrew), `mu` (mise tools), and `ghu` (GitHub CLI extensions), or `u` for all of them.
- Deleting a package from `mise.toml` does not uninstall it. Use `brew uninstall`.

Development tools are listed in [mise/config.toml](mise/config.toml), the global mise configuration.

---

## Repository Location and DOTFILES Resolution

- Recommended clone path: `~/Developer/dotfiles`.
- During installation, mise creates a symlink from the repo’s `zshrc` to `~/.zshrc`. The shell configuration then derives the repository path via that symlink and exports it as `DOTFILES`.
  - In other words, `DOTFILES` resolves automatically as “the directory containing the file that `~/.zshrc` links to”, so the repository can live anywhere as long as `~/.zshrc` is linked by `mise dot apply`.
  - If you choose not to symlink `~/.zshrc`, set `DOTFILES` manually in your environment to the repo root so custom scripts on your `PATH` (e.g., `bin/*`) are available: `export DOTFILES=~/Developer/dotfiles && export PATH="$DOTFILES/bin:$PATH"`.
- Fastfetch configuration is managed through the `fastfetch/` folder, linked to `~/.config/fastfetch`.
- Ghostty configuration is managed through `ghostty/config.ghostty`, linked to `~/.config/ghostty/config.ghostty`.
- Prompt configuration is managed through `starship.toml`, linked to `~/.config/starship.toml`.
- `zsh/prompt.zsh` only initializes Starship; prompt layout and custom segments live in `starship.toml`.

## Yazi

The Yazi configuration shows Git status indicators beside files and directories
using the official [Git plugin](https://github.com/yazi-rs/plugins/tree/main/git.yazi).
After the setup, restore the locked plugin version:

```sh
ya pkg install
```

Restart Yazi after setup. Plugin versions are tracked in `yazi/package.toml`;
downloaded plugins are ignored by Git. Run `ya pkg upgrade` to update them and
review the resulting manifest changes.

## Maintenance

[mise.toml](mise.toml) documents the intended preferences and where
to find them in macOS or app settings. To check a single preference without
applying changes, run `defaults read` with its domain and key, for example
`defaults read com.apple.WindowManager EnableStandardClickToShowDesktop`.

See [Swift completion](AGENTS.md#swift-completion) for update instructions.

## Setup SSH

You need to modify your ~/.ssh/config file to automatically load keys into the ssh-agent and store passphrases in your keychain.

`touch ~/.ssh/config && chmod 600 ~/.ssh/config`

```
Host github.com
  UseKeychain yes
  AddKeysToAgent yes
  IdentityFile ~/.ssh/id_ed25519
```

Add your SSH private key to the ssh-agent and store your passphrase in the keychain.

```
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

Check the connection with `ssh -T git@github.com`.

If GitHub answers `Permission denied (publickey)` even though the key is
registered on the account, SSH probably cannot unlock the private key. This
happens when `~/.ssh/config` is missing and `ssh-add -l` reports no identities,
especially in non-interactive sessions (such as coding agents), where SSH cannot
ask for the passphrase. Apply the two steps above to fix it.

More info can be found here:

- [Connecting to Github with ssh](https://help.github.com/en/articles/connecting-to-github-with-ssh)
- [Generating a new ssh key and adding it to the ssh agent](https://help.github.com/en/articles/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent)
- [Managing multiple github SSH keys on mac](https://samwize.com/2022/04/06/managing-multiple-github-ssh-keys-on-mac/)

## Rex

The Rex configuration lives in `rex/` and adds a floating lazygit layer for the
selected pane's directory (`cmd+g`) and a clear-terminal shortcut (`cmd+r`).
Rex has no Homebrew cask, so install the app manually; mise links its
configuration.

App preferences (themes, fonts, sidebar) are stored by Rex in macOS defaults
and are not tracked here.
