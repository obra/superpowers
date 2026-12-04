#!/usr/bin/env bash
# Cursor Desktop workaround for superpowers.
#
# Cursor Desktop on Windows ignores the plugin manifest's hooks and reads only
# ~/.cursor/hooks.json. This adds superpowers' sessionStart entry to that file
# and keeps every other hook already in it.
set -euo pipefail

hooks_file="$HOME/.cursor/hooks.json"
hook='{"command": "./hooks/run-hook.cmd session-start"}'

write_fresh_file() {
  printf '{\n  "version": 1,\n  "hooks": {\n    "sessionStart": [\n      %s\n    ]\n  }\n}\n' "$hook"
}

mkdir -p "$HOME/.cursor"

if [[ ! -f "$hooks_file" ]]; then
  write_fresh_file >"$hooks_file"
  echo "Cursor hooks.json created at $hooks_file"
  exit 0
fi

if command -v jq >/dev/null 2>&1; then
  merged="$(mktemp)"
  if jq --argjson hook "$hook" '
    .version = (.version // 1)
    | .hooks = (.hooks // {})
    | .hooks.sessionStart =
        ([.hooks.sessionStart[]? | select(.command != $hook.command)] + [$hook])
  ' "$hooks_file" >"$merged"; then
    mv "$merged" "$hooks_file"
    echo "Cursor hooks.json updated at $hooks_file"
    exit 0
  fi
  rm -f "$merged"
  echo "error: $hooks_file is not valid JSON, left untouched" >&2
  exit 1
fi

# Without jq the file cannot be merged safely: keep the old one beside it.
cp "$hooks_file" "$hooks_file.bak"
write_fresh_file >"$hooks_file"
echo "jq not found, previous hooks saved as $hooks_file.bak" >&2
echo "Cursor hooks.json written at $hooks_file"
