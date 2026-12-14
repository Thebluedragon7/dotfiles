# Documentation

- `README.md` — repository purpose, Stow workflow, backup/restore, checks, exclusions.
- `docs/package-inventory.md` — installed-state package inventory.
- `docs/legacy-scripts.md` — legacy installer assessment and quarantine.
- `packages/README.md` — reference-inventory policy and source separation.
- `packages/foreign/provenance.md` — foreign-package provenance assessment; foreign is not automatically AUR.
- `packages/mise/README.md` — mise, system, and transitional runtime inventory.
- `packages/gnome/extensions.txt` — installed, enabled, disabled, and stale GNOME extension inventory.
- `packages/gnome/vendored.md` — historical vendored extension record; source removed.
- `packages/flatpak/remotes.md` — Flatpak remotes, scope, and runtime policy.
- `system/ly/README.md` — LY reference policy and sanitized example.
- `system/ly/config.example.ini` — sanitized LY configuration reference.
- `stow/README.md` — Stow package rules.
- `stow/nvim/README.md` — Neovim configuration layout, keymaps, LSP/Mason, and formatting.
- `archive/README.md` — archived installers and legacy configurations.

## Reproducibility note

The package files are reference inventories, not immutable snapshots. Arch
repository packages, AUR packages, Flatpak versions, and GNOME extension
versions change. Do not claim exact reproducibility from package names alone.
