# Dotfiles

Setup for my Apple Silicon Macs: Homebrew packages, development tools, dotfiles,
macOS preferences, and Xcode files, applied with
[`mise bootstrap`](https://mise.jdx.dev/bootstrap.html). Intel Macs are not supported.

## Set up a new Mac

### With a coding agent

Install [T3 Code](https://t3.codes) or another coding agent, then ask:

> Clone https://github.com/alemar11/dotfiles to ~/Developer/dotfiles, read its AGENTS.md, and set up this Mac.

You still provide the administrator password, the GitHub and App Store logins, and
app permissions.

### By hand

1. Run the setup in a terminal:

   ```sh
   git clone https://github.com/alemar11/dotfiles.git ~/Developer/dotfiles
   cd ~/Developer/dotfiles
   ./bootstrap.sh
   ```

2. Run `gh auth login`, then `./bootstrap.sh` again to install the GitHub CLI extensions.
3. [Set up SSH](AGENTS.md#ssh) for GitHub.
4. Run `ya pkg install` to install the Yazi plugins.
5. Install the [App Store apps](app-store.md), [Rex](https://www.superlogical.com/rex), and [T3 Code](https://t3.codes), which offers to install Claude Code, Codex, and Antigravity.
6. In Xcode > Settings > Behaviors, choose [open-terminal.sh](xcode/behaviors/open-terminal.sh) as the script to run.

If something fails, see [Fix what failed](AGENTS.md#3-fix-what-failed).

## Everyday use

```sh
./bootstrap.sh --dry-run     # Preview every change
./bootstrap.sh               # Apply everything; safe to run again
mise bootstrap status        # Compare this Mac with the repository
u                            # Upgrade packages, tools, and GitHub CLI extensions
```

`./bootstrap.sh` overwrites preferences changed in System Settings and Xcode files
changed in Xcode. Copy the changes you want to keep into this repository first.

## What to edit

| File | Contents |
|---|---|
| [mise.toml](mise.toml) | Homebrew packages, links, macOS preferences |
| [mise/config.toml](mise/config.toml) | Development tools |
| [app-store.md](app-store.md) | Mac App Store apps |
| [AGENTS.md](AGENTS.md) | Technical details and instructions for coding agents |
