# Archived legacy installers

These files are preserved historical artifacts. They are **not supported** and
must **never be executed**.

The path references inside the archived scripts still use the former
`~/arch-dotfiles` checkout name. They are historical and must not be run.

Archived scripts:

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

Safety properties:

- All archived files are mode `0644` and non-executable.
- The original root `main.sh` is archived as `main.sh.legacy`; there is no
  root runner or refusal stub.
- External pre-quarantine backups and checksums are stored outside the
  repository until final acceptance.
- No archived script has been executed during or after quarantine.

These scripts contain destructive or privileged operations, including package
updates, package installation, service changes, group changes, container
creation, display-manager replacement, remote shell installers, and reboot.
They are not sources of package inventory and must not be used for installation.

Use `README.md` and `docs/legacy-scripts.md` instead.
