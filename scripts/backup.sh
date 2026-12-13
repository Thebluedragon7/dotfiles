#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib/backup-common.sh
. "$SCRIPT_DIR/lib/backup-common.sh"

usage() {
    cat <<'EOF'
Usage:
  backup.sh --source-home DIR --backup-root DIR --tag TAG
            (--paths-file FILE | --include PATH)... [--include PATH...]

Required:
  --source-home DIR   Home directory to read from.
  --backup-root DIR   Directory that will contain the backup tag.
  --tag TAG           Backup name. Must not already exist.

Path selection:
  --paths-file FILE   File containing one relative path per line.
  --include PATH      Relative path to include. Repeatable.
                      At least one --paths-file or --include is required.

Rules:
  - Included paths must be relative to --source-home.
  - Absolute paths, '.', '..', empty components and paths escaping
    --source-home are rejected.
  - Existing symlinked or non-directory parent components are rejected.
  - Final symlinks are preserved; relative, absolute and broken targets
    are never dereferenced.
  - Sensitive directories are pruned during find traversal.
  - Sensitive paths cannot be overridden. There is no --exclude option.
  - Carriage returns, tabs and newlines are rejected in paths and link targets.
  - Browser-profile and credential-store exclusions are best-effort,
    not an exhaustive inventory.

Test hooks:
  BACKUP_TEST_FAIL_AFTER=N injects a failure after N copied entries.
  BACKUP_TEST_FAIL_DURING_PUBLICATION=1 injects a failure after reservation.
  BACKUP_TEST_FAIL_PUBLICATION_STAGE=reserved|files|manifest
  BACKUP_TEST_SLEEP_AFTER_RESERVATION=N pauses after reservation.
EOF
}

source_home=
backup_root=
tag=
paths_file=
includes=()

while (($#)); do
    case $1 in
        --source-home)
            (($# >= 2)) || die "--source-home requires an argument"
            source_home=$2
            shift 2
            ;;
        --backup-root)
            (($# >= 2)) || die "--backup-root requires an argument"
            backup_root=$2
            shift 2
            ;;
        --tag)
            (($# >= 2)) || die "--tag requires an argument"
            tag=$2
            shift 2
            ;;
        --paths-file)
            (($# >= 2)) || die "--paths-file requires an argument"
            paths_file=$2
            shift 2
            ;;
        --include)
            (($# >= 2)) || die "--include requires an argument"
            includes+=("$2")
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            die "unknown argument: $1 (no custom --exclude option exists)"
            ;;
    esac
done

[[ -n $source_home ]] || die "--source-home is required"
[[ -n $backup_root ]] || die "--backup-root is required"
[[ -n $tag ]] || die "--tag is required"

if [[ -z $paths_file && ${#includes[@]} -eq 0 ]]; then
    die "at least one --paths-file or --include is required; refusing to back up the entire home directory"
fi

if [[ -n ${BACKUP_TEST_FAIL_AFTER:-} ]]; then
    [[ $BACKUP_TEST_FAIL_AFTER =~ ^[0-9]+$ ]] \
        || die "BACKUP_TEST_FAIL_AFTER must be a non-negative integer"
fi
if [[ -n ${BACKUP_TEST_FAIL_DURING_PUBLICATION:-} ]]; then
    [[ $BACKUP_TEST_FAIL_DURING_PUBLICATION =~ ^[01]$ ]] \
        || die "BACKUP_TEST_FAIL_DURING_PUBLICATION must be 0 or 1"
fi
if [[ -n ${BACKUP_TEST_FAIL_PUBLICATION_STAGE:-} ]]; then
    case $BACKUP_TEST_FAIL_PUBLICATION_STAGE in
        reserved|files|manifest) ;;
        *) die "BACKUP_TEST_FAIL_PUBLICATION_STAGE must be reserved, files, or manifest" ;;
    esac
fi
if [[ -n ${BACKUP_TEST_SLEEP_AFTER_RESERVATION:-} ]]; then
    [[ $BACKUP_TEST_SLEEP_AFTER_RESERVATION =~ ^[0-9]+$ ]] \
        || die "BACKUP_TEST_SLEEP_AFTER_RESERVATION must be a non-negative integer"
fi

require_cmd awk
require_cmd find
require_cmd realpath
require_cmd sha256sum
require_cmd stat
require_cmd readlink
require_cmd sort
require_cmd mkdir
require_cmd mv
require_cmd rm
require_cmd rmdir

validate_tag "$tag"

source_home=$(realpath -e -- "$source_home") || die "source home does not exist: $source_home"
[[ -d $source_home ]] || die "source home is not a directory: $source_home"

backup_root_input=$backup_root
if [[ $backup_root_input != / ]]; then
    while [[ $backup_root_input == */ ]]; do
        backup_root_input=${backup_root_input%/}
    done
fi
if [[ -L $backup_root_input ]]; then
    die "backup root must not be a symlink; pass the canonical directory path: $backup_root_input"
fi

backup_root=$(realpath -m -- "$backup_root_input") || die "cannot resolve backup root"
if [[ -e $backup_root && ! -d $backup_root ]]; then
    die "backup root exists but is not a directory: $backup_root"
fi

check_backup_parent_security() {
    local dir
    local mode

    dir=$(dirname -- "$backup_root")
    while [[ ! -d $dir ]]; do
        [[ $dir == / ]] && die "cannot find an existing parent for backup root: $backup_root"
        dir=$(dirname -- "$dir")
    done

    while :; do
        mode=$(stat_mode "$dir") || die "cannot stat backup root parent: $dir"
        if (((8#$mode & 0022) != 0)) && (((8#$mode & 01000) == 0)); then
            die "backup root parent is group/other-writable without sticky protection: $dir ($mode)"
        fi
        [[ $dir == / ]] && break
        dir=$(dirname -- "$dir")
    done
}
check_backup_parent_security

if is_within "$backup_root" "$source_home"; then
    die "backup root must not be inside source home: $backup_root"
fi
if is_within "$source_home" "$backup_root"; then
    die "source home must not be inside backup root: $source_home"
fi

backup_root_existed=0
if [[ -e $backup_root ]]; then
    backup_root_existed=1
else
    mkdir -p -m 0700 -- "$backup_root" || die "cannot create backup root: $backup_root"
    chmod 0700 -- "$backup_root" || die "cannot set backup root mode: $backup_root"
fi
[[ -d $backup_root ]] || die "backup root is not a directory: $backup_root"

root_mode=$(stat_mode "$backup_root")
root_uid=$(stat -c '%u' -- "$backup_root") || die "cannot stat backup root ownership: $backup_root"
[[ $root_uid == $EUID ]] \
    || die "backup root is not owned by the current user: $backup_root (uid $root_uid, expected $EUID)"
if ((backup_root_existed == 0)); then
    [[ $root_mode == 700 ]] || die "new backup root is not 0700: $backup_root ($root_mode)"
else
    if (((8#$root_mode & 0022) != 0)); then
        die "existing backup root is group/other-writable: $backup_root ($root_mode)"
    fi
    [[ ${root_mode: -2} == 00 ]] \
        || warn "existing backup root is more permissive than 0700: $backup_root ($root_mode)"
fi

final_dir="$backup_root/$tag"
if [[ -e $final_dir || -L $final_dir ]]; then
    die "backup tag already exists: $tag"
fi

roots=()

add_root() {
    local raw=$1
    local rel
    local src

    if ! rel=$(normalize_relpath "$raw"); then
        die "invalid included path (must be relative and must not contain '.', '..', or escape source home): $raw"
    fi

    src="$source_home/$rel"
    if [[ ! -e $src && ! -L $src ]]; then
        die "explicitly requested source path is missing: $raw"
    fi

    if parent_has_unsafe_component "$source_home" "$rel"; then
        die "included path has a symlinked or non-directory parent component: $raw"
    fi

    if is_sensitive_relpath "$rel"; then
        warn "sensitive path excluded by policy: $rel"
        return 0
    fi

    roots+=("$rel")
}

if [[ -n $paths_file ]]; then
    [[ -f $paths_file ]] || die "paths file not found: $paths_file"
    while IFS= read -r line || [[ -n $line ]]; do
        [[ $line == *$'\r'* ]] \
            && die "paths-file line contains a carriage return; CRLF is not accepted: $paths_file"
        [[ -z $line ]] && continue
        [[ $line =~ ^[[:space:]]*# ]] && continue
        add_root "$line"
    done < "$paths_file"
fi

for include in "${includes[@]}"; do
    add_root "$include"
done

if ((${#roots[@]} == 0)); then
    die "no eligible paths to back up"
fi

if [[ -e $final_dir || -L $final_dir ]]; then
    die "backup tag already exists: $tag"
fi

staging=""
reserved_tag=0
publication_complete=0
reservation_token=""

cleanup_own_reservation() {
    local marker=""
    [[ -d $final_dir && ! -L $final_dir ]] || return 0
    [[ -e $final_dir/COMPLETE ]] && return 0
    [[ -f $final_dir/.reservation && ! -L $final_dir/.reservation ]] || {
        warn "not removing reservation without a regular ownership marker: $final_dir"
        return 0
    }
    marker=$(< "$final_dir/.reservation") || marker=""
    if [[ $marker != "$reservation_token" ]]; then
        warn "not removing reservation with a foreign token: $final_dir"
        return 0
    fi
    # Make nested published directories removable, including read-only modes.
    if [[ -d $final_dir/files ]]; then
        find "$final_dir/files" -type d -exec chmod 0700 {} + 2>/dev/null || true
    fi
    rm -rf -- "$final_dir/files" "$final_dir/manifest.tsv" "$final_dir/COMPLETE" "$final_dir/.reservation" 2>/dev/null \
        || warn "could not remove incomplete reservation: $final_dir"
    rmdir -- "$final_dir" 2>/dev/null \
        || warn "could not remove incomplete reservation directory: $final_dir"
}

cleanup_on_exit() {
    local status=$?
    trap - EXIT
    if ((status != 0)); then
        if ((reserved_tag == 1 && publication_complete == 0)); then
            cleanup_own_reservation
        fi
        if [[ -n $staging && -d $staging ]]; then
            warn "backup did not complete; incomplete staging retained at: $staging"
        fi
    fi
    exit "$status"
}
trap cleanup_on_exit EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

staging=$(mktemp -d "$backup_root/.staging-$tag.XXXXXX") || die "cannot create staging directory"
chmod 0700 -- "$staging" || die "cannot set staging directory mode"
[[ $(stat_mode "$staging") == 700 ]] || die "staging directory is not 0700"

files_dir="$staging/files"
manifest="$staging/manifest.tsv"
entry_list="$staging/.entries"
find_list="$staging/.find-list"
dir_modes="$staging/.dir-modes"
mkdir -p -- "$files_dir"
chmod 0700 -- "$files_dir" || die "cannot set staging files directory mode"
[[ $(stat_mode "$files_dir") == 700 ]] || die "staging files directory is not 0700"
: > "$entry_list"
: > "$dir_modes"

created_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)
check_manifest_text "$source_home" || die "source home contains a tab, carriage return, or newline; refusing manifest ambiguity"

{
    printf '# arch-dotfiles backup manifest v1\n'
    printf '# tag\t%s\n' "$tag"
    printf '# source_home\t%s\n' "$source_home"
    printf '# created_utc\t%s\n' "$created_utc"
    printf 'type\tpath\tmode\tsize\tsha256\tlink_target\n'
} > "$manifest"

declare -A seen=()
entries=0
backup_operations=0

find_prune=()
for sensitive in "${SENSITIVE_ROOTS[@]}"; do
    find_prune+=( -path "$source_home/$sensitive" -prune -o )
done

# Gather and globally sort all entries. find -prune prevents descending
# into mandatory sensitive directories before any filtering occurs.
for root in "${roots[@]}"; do
    src_root="$source_home/$root"
    find -P -- "$src_root" "${find_prune[@]}" -print0 > "$find_list" \
        || die "find failed for: $root"

    while IFS= read -r -d '' src; do
        if [[ $src == "$source_home" ]]; then
            die "refusing to include the source home root"
        fi

        rel=${src#"$source_home"/}
        if [[ $rel == "$src" ]]; then
            die "source entry is outside source home: $src"
        fi
        if ! rel=$(normalize_relpath "$rel"); then
            die "source entry has an unsafe path: $src"
        fi
        if is_sensitive_relpath "$rel"; then
            continue
        fi
        if [[ -n ${seen[$rel]+x} ]]; then
            continue
        fi
        seen[$rel]=1
        printf '%s\n' "$rel" >> "$entry_list"
    done < "$find_list"
done

LC_ALL=C sort -u -o "$entry_list" -- "$entry_list" || die "cannot sort backup entries"
rm -f -- "$find_list"

while IFS= read -r rel; do
    src="$source_home/$rel"
    if parent_has_unsafe_component "$source_home" "$rel"; then
        die "source entry has a symlinked or non-directory parent component: $rel"
    fi

    dest="$files_dir/$rel"

    if [[ -L $src ]]; then
        link=$(readlink -- "$src")
        check_manifest_text "$link" || die "symlink target contains a tab, carriage return, or newline: $rel"
        [[ -n $link ]] || die "empty symlink target: $rel"
        mkdir -p -- "$(dirname -- "$dest")"
        cp -a --no-dereference -- "$src" "$dest"
        [[ $(readlink -- "$dest") == "$link" ]] || die "backup symlink verification failed: $rel"
        mode=$(stat_mode "$src")
        printf 'symlink\t%s\t%s\t-\t-\t%s\n' "$rel" "$mode" "$link" >> "$manifest"
    elif [[ -d $src ]]; then
        mkdir -p -- "$dest"
        chmod 0700 -- "$dest"
        touch -r "$src" -- "$dest"
        mode=$(stat_mode "$src")
        printf 'dir\t%s\t%s\t-\t-\t-\n' "$rel" "$mode" >> "$manifest"
        printf '%s\t%s\n' "$mode" "$rel" >> "$dir_modes"
    elif [[ -f $src ]]; then
        mkdir -p -- "$(dirname -- "$dest")"
        cp -a -- "$src" "$dest"
        mode=$(stat_mode "$src")
        size=$(stat_size "$src")
        sha=$(sha256_of "$src")
        [[ $(stat_mode "$dest") == "$mode" ]] || die "backup file mode verification failed: $rel"
        [[ $(stat_size "$dest") == "$size" ]] || die "backup file size verification failed: $rel"
        [[ $(sha256_of "$dest") == "$sha" ]] || die "backup file checksum verification failed: $rel"
        printf 'file\t%s\t%s\t%s\t%s\t-\n' "$rel" "$mode" "$size" "$sha" >> "$manifest"
    else
        die "unsupported source file type: $src"
    fi

    entries=$((entries + 1))
    backup_operations=$((backup_operations + 1))
    if [[ -n ${BACKUP_TEST_FAIL_AFTER:-} ]] \
        && ((backup_operations == BACKUP_TEST_FAIL_AFTER)); then
        die "injected backup failure after $backup_operations operations"
    fi
done < "$entry_list"

rm -f -- "$entry_list"

if ((entries == 0)); then
    die "no eligible entries to back up"
fi

# Apply recorded directory permissions only after all population is complete.
if [[ -s $dir_modes ]]; then
    awk -F'\t' '{ n = gsub(/\//, "/", $2); printf "%s\t%s\t%s\n", n, $2, $1 }' "$dir_modes" \
        | LC_ALL=C sort -t$'\t' -k1,1nr -k2,2r \
        > "$staging/.dir-modes.sorted"
    while IFS=$'\t' read -r depth rel mode; do
        chmod "$mode" -- "$files_dir/$rel" \
            || die "cannot apply final backup directory mode: $rel"
        [[ $(stat_mode "$files_dir/$rel") == "$mode" ]] \
            || die "backup directory mode verification failed after chmod: $rel"
    done < "$staging/.dir-modes.sorted"
fi
rm -f -- "$dir_modes" "$staging/.dir-modes.sorted"

printf 'complete\n' > "$staging/COMPLETE"

# Reserve the tag with mkdir: this is atomic and refuses existing tags,
# including dangling symlinks, without overwriting a concurrent publisher.
if [[ -e $final_dir || -L $final_dir ]]; then
    die "backup tag already exists or appeared: $tag"
fi
mkdir -m 0700 -- "$final_dir" || die "cannot reserve backup tag (concurrent publication?): $tag"
[[ $(stat_mode "$final_dir") == 700 ]] || die "reserved tag is not 0700: $final_dir"
reservation_token="$$-$(date +%s)-$RANDOM"
if ! printf '%s\n' "$reservation_token" > "$final_dir/.reservation"; then
    rmdir -- "$final_dir" 2>/dev/null \
        || warn "could not remove empty failed reservation: $final_dir"
    die "cannot write reservation marker: $final_dir"
fi
reserved_tag=1
chmod 0600 -- "$final_dir/.reservation" || die "cannot protect reservation marker"

maybe_fail_publication() {
    local stage=$1
    if [[ ${BACKUP_TEST_FAIL_DURING_PUBLICATION:-0} == 1 && $stage == reserved ]]; then
        die "injected publication failure after reservation"
    fi
    if [[ ${BACKUP_TEST_FAIL_PUBLICATION_STAGE:-} == "$stage" ]]; then
        die "injected publication failure at stage: $stage"
    fi
}

if [[ ${BACKUP_TEST_SLEEP_AFTER_RESERVATION:-0} -gt 0 ]]; then
    sleep "$BACKUP_TEST_SLEEP_AFTER_RESERVATION"
fi

maybe_fail_publication reserved

mv -- "$staging/files" "$final_dir/files" || die "cannot publish backup files"
maybe_fail_publication files

mv -- "$staging/manifest.tsv" "$final_dir/manifest.tsv" || die "cannot publish backup manifest"
maybe_fail_publication manifest

mv -- "$staging/COMPLETE" "$final_dir/COMPLETE" || die "cannot publish backup COMPLETE marker"
publication_complete=1
rm -f -- "$final_dir/.reservation" || warn "could not remove reservation marker: $final_dir"
rmdir -- "$staging" || warn "could not remove empty staging directory: $staging"
trap - EXIT

note "Backup complete: $final_dir"
note "Entries: $entries"
note "Manifest: $final_dir/manifest.tsv"
