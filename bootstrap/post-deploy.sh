#!/bin/sh
# post-deploy.sh: finish a dotfiles deploy on a new (or migrated) machine.
#
# install.sh puts the files in $HOME. This script handles what a file copy cannot:
#   roots     machine-specific Guix roots (profiles and `guix build -r` links) that become dangling
#             /gnu/store symlinks when copied from another machine
#   flatpak   the flatpak profile + shim, and the ArtCraft apps (WordCraft/GridCraft/DeckCraft/PdfCraft)
#   fonts     Office-compatible fonts in ~/.local/share/fonts/office + the fontconfig aliases
#   libreoffice  MS default save formats and the rice colours in LibreOffice's registrymodifications.xcu
#   desktop   ai.storyteller.*.desktop overrides + XDG_DATA_DIRS in bspwm-wl-apps
#   keys      health of what the key bindings depend on (Super+G, Super+Shift+G, Super+Tab, Super+Space ...)
#
# Usage: bootstrap/post-deploy.sh [MODE] [--only STEP[,STEP...]]
#   --check    read-only health report. Exit 0 = healthy, 1 = something to fix.   (changes nothing)
#   --plan     (default) read-only: show what is wrong and the exact commands/steps to fix it.
#   --apply    do the local, non-Guix fixes: fonts, fontconfig, desktop overrides, flatpak shim and apps
#              (checksum-verified download), LibreOffice settings (only while soffice is NOT running).
#              Guix commands are still only printed.
#   --guix     with --apply (or alone): also RUN the Guix commands for dangling/missing roots. Opt-in
#              on purpose: stale links are moved aside first (never deleted), and guix is yours to run.
#   -h         this help
# Nothing here uses sudo. Every file it replaces is backed up as <file>.bak-postdeploy-<UTC time>.
# Roots, profiles and /gnu/store links are machine-specific: they live in $HOME, are listed in
# .gitignore, and must never be committed.
set -u
REPO=$(cd "$(dirname "$0")/.." && pwd)
BS="$REPO/bootstrap"
MODE=plan; GUIX=0; ONLY=
while [ $# -gt 0 ]; do
  case $1 in
    --check) MODE=check;; --plan) MODE=plan;; --apply) MODE=apply;;
    --guix) GUIX=1; [ "$MODE" = check ] || [ "$MODE" = apply ] || MODE=apply;;
    --only) shift; [ $# -gt 0 ] || { echo "--only needs a value" >&2; exit 2; }; ONLY=$1;;
    -h|--help) awk 'NR>1 && /^#/ {sub(/^# ?/, ""); print; next} NR>1 {exit}' "$0"; exit 0;;
    *) echo "unknown option: $1 (try -h)" >&2; exit 2;;
  esac; shift
done
case $MODE in check) GUIX=0;; esac

SHORT=$(cat /proc/sys/kernel/hostname 2>/dev/null || uname -n); SHORT=${SHORT%%.*}
TS=$(date -u +%Y%m%dT%H%M%SZ)
CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles-post-deploy
FONTDIR=$HOME/.local/share/fonts/office
XCU=${LO_XCU:-$HOME/.config/libreoffice/4/user/registrymodifications.xcu}
STALE=$HOME/.dotfiles-stale-roots/$TS
CMDS=$(mktemp) || exit 1
trap 'rm -f "$CMDS"' EXIT
PATH="$HOME/.local/bin:$HOME/.local/opt/bspwm-wl/bin:$PATH"

NOK=0; NWARN=0; NBAD=0; NFIX=0
ok()   { NOK=$((NOK+1));     printf '  ok    %s\n' "$*"; }
warn() { NWARN=$((NWARN+1)); printf '  WARN  %s\n' "$*"; }
bad()  { NBAD=$((NBAD+1));   printf '  BAD   %s\n' "$*"; }
info() { printf '        %s\n' "$*"; }
head1() { printf '\n== %s\n' "$*"; }
want() { [ -z "$ONLY" ] && return 0; case ",$ONLY," in *",$1,"*) return 0;; esac; return 1; }
expand() { printf '%s' "$1" | sed -e "s|^~|$HOME|" -e "s|@HOST@|$SHORT|g"; }
have() { command -v "$1" >/dev/null 2>&1; }
q() { printf "'%s'" "$1"; }               # single-quote a path for the generated command file
doing() { [ "$MODE" = apply ]; }
# backup FILE: timestamped copy next to it (mode preserved)
backup() { [ -e "$1" ] && cp -p "$1" "$1.bak-postdeploy-$TS"; }
soffice_running() { [ -z "${LO_XCU:-}" ] && pgrep -x soffice.bin >/dev/null 2>&1; }
# file_matches REPO-FILE LIVE-FILE: 0 when LIVE equals REPO after the /home/USER substitution
file_matches() {
  [ -f "$2" ] || return 1
  sed "s|/home/USER|$HOME|g" "$1" | cmp -s - "$2"
}

# ------------------------------------------------------------------ roots
# One line per root in guix-roots.tsv. A root is healthy when [ -e PATH ] (follows the link chain, so a
# link to a missing /gnu/store item is "dangling").
root_state() { if [ -e "$1" ]; then echo ok; elif [ -L "$1" ]; then echo dangling; else echo missing; fi; }

# gen_root_cmds KIND PATH ALIAS SOURCE >> $CMDS
gen_root_cmds() {
  kind=$1; path=$2; alias=$3; src=$4
  {
    echo "mkdir -p $(q "$(dirname "$path")")"
    # move every stale link of this root aside (profile links: PATH, PATH-N-link; alias too)
    for s in "$path" "$path"-[0-9]*-link "$alias"; do
      [ -n "$s" ] || continue
      if [ -L "$s" ] && [ ! -e "$s" ]; then
        echo "mkdir -p $(q "$STALE") && mv $(q "$s") $(q "$STALE/$(echo "$s" | tr / _)")"
      fi
    done
    if [ "$kind" = profile ]; then echo "guix package -p $(q "$path") -m $(q "$src")"
    else echo "guix build -r $(q "$path") -f $(q "$src")"; fi
    if [ -n "$alias" ]; then echo "ln -sfn $(q "$(basename "$path")") $(q "$alias")"; fi
  } >> "$CMDS"
}

step_roots() {
  head1 "Guix roots (guix-roots.tsv)"
  [ -r "$BS/guix-roots.tsv" ] || { bad "guix-roots.tsv missing"; return; }
  : > "$CMDS"; seen=
  while IFS="$(printf '\t')" read -r name kind rpath src need; do
    case $name in ''|'#'*) continue;; esac
    alias=
    case $rpath in *=*) alias=$(expand "${rpath#*=}"); rpath=${rpath%%=*};; esac
    p=$(expand "$rpath"); case $src in '~'*) s=$(expand "$src");; *) s=$REPO/$src;; esac
    seen="$seen $p $alias"
    probe=${alias:-$p}; st=$(root_state "$probe")
    if [ "$need" = optional ] && [ "$st" = missing ] && [ ! -e "$p" ]; then
      info "$name: not present here (optional), skipped"; continue
    fi
    if [ -n "$alias" ] && [ "$st" = missing ] && [ "$(root_state "$p")" = ok ]; then
      warn "$name: profile $p is fine but alias $alias is missing"
      echo "ln -sfn $(q "$(basename "$p")") $(q "$alias")" >> "$CMDS"; NFIX=$((NFIX+1)); continue
    fi
    case $st in
      ok) ok "$name: $probe resolves" ;;
      *)  bad "$name: $probe is $st"
          if [ -r "$s" ]; then gen_root_cmds "$kind" "$p" "$alias" "$s"; NFIX=$((NFIX+1))
          else bad "$name: source $s not found, cannot rebuild"; fi ;;
    esac
  done < "$BS/guix-roots.tsv"
  # repo hygiene: no tracked symlink may point into /gnu/store or at a profile generation link
  if have git && [ -d "$REPO/.git" ]; then
    badl=$(git -C "$REPO" ls-files -s 2>/dev/null | awk '$1=="120000"{sub(/^[^\t]*\t/,""); print}' | while read -r f; do
      t=$(readlink "$REPO/$f"); case $t in /gnu/store/*|*-[0-9]*-link) echo "$f -> $t";; esac; done)
    if [ -n "$badl" ]; then bad "repo tracks machine-specific store links (never commit these):"; printf '%s\n' "$badl" | sed 's/^/        /'
    else ok "repo tracks no /gnu/store symlinks"; fi
  fi
  # sweep for dangling store links nobody manages
  for d in "$HOME/.guix-extra-profiles" "$HOME/.local/lib" "$HOME/.local/opt"; do
    [ -d "$d" ] || continue
    case $d in */.guix-extra-profiles) depth=2;; *) depth=1;; esac
    find "$d" -maxdepth $depth -type l 2>/dev/null | sort | while read -r l; do
      [ -e "$l" ] && continue
      case $l in *.bak*|*.prev-*|*.stale*|*-[0-9]*-link) continue;; esac
      case " $seen " in *" $l "*) continue;; esac
      echo "$l"
    done
  done > "$CMDS.unmanaged"
  while read -r l; do
    warn "unmanaged dangling root: $l -> $(readlink "$l")"
    info "not in guix-roots.tsv: rebuild it by hand, add it to guix-roots.tsv, or remove it"
  done < "$CMDS.unmanaged"; rm -f "$CMDS.unmanaged"
  [ "$MODE" = check ] && return
  if [ -s "$CMDS" ]; then
    if [ "$GUIX" = 1 ]; then
      have guix || { bad "guix not found, cannot run the commands below"; sed 's/^/    $ /' "$CMDS"; return; }
      info "running (--guix):"; sed 's/^/    $ /' "$CMDS"
      if sh -e "$CMDS"; then ok "guix roots rebuilt; re-run with --check"; else bad "a guix command failed (stale links, if any, are in $STALE)"; fi
    else
      info "run these yourself (or re-run with --apply --guix):"; sed 's/^/    $ /' "$CMDS"
    fi
  fi
}

# ------------------------------------------------------------------ fonts
find_font() {  # find_font FILE -> a copy inside a Guix font package/profile or a Flatpak runtime
  # Liberation comes from the system profile (font-liberation). Carlito/Caladea are not in Guix's
  # font-carlito output on every revision, so the freedesktop Flatpak runtime (installed with the
  # ArtCraft apps) is the dependable source: it ships google-crosextra-carlito and -caladea.
  for d in /run/current-system/profile/share/fonts "$HOME/.guix-profile/share/fonts" \
           "$HOME"/.guix-extra-profiles/*/*/share/fonts \
           "$HOME"/.local/share/flatpak/runtime/org.freedesktop.Platform/*/*/active/files/share/fonts \
           /var/lib/flatpak/runtime/org.freedesktop.Platform/*/*/active/files/share/fonts; do
    [ -d "$d" ] || continue
    f=$(find -L "$d" -name "$1" -type f 2>/dev/null | head -1); [ -n "$f" ] && { echo "$f"; return 0; }
  done; return 1
}
step_fonts() {
  head1 "Office fonts + fontconfig aliases"
  missing=0
  [ -r "$BS/office-fonts.list" ] || { bad "office-fonts.list missing"; return; }
  while IFS="$(printf '\t')" read -r need f; do
    case $need in ''|'#'*) continue;; esac
    if [ -s "$FONTDIR/$f" ]; then continue; fi
    src=$(find_font "$f") || src=
    if [ -n "$src" ] && doing; then
      mkdir -p "$FONTDIR" && cp -p "$src" "$FONTDIR/$f" && { info "copied $f"; continue; }
    fi
    if [ "$need" = required ]; then bad "font $f missing${src:+ (available at $src)}"; missing=$((missing+1))
    else warn "optional font $f missing"; fi
  done < "$BS/office-fonts.list"
  [ "$missing" = 0 ] && ok "required fonts present in $FONTDIR"
  if [ "$missing" != 0 ] && ! doing; then
    info "install the ArtCraft Flatpaks first (--only flatpak --apply: its runtime ships Carlito and Caladea),"
    info "and put font-liberation in the system config; then run: post-deploy.sh --apply --only fonts"
  fi
  conf=.config/fontconfig/conf.d/30-ms-office-aliases.conf
  if file_matches "$REPO/$conf" "$HOME/$conf"; then ok "fontconfig aliases installed"
  elif doing; then
    mkdir -p "$(dirname "$HOME/$conf")"; backup "$HOME/$conf"; rm -f "$HOME/$conf"
    sed "s|/home/USER|$HOME|g" "$REPO/$conf" > "$HOME/$conf" && info "installed $conf"
  else bad "$conf not installed or differs (run install.sh .config/fontconfig, or --apply)"; fi
  if doing && have fc-cache; then fc-cache -f "$FONTDIR" 2>/dev/null && info "fc-cache refreshed"; fi
  if have fc-match; then
    m=$(fc-match Calibri 2>/dev/null)
    case $m in *Carlito*) ok "fc-match Calibri -> Carlito";; *) warn "fc-match Calibri -> ${m:-nothing} (expected Carlito; fc-cache / restart apps?)";; esac
  else warn "fc-match not found"; fi
}

# ------------------------------------------------------------------ flatpak
flatpak_ok() { have flatpak && flatpak --version >/dev/null 2>&1; }
step_flatpak() {
  head1 "flatpak + ArtCraft apps"
  shim=$HOME/.local/bin/flatpak
  if [ ! -x "$shim" ]; then
    if doing && [ -f "$REPO/.local/bin/flatpak" ]; then
      mkdir -p "$HOME/.local/bin"; cp -p "$REPO/.local/bin/flatpak" "$shim" && info "installed $shim"
    else bad "$shim missing (run install.sh .local/bin or --apply)"; fi
  fi
  if ! flatpak_ok; then
    bad "flatpak does not run: the flatpak profile is missing or dangling (see 'Guix roots' above)"
    info "build it: guix package -p ~/.guix-extra-profiles/flatpak/flatpak -m $BS/guix/flatpak-manifest.scm"
    return
  fi
  ok "flatpak $(flatpak --version 2>/dev/null | sed 's/^Flatpak //')"
  if flatpak remotes --user 2>/dev/null | grep -q '^flathub'; then ok "user remote flathub"
  elif doing; then flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo && info "added flathub (user)"
  else bad "user remote flathub missing (needed for runtimes)"; fi
  while IFS="$(printf '\t')" read -r id ver url sum; do
    case $id in ''|'#'*) continue;; esac
    cur=$(flatpak info --user "$id" 2>/dev/null | sed -n 's/^ *Version: *//p' | head -1)
    if flatpak info --user "$id" >/dev/null 2>&1; then
      if [ "$cur" = "$ver" ]; then ok "$id $cur"; else ok "$id installed ($cur; pinned $ver)"; fi
      continue
    fi
    if ! doing; then bad "$id not installed (pinned $ver); --apply downloads and sha256-verifies it"; continue; fi
    f=$CACHE/${url##*/}; mkdir -p "$CACHE"
    have curl || { bad "$id: curl not found"; continue; }
    if [ ! -s "$f" ]; then
      if curl -fL --retry 2 -o "$f.part" "$url" && mv "$f.part" "$f"; then info "downloaded ${url##*/}"
      else rm -f "$f.part"; bad "$id: download failed"; continue; fi
    fi
    got=$(sha256sum "$f" | cut -d' ' -f1)
    if [ "$got" != "$sum" ]; then bad "$id: sha256 mismatch ($got), NOT installed; file left at $f"; continue; fi
    if flatpak install --user --noninteractive -y "$f" >/dev/null 2>&1; then ok "$id $ver installed (sha256 verified)"
    else bad "$id: flatpak install failed (try by hand: flatpak install --user $f)"; fi
  done < "$BS/flatpak-apps.tsv"
}

# ------------------------------------------------------------------ desktop overrides
step_desktop() {
  head1 "Launcher overrides (ai.storyteller.*.desktop, XDG_DATA_DIRS)"
  for n in wordcraft gridcraft deckcraft pdfcraft; do
    rel=.local/share/applications/ai.storyteller.$n.desktop
    [ -f "$REPO/$rel" ] || continue
    if file_matches "$REPO/$rel" "$HOME/$rel"; then ok "$n.desktop override"
    elif doing; then
      mkdir -p "$(dirname "$HOME/$rel")"; backup "$HOME/$rel"; rm -f "$HOME/$rel"
      sed "s|/home/USER|$HOME|g" "$REPO/$rel" > "$HOME/$rel" && info "installed $rel"
    else bad "$rel missing or differs (Flatpak's own entry points at a flatpak path that may not exist)"; fi
    [ -x "$HOME/.local/bin/$n" ] && true || warn "$HOME/.local/bin/$n wrapper missing (install.sh .local/bin)"
  done
  if grep -q 'XDG_DATA_DIRS="\$HOME/.local/share:' "$HOME/.local/bin/bspwm-wl-apps" 2>/dev/null; then ok "bspwm-wl-apps puts ~/.local/share first in XDG_DATA_DIRS"
  else bad "bspwm-wl-apps does not put ~/.local/share first in XDG_DATA_DIRS (overrides would be ignored)"; fi
}

# ------------------------------------------------------------------ LibreOffice
step_libreoffice() {
  head1 "LibreOffice settings"
  if [ ! -f "$XCU" ]; then
    warn "no $XCU: start LibreOffice once, close it, then re-run"; return
  fi
  items=$BS/libreoffice-defaults.xcu.items
  miss=0
  while IFS= read -r line; do [ -n "$line" ] || continue; grep -qxF -- "$line" "$XCU" || miss=$((miss+1)); done < "$items"
  if [ "$miss" = 0 ]; then ok "docx/xlsx/pptx are the default save formats"; fi
  col=1; grep -q "CurrentColorScheme.*<value>h4ck3r</value>" "$XCU" && col=0
  [ "$col" = 0 ] && ok "rice colours (h4ck3r scheme) applied"
  [ "$miss" = 0 ] && [ "$col" = 0 ] && return
  if [ "$MODE" = check ]; then
    [ "$miss" != 0 ] && bad "default save formats not set ($miss of 3 missing)"
    [ "$col" != 0 ] && bad "rice colours not applied"; return
  fi
  if soffice_running; then warn "LibreOffice is running; it rewrites the settings on exit. Close it and re-run"; return; fi
  if ! doing; then
    [ "$miss" != 0 ] && info "--apply would merge $(wc -l < "$items") default-filter items into the xcu (backup first)"
    [ "$col" != 0 ] && info "--apply would run lo-h4ck3r-black"; return
  fi
  if [ "$miss" != 0 ]; then
    t=$XCU.tmp.$$; cp "$XCU" "$t.0" || return
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      key=${line%%<value>*}
      grep -vF -- "$key" "$t.0" > "$t.1"; mv "$t.1" "$t.0"
    done < "$items"
    grep -v '^</oor:items>' "$t.0" > "$t"; cat "$items" >> "$t"; echo '</oor:items>' >> "$t"; rm -f "$t.0"
    if have xmlwf && [ -n "$(xmlwf "$t" 2>&1)" ]; then bad "merged xcu is not well-formed XML; left untouched"; rm -f "$t"; return; fi
    backup "$XCU"; chmod "$(stat -c %a "$XCU")" "$t" && mv "$t" "$XCU" && ok "default save formats merged (backup: $XCU.bak-postdeploy-$TS)"
  fi
  if [ "$col" != 0 ]; then
    lo=$HOME/.local/bin/lo-h4ck3r-black; [ -x "$lo" ] || lo=$REPO/.local/bin/lo-h4ck3r-black
    RICE_LO_XCU=${LO_XCU:-} "$lo" >/dev/null 2>&1 && ok "rice colours applied" || bad "lo-h4ck3r-black failed"
  fi
}

# ------------------------------------------------------------------ key binding dependencies
cmd_ok() { have "$1" && ok "$2: $1" || bad "$2: $1 not found"; }
step_keys() {
  head1 "Key binding dependencies"
  # Super+G -> wl-winhint
  P=$HOME/.guix-extra-profiles/winhint/winhint
  if [ -x "$HOME/.config/bspwm-wl/bin/wl-winhint" ]; then ok "Super+G: wl-winhint installed"; else bad "Super+G: ~/.config/bspwm-wl/bin/wl-winhint missing"; fi
  if [ -x "$P/bin/python3" ]; then
    if (. "$P/etc/profile"; LD_PRELOAD="$P/lib/libgtk-layer-shell.so.0"; export LD_PRELOAD
        timeout 20 "$P/bin/python3" -c 'import gi; gi.require_version("Gtk","3.0"); gi.require_version("GtkLayerShell","0.1")') >/dev/null 2>&1
    then ok "Super+G: winhint profile imports Gtk 3 + GtkLayerShell"
    else bad "Super+G: winhint profile python cannot import Gtk/GtkLayerShell"; fi
  else bad "Super+G: winhint profile python3 not runnable ($P dangling or missing)"; fi
  cmd_ok flock "Super+G"; cmd_ok timeout "Super+G"
  # Super+Shift+G, Super+Alt+Shift+G (wl-winpick), Super+Tab (wl-winswitch) -> bspc, jq, bemenu
  for t in "Super+Shift+G/Super+Alt+Shift+G:wl-winpick" "Super+Tab:wl-winswitch"; do
    [ -x "$HOME/.config/bspwm-wl/bin/${t#*:}" ] && ok "${t%%:*}: ${t#*:} installed" || bad "${t%%:*}: ${t#*:} missing"
  done
  if have bspc && bspc -v >/dev/null 2>&1; then ok "Super+Shift+G/Super+Tab: bspc runs ($(bspc -v 2>&1 | head -1))"
  elif have bspc; then bad "bspc is installed but does not run (its gcroot libraries are missing; see bspwm-wl-libs above)"
  else warn "bspc not found: the private bspwm-wl build is not deployed yet"; fi
  cmd_ok jq "Super+Shift+G/Super+Tab"; cmd_ok awk "Super+Tab"
  # bemenu wrapper -> patched gap-20 build
  R=$HOME/.local/lib/bemenu-gap20-root
  if [ -x "$R/bin/bemenu" ] && [ -d "$R/lib/bemenu" ]; then ok "bemenu: patched gap-20 build at $R"
  else bad "bemenu: $R is missing or dangling (the wrapper falls back to the stock bemenu, so the menus look wrong or fail)"; fi
  # Super+Space -> bspwm-wl-apps
  cmd_ok j4-dmenu-desktop "Super+Space"; cmd_ok foot "Super+Space"
  # Super+D -> fm-term vifm
  cmd_ok fm-term "Super+D"; cmd_ok vifm "Super+D"
  # rice
  cmd_ok python3 "rice"; [ -x "$HOME/.local/bin/rice-craft-theme" ] && ok "rice: rice-craft-theme installed" || bad "rice: rice-craft-theme missing"
  [ -x "$HOME/.local/bin/lo-h4ck3r-black" ] && ok "rice: lo-h4ck3r-black installed" || bad "rice: lo-h4ck3r-black missing"
}

# ------------------------------------------------------------------ main
printf 'post-deploy (%s%s) on %s, repo %s\n' "$MODE" "$([ "$GUIX" = 1 ] && echo ' +guix')" "$SHORT" "$REPO"
[ "$MODE" = check ] && printf 'check mode: read-only, nothing is changed.\n'
want roots       && step_roots
want flatpak     && step_flatpak
want desktop     && step_desktop
want fonts       && step_fonts
want libreoffice && step_libreoffice
want keys        && step_keys
printf '\nSummary: %d ok, %d warnings, %d problems\n' "$NOK" "$NWARN" "$NBAD"
if [ "$NBAD" -gt 0 ]; then
  [ "$MODE" = check ] && printf 'Fix: bootstrap/post-deploy.sh --plan (shows the commands), then --apply [--guix].\n'
  exit 1
fi
exit 0
