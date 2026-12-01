;; flatpak in its own profile, so it never clashes with the dconf/glib in the main profile.
;; Rebuild:  guix package -p ~/.guix-extra-profiles/flatpak/flatpak -m bootstrap/guix/flatpak-manifest.scm
;; ~/.local/bin/flatpak is a shim that execs this profile's flatpak.
(specifications->manifest '("flatpak"))
