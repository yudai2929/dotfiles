#!/bin/sh
set -eu
cd "$(dirname "$0")"
bin="${BINDIR:-$HOME/.local/bin}"
apps="${APPDIR:-$HOME/Applications}"
app="$apps/Rex Codex Link.app"
lsregister=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
bundle="$work/Rex Codex Link.app"
mkdir -p "$bundle/Contents/MacOS"
go build -mod=readonly -o "$bundle/Contents/MacOS/codex-rex" .
swiftc Receiver.swift -o "$bundle/Contents/MacOS/RexCodexLink"
cp Info.plist "$bundle/Contents/Info.plist"
codesign --force --sign - "$bundle"
mkdir -p "$bin" "$apps"
if [ -e "$app" ]; then
    id=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Contents/Info.plist")
    test "$id" = local.dotfiles.rex-codex-nvim
    mv "$app" "$work/previous.app"
fi
if ! ditto "$bundle" "$app" || ! "$lsregister" -f "$app"; then
    rm -rf "$app"
    if [ -e "$work/previous.app" ]; then mv "$work/previous.app" "$app"; fi
    exit 1
fi
install -m 755 "$app/Contents/MacOS/codex-rex" "$bin/codex-rex"
