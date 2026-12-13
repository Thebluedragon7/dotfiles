# Interactive tool integrations.

# Bun completions.
if [[ -r "${BUN_INSTALL:-$HOME/.bun}/_bun" ]]; then
  source "${BUN_INSTALL:-$HOME/.bun}/_bun"
fi

# thefuck is optional.
if command -v thefuck >/dev/null 2>&1; then
  eval "$(thefuck --alias 2>/dev/null)"
fi
