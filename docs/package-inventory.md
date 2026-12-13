# Package Inventory

This is an **installed-state inventory**, not an installation manifest and not
an immutable lockfile. It records what was observed on this machine. Desired
reference package lists are under `packages/`; they are not installers.

Arch repository packages, AUR packages, Flatpak versions, and upstream
extension versions are not immutable snapshots. Re-run the inventory commands
before relying on this inventory. No exact reproducibility claim is made solely
because package names are recorded.

## Snapshot summary

- Total installed packages: **1287**
- Explicit packages: **167**
- Dependency-installed packages: **1120**
- Native packages: **1260**
- Foreign packages: **27**
- Explicit native: **146**
- Explicit foreign: **21**
- Pacman orphan dependencies: **0**
- Native explicit source: core **13**, extra **133**
- Dependency split: native **1114**, foreign **6**
- Flatpak applications: **24** (all system scope, opt-in inventory)
- pnpm global direct packages: **11**
- GNOME: user **9**, system **14**, stale enabled **18**

## Important distinctions

- **Native** means installed from official Arch repositories.
- **Foreign** means not present in the current sync database. It does **not**
  automatically mean AUR.
- **Confirmed AUR** requires local origin evidence such as a paru clone remote,
  matching PKGBUILD/.SRCINFO, or a matching built package archive.
- **Probable AUR** means the package name appears in the local paru AUR cache
  but no local origin evidence establishes that the installed package came from
  AUR.
- **Foreign official Arch build** means official packager metadata is present,
  but the package is not in the current sync database.
- **Unresolved foreign** means provenance is not established.
- **Dependency-installed** packages are resolved by pacman. They are not
  individually listed here because that would create an unmaintainable dump.

## Complete explicit package inventory

### Native core

| Package | Installed version | Source | Disposition |
|---|---:|---|---|
| `base` | 3-3 | official core | core |
| `bat` | 0.27.0-1 | official extra | core |
| `dialog` | 1:1.3_20260721-1 | official extra | core |
| `direnv` | 2.38.2-1 | official extra | core |
| `fzf` | 0.75.0-1 | official extra | core |
| `git` | 2.56.1-1 | official extra | core |
| `kitty` | 0.51.1-1 | official extra | core |
| `lsd` | 1.2.0-2 | official extra | core |
| `mise` | 2026.12.6-1 | official extra | core |
| `neovim` | 0.13.0-1 | official extra | core |
| `rsync` | 3.5.2-3 | official extra | core |
| `starship` | 1.28.0-1 | official extra | core |
| `stow` | 2.4.1-1 | official extra | core |
| `thefuck` | 3.32-14 | official extra | core |
| `tmux` | 3.8_a-1 | official extra | core |
| `ttf-firacode-nerd` | 3.5.1-2 | official extra | core |
| `unzip` | 6.0-23 | official extra | core |
| `wget` | 1.25.0-6 | official extra | core |
| `wl-clipboard` | 1:2.3.0-1 | official extra | core |
| `zoxide` | 0.11.0-1 | official extra | core |
| `zsh` | 5.9.2-1 | official extra | core |
| `zsh-autosuggestions` | 0.7.1-1 | official extra | core |
| `zsh-syntax-highlighting` | 0.8.0-2 | official extra | core |

### Native desktop

| Package | Installed version | Source | Disposition |
|---|---:|---|---|
| `appmenu-gtk-module` | 26.11.1-1 | official extra | desktop |
| `bluez-utils` | 5.88-1 | official extra | desktop |
| `brightnessctl` | 0.5.1-3 | official extra | desktop |
| `cups` | 2:2.4.21-1 | official extra | desktop |
| `flatpak` | 1:1.18.6-1 | official extra | desktop |
| `gnome-backgrounds` | 51.0.1-1 | official extra | desktop |
| `gnome-browser-connector` | 42.1-8 | official extra | desktop |
| `gnome-color-manager` | 3.36.2-2 | official extra | desktop |
| `gnome-control-center` | 51.2.1-1 | official extra | desktop |
| `gnome-menus` | 3.38.1-1 | official extra | desktop |
| `gnome-remote-desktop` | 51.1-1 | official extra | desktop |
| `gnome-shell-extensions` | 51.0-1 | official extra | desktop |
| `gnome-software` | 51.1-1 | official extra | desktop |
| `gnome-tweaks` | 49.0-2 | official extra | desktop |
| `gnome-user-docs` | 51.2-1 | official extra | desktop |
| `gnome-user-share` | 48.3-1 | official extra | desktop |
| `grilo-plugins` | 1:0.3.18-3 | official extra | desktop |
| `gvfs` | 1.62.0-3 | official extra | desktop |
| `gvfs-afc` | 1.62.0-3 | official extra | desktop |
| `gvfs-goa` | 1.62.0-3 | official extra | desktop |
| `gvfs-gphoto2` | 1.62.0-3 | official extra | desktop |
| `gvfs-mtp` | 1.62.0-3 | official extra | desktop |
| `gvfs-nfs` | 1.62.0-3 | official extra | desktop |
| `gvfs-smb` | 1.62.0-3 | official extra | desktop |
| `localsearch` | 3.12.0-1 | official extra | desktop |
| `malcontent` | 0.14.0-4 | official extra | desktop |
| `nautilus` | 51.2-1 | official extra | desktop |
| `networkmanager` | 1.58.1-3 | official extra | desktop |
| `networkmanager-openvpn` | 1.12.5-2 | official extra | desktop |
| `noto-fonts` | 1:2026.12.01-1 | official extra | desktop |
| `noto-fonts-cjk` | 20240730-1 | official extra | desktop |
| `openvpn` | 2.7.10-1 | official extra | desktop |
| `orca` | 51.2-1 | official extra | desktop |
| `pipewire-pulse` | 1:1.6.12-1 | official extra | desktop |
| `power-profiles-daemon` | 0.30-1 | official extra | desktop |
| `rygel` | 1:46.1-2 | official extra | desktop |
| `sushi` | 51.2-1 | official extra | desktop |
| `ttf-dejavu` | 2.37+18+g9b5d1b2f-8 | official extra | desktop |
| `wayland` | 1.26.0-1 | official extra | desktop |
| `xdg-user-dirs-gtk` | 0.16-1 | official extra | desktop |
| `yelp` | 49.2-2 | official extra | desktop |

### Native development

| Package | Installed version | Source | Disposition |
|---|---:|---|---|
| `base-devel` | 1-2 | official core | development |
| `clang` | 23.1.7-1 | official extra | development |
| `cmake` | 4.5.1-1 | official extra | development |
| `docker` | 1:29.10.1-1 | official extra | development |
| `docker-compose` | 5.8.1-1 | official extra | development |
| `github-cli` | 2.107.0-1 | official extra | development |
| `glab` | 1.138.0-1 | official extra | development |
| `lazygit` | 0.67.0-1 | official extra | development |
| `libvips` | 8.19.0-1 | official extra | development |
| `mkcert` | 1.4.4-3 | official extra | development |
| `mono` | 6.12.0.206-2 | official extra | development |
| `mono-msbuild` | 16.10.1.xamarinxplat.2021.05.26.14.00-5 | official extra | development |
| `platformio-core` | 6.2.0-1 | official extra | development |
| `platformio-core-udev` | 6.2.0-1 | official extra | development |
| `python-pyserial` | 3.5-9 | official extra | development |
| `rustup` | 1.29.3-1 | official extra | development |
| `task` | 3.6.0-1 | official extra | development |

### Native applications

| Package | Installed version | Source | Disposition |
|---|---:|---|---|
| `baobab` | 50.0-1 | official extra | applications (opt-in) |
| `bottom` | 0.15.0-1 | official extra | applications (opt-in) |
| `decibels` | 49.6.1-2 | official extra | applications (opt-in) |
| `evince` | 1:48.5-1 | official extra | applications (opt-in) |
| `fastfetch` | 2.72.0-1 | official extra | applications (opt-in) |
| `firefox-developer-edition` | 163.0b3-1 | official extra | applications (opt-in) |
| `fretboard` | 9.1-3 | official extra | applications (opt-in) |
| `glow` | 3.1.0-1 | official extra | applications (opt-in) |
| `gnome-calculator` | 51.1-1 | official extra | applications (opt-in) |
| `gnome-calendar` | 51.0-2 | official extra | applications (opt-in) |
| `gnome-characters` | 51.0-1 | official extra | applications (opt-in) |
| `gnome-clocks` | 51.0-3 | official extra | applications (opt-in) |
| `gnome-contacts` | 51.0-1 | official extra | applications (opt-in) |
| `gnome-disk-utility` | 46.1-3 | official extra | applications (opt-in) |
| `gnome-font-viewer` | 50.0-1 | official extra | applications (opt-in) |
| `gnome-logs` | 50.0-2 | official extra | applications (opt-in) |
| `gnome-maps` | 51.3-1 | official extra | applications (opt-in) |
| `gnome-photos` | 1:44.0-9 | official extra | applications (opt-in) |
| `gnome-system-monitor` | 51.1-1 | official extra | applications (opt-in) |
| `gnome-text-editor` | 51.0-2 | official extra | applications (opt-in) |
| `gnome-weather` | 50.0-2 | official extra | applications (opt-in) |
| `gping` | 1.21.0-1 | official extra | applications (opt-in) |
| `kicad` | 10.0.9-1 | official extra | applications (opt-in) |
| `loupe` | 51.2-1 | official extra | applications (opt-in) |
| `nmap` | 7.993-2 | official extra | applications (opt-in) |
| `obsidian` | 1.15.1-1 | official extra | applications (opt-in) |
| `papers` | 51.1-1 | official extra | applications (opt-in) |
| `ppsspp` | 1.20.4-4 | official extra | applications (opt-in) |
| `scrcpy` | 5.0.1-1 | official extra | applications (opt-in) |
| `shotcut` | 26.11.15-1 | official extra | applications (opt-in) |
| `tealdeer` | 1.9.1-1 | official extra | applications (opt-in) |
| `vlc` | 3.0.24-5 | official extra | applications (opt-in) |
| `vlc-plugins-all` | 3.0.24-5 | official extra | applications (opt-in) |
| `yt-dlp` | 2026.12.06-1 | official extra | applications (opt-in) |
| `zed` | 1.32.0-1 | official extra | applications (opt-in) |

### Native hardware/machine-specific

| Package | Installed version | Source | Disposition |
|---|---:|---|---|
| `amd-ucode` | 20261124-1 | official core | hardware profile (non-generic) |
| `dmidecode` | 3.7-1 | official extra | hardware profile (non-generic) |
| `dosfstools` | 4.2-5 | official core | hardware profile (non-generic) |
| `efibootmgr` | 18-4 | official core | hardware profile (non-generic) |
| `fwupd` | 2.1.10-2 | official extra | hardware profile (non-generic) |
| `grub` | 2:2.16-1 | official core | hardware profile (non-generic) |
| `linux-firmware` | 20261124-1 | official core | hardware profile (non-generic) |
| `linux-lts` | 6.18.67-1 | official core | hardware profile (non-generic) |
| `linux-lts-headers` | 6.18.67-1 | official core | hardware profile (non-generic) |
| `lvm2` | 2.03.44-1 | official core | hardware profile (non-generic) |
| `mesa` | 1:26.3.1-3 | official extra | hardware profile (non-generic) |
| `mesa-utils` | 9.0.0-7 | official extra | hardware profile (non-generic) |
| `mokutil` | 0.7.2-3 | official extra | hardware profile (non-generic) |
| `mtools` | 1:4.0.50-1 | official extra | hardware profile (non-generic) |
| `ntfs-3g` | 2026.11.30-1 | official extra | hardware profile (non-generic) |
| `os-prober` | 1.85-1 | official extra | hardware profile (non-generic) |
| `powertop` | 2.16.1-1 | official extra | hardware profile (non-generic) |
| `usbutils` | 020-1 | official core | hardware profile (non-generic) |
| `vulkan-radeon` | 1:26.3.1-3 | official extra | hardware profile (non-generic) |
| `wireless_tools` | 30.pre9-5 | official extra | hardware profile (non-generic) |
| `wpa_supplicant` | 2:2.12-2 | official core | hardware profile (non-generic) |

### Native manual/deferred

| Package | Installed version | Source | Disposition |
|---|---:|---|---|
| `bpytop` | 1.0.68-2 | official extra | manual/deferred |
| `ly` | 1.4.1-1 | official extra | manual/deferred |
| `net-tools` | 2.10-3 | official core | manual/deferred |
| `netctl` | 1.29-2 | official extra | manual/deferred |
| `nvm` | 0.40.8-1 | official extra | manual/deferred |
| `pyenv` | 1:2.9.0-1 | official extra | manual/deferred |
| `pm2` | 7.1.4-1 | official extra | manual/deferred |
| `postgresql-libs` | 18.7-1 | official extra | manual/deferred |
| `python-pip` | 26.3-1 | official extra | manual/deferred |

### Confirmed AUR optional

| Package | Installed version | Source status | Disposition |
|---|---:|---|---|
| `android-studio` | 2026.2.3.6-1 | confirmed AUR | AUR optional; large, opt-in |

### Foreign probable AUR — explicit

| Package | Installed version | Source status | Disposition |
|---|---:|---|---|
| `arduino-ide-bin` | 2.3.11-1 | foreign (probable AUR) | optional candidate; verify PKGBUILD |
| `cheese` | 44.1-8 | foreign (probable AUR) | manual/excluded; legacy Clutter/GTK2 stack |
| `chromium-extension-web-store` | 1.5.5.4-1 | foreign (probable AUR) | optional candidate; browser extension |
| `cloudflared-bin` | 2026.12.0-1 | foreign (probable AUR) | optional/protected Cloudflare workflow |
| `ddev-bin` | 1.25.6-1 | foreign (probable AUR) | optional development candidate |
| `dscp` | 0.0.2-1 | foreign (probable AUR) | optional CLI candidate |
| `gitflow-avh` | 1.12.3-1 | foreign (probable AUR) | optional CLI candidate |
| `gnome-rounded-blur` | 1.0.2-1 | foreign (probable AUR) | optional/manual candidate |
| `libudev0-shim` | 2-2 | foreign (probable AUR) | manual; compatibility shim |
| `nvim-packer-git` | r574.ea0cc3c-1 | foreign (probable AUR) | excluded; obsolete with lazy.nvim |
| `ookla-speedtest-bin` | 1.2.0-1 | foreign (probable AUR) | optional CLI candidate |
| `open-design` | 0.27.4-1 | foreign (probable AUR) | optional candidate; large |
| `paru` | 2.2.1-1 | foreign (probable AUR) | manual AUR-helper setup |
| `stacer-bin` | 1.8.0-1 | foreign (probable AUR) | optional GUI candidate |
| `ttf-ms-fonts` | 2.0-12 | foreign (probable AUR) | manual/licensing; optional |
| `ttf-wps-fonts` | 2.0-1 | foreign (probable AUR) | excluded/obsolete |
| `ungoogled-chromium-bin` | 158.0.8127.88-1 | foreign (probable AUR) | optional browser candidate |
| `yaak-bin` | 2026.9.1-1 | foreign (probable AUR) | optional application candidate |
| `zen-browser-bin` | 1.26b-1 | foreign (probable AUR) | optional browser candidate |

### Foreign unresolved — explicit

| Package | Installed version | Source status | Disposition |
|---|---:|---|---|
| `paru-debug` | 2.1.0-2 | foreign (unresolved) | excluded; unresolved provenance |

## Foreign dependency details

These are dependency-installed foreign packages. They are not explicit
manifests and must not be installed directly. Full provenance is in
`packages/foreign/provenance.md`.

| Package | Installed version | Source status | Role |
|---|---:|---|---|
| `clutter` | 1.26.4-4 | foreign (probable AUR) | foreign dependency |
| `clutter-gst` | 3.0.27-5 | foreign (official Arch build) | foreign dependency |
| `clutter-gtk` | 1.8.4-5 | foreign (probable AUR) | foreign dependency |
| `cogl` | 1.22.8-5 | foreign (probable AUR) | foreign dependency |
| `gtk2` | 2.24.33-5 | foreign (official Arch build) | foreign dependency |
| `libcheese` | 44.1-8 | foreign (probable AUR) | foreign dependency |

## Manual and deferred notes

- `bpytop` is deprecated/manual; `bottom` remains the preferred application.
- `ly` is a protected display manager; display-manager changes require
  separate explicit approval.
- `netctl` and `net-tools` are legacy/alternative networking tools.
- `nvm` and `pyenv` are transitional; they are not installed automatically
  and are not removed here.
- `postgresql-libs`, `python-pip`, and `pm2` have no reverse dependencies in the
  installed state. They remain manual pending an explicit purpose decision.
- `kicad` and `scrcpy` are classified as applications/optional tools.
- `ttf-ms-fonts` provides the virtual `ttf-font`; `noto-fonts` and
  `ttf-dejavu` also provide it. It is manual/licensing, not a unique hard
  dependency.
- `cloudflared-bin` is optional/protected for the Cloudflare workflow, not a
  required package for manual setup.
- `cheese` and its legacy Clutter/GTK2 stack are manual/excluded.
- `paru-debug` is unresolved foreign and excluded.

## Related inventories

- `packages/foreign/provenance.md` — foreign package provenance table.
- `packages/flatpak/applications.txt` — 24 system-scope Flatpak apps, opt-in.
- `packages/flatpak/remotes.md` — Flatpak remotes and runtime policy.
- `packages/pnpm/global.json` — pinned global pnpm tools.
- `packages/mise/README.md` — mise/system/transitional runtime inventory.
- `packages/gnome/extensions.txt` — installed, enabled, disabled, and stale
  GNOME extension inventory.
- `packages/gnome/vendored.md` — historical vendored source record; source removed.

## Scope and limitations

- No package installation, removal, upgrade, or synchronization was performed.
- No Stow deployment or removal was performed.
- No runtime, project, shell, GNOME, dconf, service, Docker, Cloudflare,
  Portainer, or LY changes were performed.
- No NVM or pyenv cleanup was performed.
- No legacy script was executed.
- No secrets or credential values are recorded here.
