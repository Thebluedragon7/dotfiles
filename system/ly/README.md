# LY notes

LY is a display manager and is **not managed by this repository**. The
repository does not install, configure, enable, disable, or restart LY, and it
does not modify `/etc/ly` or `ly@*.service`.

## Sanitized reference

`config.example.ini` is a sanitized reference derived from a working LY
configuration. It is not a copy of the machine configuration and is not
deployed.

Sanitization applied:

- The login box title was replaced with a generic value.
- The battery identifier was generalized to `BAT0`.
- No autologin user was set in the source; it remains `null`.
- Runtime files such as `save.txt`, `config.ini.pacnew`, custom sessions, and
  language files were not copied.

## Use

- Review and adapt the example before copying anything to `/etc/ly/config.ini`.
- Keep machine-specific values, credentials, and hostnames out of the
  repository.
- Do not treat this file as a supported configuration or as an installation
  procedure.
- Changes to LY services or `/etc/ly` require separate explicit approval.

No system configuration is stored or applied by this directory.
