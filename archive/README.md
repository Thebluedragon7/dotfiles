# Archive

Historical material is preserved here and is never executed or deployed.

## `legacy-install/`

The original root installers, quarantined as non-executable `0644` files:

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

They contain destructive or privileged operations and must never be run. There
is no root runner or refusal stub in the repository.

## `legacy-configs/`

Superseded configuration copies preserved for reference:

- `omz/.zshrc` — legacy Oh My Zsh configuration.
- `zsh/.zshenv` — pre-Stow environment file.
- `touchegg/touchegg.conf` — retained gesture configuration; Touchegg is not
  installed.

## Removed material

The stale vendored GNOME extension source was removed from the repository. Its
versions and upstream sources are recorded in `packages/gnome/vendored.md`.
The unused Alacritty config and its `~/.config/alacritty.yml` symlink were also
removed. No GNOME state was changed.

See `docs/legacy-scripts.md` for the full legacy assessment.
