#!/usr/bin/env bash
# Deterministic regression test for SDD dispatch model selection.
#
# The skill and its dispatch templates used to require an explicit model on
# every subagent dispatch and claimed that an omitted model inherits the
# session's most expensive model. On Claude Code an omitted model instead uses
# the configured default subagent model (CLAUDE_CODE_SUBAGENT_MODEL), so that
# rule ignored the user's setting and pushed "standard" implementers onto Opus.
#
# Verifies that dispatch guidance leaves model unset by default and does not
# treat relative tier names as permission to override a configured default.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SDD_DIR="$REPO_ROOT/skills/subagent-driven-development"
SKILL="$SDD_DIR/SKILL.md"
TEMPLATES=(
  "$SDD_DIR/implementer-prompt.md"
  "$SDD_DIR/task-reviewer-prompt.md"
  "$SDD_DIR/re-review-prompt.md"
)

FAILURES=0

assert_contains() {
  local haystack="$1"
  local needle="$2"
  local description="$3"

  if printf '%s' "$haystack" | grep -Fq -- "$needle"; then
    echo "  [PASS] $description"
  else
    echo "  [FAIL] $description"
    echo "    expected to find: $needle"
    FAILURES=$((FAILURES + 1))
  fi
}

assert_not_contains() {
  local haystack="$1"
  local needle="$2"
  local description="$3"

  if printf '%s' "$haystack" | grep -Fq -- "$needle"; then
    echo "  [FAIL] $description"
    echo "    did not expect to find: $needle"
    FAILURES=$((FAILURES + 1))
  else
    echo "  [PASS] $description"
  fi
}

echo "=== Test: SDD dispatch model selection ==="

skill_text="$(cat "$SKILL")"
assert_not_contains "$skill_text" "Always specify the model explicitly" \
  "SKILL.md does not require an explicit model on every dispatch"
assert_not_contains "$skill_text" "inherits your session's model" \
  "SKILL.md does not claim an omitted model inherits the session model"
assert_not_contains "$skill_text" "floor for reviewers and for implementers" \
  "SKILL.md does not force a mid-tier floor over the configured default"
assert_contains "$skill_text" "Omit \`model\` by default" \
  "SKILL.md defaults to omitting the model parameter"
assert_contains "$skill_text" "CLAUDE_CODE_SUBAGENT_MODEL" \
  "SKILL.md names the configured default subagent model"
assert_contains "$skill_text" "never mean upgrading past the configured default" \
  "SKILL.md forbids tier names from overriding the configured default upward"

for template in "${TEMPLATES[@]}"; do
  name="${template#"$REPO_ROOT"/}"
  text="$(cat "$template")"
  assert_not_contains "$text" "model: [MODEL — REQUIRED" \
    "$name does not mark model as required"
  assert_not_contains "$text" "silently inherits the session's most expensive one" \
    "$name does not claim an omitted model inherits the session model"
  assert_contains "$text" "CLAUDE_CODE_SUBAGENT_MODEL" \
    "$name points to the configured default subagent model"
done

if ((FAILURES)); then
  echo "$FAILURES SDD model selection assertion(s) failed"
  exit 1
fi

echo "=== All SDD model selection tests passed ==="
