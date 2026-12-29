# Install dotfiles

```
./dotfiles.sh
```

---

## Platform Support

These dotfiles are intended for Apple Silicon Macs only (M1/M2/M3 and newer). They are not supported on Intel-based Macs.

---

# macOS

In the *macos* folder there are scripts to install Homebrew packages, mise-managed development tools, and apply `macOS` defaults. Claude Code, Codex and Antigravity CLIs are not installed here: T3 Code offers their official installers, which use `~/.local/bin`.

```
./macos/install.sh
```

At the end it asks whether to symlink the dotfiles (`./dotfiles.sh install`) and copy the Xcode configuration (`./macos/xcode/copy.sh`); both default to no. Pass `--link-dotfiles` and/or `--copy-xcode` to run them without prompting. Without a terminal, they are skipped unless their flag is passed.

To install only the tools configured in `mise/config.toml`:

```
./macos/mise.sh
```

# Interactive Steps and Permissions

- The macOS defaults script never prompts for a password. Unhiding `/Volumes` needs `sudo`: it runs only when sudo credentials are already cached (run `sudo -v` first) and is skipped with a warning otherwise.
- Before setup, sign in to the Mac App Store with the Apple Account that owns the apps listed in `macos/brew.sh`. Homebrew installs SF Symbols and `mas`, which downloads the App Store apps. Installation may prompt for an administrator password.
- If Xcode Command Line Tools are not installed, `brew.sh` may require them. You can install them with `xcode-select --install`.
- On a new Mac, also complete [Setup SSH](#setup-ssh): no script creates `~/.ssh/config`, and without it `git push` can fail.

# Xcode configuration

```
./macos/xcode/copy.sh
```

---

## Repository Location and DOTFILES Resolution

- Recommended clone path: `~/Developer/dotfiles`.
- During installation, `dotfiles.sh` creates a symlink from the repo’s `zshrc` to `~/.zshrc`. The shell configuration then derives the repository path via that symlink and exports it as `DOTFILES`.
  - In other words, `DOTFILES` resolves automatically as “the directory containing the file that `~/.zshrc` links to”, so the repository can live anywhere as long as `~/.zshrc` is linked by `./dotfiles.sh install`.
  - If you choose not to symlink `~/.zshrc`, set `DOTFILES` manually in your environment to the repo root so custom scripts on your `PATH` (e.g., `bin/*`) are available: `export DOTFILES=~/Developer/dotfiles && export PATH="$DOTFILES/bin:$PATH"`.
- Fastfetch configuration is managed through the `fastfetch/` folder, which `dotfiles.sh` links to `~/.config/fastfetch`.
- Ghostty configuration is managed through `ghostty/config.ghostty`, which `dotfiles.sh` links to `~/.config/ghostty/config.ghostty`.
- Prompt configuration is managed through `starship.toml`, which `dotfiles.sh` links to `~/.config/starship.toml`.
- `zsh/prompt.zsh` only initializes Starship; prompt layout and custom segments live in `starship.toml`.

## Yazi

The Yazi configuration shows Git status indicators beside files and directories
using the official [Git plugin](https://github.com/yazi-rs/plugins/tree/main/git.yazi).
After installing Yazi, link its configuration and restore the locked plugin version:

```sh
./dotfiles.sh install yazi
ya pkg install
```

Restart Yazi after setup. Plugin versions are tracked in `yazi/package.toml`;
downloaded plugins are ignored by Git. Run `ya pkg upgrade` to update them and
review the resulting manifest changes.

## Maintenance

[macos/defaults.sh](macos/defaults.sh) documents the intended preferences and where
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
Rex has no Homebrew cask, so install the app manually, then link its
configuration:

```sh
./dotfiles.sh install rex
```

App preferences (themes, fonts, sidebar) are stored by Rex in macOS defaults
and are not tracked here.
