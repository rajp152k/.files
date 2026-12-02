#!/bin/sh
set -eu
src=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
bin="$HOME/.local/bin/autolith-toast"
plist="$HOME/Library/LaunchAgents/local.autolith.toast.plist"
domain="gui/$(id -u)"
mkdir -p "$(dirname "$bin")" "$(dirname "$plist")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
/usr/bin/clang -fobjc-arc -framework Cocoa -framework CoreGraphics -framework QuartzCore \
    "$src/toast.m" -o "$tmp/autolith-toast"
plutil -create xml1 "$tmp/agent.plist"
plutil -insert Label -string local.autolith.toast "$tmp/agent.plist"
plutil -insert ProgramArguments -xml '<array/>' "$tmp/agent.plist"
plutil -insert ProgramArguments.0 -string "$bin" "$tmp/agent.plist"
plutil -insert RunAtLoad -bool YES "$tmp/agent.plist"
plutil -insert KeepAlive -bool YES "$tmp/agent.plist"
launchctl bootout "$domain/local.autolith.toast" 2>/dev/null || :
install -m 755 "$tmp/autolith-toast" "$bin"
install -m 644 "$tmp/agent.plist" "$plist"
launchctl bootstrap "$domain" "$plist"
