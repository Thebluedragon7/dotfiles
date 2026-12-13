#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib/backup-common.sh
. "$SCRIPT_DIR/lib/backup-common.sh"

usage() {
    cat <<'EOF'
Usage:
  restore.sh --backup-root DIR --backup TAG --target-home DIR [--apply]

Required:
  --backup-root DIR   Directory containing the backup tag.
  --backup TAG        Backup tag to restore.
  --target-home DIR   Existing home directory to restore into.

Behavior:
  - Dry-run by default; nothing is written without --apply.
  - The complete manifest and every checksum are validated before preflight.
  - Structural backup paths must not contain symlinks.
  - Existing files, symlinks, or symlink parents cause a full preflight abort.
  - New directories are created 0700, populated, then given manifest modes
    deepest-first after population.
  - Files are staged in the target directory and published with no-clobber mv.
  - New entries are journaled and rolled back on failure.
  - Rollback preserves modified created files/symlinks and non-empty created dirs.
  - Existing real directories may be merged without changing permissions.
  - Unrelated target files are never deleted or overwritten.

Test hooks:
  RESTORE_TEST_FAIL_AFTER=N injects a failure after N created entries.
  RESTORE_TEST_SLEEP_BEFORE_APPLY=N pauses after preflight, before writes.
EOF
}

backup_root=
backup_tag=
target_home=
apply=0

while (($#)); do
    case $1 in
        --backup-root)
            (($# >= 2)) || die "--backup-root requires an argument"
            backup_root=$2
            shift 2
            ;;
        --backup)
            (($# >= 2)) || die "--backup requires an argument"
            backup_tag=$2
            shift 2
            ;;
        --target-home)
            (($# >= 2)) || die "--target-home requires an argument"
            target_home=$2
            shift 2
            ;;
        --apply)
            apply=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            die "unknown argument: $1"
            ;;
    esac
done

[[ -n $backup_root ]] || die "--backup-root is required"
[[ -n $backup_tag ]] || die "--backup is required"
[[ -n $target_home ]] || die "--target-home is required"

require_cmd awk
require_cmd realpath
require_cmd sha256sum
require_cmd stat
require_cmd readlink
require_cmd grep
require_cmd find
require_cmd mktemp
require_cmd mv
require_cmd rmdir
require_cmd rm

validate_tag "$backup_tag"

if [[ -n ${RESTORE_TEST_FAIL_AFTER:-} ]]; then
    [[ $RESTORE_TEST_FAIL_AFTER =~ ^[0-9]+$ ]] \
        || die "RESTORE_TEST_FAIL_AFTER must be a non-negative integer"
fi
if [[ -n ${RESTORE_TEST_SLEEP_BEFORE_APPLY:-} ]]; then
    [[ $RESTORE_TEST_SLEEP_BEFORE_APPLY =~ ^[0-9]+$ ]] \
        || die "RESTORE_TEST_SLEEP_BEFORE_APPLY must be a non-negative integer"
fi

backup_root=$(realpath -e -- "$backup_root") || die "backup root does not exist: $backup_root"
[[ -d $backup_root ]] || die "backup root is not a directory: $backup_root"

target_home=$(realpath -e -- "$target_home") || die "target home does not exist: $target_home"
[[ -d $target_home ]] || die "target home is not a directory: $target_home"

final_dir="$backup_root/$backup_tag"
[[ -d $final_dir && ! -L $final_dir ]] || die "backup tag is not a real directory: $backup_tag"
[[ -f $final_dir/COMPLETE && ! -L $final_dir/COMPLETE ]] \
    || die "backup is incomplete: missing or unsafe COMPLETE marker"
grep -qx 'complete' -- "$final_dir/COMPLETE" || die "backup is incomplete: invalid COMPLETE marker"
[[ -f $final_dir/manifest.tsv && ! -L $final_dir/manifest.tsv ]] \
    || die "backup manifest is missing or a symlink: $final_dir/manifest.tsv"

manifest="$final_dir/manifest.tsv"
files_root="$final_dir/files"
[[ -d $files_root && ! -L $files_root ]] || die "backup files directory is missing or a symlink"

types=()
rels=()
modes=()
sizes=()
shas=()
links=()
declare -A seen=()
declare -A type_by_path=()
header_seen=0

while IFS= read -r line || [[ -n $line ]]; do
    [[ $line == *$'\r'* ]] \
        && die "manifest contains a carriage return; CRLF is not accepted"
    [[ -z $line ]] && continue
    [[ $line == \#* ]] && continue

    if ((header_seen == 0)); then
        [[ $line == $'type\tpath\tmode\tsize\tsha256\tlink_target' ]] \
            || die "invalid manifest header"
        header_seen=1
        continue
    fi

    IFS=$'\t' read -r type rel mode size sha link extra <<< "$line"
    [[ -z ${extra:-} ]] || die "manifest line has too many fields: $line"

    raw_rel=$rel
    if ! rel=$(normalize_relpath "$raw_rel"); then
        die "manifest contains an unsafe path: $raw_rel"
    fi
    check_manifest_text "$rel" || die "manifest path contains a tab, carriage return, or newline"
    is_sensitive_relpath "$rel" && die "manifest contains a sensitive path: $rel"

    [[ -n ${seen[$rel]+x} ]] && die "manifest contains duplicate path: $rel"
    seen[$rel]=1

    case $type in
        file)
            [[ $size =~ ^[0-9]+$ ]] || die "invalid file size for $rel"
            is_sha256 "$sha" || die "invalid SHA-256 for $rel"
            [[ $link == - ]] || die "file entry has a link target: $rel"
            ;;
        dir)
            [[ $size == - ]] || die "directory entry has a size: $rel"
            [[ $sha == - ]] || die "directory entry has a checksum: $rel"
            [[ $link == - ]] || die "directory entry has a link target: $rel"
            ;;
        symlink)
            [[ $size == - ]] || die "symlink entry has a size: $rel"
            [[ $sha == - ]] || die "symlink entry has a checksum: $rel"
            [[ -n $link ]] || die "symlink entry has no target: $rel"
            check_manifest_text "$link" || die "symlink target contains a tab, carriage return, or newline: $rel"
            ;;
        *)
            die "invalid manifest entry type for $rel: $type"
            ;;
    esac

    raw_mode=$mode
    if ! mode=$(normalize_mode "$raw_mode"); then
        die "invalid mode for $rel: $raw_mode"
    fi

    if parent_has_unsafe_component "$files_root" "$rel"; then
        die "backup tree contains a symlinked or non-directory parent: $rel"
    fi

    backup_path="$files_root/$rel"
    backup_candidate=$(realpath -s -m -- "$backup_path") \
        || die "cannot resolve backup entry: $rel"
    is_within_lexical "$backup_candidate" "$files_root" \
        || die "backup entry escapes backup files directory: $rel"

    case $type in
        file)
            [[ -f $backup_path && ! -L $backup_path ]] \
                || die "backup file missing or wrong type: $rel"
            [[ $(stat_mode "$backup_path") == "$mode" ]] \
                || die "backup mode mismatch: $rel"
            [[ $(stat_size "$backup_path") == "$size" ]] \
                || die "backup size mismatch: $rel"
            [[ $(sha256_of "$backup_path") == "${sha,,}" ]] \
                || die "backup checksum mismatch: $rel"
            ;;
        dir)
            [[ -d $backup_path && ! -L $backup_path ]] \
                || die "backup directory missing or wrong type: $rel"
            [[ $(stat_mode "$backup_path") == "$mode" ]] \
                || die "backup directory mode mismatch: $rel"
            ;;
        symlink)
            [[ -L $backup_path ]] || die "backup symlink missing: $rel"
            [[ $(readlink -- "$backup_path") == "$link" ]] \
                || die "backup symlink target mismatch: $rel"
            ;;
    esac

    target_path="$target_home/$rel"
    candidate=$(realpath -s -m -- "$target_path") \
        || die "cannot resolve target path: $rel"
    is_within_lexical "$candidate" "$target_home" \
        || die "manifest path escapes target home: $rel"

    types+=("$type")
    rels+=("$rel")
    modes+=("$mode")
    sizes+=("$size")
    shas+=("${sha,,}")
    links+=("$link")
    type_by_path[$rel]=$type
done < "$manifest"

((header_seen == 1)) || die "manifest header missing"
((${#rels[@]} > 0)) || die "manifest contains no entries"

# Reject hierarchies where a file or symlink is used as a parent.
for rel in "${rels[@]}"; do
    prefix=
    IFS='/' read -r -a parts <<< "$rel"
    for ((i = 0; i < ${#parts[@]} - 1; i++)); do
        if [[ -n $prefix ]]; then
            prefix="$prefix/${parts[i]}"
        else
            prefix=${parts[i]}
        fi
        if [[ -n ${type_by_path[$prefix]+x} && ${type_by_path[$prefix]} != dir ]]; then
            die "manifest uses a non-directory as a parent: $prefix"
        fi
    done
done

conflicts=()
for i in "${!rels[@]}"; do
    rel=${rels[$i]}
    target_path="$target_home/$rel"

    if parent_has_unsafe_component "$target_home" "$rel"; then
        conflicts+=("unsafe existing parent (symlink or non-directory): $rel")
        continue
    fi

    if [[ -L $target_path ]]; then
        conflicts+=("existing symlink: $rel")
        continue
    fi

    if [[ -e $target_path ]]; then
        if [[ -d $target_path && ${types[$i]} == dir ]]; then
            continue
        fi
        conflicts+=("existing path conflicts with manifest entry: $rel")
    fi
done

if ((${#conflicts[@]} > 0)); then
    printf 'Restore preflight failed; no changes made.\n' >&2
    printf '  %s\n' "${conflicts[@]}" >&2
    exit 1
fi

if ((apply == 0)); then
    note "DRY-RUN: no changes will be made. Use --apply to restore."
    for i in "${!rels[@]}"; do
        case ${types[$i]} in
            file)
                note "would restore file: ${rels[$i]}"
                ;;
            dir)
                note "would ensure directory: ${rels[$i]}"
                ;;
            symlink)
                note "would restore symlink: ${rels[$i]} -> ${links[$i]}"
                ;;
        esac
    done
    note "Dry-run complete; target home unchanged."
    exit 0
fi

if [[ ${RESTORE_TEST_SLEEP_BEFORE_APPLY:-0} -gt 0 ]]; then
    sleep "$RESTORE_TEST_SLEEP_BEFORE_APPLY"
fi

restore_in_progress=1
restore_finished=0
restore_operations=0
created_files=()
created_file_shas=()
created_links=()
created_link_targets=()
created_dirs=()
declare -A created_dir_set=()

maybe_inject_failure() {
    restore_operations=$((restore_operations + 1))
    if [[ -n ${RESTORE_TEST_FAIL_AFTER:-} ]] \
        && ((restore_operations == RESTORE_TEST_FAIL_AFTER)); then
        die "injected restore failure after $restore_operations operations"
    fi
}

rollback_restore() {
    local i path current_sha
    warn "rollback: removing entries created by this restore"

    # Make created directories writable enough to remove journaled content.
    for ((i = 0; i < ${#created_dirs[@]}; i++)); do
        path=${created_dirs[$i]}
        if [[ -d $path && ! -L $path ]]; then
            chmod 0700 -- "$path" 2>/dev/null || warn "could not reopen created directory: $path"
        fi
    done

    for ((i = ${#created_links[@]} - 1; i >= 0; i--)); do
        path=${created_links[$i]}
        if [[ -L $path ]]; then
            if [[ $(readlink -- "$path") == "${created_link_targets[$i]}" ]]; then
                rm -f -- "$path" || warn "could not remove created symlink: $path"
            else
                warn "preserving modified symlink: $path"
            fi
        fi
    done

    for ((i = ${#created_files[@]} - 1; i >= 0; i--)); do
        path=${created_files[$i]}
        if [[ -f $path && ! -L $path ]]; then
            current_sha=$(sha256_of "$path" 2>/dev/null || true)
            if [[ $current_sha == "${created_file_shas[$i]}" ]]; then
                rm -f -- "$path" || warn "could not remove created file: $path"
            else
                warn "preserving modified created file: $path"
            fi
        fi
    done

    for ((i = ${#created_dirs[@]} - 1; i >= 0; i--)); do
        path=${created_dirs[$i]}
        if [[ -d $path && ! -L $path ]]; then
            rmdir -- "$path" 2>/dev/null || warn "preserving non-empty created directory: $path"
        fi
    done
}

cleanup_on_exit() {
    local status=$?
    trap - EXIT
    if ((restore_in_progress == 1 && restore_finished == 0)); then
        rollback_restore
    fi
    exit "$status"
}
trap cleanup_on_exit EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

ensure_dir() {
    local target=$1
    local current=$target_home
    local rel part
    local -a parts

    [[ $target == "$target_home" ]] && return 0
    rel=${target#"$target_home"/}
    IFS='/' read -r -a parts <<< "$rel"

    for part in "${parts[@]}"; do
        current="$current/$part"
        if [[ -L $current ]]; then
            die "refusing symlink parent during restore: $current"
        fi
        if [[ -e $current ]]; then
            [[ -d $current ]] || die "parent is not a directory during restore: $current"
            continue
        fi
        mkdir -- "$current" || die "cannot create directory during restore: $current"
        chmod 0700 -- "$current" || die "cannot set temporary directory mode: $current"
        created_dirs+=("$current")
        created_dir_set[$current]=1
        maybe_inject_failure
    done
}

validate_backup_source_entry() {
    local rel=$1
    local expected_type=$2
    local backup_path="$files_root/$rel"
    local backup_candidate

    if parent_has_unsafe_component "$files_root" "$rel"; then
        die "backup tree became unsafe before use: $rel"
    fi
    backup_candidate=$(realpath -s -m -- "$backup_path") \
        || die "cannot resolve backup entry before use: $rel"
    is_within_lexical "$backup_candidate" "$files_root" \
        || die "backup entry escaped backup files directory before use: $rel"

    case $expected_type in
        file)
            [[ -f $backup_path && ! -L $backup_path ]] \
                || die "backup file changed type before use: $rel"
            ;;
        symlink)
            [[ -L $backup_path ]] || die "backup symlink changed type before use: $rel"
            ;;
        *)
            die "internal error: unsupported backup entry type: $expected_type"
            ;;
    esac
}

# Create directories with temporary 0700 permissions, then populate.
for i in "${!rels[@]}"; do
    [[ ${types[$i]} == dir ]] || continue
    ensure_dir "$target_home/${rels[$i]}"
done

for i in "${!rels[@]}"; do
    [[ ${types[$i]} == file ]] || continue
    rel=${rels[$i]}
    target_path="$target_home/$rel"
    backup_path="$files_root/$rel"
    parent_dir=$(dirname -- "$target_path")
    ensure_dir "$parent_dir"
    [[ ! -e $target_path && ! -L $target_path ]] \
        || die "target appeared during restore: $rel"
    validate_backup_source_entry "$rel" file

    tmp_file=$(mktemp "$parent_dir/.restore-tmp.XXXXXX") \
        || die "cannot create temporary restore file: $rel"
    if ! cp -a --no-dereference -- "$backup_path" "$tmp_file"; then
        rm -f -- "$tmp_file"
        die "cannot stage file for restore: $rel"
    fi
    if [[ $(stat_mode "$tmp_file") != "${modes[$i]}" ]] \
        || [[ $(stat_size "$tmp_file") != "${sizes[$i]}" ]] \
        || [[ $(sha256_of "$tmp_file") != "${shas[$i]}" ]]; then
        rm -f -- "$tmp_file"
        die "staged file verification failed: $rel"
    fi

    if ! mv -n -- "$tmp_file" "$target_path"; then
        rm -f -- "$tmp_file"
        die "cannot publish restored file: $rel"
    fi
    if [[ -e $tmp_file || -L $tmp_file ]]; then
        rm -f -- "$tmp_file"
        die "target appeared during restore: $rel"
    fi

    sha=$(sha256_of "$target_path" 2>/dev/null || true)
    created_files+=("$target_path")
    created_file_shas+=("$sha")
    maybe_inject_failure
    [[ $(stat_mode "$target_path") == "${modes[$i]}" ]] \
        || die "restored mode mismatch: $rel"
    [[ $(stat_size "$target_path") == "${sizes[$i]}" ]] \
        || die "restored size mismatch: $rel"
    [[ $(sha256_of "$target_path") == "${shas[$i]}" ]] \
        || die "restored checksum mismatch: $rel"
done

for i in "${!rels[@]}"; do
    [[ ${types[$i]} == symlink ]] || continue
    rel=${rels[$i]}
    target_path="$target_home/$rel"
    ensure_dir "$(dirname -- "$target_path")"
    [[ ! -e $target_path && ! -L $target_path ]] \
        || die "target appeared during restore: $rel"
    validate_backup_source_entry "$rel" symlink
    [[ $(readlink -- "$files_root/$rel") == "${links[$i]}" ]] \
        || die "backup symlink target changed before use: $rel"
    ln -s -- "${links[$i]}" "$target_path" \
        || die "cannot restore symlink: $rel"
    created_links+=("$target_path")
    created_link_targets+=("${links[$i]}")
    maybe_inject_failure
    [[ $(readlink -- "$target_path") == "${links[$i]}" ]] \
        || die "restored symlink target mismatch: $rel"
done

# Apply manifest directory modes only after all population is complete,
# deepest-first. Existing directories are intentionally left unchanged.
restore_dir_rels=()
restore_dir_modes=()
for i in "${!rels[@]}"; do
    [[ ${types[$i]} == dir ]] || continue
    target_path="$target_home/${rels[$i]}"
    if [[ -n ${created_dir_set[$target_path]+x} ]]; then
        restore_dir_rels+=("${rels[$i]}")
        restore_dir_modes+=("${modes[$i]}")
    fi
done

if ((${#restore_dir_rels[@]} > 0)); then
    mapfile -t restore_dir_order < <(
        for i in "${!restore_dir_rels[@]}"; do
            printf '%s\t%s\n' "${restore_dir_rels[$i]}" "$i"
        done \
            | awk -F'\t' '{ n = gsub(/\//, "/", $1); printf "%s\t%s\t%s\n", n, $1, $2 }' \
            | LC_ALL=C sort -t$'\t' -k1,1nr -k2,2r
    )
    for line in "${restore_dir_order[@]}"; do
        IFS=$'\t' read -r depth rel idx <<< "$line"
        target_path="$target_home/$rel"
        chmod "${restore_dir_modes[$idx]}" -- "$target_path" \
            || die "cannot apply final directory mode: $rel"
        [[ $(stat_mode "$target_path") == "${restore_dir_modes[$idx]}" ]] \
            || die "final directory mode verification failed: $rel"
    done
fi

for i in "${!rels[@]}"; do
    [[ ${types[$i]} == dir ]] || continue
    rel=${rels[$i]}
    target_path="$target_home/$rel"
    [[ -d $target_path && ! -L $target_path ]] \
        || die "restored directory missing or wrong type: $rel"
    if [[ -n ${created_dir_set[$target_path]+x} ]]; then
        [[ $(stat_mode "$target_path") == "${modes[$i]}" ]] \
            || die "restored directory mode mismatch: $rel"
    fi
done

restore_finished=1
note "Restore complete: $target_home"
note "Entries restored: ${#rels[@]}"
