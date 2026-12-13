#!/usr/bin/env bash
# Shared helpers for the arch-dotfiles backup/restore tooling.
# This file is sourced by backup.sh and restore.sh. It is not a manifest parser.

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

warn() {
    printf 'WARN: %s\n' "$*" >&2
}

note() {
    printf '%s\n' "$*"
}

require_cmd() {
    command -v -- "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

validate_tag() {
    local tag=${1-}
    [[ -n $tag ]] || die "backup tag must not be empty"
    [[ $tag =~ ^[A-Za-z0-9._-]+$ ]] || die "invalid backup tag: $tag"
    [[ $tag != . && $tag != .. ]] || die "invalid backup tag: $tag"
}

# Canonical containment check using realpath -m (follows existing symlinks).
is_within() {
    local path root
    path=$(realpath -m -- "$1") || return 1
    root=$(realpath -m -- "$2") || return 1
    [[ $path == "$root" ]] && return 0
    if [[ $root == / ]]; then
        [[ $path == /* ]] && return 0
    else
        [[ $path == "$root"/* ]] && return 0
    fi
    return 1
}

# Lexical containment check using realpath -s -m (does not follow symlinks).
is_within_lexical() {
    local path root
    path=$(realpath -s -m -- "$1") || return 1
    root=$(realpath -s -m -- "$2") || return 1
    [[ $path == "$root" ]] && return 0
    if [[ $root == / ]]; then
        [[ $path == /* ]] && return 0
    else
        [[ $path == "$root"/* ]] && return 0
    fi
    return 1
}

# Normalize a relative path and reject absolute paths, '.', '..',
# empty components, trailing slashes, tabs, carriage returns, and newlines.
normalize_relpath() {
    local path=${1-}
    local component
    local -a parts

    [[ -n $path ]] || return 1
    [[ $path != /* ]] || return 1
    [[ $path != *$'\n'* && $path != *$'\t'* && $path != *$'\r'* ]] || return 1
    [[ $path != */ && $path != *//* ]] || return 1

    IFS='/' read -r -a parts <<< "$path"
    for component in "${parts[@]}"; do
        [[ -n $component ]] || return 1
        [[ $component != . && $component != .. ]] || return 1
    done

    printf '%s\n' "$path"
}

# Normalize stat's mode output to at least three octal digits.
normalize_mode() {
    local mode=${1-}
    [[ $mode =~ ^[0-7]{1,4}$ ]] || return 1
    if ((${#mode} == 4)) && [[ $mode == 0* ]]; then
        mode=${mode:1}
    fi
    case ${#mode} in
        1) mode="00$mode" ;;
        2) mode="0$mode" ;;
    esac
    printf '%s\n' "$mode"
}

# Mandatory sensitive roots. These are used both for path filtering and
# for find(1) pruning. Browser and credential-store lists are best-effort
# and not an exhaustive inventory; review before backing up unfamiliar apps.
SENSITIVE_ROOTS=(
    .ssh
    .gnupg
    .cloudflared
    .aws
    .azure
    .kube
    .docker
    .config/containers
    .config/gh
    .config/glab-cli
    .config/gcloud
    .config/rclone
    .config/sops
    .password-store
    .local/share/keyrings
    .pki
    .cert
    .netrc
    .npmrc
    .yarnrc
    .pypirc
    .git-credentials
    .gem/credentials
    .cargo/credentials
    .cargo/credentials.toml
    .config/opencode
    .mozilla
    .config/google-chrome
    .config/chromium
    .config/BraveSoftware
    .config/brave-browser
    .config/vivaldi
    .config/microsoft-edge
    .config/microsoft-edge-beta
    .config/microsoft-edge-dev
    .config/firefox
    .config/librewolf
    .config/waterfox
    .config/opera
    .config/thorium
    .config/ungoogled-chromium
    .config/Whale
    .config/naver-whale
    .config/torbrowser
    .config/Code
    ".config/Code - OSS"
    .zen
    .config/zen
)

is_sensitive_relpath() {
    local rel=${1-}
    local root

    for root in "${SENSITIVE_ROOTS[@]}"; do
        if [[ $rel == "$root" || $rel == "$root"/* ]]; then
            return 0
        fi
    done
    return 1
}

check_manifest_text() {
    local value=${1-}
    [[ $value != *$'\n'* && $value != *$'\t'* && $value != *$'\r'* ]]
}

stat_mode() {
    normalize_mode "$(stat -c '%a' -- "$1")"
}

stat_size() {
    stat -c '%s' -- "$1"
}

sha256_of() {
    sha256sum -- "$1" | cut -d' ' -f1
}

is_mode() {
    [[ ${1-} =~ ^[0-7]{1,4}$ ]]
}

is_sha256() {
    [[ ${1-} =~ ^[0-9a-fA-F]{64}$ ]]
}

is_size() {
    [[ ${1-} =~ ^[0-9]+$ ]]
}

# Return success when an existing parent component of rel is a symlink
# or a non-directory. Missing parents are allowed; they will be created.
parent_has_unsafe_component() {
    local root=$1
    local rel=$2
    local current=$root
    local -a parts
    local count
    local i

    IFS='/' read -r -a parts <<< "$rel"
    count=${#parts[@]}
    for ((i = 0; i < count - 1; i++)); do
        current="$current/${parts[i]}"
        if [[ -L $current ]]; then
            return 0
        fi
        if [[ -e $current && ! -d $current ]]; then
            return 0
        fi
    done
    return 1
}
