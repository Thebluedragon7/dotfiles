# Desktop settings

GNOME extension inventory is maintained in:

- `packages/gnome/extensions.txt`
- `packages/gnome/vendored.md` (historical record; vendored source removed)

`packages/gnome/extensions.txt` separates:

- installed user extensions and their enabled state
- installed system extensions and their enabled/disabled state
- enabled UUIDs with no installed extension directory (stale state)

GNOME dconf remains protected. Do not dump, rewrite, or apply dconf settings
from this repository. Do not enable, disable, install, remove, or update
extensions as part of repository maintenance.
