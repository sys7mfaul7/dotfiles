;; Runtime libraries for the (private) bspwm-wl build and its bspc: kept in a GC-rooted profile
;; so the binaries in ~/.local/opt/bspwm-wl never depend on an unrooted /gnu/store path.
;; Rebuild:  guix package -p ~/.local/opt/bspwm-wl/gcroot-$(hostname) -m bootstrap/guix/bspwm-wl-gcroot-manifest.scm
;;           ln -sfn gcroot-$(hostname) ~/.local/opt/bspwm-wl/gcroot
;; The binaries are not in this repo; see the private bspwm-wl repo for how they are built.
(specifications->manifest
 '("gcc-toolchain" "libdrm" "libinput" "libxkbcommon" "pixman" "wayland" "wlroots"))
