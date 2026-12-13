# Stow packages

This directory contains independent user-level packages for GNU Stow.

## Rules

- Each application has its own package.
- Package filenames are normal hidden names such as `.zshrc` and `.tmux.conf`.
- Use `--no-folding`.
- Simulate before applying.
- Apply one package at a time, after backing up conflicting files or symlinks.
- Never use `--adopt` without an explicit review.
- Never use wildcard package lists.
- `system/` is reference material and must never be treated as a Stow package.
- Do not place secrets, credentials, browser profiles, or OpenCode
  configuration here.
- `mise` is prepared but not deployed; do not deploy it without separate
  approval.

## Workflow

```bash
stow --simulate --verbose --no-folding -d stow -t "$HOME" <package>
stow --verbose --no-folding -d stow -t "$HOME" <package>
```

The reviewed backup tooling lives in `scripts/backup.sh` and
`scripts/restore.sh`. Keep backups outside the repository.

## Current packages

```text
zsh/
mise/
kitty/
starship/
bottom/
nvim/
tmux/
zed/
glow/
```

Fastfetch is intentionally absent until a real configuration exists.
