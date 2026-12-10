# dotfiles

My personal dotfiles for macOS (Apple Silicon).

## Install on a fresh Mac

Open Terminal.app (not iTerm2, the script configures iTerm2's settings folder) and run:

```bash
xcode-select --install
git clone https://github.com/danimoradev/dotfiles.git ~/.dotfiles
~/.dotfiles/bin/install
```

HTTPS is used because a fresh Mac has no SSH key yet. After `gh auth login`, pushing over HTTPS works through the GitHub CLI credential helper.

The install script, in order:

1. Checks for the Xcode Command Line Tools
2. Installs Homebrew and everything in `config/Brewfile` (CLI tools, apps, the Nerd Font)
3. Installs Oh My Zsh
4. Symlinks the files below (existing files are backed up first)
5. Points iTerm2 at `config/iterm`, loading and saving its settings there
6. Installs Node (fnm) and global npm packages
7. Opens Laravel Herd so it installs PHP and Composer, then installs Pint globally
8. Optionally installs Claude Code and applies the macOS defaults

It can be run again on an existing Mac. The files it symlinks:

| Repository file | Location |
|---|---|
| `home/.zshrc` | `~/.zshrc` |
| `home/.gitconfig` | `~/.gitconfig` |
| `home/.gitconfig-square1` | `~/.gitconfig-square1` |
| `home/.global-gitignore` | `~/.global-gitignore` |
| `home/.homestead_profile` | `~/.homestead_profile` |
| `config/zed/*.json` | `~/.config/zed/` |
| `config/claude/*` | `~/.claude/` (via `bin/install-claude-code`) |
| `bin/php-format` | `~/.local/bin/php-format` |
| `config/bottom/bottom.toml` | `~/Library/Application Support/bottom/bottom.toml` |

PHP and Composer are provided by [Laravel Herd](https://herd.laravel.com). Open Herd once after installing it.

`home/.aliases` and `home/.functions` aren't symlinked: `.zshrc` sources them straight from `~/.dotfiles/home/`.

Rosetta isn't installed by default, and upgrading to macOS 27.0 removes it. Nothing here needs it; if an Intel-only app asks for it, run `softwareupdate --install-rosetta --agree-to-license`.

Machine specific shell settings that shouldn't be committed go in `~/.zshrc.local`.

## macOS defaults

```bash
~/.dotfiles/macos/set-defaults.sh
```

Review the script before running it. Some settings need a logout to take effect, and a few (FileVault, Safari developer features) have to be enabled by hand.

## Update

```bash
~/.dotfiles/bin/update
```

Pulls this repository and updates Homebrew, npm (for every fnm Node version) and global Composer packages.
