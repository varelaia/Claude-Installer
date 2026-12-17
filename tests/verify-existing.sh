#!/usr/bin/env bash
set -eu
repo=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export HOME="$work" PATH="$work/.local/bin:/usr/bin:/bin" SHELL=/bin/bash
mkdir -p "$HOME/.local/bin"
client="$HOME/.local/bin/claude"
printf '#!/bin/sh\nexit 42\n' > "$client"
chmod +x "$client"
if bash "$repo/scripts/install_claude.sh" >/dev/null 2>&1; then exit 1; fi
printf '#!/bin/sh\nexit 0\n' > "$client"
if bash "$repo/scripts/install_claude.sh" >/dev/null 2>&1; then exit 1; fi
printf '#!/bin/sh\necho claude-1.2.3\n' > "$client"
bash "$repo/scripts/install_claude.sh" | grep -F 'claude-1.2.3'
