#!/usr/bin/env bash
# Session-start hook for Superpowers on Mistral Vibe.
#
# Reads skills/using-superpowers/SKILL.md and emits the JSON shape
# Vibe expects for session_start hooks: hook_specific_output.additional_context.
#
# Vibe injects PLUGIN_ROOT into the hook environment automatically.

set -euo pipefail

# Resolve plugin root: PLUGIN_ROOT is set by Vibe, fall back to relative path.
PLUGIN_ROOT="${PLUGIN_ROOT:-}"
if [ -z "$PLUGIN_ROOT" ]; then
  case "$0" in
    */*|*\\*) SCRIPT_DIR="${0%[/\\]*}" ;;
    *) SCRIPT_DIR="." ;;
  esac
  PLUGIN_ROOT="${SCRIPT_DIR}/../.."
fi

# Read the using-superpowers skill content.
SKILL_MD="${PLUGIN_ROOT}/skills/using-superpowers/SKILL.md"
SKILL_CONTENT="Error reading using-superpowers skill"
if [ -r "$SKILL_MD" ]; then
  IFS= read -r -d '' SKILL_CONTENT < "$SKILL_MD" || true
  # Strip trailing newlines
  while [[ $SKILL_CONTENT == *$'\n' ]]; do
    SKILL_CONTENT="${SKILL_CONTENT%$'\n'}"
  done
fi

# Build the bootstrap message wrapped in EXTREMELY_IMPORTANT tags.
BOOTSTRAP="<EXTREMELY_IMPORTANT>
You have superpowers.

**Below is the full content of your 'superpowers:using-superpowers' skill - your introduction to using skills. For all other skills, use the 'skill' tool:**

${SKILL_CONTENT}
</EXTREMELY_IMPORTANT>"

# Escape the bootstrap for JSON embedding using bash parameter substitution.
escape_for_json() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    ESCAPED="$s"
}

escape_for_json "$BOOTSTRAP"

# Emit Vibe's expected JSON shape for session_start hooks.
# Absorb EPIPE silently (harness may close stdout early on Windows).
trap '' PIPE
printf '{\n  "hook_specific_output": {\n    "additional_context": "%s"\n  }\n}\n' "$ESCAPED" 2>/dev/null || true

exit 0
