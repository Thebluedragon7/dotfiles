# ~/.zshrc — interactive zsh configuration.

export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_THEME=""
plugins=(git sudo)

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# mise: interactive activation. Non-interactive shims are in .zshenv.
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# Vite+ shell integration: exactly once, after mise.
VITE_PLUS_ENV="${VITE_PLUS_ENV:-$HOME/.config/vite-plus/env}"
if [[ -r "$VITE_PLUS_ENV" ]]; then
  source "$VITE_PLUS_ENV"
fi

# mise and Vite+ set PATH as a scalar; deduplicate again.
path=("${(@s.:.)PATH}")
path=("${(@)path:#}")
export PATH

# zoxide.
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# fzf key bindings (Ctrl+R, Ctrl+T, Alt+C).
if command -v fzf >/dev/null 2>&1; then
  if [[ -r /usr/share/fzf/key-bindings.zsh ]]; then
    source /usr/share/fzf/key-bindings.zsh
  fi
  if [[ -r /usr/share/fzf/completion.zsh ]]; then
    source /usr/share/fzf/completion.zsh
  fi
fi

# Starship owns the prompt; the OMZ theme is intentionally empty.
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# Modular configuration.
ZSH_CONFIG_DIR="$HOME/.config/zsh"
if [[ -r "$ZSH_CONFIG_DIR/aliases.zsh" ]]; then
  source "$ZSH_CONFIG_DIR/aliases.zsh"
fi
if [[ -r "$ZSH_CONFIG_DIR/functions.zsh" ]]; then
  source "$ZSH_CONFIG_DIR/functions.zsh"
fi
if [[ -r "$ZSH_CONFIG_DIR/tools.zsh" ]]; then
  source "$ZSH_CONFIG_DIR/tools.zsh"
fi

# Inline suggestions use zsh's own loaded history.
ZSH_AUTOSUGGEST_STRATEGY=(history)

# Arch-packaged zsh-autosuggestions.
if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# Arch-packaged zsh-syntax-highlighting: last widget integration.
if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# direnv: final initialization hook.
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi
