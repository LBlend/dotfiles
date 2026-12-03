# Read by every zsh, including the login shell SDDM uses to start Hyprland,
# so these variables also reach GUI apps. Keep it quiet: no output, nothing
# that needs a terminal (GPG_TTY lives in .zshrc for that reason).

### Default programs ###
export BROWSER=librewolf
export TERMINAL=kitty
export EDITOR='nvim'
export VISUAL='nvim'
export MANPAGER='nvim +Man!'

### XDG base directories ###
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

### Keep programs out of $HOME ###
export CARGO_HOME="$XDG_DATA_HOME"/cargo
export CUDA_CACHE_PATH="$XDG_CACHE_HOME"/nv
export DISCORD_USER_DATA_DIR="$XDG_DATA_HOME"
export DOCKER_CONFIG="$XDG_CONFIG_HOME"/docker
export FFMPEG_DATADIR="$XDG_CONFIG_HOME"/ffmpeg
export GNUPGHOME="$XDG_DATA_HOME"/gnupg
export GOPATH="$XDG_DATA_HOME"/go
export GOMODCACHE="$XDG_CACHE_HOME"/go/mod
export NUGET_PACKAGES="$XDG_CACHE_HOME"/NuGetPackages
export NVM_DIR="$XDG_DATA_HOME"/nvm
export PYENV_ROOT="$XDG_DATA_HOME"/pyenv
#export RIPGREP_CONFIG_PATH="$XDG_CONFIG_HOME"/ripgrep/config
export RUFF_CACHE_DIR="$XDG_CACHE_HOME"/ruff
export RUSTUP_HOME="$XDG_DATA_HOME"/rustup
export WAKATIME_HOME="$XDG_CONFIG_HOME"/wakatime

### PATH ###
# typeset -U keeps only the first copy of each entry.
# ~/.local/bin is also where uv installs tools.
typeset -U path PATH
path=("$HOME/.local/bin" "$CARGO_HOME/bin" $path)
export PATH
