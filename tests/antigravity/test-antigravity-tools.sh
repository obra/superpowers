#!/usr/bin/env bash
# Validate the Antigravity (agy) tool mapping: subagent dispatch via
# invoke_subagent (self/research types and Model tiers), task tracking via
# update_steps, file ops via write_file/edit_file, and SKILL.md pointing at the
# mapping. The plugin manifest and layout are checked by test-plugin-manifest.sh.
#
# Mirrors tests/pi/test-pi-extension.mjs's "tools reference documents
# harness-specific mappings" check. CI-safe: does not require `agy` installed.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

MAPPING="$REPO_ROOT/skills/using-superpowers/references/antigravity-tools.md"
SKILL="$REPO_ROOT/skills/using-superpowers/SKILL.md"

fail() { echo "FAIL: $*" >&2; exit 1; }

echo "test-antigravity-tools: checking Antigravity tool mapping"

# --- Mapping exists ---------------------------------------------------------
[ -f "$MAPPING" ] || fail "tool mapping missing at $MAPPING"

# --- Core action→tool mappings are documented -------------------------------
for tool in read_file write_file edit_file update_steps invoke_subagent send_message manage_subagents ask_question; do
  grep -q "$tool" "$MAPPING" \
    || fail "mapping does not document the '$tool' tool"
done

# --- Subagents use the built-in self/research types -------------------------
grep -q '`self`' "$MAPPING" \
  || fail "mapping does not document the built-in 'self' subagent type"
grep -q '`research`' "$MAPPING" \
  || fail "mapping does not document the built-in 'research' subagent type"

# --- Subagent Model tier enum is documented ---------------------------------
for tier in inherit flash_lite flash pro; do
  grep -q "\`$tier\`" "$MAPPING" \
    || fail "mapping does not document the '$tier' Model tier"
done

# --- Task tracking documents update_steps (not manage_task) -----------------
grep -q 'update_steps' "$MAPPING" \
  || fail "mapping does not document task tracking via 'update_steps'"
grep -q 'manage_task' "$MAPPING" \
  || fail "mapping does not distinguish 'manage_task' from task tracking"

# --- SKILL.md Platform Adaptation links the mapping -------------------------
grep -q "antigravity-tools.md" "$SKILL" \
  || fail "SKILL.md Platform Adaptation does not reference antigravity-tools.md"

echo "PASS: Antigravity tool mapping valid (tools, subagent types/models, update_steps, SKILL.md link)"
