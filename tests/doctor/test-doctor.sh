#!/usr/bin/env bash
# Tests for scripts/doctor.sh: a clean checkout passes, version drift,
# malformed manifests, missing files, missing skill files, and wrong hook
# output shapes fail with actionable diagnostics, and --json reports the same
# checks.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
DOCTOR="$REPO_ROOT/scripts/doctor.sh"

FAILURES=0
PASSES=0
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf "$TEST_ROOT"' EXIT

pass() { echo "  [PASS] $1"; PASSES=$((PASSES + 1)); }
fail() { echo "  [FAIL] $1"; FAILURES=$((FAILURES + 1)); }

make_fixture() {
    local dir="$1"
    mkdir -p "$dir/hooks" "$dir/skills/using-superpowers" "$dir/.claude-plugin" "$dir/.hermes-plugin"
    cp "$REPO_ROOT/hooks/session-start" "$REPO_ROOT/hooks/run-hook.cmd" \
        "$REPO_ROOT/hooks/hooks.json" "$REPO_ROOT/hooks/hooks-cursor.json" "$dir/hooks/"
    cp "$REPO_ROOT/skills/using-superpowers/SKILL.md" "$dir/skills/using-superpowers/SKILL.md"
    cat > "$dir/.version-bump.json" <<'JSON'
{
  "files": [
    { "path": "package.json", "field": "version" },
    { "path": ".claude-plugin/plugin.json", "field": "version" },
    { "path": ".hermes-plugin/plugin.yaml", "field": "version" }
  ]
}
JSON
    cat > "$dir/package.json" <<'JSON'
{ "name": "superpowers", "version": "1.0.0" }
JSON
    cat > "$dir/.claude-plugin/plugin.json" <<'JSON'
{ "name": "superpowers", "version": "1.0.0" }
JSON
    printf 'name: superpowers\nversion: 1.0.0\n' > "$dir/.hermes-plugin/plugin.yaml"
}

run_doctor() {
    RC=0
    OUT="$(bash "$DOCTOR" "$@" 2>&1)" || RC=$?
}

assert_contains() {
    local haystack="$1" needle="$2" description="$3"
    if grep -Fq -- "$needle" <<<"$haystack"; then
        pass "$description"
    else
        fail "$description"
        echo "    expected to find: $needle"
        printf '%s\n' "$haystack" | sed 's/^/      /'
    fi
}

assert_not_contains() {
    local haystack="$1" needle="$2" description="$3"
    if grep -Fq -- "$needle" <<<"$haystack"; then
        fail "$description"
        echo "    did not expect to find: $needle"
    else
        pass "$description"
    fi
}

json_check() {
    local json="$1" expression="$2" description="$3"
    if printf '%s' "$json" | node -e '
const fs = require("fs");
const report = JSON.parse(fs.readFileSync(0, "utf8"));
const ok = Function("report", `return (${process.argv[1]});`)(report);
if (!ok) {
  console.error("assertion failed: " + process.argv[1]);
  process.exit(1);
}
' "$expression" 2>&1; then
        pass "$description"
    else
        fail "$description"
    fi
}

echo "doctor script tests"

# --- clean repository and clean fixture pass ---------------------------------
run_doctor --plugin-root "$REPO_ROOT" --json
if [[ "$RC" -eq 0 ]]; then
    pass "doctor exits 0 on the repository"
else
    fail "doctor exits 0 on the repository (rc=$RC)"
    printf '%s\n' "$OUT" | sed 's/^/      /'
fi
json_check "$OUT" 'report.ok === true && report.failed === 0 && report.passed >= 7 && report.checks.every((check) => check.status === "pass")' \
    "repository JSON report shows every check passing"

fixture="$TEST_ROOT/plugin"
make_fixture "$fixture"
run_doctor --plugin-root "$fixture"
if [[ "$RC" -eq 0 ]]; then
    pass "doctor exits 0 on a minimal fixture"
else
    fail "doctor exits 0 on a minimal fixture (rc=$RC)"
    printf '%s\n' "$OUT" | sed 's/^/      /'
fi
assert_contains "$OUT" "Superpowers doctor" "human output names the doctor"
assert_contains "$OUT" "[PASS] Claude Code registered hook command emits nested SessionStart context" \
    "human output reports the Claude hook check"
assert_contains "$OUT" "[PASS] Cursor hook emits top-level additional_context only" \
    "human output reports the Cursor hook check"
assert_not_contains "$OUT" "[FAIL]" "clean fixture has no failing checks"

# --- version drift -----------------------------------------------------------
cp "$fixture/package.json" "$TEST_ROOT/package.json.bak"
printf '{ "name": "superpowers", "version": "2.0.0" }\n' > "$fixture/package.json"
run_doctor --plugin-root "$fixture" --json
if [[ "$RC" -eq 1 ]]; then
    pass "version drift exits 1"
else
    fail "version drift exits 1 (rc=$RC)"
fi
json_check "$OUT" 'report.ok === false && report.failed === 1 && report.checks.some((c) => c.title === "manifest versions are valid and in sync" && c.status === "fail" && c.detail.includes("version drift: 2.0.0 (1), 1.0.0 (2)"))' \
    "JSON report identifies the drifted version"
cp "$TEST_ROOT/package.json.bak" "$fixture/package.json"

# --- invalid JSON manifest ---------------------------------------------------
cp "$fixture/.claude-plugin/plugin.json" "$TEST_ROOT/plugin.json.bak"
printf '{ "name": "superpowers", "version": \n' > "$fixture/.claude-plugin/plugin.json"
run_doctor --plugin-root "$fixture"
if [[ "$RC" -eq 1 ]]; then
    pass "invalid manifest JSON exits 1"
else
    fail "invalid manifest JSON exits 1 (rc=$RC)"
fi
assert_contains "$OUT" "[FAIL] manifest versions are valid and in sync: invalid JSON in .claude-plugin/plugin.json" \
    "invalid manifest JSON names the broken file"
cp "$TEST_ROOT/plugin.json.bak" "$fixture/.claude-plugin/plugin.json"

# --- missing hook file -------------------------------------------------------
mv "$fixture/hooks/session-start" "$TEST_ROOT/session-start.bak"
run_doctor --plugin-root "$fixture" --json
if [[ "$RC" -eq 1 ]]; then
    pass "missing hooks/session-start exits 1"
else
    fail "missing hooks/session-start exits 1 (rc=$RC)"
fi
json_check "$OUT" 'report.checks.some((c) => c.status === "fail" && c.detail.includes("hooks/session-start"))' \
    "JSON report names the missing hook file"
mv "$TEST_ROOT/session-start.bak" "$fixture/hooks/session-start"

# --- missing SKILL.md in a skill directory ----------------------------------
mkdir -p "$fixture/skills/empty-skill"
run_doctor --plugin-root "$fixture"
if [[ "$RC" -eq 1 ]]; then
    pass "skill directory without SKILL.md exits 1"
else
    fail "skill directory without SKILL.md exits 1 (rc=$RC)"
fi
assert_contains "$OUT" "[FAIL] skill directories contain readable SKILL.md files: missing or unreadable SKILL.md: empty-skill" \
    "missing skill file names the skill directory"
rmdir "$fixture/skills/empty-skill"

# --- wrong hook output shape -------------------------------------------------
mv "$fixture/hooks/session-start" "$TEST_ROOT/session-start.bak2"
cat > "$fixture/hooks/session-start" <<'EOF'
#!/usr/bin/env bash
context="You have superpowers. <EXTREMELY_IMPORTANT> superpowers:using-superpowers"
if [[ -n "${CURSOR_PLUGIN_ROOT:-}" ]]; then
  printf '{"additional_context":"%s"}\n' "$context"
elif [[ -n "${MUSE_PLUGIN_ROOT:-}" ]]; then
  printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$context"
else
  printf '{"additionalContext":"%s"}\n' "$context"
fi
EOF
run_doctor --plugin-root "$fixture" --json
if [[ "$RC" -eq 1 ]]; then
    pass "SDK-shaped output from the Claude hook exits 1"
else
    fail "SDK-shaped output from the Claude hook exits 1 (rc=$RC)"
fi
json_check "$OUT" 'report.checks.some((c) => c.title.includes("Claude Code registered") && c.status === "fail" && c.detail.includes("missing hookSpecificOutput")) && report.checks.some((c) => c.title.includes("Cursor hook") && c.status === "pass") && report.checks.some((c) => c.title.includes("Copilot/SDK hook") && c.status === "pass")' \
    "JSON report pinpoints only the incompatible host shapes"

# --- valid shape, bad bootstrap content -------------------------------------
cat > "$fixture/hooks/session-start" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"short context"}}'
EOF
run_doctor --plugin-root "$fixture"
if [[ "$RC" -eq 1 ]]; then
    pass "nested output without the bootstrap exits 1"
else
    fail "nested output without the bootstrap exits 1 (rc=$RC)"
fi
assert_contains "$OUT" "injected context does not contain the using-superpowers bootstrap" \
    "missing bootstrap content is explained"
mv "$TEST_ROOT/session-start.bak2" "$fixture/hooks/session-start"

# --- fallback when .version-bump.json is absent ------------------------------
mv "$fixture/.version-bump.json" "$TEST_ROOT/version-bump.json.bak"
run_doctor --plugin-root "$fixture"
if [[ "$RC" -eq 0 ]]; then
    pass "doctor without .version-bump.json validates known JSON manifests"
else
    fail "doctor without .version-bump.json validates known JSON manifests (rc=$RC)"
    printf '%s\n' "$OUT" | sed 's/^/      /'
fi
assert_contains "$OUT" "no .version-bump.json so version sync was not checked" \
    "fallback explains that version sync was skipped"
mv "$TEST_ROOT/version-bump.json.bak" "$fixture/.version-bump.json"

# --- usage errors and help ---------------------------------------------------
run_doctor --help
if [[ "$RC" -eq 0 ]]; then
    pass "--help exits 0"
else
    fail "--help exits 0 (rc=$RC)"
fi
assert_contains "$OUT" "Usage:" "--help prints usage"
assert_contains "$OUT" "--plugin-root PATH" "--help documents --plugin-root"

run_doctor --plugin-root "$TEST_ROOT/missing-dir"
if [[ "$RC" -eq 2 ]]; then
    pass "missing plugin root exits 2"
else
    fail "missing plugin root exits 2 (rc=$RC)"
fi
assert_contains "$OUT" "plugin root is not a directory" "missing plugin root explains the error"

run_doctor --bogus
if [[ "$RC" -eq 2 ]]; then
    pass "unknown argument exits 2"
else
    fail "unknown argument exits 2 (rc=$RC)"
fi

echo
echo "Results: $PASSES passed, $FAILURES failed"
[[ "$FAILURES" -eq 0 ]]
