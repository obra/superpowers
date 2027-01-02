#!/usr/bin/env bash
set -euo pipefail

# Resolve the directory where this wrapper script lives
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Reference the target script relative to SCRIPT_DIR
TARGET_SCRIPT="${SCRIPT_DIR}/session-start"

# Read the event payload from stdin and extract session_id
INPUT=$(cat)
SESSION_ID=$(printf '%s' "$INPUT" | grep -oE '"session_id"[[:space:]]*:[[:space:]]*"[^"]+"' | sed -E 's/.*"([^"]+)"$/\1/' || true)
SESSION_ID="${SESSION_ID:-default}"

FLAG_FILE="/tmp/junie-ctx-${SESSION_ID}"

# Exit silently if context was already injected for this session
if [[ -f "$FLAG_FILE" ]]; then
  exit 0
fi
touch "$FLAG_FILE"

# Execute the target script and stream its pre-formatted stdout directly
if [[ -x "$TARGET_SCRIPT" ]]; then
  exec "$TARGET_SCRIPT"
fi
