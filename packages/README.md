# Package reference inventories

This directory contains **passive reference inventories** of what was installed
on this workstation. The files are not desired-state definitions, not lockfiles,
and not installers. Installing anything from them is a manual workstation task.

## Installed-state inventory vs reference lists

- `docs/package-inventory.md` is the installed-state snapshot.
- Files under `packages/` are curated reference lists and provenance records.
- Package names do not pin versions. Arch repository, AUR, Flatpak, and
  extension versions are not immutable snapshots.
- Re-run the inventory commands before relying on these lists.

## Source separation

```text
native/     Official Arch repository packages only
aur/        Confirmed AUR packages only (established local origin)
foreign/    Neutral foreign-package provenance, including probable AUR
flatpak/    System-scope Flatpak app inventory
pnpm/       Global pnpm package pins
mise/       mise/system/transitional runtime inventory
gnome/      Installed/enabled/stale GNOME extension inventory
```

`pacman -Qm` identifies **foreign** packages, not automatically AUR packages.
Probable AUR packages stay in `foreign/provenance.md` until their origin is
established.

## Native lists

- `native/core.txt` — base/terminal essentials.
- `native/desktop.txt` — GNOME/desktop components.
- `native/development.txt` — development tooling.
- `native/applications.txt` — opt-in GUI/CLI applications.
- `native/hardware.txt` — machine-specific hardware profile.
- `native/manual.txt` — protected, deprecated, transitional, or purpose-review
  packages.

Hardware and manual packages must not appear in the generic lists.

## Foreign/AUR policy

- A package belongs in `aur/` only when local origin evidence establishes AUR
  provenance.
- `~/.cache/paru/packages.aur` is a name cache, not proof of installed origin.
- `Unknown Packager` alone is not proof of AUR origin.
- No foreign package is approved for automatic installation.
- `foreign/provenance.md` records all 27 foreign packages and their evidence.

## Flatpak

`flatpak/applications.txt` lists installed system-scope apps. Runtimes are
dependency-managed and are not installation targets. `flatpak/remotes.md`
records the system Flathub remote and the absence of a user remote.

Install applications manually if desired. Do not mass-install, update, or remove
Flatpak content as part of repository maintenance.

## pnpm, mise, and GNOME

- `pnpm/global.json` records the 11 direct global pnpm packages, including
  `aicommit2`.
- `mise/README.md` records mise/system runtimes and NVM/pyenv transitional
  dependencies.
- `gnome/extensions.txt` separates installed user, installed system, enabled,
  disabled, and stale enabled UUIDs.
- `gnome/vendored.md` records the historical vendored extension source that was
  removed from the repository; it is not used for installation.

## Dependency lists

Dependency-installed packages are resolved by pacman and are not copied into
this directory. `docs/package-inventory.md` records dependency counts and the
six relevant foreign dependency packages only.

## Checks

```bash
make check
```

`scripts/check-repo.sh` performs read-only syntax and duplicate checks on the
reference lists. It does not query pacman, Flatpak, mise, pnpm, services, or
system configuration.

## Safety

- No package installation, removal, upgrade, or synchronization.
- No Stow deployment or removal.
- No secrets, credentials, browser profiles, or OpenCode data.
- Do not infer package lists from legacy installation scripts.
- Archived legacy installers are non-executable and must never be run.
