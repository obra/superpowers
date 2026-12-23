#!/usr/bin/env bash
# Regression test for Windows plugin paths containing "&".
#
# Claude Code runs the shell:"bash" SessionStart command through Git Bash.
# When that command names run-hook.cmd directly, Git Bash hands the .cmd file
# to cmd.exe, which treats an "&" in the plugin path as a command separator
# before the wrapper starts. The hook registration must invoke the polyglot
# through bash so Git Bash executes it as a shell script instead of routing
# it through cmd.exe.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

FAILURES=0
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf "$TEST_ROOT"' EXIT

pass() { echo "  [PASS] $1"; }
fail() { echo "  [FAIL] $1"; FAILURES=$((FAILURES + 1)); }

echo "SessionStart hook path-with-ampersand tests"

amp_root="$TEST_ROOT/a&b plugin"
mkdir -p "$amp_root/hooks" "$amp_root/skills/using-superpowers" "$TEST_ROOT/home"
cp "$REPO_ROOT/hooks/run-hook.cmd" "$REPO_ROOT/hooks/session-start" \
    "$REPO_ROOT/hooks/hooks.json" "$amp_root/hooks/"
cat > "$amp_root/skills/using-superpowers/SKILL.md" <<'SKILL'
---
name: using-superpowers
description: Use when testing a plugin path containing an ampersand
---

amp-path-marker
SKILL
amp_root="$(cd "$amp_root" && pwd)"

hook_command=""
shape_rc=0
hook_command="$(node -e '
const fs = require("fs");
const hooks = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const entry = hooks && hooks.hooks && hooks.hooks.SessionStart &&
  hooks.hooks.SessionStart[0] && hooks.hooks.SessionStart[0].hooks &&
  hooks.hooks.SessionStart[0].hooks[0];
if (!entry) {
  console.error("SessionStart hook entry is missing");
  process.exit(1);
}
if (entry.shell !== "bash") {
  console.error(`SessionStart hook shell is ${JSON.stringify(entry.shell)}, expected "bash"`);
  process.exit(1);
}
if (typeof entry.command !== "string" ||
    !/^bash\s+"?\$\{CLAUDE_PLUGIN_ROOT\}\/hooks\/run-hook\.cmd"?\s+session-start$/.test(entry.command)) {
  console.error(`SessionStart command must invoke run-hook.cmd through bash: ${JSON.stringify(entry.command)}`);
  process.exit(1);
}
process.stdout.write(entry.command);
' "$amp_root/hooks/hooks.json" 2>&1)" || shape_rc=$?

if [[ "$shape_rc" -eq 0 ]]; then
    pass "hooks.json dispatches run-hook.cmd through bash"
else
    fail "hooks.json dispatches run-hook.cmd through bash"
    printf '%s\n' "$hook_command" | sed 's/^/    /'
    hook_command=""
fi

if [[ -n "$hook_command" ]]; then
    # Expand in node rather than bash pattern substitution: bash 5.2 treats
    # "&" in a replacement string as the matched text.
    expanded_command="$(AMP_PLUGIN_ROOT="$amp_root" node -e '
const fs = require("fs");
const hooks = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const command = hooks.hooks.SessionStart[0].hooks[0].command;
process.stdout.write(command.split("${CLAUDE_PLUGIN_ROOT}").join(process.env.AMP_PLUGIN_ROOT));
' "$amp_root/hooks/hooks.json")"
    out_file="$TEST_ROOT/amp.out"
    err_file="$TEST_ROOT/amp.err"
    run_rc=0
    env -i PATH="${PATH:-}" HOME="$TEST_ROOT/home" \
        CLAUDE_PLUGIN_ROOT="$amp_root" \
        bash -c "$expanded_command" >"$out_file" 2>"$err_file" || run_rc=$?

    if [[ "$run_rc" -eq 0 ]]; then
        pass "registered SessionStart command exits 0 from a path containing & and a space"
    else
        fail "registered SessionStart command exits 0 from a path containing & and a space (rc=$run_rc)"
        sed 's/^/    /' "$err_file"
    fi

    if [[ ! -s "$err_file" ]]; then
        pass "registered SessionStart command writes nothing to stderr"
    else
        fail "registered SessionStart command writes nothing to stderr"
        sed 's/^/    /' "$err_file"
    fi

    if node -e '
const fs = require("fs");
const raw = fs.readFileSync(process.argv[1], "utf8");
let payload;
try {
  payload = JSON.parse(raw);
} catch (error) {
  console.error(`invalid JSON: ${error.message}`);
  process.exit(1);
}
if (!payload || typeof payload !== "object" || Array.isArray(payload)) {
  console.error("payload is not a JSON object");
  process.exit(1);
}
if (Object.prototype.hasOwnProperty.call(payload, "additionalContext") ||
    Object.prototype.hasOwnProperty.call(payload, "additional_context")) {
  console.error("nested Claude output also included a top-level context field");
  process.exit(1);
}
const output = payload.hookSpecificOutput;
if (!output || output.hookEventName !== "SessionStart") {
  console.error("missing SessionStart hookSpecificOutput");
  process.exit(1);
}
if (typeof output.additionalContext !== "string" ||
    !output.additionalContext.includes("amp-path-marker") ||
    !output.additionalContext.includes("You have superpowers.")) {
  console.error("additionalContext did not carry the using-superpowers bootstrap");
  process.exit(1);
}
' "$out_file"; then
        pass "registered SessionStart command emits the full nested bootstrap JSON"
    else
        fail "registered SessionStart command emits the full nested bootstrap JSON"
    fi
fi

if [[ "$FAILURES" -gt 0 ]]; then
    echo "STATUS: FAILED ($FAILURES failure(s))"
    exit 1
fi
echo "STATUS: PASSED"
