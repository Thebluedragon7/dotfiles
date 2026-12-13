# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"

# Android Studio and SDK
export ANDROID_HOME="$HOME/Android/Sdk"
path+=("$ANDROID_HOME/cmdline-tools/latest/bin")
path+=("$ANDROID_HOME/platform-tools")
path+=("$ANDROID_HOME/emulator")
export JAVA_HOME=/opt/android-studio/jbr
path+=("$JAVA_HOME/bin")

export REACT_EDITOR="zeditor"

export CHROME_EXECUTABLE="/sbin/chromium"

# Jellyfin
export JELLYFIN_WEB_DIR="/usr/share/jellyfin/web/"

path+=("$HOME/.pub-cache/bin")
path+=("$BUN_INSTALL/bin")
path+=("$HOME/.local/bin")
path+=("$HOME/.cargo/bin")
path+=("$HOME/develop/flutter/bin")
path+=("$HOME/.dotnet/tools")

export PATH

# Opt out telemetry for Google's Modern Web Guidance Telemetry
export DISABLE_TELEMETRY=1

# Vite+ bin (https://viteplus.dev)
. "/home/Thebluedragon7/.config/vite-plus/env"

