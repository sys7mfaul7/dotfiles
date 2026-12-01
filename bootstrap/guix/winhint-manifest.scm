;; Profile behind Super+G (wl-winhint): Python with GTK 3 and gtk-layer-shell.
;; Rebuild:  guix package -p ~/.guix-extra-profiles/winhint/winhint -m bootstrap/guix/winhint-manifest.scm
;; (bootstrap/post-deploy.sh prints this exact command when the profile is missing or dangling.)
(specifications->manifest
 '("python" "python-pygobject" "gtk+" "gtk-layer-shell" "gobject-introspection"))
