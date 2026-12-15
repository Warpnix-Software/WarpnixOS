# WarpnixOS

W​arpnixOS is an Ubuntu-based Linux distribution developed by
Warpnix Software.

## Source tree

- `applications/` — WarpnixOS applications
- `assets/` — distribution artwork and media
- `build/` — image production configuration and scripts
- `config/` — system, desktop, and installer configuration
- `installer/` — Calamares and Krill installer components
- `packaging/` — package inventories and manifests
- `themes/` — GRUB and desktop themes
- `usr/` — distribution identity files

## Image production

The current image production workflow uses Penguins' Eggs.
See `build/eggs/README.md`.

Build configuration is preserved as source material. An ISO build
has not been validated as reproducible from a clean environment.

## License

See `LICENSE` for licensing information.
