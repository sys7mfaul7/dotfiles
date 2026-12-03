# sys7mfaul7 dotfiles

> **Requires a customised bspwm-wl.** The main session runs on my own fork of bspwm-wl (the wlroots build of [rotkonetworks/bspwm1](https://github.com/rotkonetworks/bspwm1)). The fork is not public yet. Stock bspwm-wl will start with this config, but the keys and scripts that rely on fork features won't work. These include sticky/PiP and marked windows, compositor key repeat, focus-follows-pointer without raise, popup borders and Xwayland borders. See [Customised bspwm-wl features](#customised-bspwm-wl-features).

Personal settings for my Guix System desktops (developed on a Minisforum AI X1 Pro, AMD iGPU, RTX 4090 eGPU and a Minisforum MS-S1 Max Pro AMD iGPU), running:

- **bspwm-wl**: a custom Wayland port of bspwm (wlroots). Main session. Both r2-d2 and C-3PO log into it (`.dmrc`).
- **X11 bspwm**: (X11-based) sxhkd + polybar session in `.config/bspwm` (see [X11 bspwm](#x11-bspwm)).
- **Niri**: (optional) a scrollable-tiling Wayland session that mirrors the bspwm-wl keys where it can.

There is no River or Sway user session. A leftover `river-menu` helper and `dunstrc-river` are still in the tree. Sway configs that exist on the machines belong to bot desktops, not the user session.

**Terminals and herdr.** Super+T still opens `foot` (Super+Shift+T: floating foot). Super+Ctrl+T opens Ghostty, and Super+Ctrl+Shift+T opens a floating Ghostty (`--class=com.r2d2.ghostty.float`). The same Ghostty bindings are in the live Niri config. Ghostty itself lives at `~/.config/ghostty/config` on both machines (not in this repo). It is matched to foot: DejaVu Sans Mono 12, Symbols Nerd Font Mono, padding 6, and colours from `~/.config/rices/current/ghostty.conf`. **herdr** is the terminal multiplexer on both hosts (`~/.config/herdr`, also not in this repo). New herdr panes start a login `sh`, which reads `~/.profile` only (not `~/.bash_profile`).

**PATH.** The login shell on both machines is Guix bash invoked as `sh`. `~/.profile` prepends `$HOME/.local/bin` so tools such as `bot` are on PATH in herdr panes and other `sh` login shells. `~/.bash_profile` sources `~/.profile`, then runs `guix package --search-paths` (which replaces PATH) and prepends `~/.local/bin` again so user scripts stay first.

Retro green-on-black is the master theme. The other rices are colour maps of it; these are their main role colours (from each theme's generated `map.tsv`, Selection from its `select_bg`):

| Role | Monochrome Green | Monochrome Orange | Monochrome Blue | Azure Glow | GitHub Dark | R2-D2 | C-3PO |
|---|---|---|---|---|---|---|---|
| Background | `#000000` | `#000000` | `#000000` | `#0a0e14` | `#010409` | `#010409` | `#0a0806` |
| Text | `#c0ffc0` | `#ffe0b0` | `#c0ecff` | `#a9dfff` | `#e6edf3` | `#c1c3c9` | `#e8dcc0` |
| Accent | `#00ff41` | `#ffb000` | `#00b4ff` | `#00bfff` | `#4493f8` | `#4a8cff` | `#d4a017` |
| Selection | `#1f6f2f` | `#6f561f` | `#1f566f` | `#00bfff` | `#29558c` | `#00aaff` | `#e6b422` |
| Dim | `#4f7f5a` | `#847452` | `#577b8c` | `#355a66` | `#9198a1` | `#848ea4` | `#a08c6a` |
| Charcoal panels | `#0a0e14` | `#14110a` | `#0a1114` | `#101820` | `#0d1117` | `#0d1117` | `#14110b` |

Rule per theme (`theme.conf`): Monochrome Orange hue 41, Monochrome Blue hue 199, Azure Glow hue 195 (azure rule), GitHub Dark hue 213, R2-D2 hue 221, C-3PO hue 43 (azure rule; a gold and brass variant of R2-D2, selection is gold with black text). R2-D2 also sets `ws_fg = c1c3c9`: the active waybar workspace is bold text with no highlight, while the taskbar and menus keep the blue selection.

**Theme switcher (`rice`).** Green is the master theme; the other themes (Monochrome Orange/Blue, Azure Glow, GitHub Dark, R2-D2, C-3PO) are one-to-one colour maps of it, kept in `.config/rices/<theme>/theme.conf`. `rice set <theme>` rewrites only the colour tokens of the files listed in `.config/rices/managed.list` and reloads what can reload live (waybar, borders, dunst, tray icons via `rice-tray`). `rice-menu` picks one from a menu. After a fresh install run `rice build` once (it generates each theme's `map.tsv`, `palette.sh`, `foot.ini`, `ui.sh` and `waybar.css`, which are not in git). On r2-d2 and C-3PO, `rice build` / `rice set` also write a `ghostty.conf` fragment that Ghostty includes. Edit colours only while green is active, then `rice scan && rice build`. Wallpapers are not in the repo; each theme looks for `wallpaper.jpg` in its folder (see `.config/rices/README.md`). The files in this repo are the green versions.

The theme switcher also reaches the office apps. `lo-h4ck3r-black` writes the current palette into LibreOffice's "h4ck3r" Application Colors scheme (when LibreOffice is open it only queues the change; the `libreoffice` and `soffice` wrappers apply it at the next start). `rice-craft-theme` sets the light/dark mode of the ArtCraft Flatpaks (WordCraft including a nightly profile, GridCraft, DeckCraft, PdfCraft, and Craft Anything) from the theme's background; their wrappers (`wordcraft`, `gridcraft`, `deckcraft`, `pdfcraft`, `craft-anything`) call it before launching. PdfCraft 0.8.0 has no light/dark setting of its own (it follows the system); later config paths are updated when present. `rice set` runs both.

At bspwm-wl start, `rice-host` reads `~/.config/rices/hosts.conf` and switches to the host's theme if needed (`r2-d2`/`r2d2` → r2d2, `c-3po`/`c3po` → c3po).

**Theme gallery** (same demo layout, one per rice; the backgrounds are solid colours, not the theme wallpapers):

| | |
|---|---|
| ![R2-D2](docs/media/rice-r2d2.png) R2-D2 | ![GitHub Dark](docs/media/rice-github-dark.png) GitHub Dark |
| ![Azure Glow](docs/media/rice-azure-glow.png) Azure Glow (solid background; its wallpaper isn't redistributable) | ![Monochrome Blue](docs/media/rice-monochrome-blue.png) Monochrome Blue |
| ![Monochrome Green](docs/media/rice-monochrome-green.png) Monochrome Green | ![Monochrome Orange](docs/media/rice-monochrome-orange.png) Monochrome Orange |

Fonts: the X11 session uses **DejaVu Sans Mono** (regular; Bold only for emphasis) with **Symbols Nerd Font** for icons, see [Fonts](#fonts). The Wayland sessions and the apps (GTK, Qt, foot, Ghostty, bemenu, dunst, qutebrowser UI, Emacs, Zed) use the same DejaVu Sans Mono, with Symbols Nerd Font Mono for icons. `.config/fontconfig/fonts.conf` makes it the default for monospace, sans-serif, serif and system-ui. Menus are one-line "dmenu top position bar" style on pure black.

> The bspwm-wl compositor source lives in a separate private repo. This repo only holds its config (`.config/bspwm-wl`).

## Customised bspwm-wl features

All media below was recorded in a separate headless bspwm-wl instance with demo windows only.

**Fork (compositor) features:**
- keybinds with key repeat (`bspc keybind`);
- sticky / picture-in-picture windows that follow the focused desktop, with their own border colours;
- marked-window border colour;
- presel and receptacle fixes;
- focus follows pointer without raising, plus `raise_floating_on_click`;
- Xwayland borders and Super-drag move/resize;
- Super + middle-drag floats and drags a tiled window;
- flicker-free resizes;
- nested popups kept on screen;
- optional popup borders (`popup_border_*`);
- screen capture, clipboard, hotplug and translucency;
- libinput config.

**This config adds:**
- window hints overlay (Super + G);
- rofi window picker (Super + Shift + G: current desktop, Super + Alt + Shift + G: all desktops);
- window switcher (Super + Tab);
- scratchpad with position memory (Super + S);
- minimize (Super + M);
- hide floats (Super + I);
- opacity toggle (Super + O);
- raise/lower (Super + Shift + [ / ]);
- smart move (Super + Shift + H/J/K/L);
- preselect / edge moves (Super + Alt + H/J/K/L);
- equal columns (Super + =; a horizontal stack counts as one column);
- equal row heights (Super + minus in the focused column, Super + Shift + minus on the whole desktop);
- undo the last window move (Ctrl + Alt + U);
- emoji picker (Super + Shift + `);
- `rice` themes (Super + Ctrl + Alt + T);
- waybar network module with right-click IP toggle: shows `<iface> <ip/cidr>` for every up interface with IPv4 (primary first, docker/bridge/veth/loopback skipped); the toggle is kept in `~/.local/state` so it survives logins;
- waybar tooltips (`.local/bin/waybar-tips`): bluetooth (adapter, connected devices with battery/codec), volume (default output/input, other devices, playback and recording apps), media players and a user card (host, uptime, kernel, Guix generations, session, load);
- on r2-d2 and C-3PO, waybar also has a GPU/memory widget (`.local/bin/waybar-gpu`) and a bot-cli widget (this host's bots); those helpers and the extra modules are on the machines and are not in the waybar config checked in here;
- window titles as "App: title" (e.g. `Brave: page`, `foot: btop`) in the bar and the pickers, cut to fit the monitor width (`wl-wintitle`, `wintitle.jq`; bash sets the terminal title in `prompt.sh`);
- login screen follows the wallpaper: `wl-wallpaper` copies the current wallpaper to `/var/lib/greeter-bg`, which the LightDM greeter uses (the `greeter-bg` service in each host's Guix system config).

The full key list is in [bspwm-wl keybindings](#bspwm-wl-keybindings).

| | |
|---|---|
| ![window hints](docs/media/feat-winhint.png) | ![rofi picker](docs/media/feat-winpick.png) |
| Super + G: window hints | Super + Shift + G: rofi picker |
| ![sticky and marked](docs/media/feat-sticky-marked.png) | ![presel](docs/media/feat-presel.png) |
| sticky (yellow) and marked (pink) borders | preselection feedback |

![tiling ops](docs/media/tiling-ops.gif): rotate, swap, presel insert, equal columns, float and sticky.

![sticky pip](docs/media/sticky-pip.gif): a sticky floating window (yellow border) stays on screen while switching desktops 1 → 2 → 3 → 1.

## Updates outside Guix

Clicking the bar's updates icon runs `guix-updates-run`: `guix pull`, `guix upgrade`, then `extra-updates`, then a re-check. `extra-updates` covers software Guix cannot see:

- **Craft apps** (WordCraft nightly, GridCraft, DeckCraft, PdfCraft, Craft Anything) are Flatpak bundles installed from GitHub releases, so neither guix nor `flatpak update` notices new ones. Per app it reads the channel from `~/.config/extra-updates/apps.tsv` (`stable`, `nightly`, or `hold` to leave an app alone), asks the GitHub releases API (unauthenticated, falls back to `gh` on a rate limit) and compares with `flatpak --user list`.
- **Flathub** user Flatpaks (Ghidra, Signal, ...) via `flatpak --user remote-ls --updates` and `flatpak --user update`.

```
extra-updates                  list, then ask [y/N] to install (when run in a terminal)
extra-updates --check          dry run: list only
extra-updates --apply [-y]     install everything found (-y = no prompts)
extra-updates --only gridcraft limit to matching app ids
```

Installing a Craft app downloads the bundle, checks SHA256 against `SHA256SUMS.txt` and the GPG signature in a throwaway `GNUPGHOME` that holds only the pinned ArtCraft release key (fingerprint `2B76 741B 414A AD6C D33E 6312 13A0 05C0 B9D7 C3ED`, stored in `.local/share/extra-updates/`), backs up `~/.var/app/<id>` to `~/backups`, refuses to touch a running app, installs, then runs `rice-craft-theme`. `guix-updates-loop` refreshes a cache every few hours (`~/.cache/extra-updates.json`); `waybar-guix-updates` adds the pending count to the bar number and lists the items in the tooltip.

## Layout

The repo mirrors `$HOME`, so every path here is the path it installs to.

```
.bashrc .bash_profile .profile .zshrc .zprofile .inputrc   shell
.Xresources .Xdefaults .xsession .gtkrc-2.0 .fehbg .dmrc    X11 / session
.gitconfig .guile guix-home-config.scm MiSTer.ini
.config/
  rices/        theme switcher: per-theme theme.conf, managed.list, lib/rice.py
  bspwm-wl/      bspwmrc, rules, flags, bin/ (wl-* helpers), waybar/, rofi/, wallselect.lua, solid/
  bspwm/         X11 session: bspwmrc, theme, sxhkdrc, polybar/, rofi/, scripts/
  niri/          config.kdl, waybar/, bin/
  fontconfig/    fonts.conf (DejaVu Sans Mono as the default family), conf.d (emoji, MS Office font aliases)
  xdg-desktop-portal(-wlr)/   screen-sharing portal config
  foot/ nvim/ doom/ zed/ qutebrowser/ vifm/ nnn/plugins/ mpv/ dunst/ gtk-3.0/ gtk-4.0/ qt5ct/ qt6ct/ ...
bootstrap/       post-deploy.sh and its data (Guix manifests, Flatpak pins, fonts list, LibreOffice defaults); not installed into $HOME
.local/bin/      launchers and helpers (rice, rice-menu, rice-tray, bemenu wrappers, chromium-profile, bsp-pip, bsp-pin, bspwm-sel, chromium-wl, floorp, slack, ...)
.local/share/    applications/*.desktop, wayland-sessions, wallpapers (two), icons/hicolor + Papirus-Dark tray overrides, emoji
```

Waybar configs live under the session that uses them (`.config/bspwm-wl/waybar`, `.config/niri/waybar`), not in `.config/waybar`. Polybar is under `.config/bspwm/polybar`. rofi themes are under both `.config/bspwm-wl/rofi` and `.config/bspwm/rofi`. bemenu is launched through wrappers in `.local/bin` (plus a Guix patch in `.config/guix/bemenu-gap20`).

Host-only, not in this repo: `~/.config/ghostty`, `~/.config/herdr`, `rice-host`, `~/.config/rices/hosts.conf`, and `.local/bin/waybar-gpu`. Guix System configs are not in this repo either; each desktop keeps its system config in its own private, host-specific tree.

## Install

```sh
git clone https://github.com/sys7mfaul7/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run      # see what would change
./install.sh                # symlink everything into $HOME
# or: ./install.sh --copy   # copy instead of symlink
# or: ./install.sh .config/bspwm-wl .local/bin   # just some parts
```

Anything already in the way is moved to `~/.dotfiles-backup-<timestamp>/`. Nothing is deleted. `README.md`, `install.sh`, `.gitignore` and `bootstrap/` are not installed into `$HOME`. Files that contain the placeholder `/home/USER` are always copied, with the placeholder replaced by your `$HOME`.

`./install.sh` will install the `.profile` / `.bash_profile` PATH lines above. It will not install Ghostty or herdr configs, because those are not in this repo. Log out and back in (or open a new login shell) after install so the PATH change is picked up.

## Deploy

`install.sh` only places files. Some things cannot travel as files, and copying them from another machine leaves **dangling `/gnu/store` symlinks**: Guix profiles and `guix build -r` roots are links into the store of the machine that built them. `bootstrap/post-deploy.sh` finishes the job on a new or migrated machine. It is POSIX sh, idempotent, never uses sudo, and backs up anything it replaces as `<file>.bak-postdeploy-<time>`.

```sh
git clone https://github.com/sys7mfaul7/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh                                  # 1. place the files
guix pull                                     # 2. (new Guix machine) and reconfigure, see "Guix System" below
bootstrap/post-deploy.sh --check              # 3. read-only health report, changes nothing
bootstrap/post-deploy.sh --plan               #    what is wrong + the exact guix commands (default mode)
bootstrap/post-deploy.sh --apply              # 4. fonts, fontconfig, launcher overrides, flatpak shim and apps, LibreOffice settings
bootstrap/post-deploy.sh --apply --guix       #    also run the guix commands (opt-in; see below)
bootstrap/post-deploy.sh --check              # 5. should now end with "0 problems"
```

`--only roots,flatpak,desktop,fonts,libreoffice,keys` limits it to some steps. `--check` exits 1 if anything is broken, so it also works as a post-clone test.

| Step | What it does |
|---|---|
| `roots` | Reads `bootstrap/guix-roots.tsv` and tests every root with `[ -e ]` (which sees a link into a missing store item as dangling). For each missing or dangling root it prints the rebuild commands: stale links are moved to `~/.dotfiles-stale-roots/<time>/` (never deleted), then `guix package -p <profile> -m <manifest>` or `guix build -r <root> -f <file>`. The manifests are in `bootstrap/guix/`. Dangling links it does not know about are listed as warnings. It runs guix only with `--guix`: the commands are yours to run, and a stale link is never removed silently. |
| `flatpak` | Checks the `flatpak` profile and the `~/.local/bin/flatpak` shim, adds the user Flathub remote, and installs the ArtCraft apps pinned in `bootstrap/flatpak-apps.tsv`. Each download is verified against its sha256 before `flatpak install`; a mismatch stops that app. |
| `desktop` | Installs the `ai.storyteller.*.desktop` overrides (Flatpak's own entries point at a path that does not exist here) and checks that `bspwm-wl-apps` puts `~/.local/share` first in `XDG_DATA_DIRS`, so the overrides win in the Super+Space menu. |
| `fonts` | Copies the Office-compatible fonts (Carlito, Caladea, Liberation; list in `bootstrap/office-fonts.list`) into `~/.local/share/fonts/office` from a font package found on the machine (system profile or the Flatpak runtime), installs the `Calibri -> Carlito` style aliases from `.config/fontconfig/conf.d/30-ms-office-aliases.conf`, and runs `fc-cache`. Fonts are never stored in this repo. |
| `libreoffice` | Merges docx, xlsx and pptx as the default save formats (`bootstrap/libreoffice-defaults.xcu.items`) and runs `lo-h4ck3r-black` for the rice colours. Only while LibreOffice is **not** running, because it rewrites `registrymodifications.xcu` on exit. Start LibreOffice once first on a fresh machine so the file exists. |
| `keys` | Check only: what the key bindings depend on. Super+G (`wl-winhint`: the winhint profile must import Gtk 3 and GtkLayerShell), Super+Shift+G, Super+Alt+Shift+G and Super+Tab (`wl-winpick`, `wl-winswitch`: `bspc`, `jq`, the patched `bemenu`), Super+Space (`j4-dmenu-desktop`, `foot`), Super+D (`fm-term`, `vifm`) and the rice helpers. |

Guix roots after a deploy (all machine-specific, all under `$HOME`):

| Root | Used by | Rebuild |
|---|---|---|
| `~/.guix-extra-profiles/winhint/winhint` | Super+G, `wl-winhint` | `guix package -p ~/.guix-extra-profiles/winhint/winhint -m bootstrap/guix/winhint-manifest.scm` |
| `~/.local/lib/bemenu-gap20-root` | every bemenu menu (the `bemenu` and `bemenu-run` wrappers) | `guix build -r ~/.local/lib/bemenu-gap20-root -f ~/.config/guix/bemenu-gap20/bemenu-gap20.scm` |
| `~/.guix-extra-profiles/flatpak/flatpak` | the `flatpak` shim, the ArtCraft apps | `guix package -p ~/.guix-extra-profiles/flatpak/flatpak -m bootstrap/guix/flatpak-manifest.scm` |
| `~/.local/opt/bspwm-wl/gcroot` | `bspc` and the bspwm-wl binaries (private repo) | `guix package -p ~/.local/opt/bspwm-wl/gcroot-$(hostname) -m bootstrap/guix/bspwm-wl-gcroot-manifest.scm`, then `ln -sfn gcroot-$(hostname) ~/.local/opt/bspwm-wl/gcroot` |
| `~/.local/opt/llama-libs-profile` | optional, llama.cpp builds | `guix package -p ~/.local/opt/llama-libs-profile -m bootstrap/guix/llama-libs-manifest.scm` |

These links, `/gnu/store` symlinks, `*-N-link` profile generations and `*-root` build links are in `.gitignore` and must never be committed. `post-deploy.sh --check` also fails if the repo tracks a symlink into `/gnu/store`. The bspwm-wl binaries themselves come from the private bspwm-wl repo; this repo only keeps the manifest for the libraries they run against. Add a new root by adding a line to `bootstrap/guix-roots.tsv` and its manifest to `bootstrap/guix/`.

### Machine-specific values

Nothing in this repo names a host, user or home directory. Shell scripts and configs that run through a shell use `$HOME` or `~`. A few programs cannot expand either, so those files use the placeholder **`/home/USER`** instead. `install.sh` always installs them as a **copy** with `/home/USER` replaced by your `$HOME`, even in symlink mode. Re-run `./install.sh` after editing one of them in the repo. Files with the placeholder:

- `.config/bspwm-wl/wallpaper`, `.config/bspwm-wl/wallpaper.last`
- `.config/btop/btop.conf`, `.config/geany/geany.conf`, `.config/gtk-3.0/bookmarks`
- `.config/qt5ct/qt5ct.conf`, `.config/qt6ct/qt6ct.conf`, `.config/.qmk-real/.qmk-real.ini`
- `.config/transmission-daemon/settings.json`, `.config/xdg-desktop-portal-wlr/config`
- `.local/share/applications/*.desktop` (launchers with `Exec=`/`Icon=` under `~/.local`), `.local/share/wayland-sessions/bspwm-wl.desktop`

List them any time with `git grep -l /home/USER`.

Other values to set for your own machine:

- `.config/brscan4/brsanenetdevice4.cfg`: the scanner's address is the placeholder `192.0.2.10`. Put your scanner's LAN IP there (or run `brsaneconfig4 -a ...`).

Guix System: this repo has no system config. Start from the installer's `config.scm` (or your own), add the nonguix channel from `.config/guix/channels.scm`, then:

```sh
guix pull        # uses .config/guix/channels.scm (nonguix)
sudo guix system reconfigure /path/to/your/config.scm
```

On these desktops, `.local/bin/guix-reconfig` runs the right `sudo guix system reconfigure -L <packages> <config>` for the machine (`-n` / `--dry-run` only prints the command). The Guix System config trees themselves stay in the private per-host repos.

Set your login password with `passwd` after the first boot.

Not included, supply them yourself:

- **Wallpapers.** Only the two current ones are in `.local/share/wallpapers/`. Drop your own images there; every session's wallpaper picker reads that folder.
- **Fonts** in `~/.local/share/fonts`: Symbols Nerd Font for X11 (see [Fonts](#fonts)). DejaVu Sans Mono comes from Guix (`font-dejavu`).
- **Secrets.** Any value set to `REPLACE_ME` needs your own key, for example in `.config/zed/settings.json` and `.config/transmission-daemon/settings.json`.
- **Doom Emacs core.** Clone Doom into `~/.config/emacs`, then run `doom sync`. `.config/doom` holds the personal config.

## bspwm-wl keybindings

The tables below match the bindings in use on r2-d2 and C-3PO. Some of them (Ghostty, screenshots, monitor keys, and others) are ahead of the `.config/bspwm-wl/bspwmrc` checked in here. In the tables, `(repeat)` means the key repeats while held. `$WB` is `~/.config/bspwm-wl/bin` and `$X11B` is `~/.local/bin`.

### apps / launchers

| Keys | Action |
|---|---|
| `super + t` | `foot` |
| `super + slash` | `colorpick` |
| `super + shift + t` | `foot --app-id=foot-float` |
| `super + ctrl + t` | `$HOME/.local/bin/ghostty` |
| `super + ctrl + shift + t` | `$HOME/.local/bin/ghostty --class=com.r2d2.ghostty.float` |
| `super + ctrl + alt + t` | `rice-menu` (colour theme picker) |
| `super + space` | `$HOME/.local/bin/bspwm-wl-apps` |
| `super + ctrl + space` | `$HOME/.local/bin/bspwm-wl-menu` |
| `super + d` | `fm-term vifm tiled user` |
| `super + shift + d` | `fm-term vifm float user` |
| `super + ctrl + d` | `fm-term vifm tiled sudo` |
| `super + ctrl + shift + d` | `fm-term vifm float sudo` |
| `super + alt + d` | `fm-term nnn tiled user` |
| `super + alt + shift + d` | `fm-term nnn float user` |
| `super + alt + ctrl + d` | `fm-term nnn tiled sudo` |
| `super + alt + ctrl + shift + d` | `fm-term nnn float sudo` |
| `super + c` | `$WB/wl-calc` |
| `super + b` | `chromium-wl` |
| `super + alt + shift + b` | `chromium-profile pick` (new window in a chosen profile) |
| `super + alt + shift + t` | `chromium-profile tag` (set/correct the focused window's profile tag) |
| `super + shift + b` | `bspc rule -a chromium-browser -o state=floating center=on rectangle=1204x1152+0+0 && chromium-wl` |
| `super + ctrl + b` | `qutebrowser` |
| `super + ctrl + shift + b` | `bspc rule -a qutebrowser -o state=floating center=on rectangle=1204x1152+0+0 && qutebrowser` |
| `super + ctrl + e` | `emacsclient -c -a ""` |
| `super + ctrl + shift + e` | floating `emacsclient -c -a ""` |
| `super + y` | `foot -e nnn` |
| `super + m` | `$WB/wl-minimize` |
| `super + n` | `foot -e nvim` |
| `super + shift + n` | `foot --app-id=foot-float -e nvim` |
| `super + e` | `zed` |
| `super + shift + e` | `bspc rule -a dev.zed.Zed -o state=floating center=on rectangle=1600x900+0+0; zed` |
| `super + v` | `$WB/wl-clip` |
| `super + alt + c` | `$WB/wl-clip` |
| `super + alt + shift + c` | `$WB/wl-autocenter toggle` (wide monitor: centre a lone window at 1/3 width) |
| `super + shift + Left/Right` (or `h`/`l`) | lone centred window on a wide monitor: slide left / centre / right slot (`wl-autocenter move`); at the edge it moves to the next monitor as before |
| `super + alt + v` | `pavucontrol` |
| `super + alt + n` | `$WB/wl-bartui network` |
| `super + alt + b` | `bt-menu` |
| `super + alt + p` | `$WB/wl-powermenu` |
| `super + alt + x` | `tessen -d rofi` (pass picker) |
| `super + alt + o` | `$WB/wl-scratchterm` |
| `super + alt + h` | `pkill -USR1 -x .waybar-real` |
| `super + alt + u` | `pkill -USR1 -x .waybar-real` |
| `ctrl + alt + w` | `$WB/wl-barreset` |
| `super + F1` | `keyhelp-menu` (searchable list of all hotkeys) |
| `super + F10` | `hermes-portrait-menu` |
| `super + ctrl + Escape` | `llm-panel menu` (same as the waybar LLM widget) |
| `super + ctrl + shift + Escape` | `ai-up` (start the local AI services) |

### session

| Keys | Action |
|---|---|
| `ctrl + super + alt + p` | `loginctl poweroff` |
| `ctrl + super + alt + Delete` | `loginctl reboot` |
| `ctrl + super + alt + q` | `bspc quit` |
| `super + alt + q` | `bspc quit` |
| `ctrl + alt + l` | `swaylock` in the active rice colours |
| `ctrl + super + alt + k` | `bspc node -k` |
| `ctrl + super + alt + r` | reload `$HOME/.config/bspwm-wl/bspwmrc` |
| `ctrl + alt + b` | reload the config and notify |

### media keys

| Keys | Action |
|---|---|
| `XF86MonBrightnessUp` | `$HOME/.local/bin/sys-brightness up` |
| `XF86MonBrightnessDown` | `$HOME/.local/bin/sys-brightness down` |
| `XF86AudioRaiseVolume` | `$HOME/.local/bin/sys-volume up` |
| `XF86AudioLowerVolume` | `$HOME/.local/bin/sys-volume down` |
| `XF86AudioMute` | `$HOME/.local/bin/sys-volume mute` |
| `XF86AudioNext` | `$HOME/.local/bin/sys-media next` |
| `XF86AudioPrev` | `$HOME/.local/bin/sys-media prev` |
| `XF86AudioPlay` | `$HOME/.local/bin/sys-media toggle` |
| `XF86AudioStop` | `$HOME/.local/bin/sys-media stop` |

### close / state / flags

| Keys | Action |
|---|---|
| `super + shift + w` | `$X11B/bspwm-sel kill` |
| `super + w` | `$X11B/bspwm-sel close` |
| `super + q` | `qalculate-gtk` (floating, centred) |
| `ctrl + alt + q` | `bspc quit` |
| `super + shift + alt + w` | close every window on this desktop |
| `super + f` | `$X11B/bspwm-sel float` |
| `super + shift + f` | `$WB/wl-fullscreen fake` (fullscreen below the bar) |
| `super + alt + shift + f` | `$WB/wl-fullscreen real` (real fullscreen, bar hidden) |
| `ctrl + alt + h` | `$WB/wl-hidenode --menu` |
| `super + p` | `$X11B/bspwm-sel pin` |
| `super + shift + p` | `bsp-pip` |
| `super + shift + alt + p` | `bsp-pip --big` |
| `ctrl + alt + u` | `bspwm-undo restore` (undo the last window move) |
| `super + Escape` | close a bemenu/rofi/pinentry menu that lost focus |

### layout

| Keys | Action |
|---|---|
| `super + u` | `bspc node @parent -R 90` (same as Super+R: rotate this split) |
| `super + r` | rotate this split clockwise |
| `super + shift + r` | rotate this split back |
| `super + ctrl + r` | rotate the whole desktop |
| `super + ctrl + shift + r` | rotate the whole desktop back |
| `super + ctrl + alt + b` | `bspc node @/ -B` (balance) |
| `super + ctrl + equal` | `$WB/wl-center` |
| `super + shift + equal` | `$WB/wl-center fit` |
| `super + plus` | `$WB/wl-center fit` |
| `super + a` | `bspc node -f @parent` |
| `super + shift + a` | back down to a leaf window |

### desktops

| Keys | Action |
|---|---|
| `super + bracketleft` | previous desktop on this monitor |
| `super + bracketright` | next desktop on this monitor |
| `super + apostrophe` | last desktop |
| `super + shift + apostrophe` | send the focused window to the last desktop |
| `super + alt + shift + apostrophe` | send the focused window to the last desktop and follow |
| `ctrl + super + alt + l` | `$WB/wl-blank` |
| `super + Prior` | next desktop on this monitor |
| `super + Next` | previous desktop on this monitor |
| `super + shift + Prior` | `$X11B/bspwm-sel shift next` |
| `super + shift + Next` | `$X11B/bspwm-sel shift prev` |
| `super + alt + shift + Prior` | `$X11B/bspwm-sel shiftfollow next` |
| `super + alt + shift + Next` | `$X11B/bspwm-sel shiftfollow prev` |

_In the loop below, `$i` is 1-9 or 0, and `$n` is desktop 1-10._

| Keys | Action |
|---|---|
| `super + $i` | `bspc desktop -f focused:^$n` (focused monitor only) |
| `super + ctrl + $i` | `bspc node -d focused:^$n` |
| `super + shift + $i` | `$X11B/bspwm-sel send $i` |
| `super + alt + shift + $i` | `$X11B/bspwm-sel sendfollow $i` |

### monitors

| Keys | Action |
|---|---|
| `super + period` | focus the next monitor (left-to-right, top-to-bottom) |
| `super + comma` | focus the previous monitor |
| `super + shift + period` | send the marked/focused window(s) to the next monitor, no follow |
| `super + shift + comma` | send to the previous monitor, no follow |
| `super + alt + shift + period` | send to the next monitor and follow |
| `super + alt + shift + comma` | send to the previous monitor and follow |
| `super + ctrl + alt + shift + period` | move this workspace's windows to the next monitor |
| `super + ctrl + alt + shift + comma` | move this workspace's windows to the previous monitor |
| `super + ctrl + alt + m` | `$WB/wl-monitors pick` (C-3PO: `ctrl + alt + m`) |

### focus / cycle

| Keys | Action |
|---|---|
| `alt + Tab` | `$WB/wl-cycle-local prev` |
| `alt + shift + Tab` | `$WB/wl-cycle-local next` |
| `super + Tab` | `$WB/wl-winswitch` |
| `super + shift + Tab` | `$WB/wl-winswitch` |
| `super + g` | `$WB/wl-winhint` (letter = focus, Shift+letter = swap) |
| `super + alt + shift + g` | `$WB/wl-winpick` (rofi hint list, all desktops) |
| `super + shift + g` | `$WB/wl-winpick local` (current desktop only) |
| `super + ctrl + Tab` | `$WB/wl-cycle-local next` |
| `super + ctrl + shift + Tab` | `$WB/wl-cycle-local prev` |
| `super + backslash` | focus the last window |
| `super + shift + backslash` | swap with the last window |
| `super + alt + shift + backslash` | swap with the last window and follow |

_In the loops below, `$k` is h/j/k/l or the arrow keys, and `$dir` is west/south/north/east._

| Keys | Action |
|---|---|
| `super + $k` | `$WB/wl-monitors focusdir $dir` (stay on this monitor; at its edge, cross to the monitor in `$dir`) |
| `super + shift + $k` (repeat) | `$WB/wl-smartmove $dir` |
| `ctrl + alt + $k` | `bspc node -s $dir.local` |
| `super + alt + $k` | `$WB/wl-altdir $dir` (floating: edge, tiled: presel) |
| `super + alt + shift + Left` (repeat) | move a floating window left 80 px |
| `super + alt + shift + Right` (repeat) | move a floating window right 80 px |
| `super + alt + shift + Up` (repeat) | move a floating window up 80 px |
| `super + alt + shift + Down` (repeat) | move a floating window down 80 px |

### preselection

| Keys | Action |
|---|---|
| `super + ctrl + v` | `bspc node -p south` |
| `super + ctrl + q` | `bspc node -p cancel` |
| `super + alt + Escape` | cancel preselection (also a pending smart-move) |
| `super + Return` | `$X11B/bspwm-sel toggle` |
| `super + shift + Escape` | `$X11B/bspwm-sel clear` |

### resize

| Keys | Action |
|---|---|
| `super + ctrl + Up` (repeat) | `$X11B/bspwm-cresize shrink v` |
| `super + ctrl + Down` (repeat) | `$X11B/bspwm-cresize grow v` |
| `super + ctrl + Left` (repeat) | `$WB/wl-autocenter resize shrink || $X11B/bspwm-cresize shrink h` (lone centred window on a wide monitor: narrower) |
| `super + ctrl + Right` (repeat) | `$WB/wl-autocenter resize grow || $X11B/bspwm-cresize grow h` (lone centred window: wider) |
| `super + KP_Add` (repeat) | `$X11B/bspwm-resize grow` |
| `super + KP_Subtract` (repeat) | `$X11B/bspwm-resize shrink` |

### scratchpad

| Keys | Action |
|---|---|
| `super + s` | `$WB/wl-scratch toggle` |
| `super + shift + s` | `$WB/wl-scratch add` |
| `super + ctrl + s` | `$WB/wl-scratch remove` |

### desktop rename / equal columns and rows

| Keys | Action |
|---|---|
| `super + alt + equal` | `$WB/wl-rename` (type a name; `-` or `reset` = default number; Esc cancels) |
| `super + equal` | `$WB/wl-eqkey` (floating: centre, tiled: equal-width columns) |
| `super + KP_Equal` | `$WB/wl-eqkey` (keypad `=`: same as Super+=) |
| `super + shift + KP_Equal` | `$WB/wl-center fit` |
| `super + ctrl + alt + equal` | `$WB/wl-eqcols -r` (equal columns and equal rows in each column) |
| `super + minus` | `$WB/wl-eqrows` (equal row heights in the focused window's column; keypad minus still shrinks) |
| `super + shift + minus` | `$WB/wl-eqrows --all` (equal row heights in every column, widths unchanged) |

### window stacking / minimize / floats / opacity / emoji

| Keys | Action |
|---|---|
| `super + shift + bracketleft` | `$WB/wl-stack raise` |
| `super + shift + bracketright` | `$WB/wl-stack lower` |
| `super + i` | `$WB/wl-hidefloats` |
| `super + o` | `$WB/wl-opacity` |
| `super + shift + grave` | `$WB/wl-emoji` |
| `super + alt + w` | `$WB/wl-wallselect` |
| `super + ctrl + w` | `$WB/wl-wallpaper toggle` (wallpaper on/off, plain black) |

### screenshots

Print takes the focused window, Shift+Print a region, and Super+Shift+Alt+Print the whole screen. Ctrl saves the file, Super opens it in the editor, and both together save and edit.

| Keys | Action |
|---|---|
| `Print` | `$WB/wl-shot window` |
| `ctrl + Print` | `$WB/wl-shot window save` |
| `super + Print` | `$WB/wl-shot window edit` |
| `ctrl + super + Print` | `$WB/wl-shot window save edit` |
| `shift + Print` | `$WB/wl-shot area` |
| `ctrl + shift + Print` | `$WB/wl-shot area save` |
| `super + shift + Print` | `$WB/wl-shot area edit` |
| `ctrl + super + shift + Print` | `$WB/wl-shot area save edit` |
| `super + shift + alt + Print` | `$WB/wl-shot full` |
| `ctrl + super + shift + alt + Print` | `$WB/wl-shot full save` |

Mouse: Super + left-drag moves a window, and Super + right-drag resizes it. Focus follows the mouse, and a click raises the window. The mouse is set up left-handed.

Bar: clicking the dots (󰇙) between the Guix logo and the workspaces opens the window switcher (`wl-winswitch`). In Niri the same dots open the overview (`niri msg action toggle-overview`).

X11 bspwm uses mostly the same keys, listed under [X11 keybindings](#x11-keybindings). Niri's equivalents are in `.config/niri/config.kdl` (including the Ghostty bindings, which match bspwm-wl on the machines). Super+T still opens `foot` there too.

## X11 bspwm

The X11 session is our own: `bspwm` + `sxhkd` + `polybar` + `rofi` + `dunst`, all written for this repo. Everything lives in `.config/bspwm`:

```
.config/bspwm/
  bspwmrc        session start: input, monitors, DPI, theme, bar, autostart
  theme          THE one file for fonts, colours, borders, gaps, bar height, cursor, terminal
  sxhkdrc        key bindings (a "# text" line above each binding is its help text)
  polybar/       config.ini (colours and fonts come from generated/polybar.ini)
  rofi/          dmenu.rasi (one-line menu), windows.rasi (window switcher)
  scripts/       dpi, theme-apply, bar, launcher, power-menu, screenshot, wallselect, ...
  picom.conf     compositor (only shadows/opacity rules; picom is optional)
  menu.csv       right-click desktop menu (jgmenu)
  generated/     written at every start by scripts/theme-apply; not in git
```

Shared helpers in `.local/bin`: `sys-volume`, `sys-brightness`, `sys-media` (media keys, also used by bspwm-wl and niri), `polybar-ws`, `polybar-wintitle`, `display-auto`, `rofi-calc`, `rofi-emoji`, `bsp-*`, `bspwm-*`.

Start it from the display manager's **bspwm** entry, or with `startx`/`.xsession` (no argument = bspwm).

### Fonts

Requirements:

- **DejaVu Sans Mono**: the text font everywhere, in every session and app (Guix: `font-dejavu`). `.config/fontconfig/fonts.conf` sets it as the default family.
- **Symbols Nerd Font** (families `Symbols Nerd Font` and `Symbols Nerd Font Mono`): icons in the bar, menus and notifications (polybar and the bspwm-wl and niri waybars). Get `NerdFontsSymbolsOnly.zip` from the [ryanoasis/nerd-fonts releases](https://github.com/ryanoasis/nerd-fonts/releases), unzip it into `~/.local/share/fonts/NerdFontsSymbolsOnly/` and run `fc-cache -f`. Font files are not in this repo.

Text uses the regular weight (DejaVu calls it *Book*); **Bold** is used only for emphasis.

**Changing the font.** The font is defined once, in `.config/bspwm/theme`:

```sh
FONT_FAMILY="DejaVu Sans Mono"   # any name from: fc-list : family
FONT_STYLE="Book"                # normal weight (Regular/Book)
FONT_EMPH_STYLE="Bold"           # emphasis only
FONT_SIZE="11"                   # points
ICON_FONT="Symbols Nerd Font Mono"
```

Edit it and press `ctrl + super + alt + s` (reload) or log in again. `scripts/theme-apply` regenerates the polybar, rofi, dunst, xsettingsd (GTK/Qt) and jgmenu settings from it.

### DPI and sizes

All sizes are in **points**, so they follow the screen DPI. At login `scripts/dpi`:

1. reads the physical size of the primary (or first connected) output from `xrandr`,
2. computes DPI = pixels x 25.4 / mm (screens under 18" are treated as laptops and scaled by 0.6, since they are viewed closer),
3. rounds to a multiple of 24 (96, 120, 144, ...) and keeps it between 96 and 288 (96 if the size is unknown),
4. applies it with `xrdb -merge` (`Xft.dpi`, antialias, hintslight, no subpixel) and exports `XFT_DPI`.

To force a value, put a number in `~/.config/bspwm/dpi` (for example `echo 120 > ~/.config/bspwm/dpi`) or export `BSPWM_DPI=120` before starting the session. `dpi` with no argument prints the value it would use.

Reference look at 96 DPI: 11 pt text, bar 16.5 pt = 22 px (the bspwm-wl and niri waybars are 22 px too). At 144 DPI the bar is 33 px. Polybar's `dpi` and rofi's `dpi` are set to the session DPI, the cursor is 24 px x DPI/96, and GTK/Qt get it through xsettingsd and `QT_FONT_DPI`.

Bar text and icons are centred with per-font vertical offsets in `theme` (`BAR_YOFF_TEXT`, `BAR_YOFF_ICON`, `BAR_YOFF_ICON_BIG`, pixels at 96 DPI, + = down). `theme-apply` scales them with the DPI (3/2/3 at 96 DPI become 5/3/5 at 144). If you change the font, rerun `theme-apply` and nudge these until digits and icons line up.

Apps that do **not** follow the session DPI (fixed sizes, change them by hand):

| App | Where the size is set |
|---|---|
| xterm | `faceSize` in `.Xresources` |
| foot | `font` / `pad` in `.config/foot/foot.ini` (rice colours via `current/foot.ini`) |
| Ghostty (on the machines) | `font-family` / `font-size` in `~/.config/ghostty/config` (colours via `rices/current/ghostty.conf`) |
| zathura | `font` in `.config/zathura/zathurarc` |
| GTK 2 apps | `gtk-font-name` in `.gtkrc-2.0` |
| bspwm-wl and niri bars | `font-size` in `.config/bspwm-wl/waybar/style.css`, `.config/niri/waybar/style.css` |
| Wayland notifications | `font` in `.config/dunst/dunstrc` (X11 uses the generated one) |

### Misc third-party apps and tools

On the Waybar bars (bspwm-wl and niri), clicking the network widget opens the GUI `nm-connection-editor` and clicking bluetooth opens `blueman-manager`; the terminal tools are still there, with `nmtui` on a middle-click of the network widget (right-click toggles the interface and IP) and `bluetui` on a right-click of bluetooth. The X11 polybar keeps `nmtui` and `bluetui` on left-click, with the network GUI on right-click. `super + alt + n` always opens `nmtui`. The icon theme is **Papirus-Dark** (Guix `papirus-icon-theme`) and the cursor **Adwaita** (`adwaita-icon-theme`), set in `theme` (`ICON_THEME`, `CURSOR_THEME`), GTK 2/3/4 settings, qt5ct/qt6ct, `.Xresources`, `.icons/default` and the niri config; GTK is Adwaita-dark with our green `gtk.css`. `scripts/lock` uses `i3lock` if installed and falls back to `slock`. **KeePassXC** (also the Secret Service keyring) starts from `.local/bin/keepassxc-r2d2`, which both the login autostart (bspwm-wl and X11) and the app launcher entry (`.local/share/applications/org.keepassxc.KeePassXC.desktop`) use. It sets `QT_QPA_PLATFORMTHEME=qt5ct` so KeePassXC (a Qt5 app, Classic theme) gets the rice colours, and opens both databases (`~/.keepassxc/Personal-Passwords.kdbx` and `Work-Passwords.kdbx`) so each asks to unlock; it is single instance, so the launcher just raises a running window. At login it starts 3 s after the bar so its tray icon appears. Set **Tray icon type** to *Monochrome (light)*: the rice-coloured tray keys in `.local/share/icons/Papirus-Dark/*/panel/keepassxc-monochrome-light*.svg` override Papirus-Dark's white ones. `kbd-layout`, `pass-menu` and `android-mount` need `setxkbmap`, `pass` and `simple-mtpfs`.

### X11 keybindings

From `.config/bspwm/sxhkdrc` (press `super + F1` for the same list in a menu). `{a,b}` means one binding per choice, in order; `{shift + }` means "with or without shift".

### launching

| Keys | Action |
|---|---|
| `super + {shift + }t` | terminal (shift: floating) |
| `super + ctrl + {shift + }t` | plain xterm (shift: floating) |
| `super + alt + t` | pick which terminal to open |
| `super + space` | app launcher (one-line menu at the top) |
| `super + ctrl + space` | run a command |
| `super + {shift + }b` | chromium (shift: floating) |
| `super + ctrl + {shift + }b` | qutebrowser (shift: floating) |
| `super + e` | zed (shift: floating 1600x900) |
| `super + shift + e` | ″ |
| `super + ctrl + {shift + }e` | emacs (shift: floating) |
| `super + {shift + }n` | neovim in xterm (shift: floating) |
| `super + y` | nnn in a floating terminal |
| `super + {shift + ,ctrl + ,ctrl + shift + }d` | vifm (shift: floating, ctrl: as root) |
| `super + alt + {shift + ,ctrl + ,ctrl + shift + }d` | nnn (shift: floating, ctrl: as root) |
| `super + q` | qalculate (floating) |
| `super + alt + v` | volume mixer |
| `super + alt + o` | drop-down scratch terminal |

### menus and tools

| Keys | Action |
|---|---|
| `super + F1` | show this list |
| `super + c` | calculator (bc) |
| `super + shift + grave` | emoji picker |
| `super + {v,alt + c}` | clipboard history |
| `super + slash` | colour picker |
| `super + alt + w` | wallpaper picker |
| `super + ctrl + w` | wallpaper on / plain black |
| `super + alt + s` | screenshot menu |
| `{shift + }Print` | screenshot: area / whole screen (saved and copied) |
| `super + Print` | flameshot |
| `super + alt + n` | network (nmtui) |
| `super + alt + b` | bluetooth |
| `super + alt + a` | mount an Android phone |
| `super + alt + k` | keyboard layout |
| `super + alt + x` | password store |
| `super + alt + p` | power menu |
| `~button3` | desktop right-click menu |
| click the bar dots (󰇙) | window list (rofi, dmenu theme) |

### session

| Keys | Action |
|---|---|
| `ctrl + super + alt + {p,Delete,q,k,s}` | poweroff / reboot / log out / xkill / reload the session |
| `ctrl + alt + q` | log out |
| `super + Escape` | reload key bindings |
| `super + alt + {h,u}` | hide / show the bar |
| `ctrl + alt + l` | lock the screen |
| `ctrl + super + alt + l` | screen off now, no lock (any input wakes it) |
| `ctrl + alt + {plus,minus,t}` | opacity of the focused window: less / more / reset |
| `super + o` | toggle opacity of the focused window |
| `XF86MonBrightness{Up,Down}` | brightness |
| `XF86Audio{RaiseVolume,LowerVolume,Mute}` | volume |
| `XF86Audio{Next,Prev,Play,Stop}` | media player |

### windows

| Keys | Action |
|---|---|
| `super + {shift + }x` | close / kill |
| `super + {shift + }w` | close / kill (respects a marked selection) |
| `super + shift + alt + w` | close every window on this desktop |
| `super + n ; {x,k}` | then x: close, k: kill all other windows here |
| `super + n ; m` | then m: pull all marked windows here |
| `super + n ; {1-9}` | then 1-9: pull every window from that desktop here |
| `super + f` | floating toggle |
| `super + shift + f` | fullscreen toggle |
| `super + p` | pin on all desktops |
| `super + shift + {alt + }p` | picture-in-picture (alt: bigger) |
| `super + m` | minimize to the hidden M desktop |
| `ctrl + alt + h` | bring back a minimized / hidden window |
| `super + i` | hide / show all floating windows here |
| `super + {shift + ,ctrl + }s` | scratchpad: toggle / add focused / remove focused |
| `super + {Left,Down,Up,Right}` | focus in a direction |
| `super + shift + {Left,Down,Up,Right,h,j,k,l}` | move (tiled: swap, floating: nudge) |
| `ctrl + alt + {Left,Down,Up,Right}` | swap with the neighbour |
| `alt + {shift + }Tab` | previous / next window |
| `super + Tab` | window switcher with previews (hold Super, tap Tab; shift: backwards) |
| `super + shift + Tab` | ″ |
| `super + shift + {bracketleft,bracketright}` | raise / lower in the stack |
| `super + {equal,KP_Equal}` | floating: centre the window; tiled: equal-width columns (keypad = too) |
| `super + shift + KP_Equal` | centre floating window at 50% x 80% |
| `super + {ctrl + equal,shift + equal,plus}` | centre floating window (shift / plus: 50% x 80%) |
| `super + alt + shift + {Left,Down,Up,Right}` | move floating window fast (80 px, repeats while held) |
| `super + {KP_Add,minus,KP_Subtract}` | grow / shrink |
| `super + ctrl + {Up,Down,Left,Right}` | grow / shrink around the centre |
| `super + alt + {plus,minus}` | tiled window bigger / smaller |
| `super + ctrl + {plus,minus}` | floating window bigger / smaller |
| `super + a` | select parent (repeat to climb) / back down to a window |
| `super + shift + a` | ″ |
| `super + g` | window groups: toggle / join neighbour / next / previous |
| `super + ctrl + shift + {Left,Down,Up,Right}` | ″ |
| `super + ctrl + {shift + }Tab` | ″ |

### layout and preselection

| Keys | Action |
|---|---|
| `super + alt + {Left,Down,Up,Right}` | floating: snap to that edge (below the bar); tiled: preselect (press again to cancel) |
| `super + ctrl + {v,q}` | preselect below / cancel |
| `super + alt + Escape` | cancel preselection (also a pending smart-move) |
| `super + {Return,shift + Escape}` | move into the preselected spot / clear the selection |
| `super + u` | rotate the split of this window |
| `super + {shift + }r` | rotate the whole desktop |
| `super + ctrl + alt + b` | balance |
| `super + ctrl + alt + equal` | equal columns and equal rows in each column |

### desktops

| Keys | Action |
|---|---|
| `super + {ctrl + }{1-9,0}` | go to desktop 1-10 / send window there |
| `super + {alt + }shift + {1-9,0}` | send window to desktop 1-10 (alt: and follow) |
| `super + {bracketleft,bracketright}` | previous / next desktop |
| `super + {Next,Prior}` | previous / next desktop on this monitor |
| `super + {alt + }shift + {Next,Prior}` | send window left / right (alt: and follow) |
| `super + {shift + }apostrophe` | last desktop |
| `super + ctrl + r` | rename this desktop |

## License

These are personal configs, shared as-is. Third-party pieces keep their own licenses.
