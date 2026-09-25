# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Skip oh-my-zsh's compaudit insecure-directory scan on startup.
# Safe on a single-user machine.
ZSH_DISABLE_COMPFIX="true"

# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="cloud"

plugins=(git)

# Add Homebrew's completions before oh-my-zsh runs compinit
fpath=(/opt/homebrew/share/zsh/site-functions $fpath)

source $ZSH/oh-my-zsh.sh

# Homestead helper
source ~/.homestead_profile

# Do not auto update brew on every install (bin/update handles it)
export HOMEBREW_NO_AUTO_UPDATE=1

# Paths
export PATH="/usr/local/bin:$PATH"
export PATH="/opt/homebrew/bin:$PATH"
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
export PATH="$PATH:$HOME/.composer/vendor/bin"

# Herd injected PHP 8.4 configuration.
export HERD_PHP_84_INI_SCAN_DIR="/Users/mora/Library/Application Support/Herd/config/php/84/"

# Herd injected PHP 8.5 configuration.
export HERD_PHP_85_INI_SCAN_DIR="/Users/mora/Library/Application Support/Herd/config/php/85/"

# Herd injected PHP binary.
export PATH="/Users/mora/Library/Application Support/Herd/bin/":$PATH

# Claude Code, basecamp CLI, php-format
export PATH="$HOME/.local/bin:$PATH"

# fnm - Node.js version manager
eval "$(fnm env --use-on-cd --shell zsh)"

# Raise the open file limit to avoid "Too many open files" in test runs
ulimit -n 65536

# Aliases and functions
for file in ~/.dotfiles/home/.{aliases,functions}; do
    [ -r "$file" ] && source "$file"
done
unset file

# zoxide: smarter cd. `z foo` jumps to the most used directory matching foo
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init zsh)"
fi

# fzf: fuzzy history search (ctrl-r), file picker (ctrl-t), cd into subdirectory (alt-c)
if command -v fzf &> /dev/null; then
    source <(fzf --zsh)
fi

# Machine specific settings that shouldn't be committed
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# Plugins installed via Homebrew. Syntax highlighting must be sourced last.
[ -f /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && \
    source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
    source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
