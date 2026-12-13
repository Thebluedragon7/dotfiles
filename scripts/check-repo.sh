#!/usr/bin/env bash
# Repository-only maintenance checks for the dotfiles repository.
#
# This script reads files only. It does not invoke pacman, flatpak, mise, pnpm,
# Stow, systemctl, gsettings, or dconf, and it never touches $HOME.
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"

pass=0
fail=0
ok() { pass=$((pass + 1)); printf 'PASS: %s\n' "$1"; }
bad() { fail=$((fail + 1)); printf 'FAIL: %s\n' "$1"; }

require_file() {
    if [[ -f $1 ]]; then ok "exists $1"; else bad "missing $1"; fi
}

load_names() {
    local file=$1
    local -n out=$2
    out=()
    local line name lineno=0
    while IFS= read -r line || [[ -n $line ]]; do
        lineno=$((lineno + 1))
        line=${line%$'\r'}
        if [[ -z $line || $line == \#* ]]; then
            continue
        fi
        if [[ $line =~ [[:space:]] ]]; then
            bad "$file:$lineno: expected one name per line"
            continue
        fi
        name=$line
        if [[ $name == -* ]]; then
            bad "$file:$lineno: name must not start with a dash"
            continue
        fi
        if [[ ! $name =~ ^[A-Za-z0-9@._+-]+$ ]]; then
            bad "$file:$lineno: invalid name: $name"
            continue
        fi
        out+=("$name")
    done < "$file"
}

# Reference lists and documentation that must exist.
for f in \
    README.md Makefile \
    docs/README.md docs/package-inventory.md docs/legacy-scripts.md \
    packages/README.md packages/foreign/provenance.md \
    packages/flatpak/applications.txt packages/flatpak/remotes.md \
    packages/pnpm/global.json packages/mise/README.md \
    packages/gnome/extensions.txt packages/gnome/vendored.md \
    archive/README.md archive/legacy-install/README.md \
    archive/legacy-configs/README.md \
    system/README.md system/ly/README.md system/ly/config.example.ini \
    stow/README.md scripts/backup.sh scripts/restore.sh \
    scripts/lib/backup-common.sh scripts/check-repo.sh; do
    require_file "$f"
done

# Stow package files must remain present.
for f in \
    stow/zsh/.zshenv stow/zsh/.zshrc \
    stow/zsh/.config/zsh/aliases.zsh \
    stow/zsh/.config/zsh/functions.zsh \
    stow/zsh/.config/zsh/tools.zsh \
    stow/mise/.config/mise/config.toml \
    stow/kitty/.config/kitty/kitty.conf \
    stow/starship/.config/starship.toml \
    stow/bottom/.config/bottom/bottom.toml \
    stow/nvim/.config/nvim/init.lua \
    stow/nvim/.config/nvim/lazy-lock.json \
    stow/tmux/.tmux.conf \
    stow/zed/.config/zed/settings.json \
    stow/zed/.config/zed/keymap.json \
    stow/zed/.config/zed/tasks.json \
    stow/glow/.config/glow/glow.yml; do
    require_file "$f"
done

# The abandoned provisioning framework must not reappear.
for p in bootstrap.sh bootstrap tests main.sh gnome-extensions alacritty; do
    [[ ! -e $p ]] && ok "absent $p" || bad "unexpected $p"
done

# Native reference lists: syntax and duplicates only. No count assertions.
native_files=(core desktop development applications hardware manual)
for stage in "${native_files[@]}"; do
    file=packages/native/$stage.txt
    require_file "$file"
done
declare -a generic=() hardware=() manual=()
load_names packages/native/core.txt generic
for stage in desktop development applications; do
    declare -a more=()
    load_names "packages/native/$stage.txt" more
    generic+=("${more[@]}")
done
load_names packages/native/hardware.txt hardware
load_names packages/native/manual.txt manual

for stage in core desktop development applications hardware manual; do
    declare -a names=()
    load_names "packages/native/$stage.txt" names
    dupes=$(printf '%s\n' "${names[@]}" | sort | uniq -d)
    [[ -z $dupes ]] && ok "native/$stage has no duplicates" || bad "native/$stage duplicates: $dupes"
done
for p in "${generic[@]}"; do
    if printf '%s\n' "${hardware[@]}" | grep -qxF -- "$p"; then
        bad "generic list contains hardware package: $p"
    fi
    if printf '%s\n' "${manual[@]}" | grep -qxF -- "$p"; then
        bad "generic list contains manual package: $p"
    fi
done
ok "generic lists checked against hardware/manual"
common=$(comm -12 <(printf '%s\n' "${hardware[@]}" | sort) <(printf '%s\n' "${manual[@]}" | sort) || true)
[[ -z $common ]] && ok "hardware and manual lists are disjoint" || bad "hardware/manual overlap: $common"

# Flatpak reference IDs.
declare -a apps=()
load_names packages/flatpak/applications.txt apps
invalid=0
for id in "${apps[@]}"; do
    [[ $id =~ ^[A-Za-z0-9._-]+$ ]] || { bad "invalid Flatpak ID: $id"; invalid=1; }
done
(( invalid == 0 )) && ok "Flatpak IDs have valid syntax"
dupes=$(printf '%s\n' "${apps[@]}" | sort | uniq -d)
[[ -z $dupes ]] && ok "Flatpak IDs have no duplicates" || bad "Flatpak duplicates: $dupes"

# pnpm reference JSON.
if python3 - packages/pnpm/global.json <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
assert isinstance(data["pnpmVersion"], str) and data["pnpmVersion"]
assert isinstance(data["packages"], dict) and data["packages"]
assert all(isinstance(v, str) and v for v in data["packages"].values())
PY
then
    ok "pnpm reference JSON is valid"
else
    bad "pnpm reference JSON is invalid"
fi

# Archived legacy material must stay non-executable.
if find archive/legacy-install -type f -perm /111 -print -quit | grep -q .; then
    bad "archived legacy files are executable"
else
    ok "archived legacy files are non-executable"
fi
archive_count=$(find archive/legacy-install -maxdepth 1 -type f \( -name '*.sh' -o -name 'main.sh.legacy' \) | wc -l)
(( archive_count == 9 )) && ok "archive contains 9 legacy scripts" || bad "archive contains $archive_count legacy scripts"

# No package-manager or Stow automation may return to the executable paths.
auto_files=(Makefile scripts/backup.sh scripts/restore.sh scripts/lib/backup-common.sh)
if grep -nE '(pacman[[:space:]]+-S|flatpak[[:space:]]+install|pnpm[[:space:]]+add|mise[[:space:]]+install|stow[[:space:]]+--?(simulate|verbose|no-folding))' "${auto_files[@]}"; then
    bad "package-manager or Stow automation found in scripts/Makefile"
else
    ok "no package-manager or Stow automation in scripts/Makefile"
fi
if grep -nE 'curl[^|]*\|[[:space:]]*(bash|sh)' "${auto_files[@]}"; then
    bad "remote shell execution found in scripts/Makefile"
else
    ok "no remote shell execution in scripts/Makefile"
fi

# Secret-like assignments in repository documentation and reference lists.
secret_targets=(packages docs README.md system archive/README.md scripts/check-repo.sh)
if grep -RInE '(^|[^[:alnum:]_])(password|token|secret|api[_-]?key)[[:space:]]*[:=][[:space:]]*[^[:space:]]+|BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]+|AKIA[0-9A-Z]{16}' "${secret_targets[@]}" >/dev/null 2>&1; then
    bad "secret-like content found in repository documentation"
else
    ok "no secret-like assignments in repository documentation"
fi

printf '\nRESULT: pass=%d fail=%d\n' "$pass" "$fail"
exit "$fail"
