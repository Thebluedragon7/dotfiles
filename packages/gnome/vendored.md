# Historical GNOME extension source record

The repository previously contained legacy vendored extension source under
`gnome-extensions/`: 12 extension directories, 716 tracked files, approximately
12 MB. That source has been removed during the dotfiles cleanup.

This file preserves the versions and upstream sources for reference. It is
**not** an installation source, and no additional vendored extension source
should be added. The authoritative inventory of what is installed is
`packages/gnome/extensions.txt`.

| Vendored UUID | Former vendored version | Installed state | Source |
|---|---:|---|---|
| `Vitals@CoreCoding.com` | 61 | not installed | https://github.com/corecoding/Vitals |
| `arcmenu@arcmenu.com` | 45 | installed (current 74) | https://gitlab.com/arcmenu/ArcMenu |
| `blur-my-shell@aunetx` | 46 | installed (current 78) | https://github.com/aunetx/gnome-shell-extension-blur-my-shell |
| `burn-my-windows@schneegans.github.com` | 32 | installed (current 49) | https://github.com/Schneegans/Burn-My-Windows |
| `caffeine@patapon.info` | 48 | installed (current 61) | https://github.com/eonpatapon/gnome-shell-extension-caffeine |
| `clipboard-indicator@tudmotu.com` | 45 | not installed | https://github.com/Tudmotu/gnome-shell-extension-clipboard-indicator |
| `cloudflare-warp-toggle@khaled.is-a.dev` | 4 | not installed | https://github.com/Khaled-Does-Stuff/gnome-cloudflare-warp-toggle |
| `dash-to-dock@micxgx.gmail.com` | 81 | installed (current 111) | https://micheleg.github.io/dash-to-dock/ |
| `gsconnect@andyholmes.github.io` | 55 | installed (current 74) | https://github.com/GSConnect/gnome-shell-extension-gsconnect/wiki |
| `openweather-extension@jenslody.de` | 121 | not installed | https://gitlab.com/skrewball/openweather |
| `transparent-top-bar@ftpix.com` | 15 | installed (current 28) | https://github.com/lamarios/gnome-shell-extension-transparent-top-bar |
| `transparent-window-moving@noobsai.github.com` | 13 | not installed | https://github.com/Noobsai/transparent-window-moving |

Several former vendored copies were older than the installed extensions. Two
installed user extensions were not vendored at all:
`appindicatorsupport@rgcjonas.gmail.com` and
`night-light-slider-updated@vilsbeg.codeberg.org`.

Do not use this record to install or update extensions.
