# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Environment variables live in ~/.zshenv (so GUI apps get them too).

export ZSH="$XDG_DATA_HOME/oh-my-zsh"
ZSH_COMPDUMP="$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"

ZSH_THEME="xiong-chiamiov-plus"

plugins=(
    git
    archlinux
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# GPG needs the current terminal, so this one stays here, not in ~/.zshenv
export GPG_TTY=$(tty)

# Set-up icons for files/folders in terminal
alias ls='eza -a --icons auto'
alias lt='eza -a --tree --level=1 --icons auto'
### Aliases ###
# Git
alias ga="git add ."
alias gc="git commit -m"
alias gp="git push"
# Wireguard
alias vpnon="sudo wg-quick up $HOME/.config/wireguard/peer_misc.conf"
alias vpnoff="sudo wg-quick down $HOME/.config/wireguard/peer_misc.conf"
# Navigation
alias dl="cd ~/Downloads"
alias d="cd ~/Documents"
# Misc
alias ll="eza -lahg --git --group-directories-first -F --icons auto"
alias open="xdg-open"
alias grep="rg --color=auto"
alias find="fd"
alias du="dust"
alias df="duf"
alias cat="bat --paging=never"
alias ff="fastfetch"
alias ydl="yt-dlp --all-subs --embed-subs --embed-thumbnail --embed-chapters --sponsorblock-remove all"
alias gdl="gallery-dl --cookies-from-browser firefox"
alias mirrorphone="scrcpy --video-codec=h265 -m1920 --max-fps=60 --no-audio -K"
alias i2ptun="ssh -fTNL 4444:127.0.0.1:4444 -L 7070:127.0.0.1:7070 bertil"

# Set-up FZF key bindings (CTRL R for fuzzy history finder)
source <(fzf --zsh)

HISTFILE="$XDG_STATE_HOME"/zsh/history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory
setopt BANG_HIST
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

bindkey ' ' magic-space

chpwd() {
  ll
}

# Redirect stderr to /dev/null
alias -g NE='2>/dev/null'

# Redirect stdout to /dev/null
alias -g NO='>/dev/null'

# Redirect both stdout and stderr to /dev/null
alias -g NUL='>/dev/null 2>&1'

autoload -Uz zmv

# Copy current command buffer to clipboard (Wayland)
function copy-buffer-to-clipboard() {
  echo -n "$BUFFER" | wl-copy
  zle -M "Copied to clipboard"
}
zle -N copy-buffer-to-clipboard
bindkey '^X^C' copy-buffer-to-clipboard

bindkey -s '^Xgc' 'git commit -m ""\C-b'

### Load Programs ###
eval "$(zoxide init --cmd cd zsh)"

function restart-gpg() {
    echo "🔍 Checking for GPG lock files..."
    
    # Remove any existing lock files
    local gnupg_dir="${GNUPGHOME:-$HOME/.gnupg}"
    if [ -d "$gnupg_dir" ]; then
        command find "$gnupg_dir" -name "*.lock" -delete 2>/dev/null
        rm -f "$gnupg_dir"/public-keys.d/pubring.db.lock 2>/dev/null
        echo "🗑️  Removed lock files"
    fi
    
    # Restart GPG agent
    echo "🔄 Restarting GPG agent..."
    gpgconf --reload gpg-agent
    
    # Test GPG
    echo "🧪 Testing GPG signing..."
    if echo "test" | gpg --clearsign > /dev/null 2>&1; then
        echo "✅ GPG is working properly now!"
    else
        echo "❌ GPG is still having issues. You may need manual intervention."
    fi
}

# nvm (NVM_DIR is set in ~/.zshenv)
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# pyenv (PYENV_ROOT is set in ~/.zshenv)
eval "$(pyenv init - zsh)"
