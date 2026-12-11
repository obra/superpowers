#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
HOOK_SCRIPT="$REPO_ROOT/ai.mistral.vibe/scripts/session-start.sh"

FAILURES=0

pass() {
    echo "  [PASS] $1"
}

fail() {
    echo "  [FAIL] $1"
    FAILURES=$((FAILURES + 1))
}

echo "Mistral Vibe session-start hook tests"

# Test 1: the hook emits valid JSON with the expected Vibe shape.
OUTPUT="$(PLUGIN_ROOT="$REPO_ROOT" bash "$HOOK_SCRIPT" 2>&1)" || {
    fail "hook exited non-zero"
    echo "$OUTPUT" | sed 's/^/      /'
    exit 1
}

if printf '%s' "$OUTPUT" | node -e '
const fs = require("fs");
const input = fs.readFileSync(0, "utf8");
let payload;
try {
  payload = JSON.parse(input);
} catch (error) {
  console.error(`invalid JSON: ${error.message}`);
  process.exit(1);
}

if (!payload.hook_specific_output || typeof payload.hook_specific_output !== "object") {
  console.error("missing hook_specific_output object");
  process.exit(1);
}

const context = payload.hook_specific_output.additional_context;
if (typeof context !== "string" || context.trim() === "") {
  console.error("additional_context is empty or not a string");
  process.exit(1);
}

if (!context.includes("You have superpowers")) {
  console.error("additional_context does not contain the bootstrap preamble");
  process.exit(1);
}

if (!context.includes("EXTREMELY_IMPORTANT")) {
  console.error("additional_context is not wrapped in EXTREMELY_IMPORTANT tags");
  process.exit(1);
}

if ("additional_context" in payload || "additionalContext" in payload || "hookSpecificOutput" in payload) {
  console.error("output contains foreign top-level fields");
  process.exit(1);
}
'; then
    pass "hook emits valid Vibe JSON with additional_context in hook_specific_output"
else
    fail "hook emits valid Vibe JSON with additional_context in hook_specific_output"
    echo "    output:"
    echo "$OUTPUT" | sed 's/^/      /'
fi

# Test 2: the bootstrap contains the using-superpowers skill content.
if printf '%s' "$OUTPUT" | node -e '
const fs = require("fs");
const payload = JSON.parse(fs.readFileSync(0, "utf8"));
const context = payload.hook_specific_output.additional_context;
if (!context.includes("using-superpowers")) {
  console.error("context does not mention using-superpowers");
  process.exit(1);
}
if (!context.includes("Invoke relevant or requested skills")) {
  console.error("context does not contain skill invocation instructions");
  process.exit(1);
}
'; then
    pass "bootstrap contains the using-superpowers skill body"
else
    fail "bootstrap contains the using-superpowers skill body"
fi

# Test 3: hooks.toml declares the session_start hook pointing at the script.
if node -e '
const fs = require("fs");
const toml = fs.readFileSync(process.argv[1], "utf8");
if (!toml.includes("type = \"session_start\"")) {
  console.error("hooks.toml missing session_start type");
  process.exit(1);
}
if (!toml.includes("session-start.sh")) {
  console.error("hooks.toml does not reference session-start.sh");
  process.exit(1);
}
if (!toml.includes("PLUGIN_ROOT")) {
  console.error("hooks.toml does not use PLUGIN_ROOT variable");
  process.exit(1);
}
' "$REPO_ROOT/ai.mistral.vibe/hooks.toml"; then
    pass "hooks.toml declares session_start hook with correct command"
else
    fail "hooks.toml declares session_start hook with correct command"
fi

# Test 4: plugin.json is valid and has the right schema/namespace.
if node -e '
const fs = require("fs");
const manifest = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
if (manifest.$schema !== "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json") {
  console.error("wrong $schema");
  process.exit(1);
}
if (manifest.name !== "superpowers") {
  console.error("wrong name");
  process.exit(1);
}
const ext = manifest.extensions && manifest.extensions["ai.mistral.vibe"];
if (!ext || ext.toolNamespace !== "superpowers") {
  console.error("missing or wrong ai.mistral.vibe extension / toolNamespace");
  process.exit(1);
}
' "$REPO_ROOT/plugin.json"; then
    pass "plugin.json has valid Agent Plugins 1.0 schema and Vibe extension"
else
    fail "plugin.json has valid Agent Plugins 1.0 schema and Vibe extension"
fi

# Test 5: vibe-tools.md exists and covers key actions.
if node -e '
const fs = require("fs");
const md = fs.readFileSync(process.argv[1], "utf8");
const required = ["read_file", "write_file", "edit", "bash", "skill", "agents_spawn", "todo"];
for (const term of required) {
  if (!md.includes(term)) {
    console.error(`vibe-tools.md missing mapping for: ${term}`);
    process.exit(1);
  }
}
' "$REPO_ROOT/skills/using-superpowers/references/vibe-tools.md"; then
    pass "vibe-tools.md covers all required tool mappings"
else
    fail "vibe-tools.md covers all required tool mappings"
fi

# Test 6: SKILL.md Platform Adaptation lists Mistral Vibe.
if grep -q "Mistral Vibe.*vibe-tools.md" "$REPO_ROOT/skills/using-superpowers/SKILL.md"; then
    pass "SKILL.md Platform Adaptation references vibe-tools.md"
else
    fail "SKILL.md Platform Adaptation references vibe-tools.md"
fi

# Test 7: .version-bump.json tracks plugin.json.
if node -e '
const fs = require("fs");
const data = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const entry = data.files.find(f => f.path === "plugin.json");
if (!entry || entry.field !== "version") {
  console.error("plugin.json not registered in .version-bump.json");
  process.exit(1);
}
' "$REPO_ROOT/.version-bump.json"; then
    pass ".version-bump.json tracks plugin.json version"
else
    fail ".version-bump.json tracks plugin.json version"
fi

# Test 8: the hook works with an empty PATH (use absolute bash path like the
# existing hooks test does, since PATH="" means bash itself can't be resolved).
BASH_BIN="$(command -v bash)"
if PATH="" PLUGIN_ROOT="$REPO_ROOT" "$BASH_BIN" "$HOOK_SCRIPT" 2>/dev/null | node -e '
const fs = require("fs");
const payload = JSON.parse(fs.readFileSync(0, "utf8"));
if (!payload.hook_specific_output?.additional_context?.includes("You have superpowers")) {
  process.exit(1);
}
' 2>/dev/null; then
    pass "hook works with empty PATH"
else
    fail "hook works with empty PATH"
fi

# Test 9: EPIPE safety.
set +e
PLUGIN_ROOT="$REPO_ROOT" bash "$HOOK_SCRIPT" 2>/dev/null | :
EPIPE_RC="${PIPESTATUS[0]}"
set -e
if [ "$EPIPE_RC" -eq 0 ]; then
    pass "hook exits 0 when stdout is closed early (EPIPE)"
else
    fail "hook exits 0 when stdout is closed early (EPIPE) — got rc=$EPIPE_RC"
fi

if [ "$FAILURES" -gt 0 ]; then
    echo "STATUS: FAILED ($FAILURES failure(s))"
    exit 1
fi

echo "STATUS: PASSED"
