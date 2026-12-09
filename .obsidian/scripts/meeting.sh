#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Meeting
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🤝
# @raycast.packageName Worklog

# Documentation:
# @raycast.description Open the meeting picker in Obsidian: 1:1, 1:1 with my lead, or any other meeting. Opens the planned note or creates one.
# @raycast.author Sven Liebig

# The vault name IS the vault's folder name (there is no separate setting).
# Derive it from this script's real location (<vault>/.obsidian/scripts/),
# resolving symlinks so a symlinked CLI shortcut still finds the vault.
SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
VAULT="$(basename "$(cd "$(dirname "$SCRIPT_PATH")/../.." && pwd)")"

# osascript ships with macOS, so this works under Raycast's minimal PATH
urlencode() { osascript -l JavaScript -e 'function run(argv){ return encodeURIComponent(argv[0]) }' -- "$1"; }

# runs the picker command registered by _templates/meeting.md and brings Obsidian
# to the front, because the picker is shown there
open "obsidian://adv-uri?vault=$(urlencode "$VAULT")&commandid=meetings%3Apicker"
