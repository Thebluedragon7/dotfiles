# dotfiles

User-level dotfiles for an Arch Linux GNOME workstation, managed with GNU Stow.
Package inventories under `packages/` are **reference lists only**. This
repository does not install packages, provision a workstation, or modify system
configuration.

## Current state

- Deployed Stow packages: `zsh`, `kitty`, `starship`, `bottom`, `nvim`, `tmux`,
  `zed`, and `glow`.
- Prepared but **not deployed**: `mise`. The active
  `~/.config/mise/config.toml` is a regular file, not a Stow symlink.
- Archived legacy installers are under `archive/legacy-install/`. They are
  non-executable and must never be run.
- There is no root installer, bootstrap script, or automated Stow deployment.
- Legacy configuration copies are preserved under `archive/legacy-configs/`.

## Repository layout

```text
stow/        GNU Stow packages, one independent package per application
packages/    Passive reference inventories; no installers
scripts/     Reviewed backup/restore tooling and repository checks
archive/     Non-executable historical installers and legacy configurations
system/      System reference notes (LY); never Stow-managed
docs/        Package inventory, legacy-script assessment, maintenance notes
assets/      Retained images
desktop/     GNOME reference notes
```

## Stow workflow

Each application has an independent package under `stow/`. Apply packages
manually, one at a time, after a backup:

```bash
stow --simulate --verbose --no-folding -d stow -t "$HOME" <package>
stow --verbose --no-folding -d stow -t "$HOME" <package>
```

Rules:

- Use `--no-folding`.
- Simulate before every deployment.
- Apply one package per invocation; never use wildcard package lists.
- Never use `stow --adopt` without an explicit review.
- Never treat `system/` as a Stow package.
- Back up conflicting files and symlinks before replacing them.
- Do not deploy `mise` unless the change is separately reviewed.

## Backup and restore

The reviewed tools live in `scripts/` and are independent of Stow:

```bash
scripts/backup.sh --source-home "$HOME" --backup-root /path/outside/repo \
  --tag <tag> --paths-file <file>

scripts/restore.sh --backup-root /path/outside/repo --backup <tag> \
  --target-home "$HOME"            # dry-run
scripts/restore.sh ... --apply     # explicit restore
```

Keep backups outside the repository. Restoration is dry-run by default and
requires `--apply`.

## Repository checks

```bash
make check    # syntax, Stow file presence, reference-list checks
make tree     # print the prepared Stow tree
```

`scripts/check-repo.sh` is read-only. It validates reference-list syntax and
duplicates, hardware/manual separation, Flatpak IDs, pnpm JSON, archived-file
modes, and the absence of the abandoned installer framework. It does not query
package managers, Stow, services, or system configuration.

## Package inventories

The files under `packages/` document what was installed on this workstation.
They are **reference lists, not desired state and not installers**.

- Native official-repository lists: `packages/native/`
- Confirmed AUR packages only: `packages/aur/`
- Foreign/probable-AUR provenance: `packages/foreign/provenance.md`
- Flatpak applications and scope: `packages/flatpak/`
- Global pnpm pins: `packages/pnpm/global.json`
- mise/system runtime inventory: `packages/mise/README.md`
- GNOME extension inventory: `packages/gnome/extensions.txt`

`packages/native/hardware.txt` is machine-specific and must be reviewed before
any manual installation. `packages/native/manual.txt` contains protected,
deprecated, transitional, or purpose-unresolved packages.

`pacman -Qm` means **foreign**, not automatically AUR. Only packages with
established local origin evidence are listed under `packages/aur/`.

Installing anything from these lists is a manual workstation task. Run the
package manager yourself, review the current repository state first, and do not
treat package names as immutable version pins.

## Machine-specific settings

- Hardware packages: `packages/native/hardware.txt` (reference only).
- Protected/manual packages: `packages/native/manual.txt` (reference only).
- System reference material: `system/` (never Stow-managed).
- LY: `system/ly/` documents a sanitized reference; `/etc/ly` is not managed.
- The active mise config is a regular file; the Stow package is prepared but not
  deployed.

## Intentionally not automated

- Native, AUR, Flatpak, mise, or pnpm installation.
- Stow deployment, conflict backup, or rollback scripting.
- GNOME settings, dconf, and extension installation/state.
- Docker, Cloudflare, Portainer, LY, and system services.
- SSH/GPG keys, Git identity, browser profiles, and OpenCode data.
- NVM/pyenv cleanup.

## Documentation

- `docs/package-inventory.md` — installed-state package inventory.
- `docs/legacy-scripts.md` — legacy installer assessment and quarantine.
- `packages/README.md` — reference-inventory policy.
- `packages/foreign/provenance.md` — foreign/AUR provenance assessment.
- `packages/gnome/extensions.txt` — GNOME extension inventory.
- `packages/gnome/vendored.md` — historical vendored extension record.
- `system/ly/README.md` — LY reference policy and sanitized example.
- `archive/README.md` — archived installers and legacy configurations.
- `stow/README.md` — Stow package rules.
- `stow/nvim/README.md` — Neovim layout, keymaps, LSP/Mason, and formatting workflow.
