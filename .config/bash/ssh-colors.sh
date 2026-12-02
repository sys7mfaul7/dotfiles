# Remote-host colours over SSH. Sourced from ~/.bashrc after completion.sh.
# Interactive shells only: scripts, ssh commands and cron never get LS_COLORS
# patches, OSC sequences, or an EXIT trap.
case $- in *i*) ;; *) return 0 2>/dev/null || exit 0 ;; esac
# Idempotent: do not stack EXIT traps if bashrc is sourced twice.
[ -n "${__SSH_COLORS_READY-}" ] && return 0
__SSH_COLORS_READY=1

# Foreground / background come from the active rice so a `rice set` is
# picked up in new shells. Fall back to this host's standard palette.
__ssh_colors_load() {
  local pal="$HOME/.config/rices/current/palette.sh" line val
  local C_FG= C_BG=
  if [ -r "$pal" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      case $line in
        C_FG=*)
          val=${line#C_FG=}
          val=${val#\'}
          val=${val#\"}
          val=${val%\'}
          val=${val%\"}
          C_FG=$val
          ;;
        C_BG=*)
          val=${line#C_BG=}
          val=${val#\'}
          val=${val#\"}
          val=${val%\'}
          val=${val%\"}
          C_BG=$val
          ;;
      esac
    done < "$pal"
  fi
  if ! [[ ${C_FG} =~ ^#[0-9a-fA-F]{6}$ ]]; then
    case $(uname -n) in
      c-3po*|c3po*) C_FG='#e8dcc0' ;;
      *)            C_FG='#c1c3c9' ;;
    esac
  fi
  if ! [[ ${C_BG} =~ ^#[0-9a-fA-F]{6}$ ]]; then
    case $(uname -n) in
      c-3po*|c3po*) C_BG='#0a0806' ;;
      *)            C_BG='#010409' ;;
    esac
  fi
  __SSH_COLOR_FG=$C_FG
  __SSH_COLOR_BG=$C_BG
}

# #rrggbb -> 38;2;R;G;B  (truecolor SGR used by dircolors / ls)
__ssh_colors_sgr() {
  local h=${1#\#}
  printf '38;2;%d;%d;%d' "$((16#${h:0:2}))" "$((16#${h:2:2}))" "$((16#${h:4:2}))"
}

# Ensure LS_COLORS has a no= entry for this host's default foreground so
# "normal" ls/readline text is not inherited from the SSH client. Keep any
# existing rs= (normally rs=0) so a reset still means "terminal default",
# which OSC 10 below makes this host's foreground.
__ssh_colors_set_ls() {
  local sgr ls out seg
  sgr=$(__ssh_colors_sgr "$1") || return 0
  ls=${LS_COLORS-}
  out=
  while [ -n "$ls" ]; do
    seg=${ls%%:*}
    if [ "$seg" = "$ls" ]; then ls=; else ls=${ls#*:}; fi
    case $seg in
      no=*|'') continue ;;
      *) out=${out:+$out:}$seg ;;
    esac
  done
  export LS_COLORS="no=${sgr}${out:+:$out}"
}

__ssh_colors_reset() {
  # Restore the local terminal's configured default colours (OSC 110/111/112).
  printf '\e]110\a\e]111\a\e]112\a'
  if [ -n "${__ssh_colors_prev_exit-}" ]; then
    eval "$__ssh_colors_prev_exit"
  fi
}

__ssh_colors_install_exit() {
  local old q enc
  q="'"
  enc="${q}\\${q}${q}"
  old=$(trap -p EXIT)
  if [ -z "$old" ]; then
    __ssh_colors_prev_exit=
  else
    # trap -p prints: trap -- 'body' EXIT ; a quote in body is encoded as '\''
    old=${old#trap -- \'}
    old=${old%\' EXIT}
    __ssh_colors_prev_exit=${old//$enc/$q}
  fi
  trap '__ssh_colors_reset' EXIT
}

__ssh_colors_apply_osc() {
  # Plain text colour is the terminal's default foreground. Only an OSC
  # from the remote can change it. Also set background and cursor so the
  # session matches this host's rice; both hosts use near-black backgrounds
  # with a cool (r2-d2) or warm (C-3PO) tint, and foot's cursor follows fg.
  case ${TERM-} in
    foot*|xterm*|tmux*|screen*|alacritty*|kitty*|wezterm*|st|st-*|rxvt*|ghostty*) ;;
    *) return 0 ;;
  esac
  # SSH_CONNECTION is also set for non-interactive ssh; those already
  # returned at the top. Still require a tty so `ssh host cmd` never
  # leaks escapes into captured output.
  [ -n "${SSH_CONNECTION-}${SSH_TTY-}" ] || return 0
  [ -t 1 ] || return 0
  printf '\e]10;%s\a\e]11;%s\a\e]12;%s\a' "$__SSH_COLOR_FG" "$__SSH_COLOR_BG" "$__SSH_COLOR_FG"
  __ssh_colors_install_exit
}

__ssh_colors_load
__ssh_colors_set_ls "$__SSH_COLOR_FG"
__ssh_colors_apply_osc
