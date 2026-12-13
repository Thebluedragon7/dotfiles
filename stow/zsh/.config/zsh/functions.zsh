# Shell functions.

remove-orphan() {
  local orphans
  orphans=$(pacman -Qdtq 2>/dev/null) || {
    print 'No orphaned packages.'
    return 0
  }

  if [[ -z "$orphans" ]]; then
    print 'No orphaned packages.'
    return 0
  fi

  print -r -- 'Orphaned packages:'
  print -r -- "$orphans"

  local reply
  print -n 'Remove these packages? [y/N] '
  read -r reply
  if [[ "$reply" != [yY] ]]; then
    print 'Aborted.'
    return 1
  fi

  sudo pacman -Rns -- ${(f)orphans}
}

reload() {
  print '[+] Reloading .zshrc'
  source "$HOME/.zshrc"
  print '[+] Reloading .zshenv'
  source "$HOME/.zshenv"
}

flatten-dir() {
  local source_dir="${1:-.}"

  if [[ ! -d "$source_dir" ]]; then
    print -u2 -- "Error: '$source_dir' is not a directory."
    return 1
  fi

  source_dir="${source_dir:A}"
  local parent_dir="${source_dir:h}"
  local -a conflicts
  local item

  for item in "$source_dir"/*(DN); do
    [[ "$item" == "$source_dir" ]] && continue
    if [[ -e "$parent_dir/${item:t}" || -L "$parent_dir/${item:t}" ]]; then
      conflicts+=("${item:t}")
    fi
  done

  if (( ${#conflicts[@]} )); then
    print -u2 -- 'Error: Conflicting files already exist in parent:'
    printf '  %s\n' "${conflicts[@]}"
    return 1
  fi

  for item in "$source_dir"/*(DN); do
    mv -- "$item" "$parent_dir/" || return 1
  done

  rmdir -- "$source_dir" || return 1
  print -- "Successfully flattened into $parent_dir"
}
