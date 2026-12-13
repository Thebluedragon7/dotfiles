# mise runtime inventory

This file records installed-state runtimes and transitional dependencies. It is
an inventory, not an immutable lockfile.

## mise-managed runtimes

```text
Node 24.24.0       default
Node 26.15.0       selectable
Node 26.14.0       retained
pnpm 12.28.0        active; 12.27.0 retained
Bun 1.4.5
Python 3.14.10
uv 0.13.10
```

The approved mise policy is stored in `stow/mise/.config/mise/config.toml`.
The active `~/.config/mise/config.toml` is currently a regular file, not a
Stow symlink. The mise Stow package is prepared but **not deployed**.

## System runtimes

```text
Node 26.15.0
npm 12.2.3
Python 3.14.10
```

System runtimes remain available for system applications and non-mise shells.

## Transitional dependencies

```text
NVM 0.40.8-1
  Node 24.22.2, 24.23.0, 24.24.0

pyenv 2.9.0-1
  Python 2.7.18, 3.12.3, 3.13.0
  global version: system
```

NVM and pyenv are not initialized by the deployed Zsh configuration. They are
preserved for transition and must not be removed or cleaned up automatically.

## External tools

These are not pacman-managed and are documented for reproducibility only:

```text
Vite+ 1.7.0
OpenCode 2.5.1
Oh My Zsh 8e3f188
```

## Unsupported `.nvmrc` behavior

Unsupported `.nvmrc` versions produce a mise warning and fall back to the
system Node binary. In the current environment that is **Node 26.15.0**, not
Node 24.24.0. Legacy projects requesting Node 18, 20, 22, or exact 24.22.x are
not fully compatible with the agreed Node 24/26 policy.

No project files, mise configuration, runtime installations, or NVM/pyenv
installations are changed by this inventory.
