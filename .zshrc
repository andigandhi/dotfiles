# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# LCARS theme (symlinked into $ZSH/custom/themes by install.sh)
ZSH_THEME="lcars"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# For entering the Yubikey PIN
export GPG_TTY=$(tty)
# Local Bins
export PATH="$PATH:$HOME/.local/bin:$HOME/.dotfiles/bins:$HOME/.local/share/gem/ruby/3.3.0/bin"

# LCARS: play the classic interface beeps (lcars-beep [beep|deny|ready|alert|red])
alias lcars-beep="$HOME/.dotfiles/bins/lcars-beep"

alias ls="lsd"
alias ll="ls -l"

alias top="btop"

alias ip="ip -c"

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}
# eval "$(zellij setup --generate-auto-start zsh)"

# SSH agent: share ONE agent across all shells instead of starting a fresh
# one per terminal (the old `eval ssh-agent -s` leaked an agent per shell).
_lcars_ssh_agent() {
	local env_file="${XDG_RUNTIME_DIR:-/tmp}/ssh-agent-env.$USER"
	if [[ -f $env_file ]] && source $env_file 2>/dev/null \
	   && kill -0 "$SSH_AGENT_PID" 2>/dev/null; then
		return  # agent is still alive, reuse it
	fi
	eval "$(ssh-agent -s)" &>/dev/null
	cat >| $env_file <<EOF
export SSH_AUTH_SOCK='$SSH_AUTH_SOCK'
export SSH_AGENT_PID='$SSH_AGENT_PID'
EOF
	chmod 600 $env_file
}
_lcars_ssh_agent

[ -f ~/.config/zsh/env ] && source ~/.config/zsh/env
export PATH=/opt/swift/usr/bin:$PATH

export NVM_DIR="$HOME/.nvm"
# Lazy-nvm: sourcing nvm.sh cost ~160ms per shell start. Put the default
# node into PATH directly, and only load full nvm when first invoked.
if [ -d "$NVM_DIR/versions/node" ]; then
  _nvm_alias=$(cat "$NVM_DIR/alias/default" 2>/dev/null)
  case "$_nvm_alias" in
    v*) _nvm_match=("$NVM_DIR/versions/node/$_nvm_alias"N) ;;
    *)  _nvm_match=("$NVM_DIR/versions/node/v$_nvm_alias"*(Nn)) ;;
  esac
  if [ -d "$_nvm_match[-1]/bin" ]; then
    export PATH="$_nvm_match[-1]/bin:$PATH"
  fi
  unset _nvm_alias _nvm_match
fi
nvm() {
  unset -f nvm
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
  nvm "$@"
}
