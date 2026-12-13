# ~/.zshenv — environment for every zsh invocation.
# Keep lightweight: no prompt, plugins, or completion setup.

# Deduplicate PATH while preserving the first occurrence.
typeset -U path

# Optional untracked machine/work-specific overrides. Never commit this file.
if [[ -r "$HOME/.config/zsh/local.zsh" ]]; then
  source "$HOME/.config/zsh/local.zsh"
fi

# Core environment.
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export REACT_EDITOR="${REACT_EDITOR:-zeditor}"
export DISABLE_TELEMETRY="${DISABLE_TELEMETRY:-1}"
export PNPM_HOME="${PNPM_HOME:-$HOME/.local/share/pnpm}"

# Machine-specific values (JAVA_HOME, CHROME_EXECUTABLE, JELLYFIN_WEB_DIR)
# live in ~/.config/zsh/local.zsh.

# Prepend runtime tool paths, matching the previous precedence.
if [[ -d "$HOME/.opencode/bin" ]]; then
  path=("$HOME/.opencode/bin" "${path[@]}")
fi

if [[ -n "$PNPM_HOME" ]]; then
  path=("$PNPM_HOME/bin" "${path[@]}")
fi

# Append SDK and user toolchain paths.
if [[ -n "$ANDROID_HOME" ]]; then
  path+=(
    "$ANDROID_HOME/cmdline-tools/latest/bin"
    "$ANDROID_HOME/platform-tools"
    "$ANDROID_HOME/emulator"
  )
fi

if [[ -n "$JAVA_HOME" ]]; then
  path+=("$JAVA_HOME/bin")
fi

path+=(
  "$HOME/.pub-cache/bin"
  "$BUN_INSTALL/bin"
  "$HOME/.local/bin"
  "$HOME/.cargo/bin"
  "$HOME/develop/flutter/bin"
  "$HOME/.dotnet/tools"
)

# mise shims for non-interactive shells. Interactive activation is in .zshrc.
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh --shims)"
fi

# mise sets PATH as a scalar, so convert and deduplicate again.
path=("${(@s.:.)PATH}")
path=("${(@)path:#}")
export PATH
