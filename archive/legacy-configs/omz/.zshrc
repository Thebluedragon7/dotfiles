export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="bira"

plugins=(git sudo zsh-autosuggestions zsh-syntax-highlighting)

source $ZSH/oh-my-zsh.sh

alias ls="lsd"
alias cat="bat"
alias vi="nvim"
alias vim="nvim"
alias dlv="yt-dlp --format mp4 -o \"%(title)s.%(ext)s\""
alias dla="yt-dlp --extract-audio --audio-format m4a -o \"%(title)s.%(ext)s\""
alias remove-orphan="sudo pacman -Rns $(pacman -Qdtq)"
alias ping="gping --clear"
alias p="pnpm"
alias cf="cloudflared"
alias work-repo='git config --local user.name "Milan Gurung" && git config --local user.email "milan@dvorakinnovation.com" && git config --local user.signingkey D8FF975D0D68657C3A8D94D6C0946192BA406CB6'

reload() {
    echo "[+] Reloading .zshrc"
    source ~/.zshrc
    echo "[+] Reloading .zshenv"
    source ~/.zshenv
}


flatten-dir() {
  local source_dir="${1:-.}"

  if [[ ! -d "$source_dir" ]]; then
    echo "Error: '$source_dir' is not a directory."
    return 1
  fi

  source_dir="${source_dir:A}"

  local target_dir="$source_dir"
  local parent_dir="${source_dir:h}"

  # Detect conflicts before moving anything.
  local conflicts=()
  local item

  for item in "$source_dir"/*(DN); do
    [[ "$item" == "$source_dir" ]] && continue

    if [[ -e "$parent_dir/${item:t}" || -L "$parent_dir/${item:t}" ]]; then
      conflicts+=("${item:t}")
    fi
  done

  if (( ${#conflicts[@]} )); then
    echo "Error: Conflicting files already exist in parent:"
    printf '  %s\n' "${conflicts[@]}"
    return 1
  fi

  for item in "$source_dir"/*(DN); do
    mv -- "$item" "$parent_dir/" || return 1
  done

  rmdir -- "$source_dir" || return 1

  echo "Successfully flattened into $parent_dir"
}

eval "$(starship init zsh)"

# nvm
source /usr/share/nvm/init-nvm.sh

# Pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

eval $(thefuck --alias)

eval "$(direnv hook zsh)"

# opencode
export PATH=$HOME/.opencode/bin:$PATH

# Vite+ bin (https://viteplus.dev)
. "$HOME/.config/vite-plus/env"

eval "$(mise activate zsh)"
