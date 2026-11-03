# ============================================================================
#  lcars.zsh-theme — Oh-My-Zsh prompt in LCARS style
#  Colors and spirit: Library computer, see
#  https://github.com/joernweissenborn/lcars
# ============================================================================
#  Install: symlink into $ZSH/custom/themes (see install.sh), then
#  set ZSH_THEME="lcars" in ~/.zshrc.
# ============================================================================

# --- LCARS palette ----------------------------------------------------------
_lcars_neon_carrot='#FF9933'
_lcars_atomic_tangerine='#FF9900'
_lcars_golden_tanoi='#FFCC66'
_lcars_pale_canary='#FFFF99'
_lcars_eggplant='#664466'
_lcars_lavender='#9977AA'
_lcars_blue_bell='#9999CC'
_lcars_anakiwa='#99CCFF'
_lcars_periwinkle='#CCDDFF'
_lcars_mariner='#3366CC'
_lcars_gray='#223344'
_lcars_red_alert='#EE1100'
_lcars_husk='#BBAA55'

# --- Stardate ----------------------------------------------------------------
# Fan-style day-count stardate: (year-1900)*10 + day-of-year, with a
# tenth-of-a-day fraction. Cheap, deterministic, very LCARS.
function lcars_stardate {
  local -i _d=$((10#$(date +%j))) _y=$(date +%Y)
  local -i _s=$(( 10#$(date +%H) * 3600 + 10#$(date +%M) * 60 + 10#$(date +%S) ))
  print $(( (_y - 1900) * 100 + _d )).$(( _s * 10 / 86400 ))
}

# --- Git segments (consumed by lib/git.zsh) ---------------------------------
ZSH_THEME_GIT_PROMPT_PREFIX="%F{${_lcars_blue_bell}}░▒▓ %f%F{${_lcars_anakiwa}}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%f %F{${_lcars_blue_bell}}▓▒░%f"
ZSH_THEME_GIT_PROMPT_DIRTY=" %F{${_lcars_neon_carrot}}✦%f"
ZSH_THEME_GIT_PROMPT_CLEAN=""
ZSH_THEME_GIT_PROMPT_ADDED="%F{${_lcars_golden_tanoi}} ✚%f"
ZSH_THEME_GIT_PROMPT_MODIFIED="%F{${_lcars_neon_carrot}} ✱%f"
ZSH_THEME_GIT_PROMPT_RENAMED="%F{${_lcars_anakiwa}} ⇒%f"
ZSH_THEME_GIT_PROMPT_DELETED="%F{${_lcars_red_alert}} ✘%f"
ZSH_THEME_GIT_PROMPT_UNTRACKED="%F{${_lcars_lavender}} ✈%f"
ZSH_THEME_GIT_PROMPT_UNSTAGED="%F{${_lcars_atomic_tangerine}} …%f"

# --- Prompt ------------------------------------------------------------------
# Line 1: host, path and branch/status (LCARS colours, no block endcaps)
# Line 2: input arrow (red after a failed command)
PROMPT="
%F{${_lcars_periwinkle}}%n@%m %f%F{${_lcars_neon_carrot}}|%f %F{${_lcars_golden_tanoi}}%~%f \$(git_prompt_info)\$(git_prompt_status)
%(?:%F{${_lcars_anakiwa}}❯%f:%F{${_lcars_red_alert}}❯%f) "

# --- Right prompt: stardate ---------------------------------------------------
RPROMPT="%F{${_lcars_husk}}STARDATE %F{${_lcars_lavender}}\$(lcars_stardate)%f"

# --- Continuation prompt --------------------------------------------------------
PROMPT2="%F{${_lcars_neon_carrot}}…%f "
