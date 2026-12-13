# Foreign package provenance

`pacman -Qm` identifies **foreign packages**, not necessarily AUR packages.
This inventory records the provenance evidence available on this machine and
does not claim that a package came from AUR unless its origin is established.

Evidence sources:

- `pacman -Qi` metadata: version, install reason, packager, build date, licenses,
  dependencies, reverse dependencies.
- `~/.cache/paru/packages.aur`: a local AUR package-name cache.
- `~/.cache/paru/clone/*`: local paru clone directories and their Git remotes.
- `/var/cache/pacman/pkg`: no cached archives were found for foreign packages.
- `~/.src/paru`: a historical source build of `paru 1.11.1` from
  `https://aur.archlinux.org/paru.git`.

Limitations:

- An AUR cache hit proves the package name exists in AUR, not that the installed
  package was built from AUR.
- `Unknown Packager` alone is not proof of AUR origin.
- No upstream version claims are made here; versions are installed-state data.

## Provenance table

| Package | Version | Reason | Packager | Status | Local evidence | Recommended disposition |
|---|---:|---|---|---|---|---|
| `android-studio` | 2026.2.3.6-1 | explicit | Unknown Packager | confirmed AUR | paru clone remote `https://aur.archlinux.org/android-studio`; matching PKGBUILD/.SRCINFO and built package archive | Confirmed AUR optional; large (3.49 GiB); opt-in |
| `arduino-ide-bin` | 2.3.11-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional candidate; verify PKGBUILD before install |
| `cheese` | 44.1-8 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Manual/excluded; legacy Clutter/GTK2 stack |
| `chromium-extension-web-store` | 1.5.5.4-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional candidate; browser extension |
| `cloudflared-bin` | 2026.12.0-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional/protected Cloudflare workflow; manual |
| `clutter` | 1.26.4-4 | dependency | Unknown Packager | probable AUR | AUR cache hit; dependency of `cheese` | Manual/excluded with cheese stack |
| `clutter-gst` | 3.0.27-5 | dependency | Antonio Rojas <arojas@archlinux.org> | foreign official Arch build | Official Arch packager metadata; not in current sync DB | Manual/excluded with cheese stack; not AUR |
| `clutter-gtk` | 1.8.4-5 | dependency | Unknown Packager | probable AUR | AUR cache hit; dependency of `cheese` | Manual/excluded with cheese stack |
| `cogl` | 1.22.8-5 | dependency | Unknown Packager | probable AUR | AUR cache hit; dependency of `clutter` | Manual/excluded with cheese stack |
| `ddev-bin` | 1.25.6-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional development candidate |
| `dscp` | 0.0.2-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional CLI candidate |
| `gitflow-avh` | 1.12.3-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional CLI candidate |
| `gnome-rounded-blur` | 1.0.2-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no reverse dependencies | Optional/manual candidate |
| `gtk2` | 2.24.33-5 | dependency | Jan Alexander Steffens (heftig) <heftig@archlinux.org> | foreign official Arch build | Official Arch packager metadata; optional for `android-studio`; not in current sync DB | Manual; not AUR |
| `libcheese` | 44.1-8 | dependency | Unknown Packager | probable AUR | AUR cache hit; dependency of `cheese` | Manual/excluded with cheese stack |
| `libudev0-shim` | 2-2 | explicit | Unknown Packager | probable AUR | AUR cache hit; no reverse dependencies | Manual; compatibility shim |
| `nvim-packer-git` | r574.ea0cc3c-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Excluded; obsolete with lazy.nvim |
| `ookla-speedtest-bin` | 1.2.0-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional CLI candidate |
| `open-design` | 0.27.4-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; incomplete paru clone directory | Optional candidate; large (2.34 GiB) |
| `paru` | 2.2.1-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; historical `~/.src/paru` AUR clone at 1.11.1; current 2.2.1 not verified | Manual AUR-helper setup; not a normal manifest package |
| `paru-debug` | 2.1.0-2 | explicit | Unknown Packager | unresolved foreign | No AUR cache hit; version does not match installed `paru` | Excluded; unresolved provenance |
| `stacer-bin` | 1.8.0-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional candidate |
| `ttf-ms-fonts` | 2.0-12 | explicit | Unknown Packager | probable AUR | AUR cache hit; provides virtual `ttf-font`; not a unique hard dependency | Manual/licensing review; optional |
| `ttf-wps-fonts` | 2.0-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; WPS Office is not installed | Excluded/obsolete |
| `ungoogled-chromium-bin` | 158.0.8127.88-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional browser candidate |
| `yaak-bin` | 2026.9.1-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; no clone or cached archive | Optional application candidate |
| `zen-browser-bin` | 1.26b-1 | explicit | Unknown Packager | probable AUR | AUR cache hit; incomplete paru clone directory | Optional browser candidate |

## Hard-dependency notes

- `ttf-ms-fonts` provides the virtual `ttf-font`. `noto-fonts` and
  `ttf-dejavu` also provide it. Reverse dependencies require the virtual, not
  specifically `ttf-ms-fonts`. It is therefore not a required generic package.
- `gtk2` is optional for `android-studio`, not a hard dependency.
- `cloudflared-bin` has no reverse dependencies. It is an optional/protected
  dependency of the existing Cloudflare workflow.
- `cheese` hard-depends on `clutter-gst`, `clutter-gtk`, and `libcheese`.
  Its legacy stack includes the foreign packages listed above.
- `paru-debug` is not a runtime requirement and has unresolved provenance.

No package in this file is approved for automatic installation. Probable AUR
packages must be verified against their current AUR PKGBUILD before any future
installation decision.
