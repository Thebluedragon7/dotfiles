# Legacy installer assessment and quarantine

The original root installers were unsafe, obsolete, and mutually destructive
when run together. They have been quarantined.

## Quarantine status

Archived under `archive/legacy-install/`:

```text
0-backup.sh
1-arch-install.sh
2-audio.sh
3-term.sh
4-software-install.sh
5-de.sh
6-omz.sh
7-finalize.sh
main.sh.legacy
```

- Every archived file is mode `0644` and non-executable.
- The original root `main.sh` is archived as `main.sh.legacy`; there is no
  root runner.
- No wildcard script runner remains.
- External pre-quarantine backups and checksums are stored outside the
  repository until final acceptance.
- No archived script has been executed.

## Script assessment

| Script | Risk | Observed operations | Disposition |
|---|---|---|---|
| `main.sh.legacy` | Critical | Iterates over `*.sh`, chmods and executes every root script | Archived; no root runner |
| `0-backup.sh` | Critical | Deletes `gnome-extensions/*`, copies user extensions into repository | Archived; never execute |
| `1-arch-install.sh` | Critical | `pacman -Syy`, `pacman -Syu`, package installs, remote shell installers, paru source build, service enable/start, config symlinks, global Git identity, `chsh` | Archived; never execute; obsolete and broken |
| `2-audio.sh` | High | Installs PipeWire packages, enables user services | Archived; never execute |
| `3-term.sh` | Critical | Clones shell plugins, installs Docker/Kitty/Starship, enables/starts Docker, adds user to `docker` and `uucp`, creates Portainer container | Archived; never execute |
| `4-software-install.sh` | High | pacman/Flatpak/Paru installs, `gsettings set` | Archived; never execute |
| `5-de.sh` | Critical | Builds LY, installs GNOME, removes GDM, enables LY, copies extensions | Archived; never execute |
| `6-omz.sh` | High | Downloads and executes the Oh My Zsh installer remotely | Archived; never execute |
| `7-finalize.sh` | Critical | Copies `.zshrc`, runs `systemctl reboot` | Archived; never execute |

## Specific findings

- `1-arch-install.sh` contains a broken Alacritty conditional and incorrect
  Kitty/Alacritty symlink paths.
- `0-backup.sh` is not a backup tool. It destroys the vendored extension
  directory before copying the current user extensions.
- `5-de.sh` performs a display-manager replacement and removes GDM.
- `7-finalize.sh` reboots the machine.
- The scripts download and execute remote code, modify system services, change
  group membership, create containers, and alter global Git identity.
- No credentials, tokens, or private keys were found in the scripts.
  One script sets a global Git identity; its values are intentionally not
  reproduced in this repository.
- The scripts are not package inventory sources and must not be used for
  installation.

## Legacy configuration remnants

Historical material retained for reference:

- Alacritty is not installed. Its repository config and the stale
  `~/.config/alacritty.yml` symlink were removed.
- `touchegg/touchegg.conf` was moved to `archive/legacy-configs/touchegg/`;
  Touchegg is not installed and no active config symlink is present.
- `gnome-extensions/` contained legacy vendored extension source; the source
  was removed. Versions and upstream sources remain in
  `packages/gnome/vendored.md`.
- `ttf-wps-fonts` is installed without WPS Office.
- `nvim-packer-git` is obsolete because the current Neovim configuration uses
  `lazy.nvim`.

## Safety rules

- Never execute any archived script.
- Do not add executable bits back.
- Do not use these scripts as an installation, backup, or inventory source.
- Use `README.md` for the manual Stow and backup workflow.
- Use `scripts/backup.sh` and `scripts/restore.sh` only in separately approved
  backup/restore operations.
