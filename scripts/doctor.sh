#!/usr/bin/env bash
# Diagnose a Superpowers checkout or installed plugin directory.
#
# Runs offline checks against the plugin files themselves: required hook and
# bootstrap files, skill directories, manifest syntax and version sync, the
# SessionStart hook under Claude Code, Cursor, Copilot/SDK, and Muse host
# shapes, and (on Windows) the run-hook.cmd wrapper. Uses only bash and Node
# built-ins; no ShellCheck, jq, yq, or network access is needed.
#
# Usage:
#   scripts/doctor.sh [--plugin-root PATH] [--json]
#
# Exit codes: 0 all checks pass, 1 one or more checks failed, 2 usage error.
set -euo pipefail

usage() {
  sed -n -e '/^#!/d' -e '/^#/!q' -e 's/^# \{0,1\}//p' "$0"
}

die_usage() {
  echo "doctor: $*" >&2
  echo "Run 'scripts/doctor.sh --help' for usage." >&2
  exit 2
}

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_ROOT=""
JSON_OUTPUT=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --plugin-root)
      [[ $# -ge 2 && -n "${2:-}" ]] || die_usage "--plugin-root requires a directory"
      PLUGIN_ROOT="$2"
      shift 2
      ;;
    --plugin-root=*)
      PLUGIN_ROOT="${1#--plugin-root=}"
      [[ -n "$PLUGIN_ROOT" ]] || die_usage "--plugin-root requires a directory"
      shift
      ;;
    --json)
      JSON_OUTPUT=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die_usage "unknown argument: $1"
      ;;
  esac
done

if [[ -z "$PLUGIN_ROOT" ]]; then
  PLUGIN_ROOT="$SCRIPT_DIR/.."
fi

[[ -d "$PLUGIN_ROOT" ]] || die_usage "plugin root is not a directory: $PLUGIN_ROOT"
PLUGIN_ROOT="$(CDPATH='' cd -- "$PLUGIN_ROOT" && pwd -P)"
if command -v cygpath >/dev/null 2>&1; then
  NATIVE_ROOT="$(cygpath -m "$PLUGIN_ROOT")"
else
  NATIVE_ROOT="$PLUGIN_ROOT"
fi

command -v node >/dev/null 2>&1 || die_usage "node is required to run doctor checks"

TMP_WORK="$(mktemp -d "${TMPDIR:-/tmp}/superpowers-doctor.XXXXXX")"
RESULTS_FILE="$TMP_WORK/results.tsv"
TMP_HOME="$TMP_WORK/home"
mkdir -p "$TMP_HOME"
: > "$RESULTS_FILE"

cleanup() {
  rm -rf "$TMP_WORK"
}
trap cleanup EXIT

PASS_COUNT=0
FAIL_COUNT=0

append_result() {
  local status="$1" title="$2" detail="${3:-}"
  detail="$(printf '%s' "$detail" | tr '\n\t' '  ')"
  printf '%s\t%s\t%s\n' "$status" "$title" "$detail" >> "$RESULTS_FILE"
}

record_pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  append_result "pass" "$1" "${2:-}"
}

record_fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  append_result "fail" "$1" "${2:-}"
}

# --- required files ---------------------------------------------------------

required_missing=()
for rel in \
  hooks/session-start \
  hooks/run-hook.cmd \
  hooks/hooks.json \
  hooks/hooks-cursor.json \
  skills/using-superpowers/SKILL.md
do
  if [[ ! -f "$PLUGIN_ROOT/$rel" || ! -r "$PLUGIN_ROOT/$rel" ]]; then
    required_missing+=("$rel")
  fi
done

if [[ "${#required_missing[@]}" -eq 0 ]]; then
  record_pass "hook and bootstrap files are present and readable"
else
  record_fail "hook and bootstrap files are present and readable" "missing or unreadable: ${required_missing[*]}"
fi

# --- skills -----------------------------------------------------------------

skill_count=0
bad_skill_dirs=()
if [[ -d "$PLUGIN_ROOT/skills" ]]; then
  for skill_dir in "$PLUGIN_ROOT"/skills/*/; do
    [[ -d "$skill_dir" ]] || continue
    skill_count=$((skill_count + 1))
    if [[ ! -f "$skill_dir/SKILL.md" || ! -r "$skill_dir/SKILL.md" ]]; then
      name="${skill_dir%/}"
      bad_skill_dirs+=("${name##*/}")
    fi
  done
fi

if [[ "$skill_count" -eq 0 ]]; then
  record_fail "skill directories contain readable SKILL.md files" "no skill directories found under skills/"
elif [[ "${#bad_skill_dirs[@]}" -gt 0 ]]; then
  record_fail "skill directories contain readable SKILL.md files" "missing or unreadable SKILL.md: ${bad_skill_dirs[*]}"
else
  record_pass "skill directories contain readable SKILL.md files" "${skill_count} skill(s)"
fi

# --- manifests and version sync ---------------------------------------------

manifest_rc=0
manifest_detail="$(
  node - "$PLUGIN_ROOT" <<'NODE'
const fs = require('fs');
const path = require('path');

const root = process.argv[2];
const configPath = path.join(root, '.version-bump.json');

function readField(object, fieldPath) {
  return fieldPath.split('.').reduce((value, key) => {
    if (value === null || value === undefined) return undefined;
    return value[/^\d+$/.test(key) ? Number(key) : key];
  }, object);
}

if (!fs.existsSync(configPath)) {
  const known = [
    'package.json',
    '.claude-plugin/plugin.json',
    '.cursor-plugin/plugin.json',
    '.codex-plugin/plugin.json',
    '.devin-plugin/plugin.json',
    '.kimi-plugin/plugin.json',
    '.antigravity-plugin/plugin.json',
    '.muse-plugin/plugin.json',
    'gemini-extension.json',
  ];
  const present = known.filter((rel) => fs.existsSync(path.join(root, rel)));
  if (present.length === 0) {
    console.log('no .version-bump.json and no known JSON manifests found');
    process.exit(1);
  }
  const problems = [];
  for (const rel of present) {
    try {
      JSON.parse(fs.readFileSync(path.join(root, rel), 'utf8'));
    } catch (error) {
      problems.push(`invalid JSON in ${rel}: ${error.message}`);
    }
  }
  if (problems.length > 0) {
    console.log(problems.join('; '));
    process.exit(1);
  }
  console.log(`parsed ${present.length} JSON manifest(s); no .version-bump.json so version sync was not checked`);
  process.exit(0);
}

let config;
try {
  config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
} catch (error) {
  console.log(`invalid .version-bump.json: ${error.message}`);
  process.exit(1);
}

const declared = Array.isArray(config.files) ? config.files : [];
if (declared.length === 0) {
  console.log('.version-bump.json declares no files');
  process.exit(1);
}

const versions = new Map();
const problems = [];
let parsedCount = 0;

for (const entry of declared) {
  if (!entry || typeof entry.path !== 'string' || typeof entry.field !== 'string') {
    problems.push('malformed entry in .version-bump.json files');
    continue;
  }
  const fullPath = path.join(root, entry.path);
  if (!fs.existsSync(fullPath)) {
    problems.push(`missing declared manifest: ${entry.path}`);
    continue;
  }

  const text = fs.readFileSync(fullPath, 'utf8');
  let value;
  if (entry.path.endsWith('.json')) {
    try {
      const data = JSON.parse(text);
      value = readField(data, entry.field);
      parsedCount += 1;
    } catch (error) {
      problems.push(`invalid JSON in ${entry.path}: ${error.message}`);
      continue;
    }
  } else if (entry.path.endsWith('.yaml') || entry.path.endsWith('.yml')) {
    const escaped = entry.field.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const match = new RegExp(`^${escaped}:[ \\t]*(.+?)[ \\t]*$`, 'm').exec(text);
    if (match) value = match[1].replace(/^["']|["']$/g, '');
    parsedCount += 1;
  } else {
    problems.push(`unsupported manifest type: ${entry.path}`);
    continue;
  }

  if (value === undefined || value === null || String(value).trim() === '') {
    problems.push(`missing field ${entry.field} in ${entry.path}`);
    continue;
  }
  const version = String(value).trim();
  versions.set(version, (versions.get(version) || 0) + 1);
}

if (versions.size > 1) {
  const summary = [...versions.entries()].map(([version, count]) => `${version} (${count})`).join(', ');
  problems.push(`version drift: ${summary}`);
}
if (versions.size === 0 && problems.length === 0) {
  problems.push('no versions could be read from declared manifests');
}

if (problems.length > 0) {
  console.log(problems.join('; '));
  process.exit(1);
}
console.log(`${parsedCount} declared manifests in sync at ${[...versions.keys()][0]}`);
NODE
)" || manifest_rc=$?

if [[ "$manifest_rc" -eq 0 ]]; then
  record_pass "manifest versions are valid and in sync" "$manifest_detail"
else
  record_fail "manifest versions are valid and in sync" "$manifest_detail"
fi

# --- hook checks ------------------------------------------------------------

validate_hook_output() {
  local shape="$1" file="$2"
  SHAPE="$shape" node -e '
const fs = require("fs");
const raw = fs.readFileSync(process.argv[1], "utf8");
let payload;
try {
  payload = JSON.parse(raw);
} catch (error) {
  console.error(`invalid JSON output: ${error.message}`);
  process.exit(1);
}
if (!payload || typeof payload !== "object" || Array.isArray(payload)) {
  console.error("hook output is not a JSON object");
  process.exit(1);
}

const shape = process.env.SHAPE;
const hasOwn = (object, key) => Object.prototype.hasOwnProperty.call(object, key);
let context;

if (shape === "nested") {
  if (!hasOwn(payload, "hookSpecificOutput")) {
    console.error("missing hookSpecificOutput");
    process.exit(1);
  }
  if (hasOwn(payload, "additionalContext") || hasOwn(payload, "additional_context")) {
    console.error("nested output also included a top-level context field");
    process.exit(1);
  }
  const output = payload.hookSpecificOutput;
  if (!output || typeof output !== "object" || Array.isArray(output)) {
    console.error("hookSpecificOutput is not an object");
    process.exit(1);
  }
  if (output.hookEventName !== "SessionStart") {
    console.error(`unexpected hookEventName: ${output.hookEventName}`);
    process.exit(1);
  }
  context = output.additionalContext;
} else if (shape === "cursor") {
  if (hasOwn(payload, "hookSpecificOutput") || hasOwn(payload, "additionalContext")) {
    console.error("cursor output included a field from another host shape");
    process.exit(1);
  }
  context = payload.additional_context;
} else if (shape === "sdk") {
  if (hasOwn(payload, "hookSpecificOutput") || hasOwn(payload, "additional_context")) {
    console.error("sdk output included a field from another host shape");
    process.exit(1);
  }
  context = payload.additionalContext;
} else {
  console.error(`unknown expected shape: ${shape}`);
  process.exit(1);
}

if (typeof context !== "string" || context.trim() === "") {
  console.error("injected context is empty or not a string");
  process.exit(1);
}
if (!context.includes("You have superpowers.") ||
    !context.includes("EXTREMELY_IMPORTANT") ||
    !context.includes("using-superpowers")) {
  console.error("injected context does not contain the using-superpowers bootstrap");
  process.exit(1);
}
if (context.includes("Error reading using-superpowers skill")) {
  console.error("hook reported an error reading using-superpowers/SKILL.md");
  process.exit(1);
}
' "$file"
}

sanitize_detail() {
  printf '%s' "$1" | tr '\n\t' '  ' | cut -c1-300
}

run_hook_check() {
  local title="$1" shape="$2" mode="$3"
  local out_file="$TMP_WORK/hook.out" err_file="$TMP_WORK/hook.err"
  local rc=0

  local -a env_args=(PATH="${PATH:-}" HOME="$TMP_HOME")
  local -a cmd=()

  if [[ "$mode" == "registered" ]]; then
    local expanded rc_expand=0
    expanded="$(PLUGIN_ROOT_FOR_NODE="$NATIVE_ROOT" node -e '
const fs = require("fs");
const hooks = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const entry = hooks && hooks.hooks && hooks.hooks.SessionStart &&
  hooks.hooks.SessionStart[0] && hooks.hooks.SessionStart[0].hooks &&
  hooks.hooks.SessionStart[0].hooks[0];
if (!entry || typeof entry.command !== "string") {
  console.error("hooks.json has no SessionStart command");
  process.exit(1);
}
process.stdout.write(entry.command.split("${CLAUDE_PLUGIN_ROOT}").join(process.env.PLUGIN_ROOT_FOR_NODE));
' "$PLUGIN_ROOT/hooks/hooks.json" 2>&1)" || rc_expand=$?
    if [[ "$rc_expand" -ne 0 ]]; then
      record_fail "$title" "$(sanitize_detail "$expanded")"
      return
    fi
    env_args+=(CLAUDE_PLUGIN_ROOT="$PLUGIN_ROOT")
    cmd=(bash -c "$expanded")
  elif [[ "$mode" == "claude-direct" ]]; then
    env_args+=(CLAUDE_PLUGIN_ROOT="$PLUGIN_ROOT")
    cmd=(bash "$PLUGIN_ROOT/hooks/session-start")
  elif [[ "$mode" == "cursor" ]]; then
    env_args+=(CURSOR_PLUGIN_ROOT="$PLUGIN_ROOT" CLAUDE_PLUGIN_ROOT="$PLUGIN_ROOT")
    cmd=(bash "$PLUGIN_ROOT/hooks/session-start")
  elif [[ "$mode" == "muse" ]]; then
    env_args+=(MUSE_PLUGIN_ROOT="$PLUGIN_ROOT" CLAUDE_PLUGIN_ROOT="$PLUGIN_ROOT")
    cmd=(bash "$PLUGIN_ROOT/hooks/session-start")
  elif [[ "$mode" == "sdk" ]]; then
    env_args+=(COPILOT_CLI=1 CLAUDE_PLUGIN_ROOT="$PLUGIN_ROOT")
    cmd=(bash "$PLUGIN_ROOT/hooks/session-start")
  else
    record_fail "$title" "unknown doctor mode: $mode"
    return
  fi

  env -i "${env_args[@]}" "${cmd[@]}" >"$out_file" 2>"$err_file" || rc=$?

  local err_text="" out_text="" validation=""
  if [[ -s "$err_file" ]]; then
    err_text="$(cat "$err_file")"
  fi
  if [[ -s "$out_file" ]]; then
    out_text="$(head -c 1000 "$out_file")"
  fi

  if [[ "$rc" -ne 0 ]]; then
    record_fail "$title" "exit $rc: $(sanitize_detail "${err_text:-$out_text}")"
    return
  fi
  if [[ -n "$err_text" ]]; then
    record_fail "$title" "stderr was not empty: $(sanitize_detail "$err_text")"
    return
  fi
  validation="$(validate_hook_output "$shape" "$out_file" 2>&1)" || {
    record_fail "$title" "$(sanitize_detail "$validation")"
    return
  }
  record_pass "$title"
}

run_hook_check "Claude Code registered hook command emits nested SessionStart context" nested registered
run_hook_check "Cursor hook emits top-level additional_context only" cursor cursor
run_hook_check "Copilot/SDK hook emits top-level additionalContext only" sdk sdk
run_hook_check "Muse hook emits nested SessionStart context" nested muse

# --- Windows wrapper --------------------------------------------------------

case "$(uname -s 2>/dev/null || true)" in
  MINGW*|MSYS*|CYGWIN*)
    if command -v cmd >/dev/null 2>&1 && command -v cygpath >/dev/null 2>&1; then
      win_out="$TMP_WORK/win.out"
      win_err="$TMP_WORK/win.err"
      win_rc=0
      env -i PATH="${PATH:-}" HOME="$TMP_HOME" CLAUDE_PLUGIN_ROOT="$PLUGIN_ROOT" \
        cmd //c "$(cygpath -w "$PLUGIN_ROOT/hooks/run-hook.cmd")" session-start \
        >"$win_out" 2>"$win_err" || win_rc=$?
      if [[ "$win_rc" -ne 0 ]]; then
        record_fail "Windows run-hook.cmd wrapper dispatches session-start" \
          "exit $win_rc: $(sanitize_detail "$(cat "$win_err" 2>/dev/null || true)")"
      elif [[ -s "$win_err" ]]; then
        record_fail "Windows run-hook.cmd wrapper dispatches session-start" \
          "stderr was not empty: $(sanitize_detail "$(cat "$win_err")")"
      elif validation="$(validate_hook_output nested "$win_out" 2>&1)"; then
        record_pass "Windows run-hook.cmd wrapper dispatches session-start"
      else
        record_fail "Windows run-hook.cmd wrapper dispatches session-start" "$(sanitize_detail "$validation")"
      fi
    fi
    ;;
esac

# --- output -----------------------------------------------------------------

if [[ "$JSON_OUTPUT" -eq 1 ]]; then
  node - "$RESULTS_FILE" "$NATIVE_ROOT" "$PASS_COUNT" "$FAIL_COUNT" <<'NODE'
const fs = require('fs');
const resultsFile = process.argv[2];
const root = process.argv[3];
const passed = Number(process.argv[4]);
const failed = Number(process.argv[5]);
const checks = fs.readFileSync(resultsFile, 'utf8')
  .split(/\r?\n/)
  .filter((line) => line !== '')
  .map((line) => {
    const [status, title, ...detailParts] = line.split('\t');
    return { status, title, detail: detailParts.join('\t') };
  });
process.stdout.write(`${JSON.stringify({ ok: failed === 0, pluginRoot: root, passed, failed, checks }, null, 2)}\n`);
NODE
else
  echo "Superpowers doctor"
  echo "Plugin root: $NATIVE_ROOT"
  while IFS=$'\t' read -r status title detail; do
    [[ -n "$status" ]] || continue
    if [[ "$status" == "pass" ]]; then
      if [[ -n "$detail" ]]; then
        echo "[PASS] $title ($detail)"
      else
        echo "[PASS] $title"
      fi
    else
      if [[ -n "$detail" ]]; then
        echo "[FAIL] $title: $detail"
      else
        echo "[FAIL] $title"
      fi
    fi
  done < "$RESULTS_FILE"
  echo "Result: $PASS_COUNT passed, $FAIL_COUNT failed"
fi

if [[ "$FAIL_COUNT" -gt 0 ]]; then
  exit 1
fi
exit 0
