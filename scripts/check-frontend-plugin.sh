#!/usr/bin/env bash
# Structure checker for the vmlpowers-frontend plugin.
# Usage: scripts/check-frontend-plugin.sh [<skill-name>|--core|--all]
# Checks: plugin manifest/marketplace version agreement, skill structure and
# frontmatter, forbidden app-specific strings, agent file, and core hand-off lines.
# Run after editing plugins/vmlpowers-frontend or the core hand-off lines.
# Requires: the `claude` CLI (plugin validate) and `jq`.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT" || exit 1

P=plugins/vmlpowers-frontend
SKILLS="writing-frontend-code designing-frontend-ui writing-e2e-tests evaluating-frontend-readiness designing-auda-ui"
OLD_NAMES='frontend-coding-conventions|frontend-design-workflow|frontend-e2e-testing|frontend-evaluation'
FORBIDDEN='customer-portal|annotation-tool|AnnotationMetrics|AuthContext\.tsx|middleware\.ts:|session\.ts|request-user\.ts|\(secure\)/layout|\.env\.e2e:[0-9]|#461|#173|#1083|this codebase|existing codebase|codebase is already|vml/js/|homepage'

FAILURES=0
fail() { echo "FAIL: $*"; FAILURES=$((FAILURES + 1)); }

check_plugin_level() {
  local pj="$P/.claude-plugin/plugin.json"
  if ! command -v jq >/dev/null 2>&1; then
    fail "jq not found; required for version checks"
  elif [[ ! -f "$pj" ]]; then
    fail "$pj missing"
  else
    local pv mv
    [[ "$(jq -r '.name' "$pj")" == "vmlpowers-frontend" ]] || fail "$pj: name is not vmlpowers-frontend"
    pv=$(jq -r '.version // empty' "$pj")
    mv=$(jq -r '.plugins[] | select(.source == "./plugins/vmlpowers-frontend") | .version' .claude-plugin/marketplace.json 2>/dev/null)
    if [[ -z "$mv" ]]; then
      fail "marketplace.json has no entry with source ./plugins/vmlpowers-frontend"
    else
      [[ "$pv" == "$mv" ]] || fail "version mismatch: $pj has '$pv', marketplace entry has '$mv'"
    fi
    [[ "$pv" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "$pj: version '$pv' is not semver-shaped"
  fi

  if [[ ! -d "$P" ]]; then
    fail "$P missing; cannot run claude plugin validate"
  elif ! command -v claude >/dev/null 2>&1; then
    fail "claude CLI not found; cannot run claude plugin validate"
  else
    local out
    out=$(claude plugin validate "$P" 2>&1) || fail "claude plugin validate $P exited non-zero:
$out"
  fi
}

# designing-auda-ui ships tokens.css and a contrast checker with a self-test.
check_auda_tools() {
  local dir="$1"
  [[ -f "$dir/tokens.css" ]] || fail "$dir/tokens.css missing"
  [[ -f "$dir/contrast-check.mjs" ]] || fail "$dir/contrast-check.mjs missing"
  [[ -f "$dir/tokens.css" && -f "$dir/contrast-check.mjs" ]] || return 0
  if ! command -v node >/dev/null 2>&1; then
    fail "node not found; cannot run contrast-check.mjs --all"
  else
    local out rc
    out=$(node "$dir/contrast-check.mjs" --all 2>&1) || fail "$dir/contrast-check.mjs --all self-test failed:
$(printf '%s\n' "$out" | grep -E '^FAIL' || printf '%s\n' "$out")"
    # CLI contract: the entry guard must not fail open (exit codes 1, 1, 2).
    local args want
    for args in "ink blue-3|1" "blue-7 blue-3 --size body-24|1" "nope surface|2"; do
      want="${args##*|}"
      rc=0
      # shellcheck disable=SC2086
      node "$dir/contrast-check.mjs" ${args%|*} >/dev/null 2>&1 || rc=$?
      [[ "$rc" == "$want" ]] || fail "$dir/contrast-check.mjs ${args%|*} exited $rc, expected $want"
    done
  fi

  # brand-lint.mjs: a clean rule passes (exit 0), each violation class fails (exit 1) and is named.
  [[ -f "$dir/brand-lint.mjs" ]] || { fail "$dir/brand-lint.mjs missing"; return 0; }
  command -v node >/dev/null 2>&1 || return 0
  local tmp
  tmp=$(mktemp -d)
  printf '%s\n' '.ok { font-weight: 400; padding: var(--space-16) 0; color: var(--ink); border-radius: 0; }' > "$tmp/ok.css"
  node "$dir/brand-lint.mjs" "$tmp/ok.css" >/dev/null 2>&1 || fail "$dir/brand-lint.mjs flags a clean rule"
  # The three brand weights and a rounded line end pass.
  printf '%s\n' '.t { font-weight: 500; } .s { font-weight: 600; } .cap { border-radius: 0 var(--line-cap) var(--line-cap) 0; }' > "$tmp/ok.css"
  node "$dir/brand-lint.mjs" "$tmp/ok.css" >/dev/null 2>&1 || fail "$dir/brand-lint.mjs flags Medium, Semibold or a rounded line end"
  local bad id out2
  for bad in "font-weight: 700|font-weight" "padding: 15px|raw-spacing" "border-radius: 8px|radius" \
             "border: 1px dotted var(--ink)|dotted" "color: #333|raw-hex" "line-height: 1|raw-line-height" \
             "font-weight: 300|font-weight" "font-family: Fraunces, serif|typeface" \
             "font-family: Geist Mono, monospace|typeface-mono"; do
    id="${bad##*|}"
    printf '.x { %s; }\n' "${bad%|*}" > "$tmp/bad.css"
    rc=0
    out2=$(node "$dir/brand-lint.mjs" "$tmp/bad.css" 2>&1) || rc=$?
    [[ "$rc" == 1 ]] || fail "$dir/brand-lint.mjs '${bad%|*}' exited $rc, expected 1"
    grep -q " $id " <<<"$out2" || fail "$dir/brand-lint.mjs '${bad%|*}' did not report $id"
  done
  rm -rf "$tmp"
}

check_skill() {
  local s="$1" dir="$P/skills/$1" md="$P/skills/$1/SKILL.md"
  [[ "$s" == "designing-auda-ui" ]] && check_auda_tools "$dir"
  if [[ ! -f "$md" ]]; then
    fail "$md missing"
    return
  fi

  local name desc
  # Only look inside the first '---' frontmatter block.
  local fm
  fm=$(awk '/^---[[:space:]]*$/ { n++; next } n == 1 { print } n >= 2 { exit }' "$md")
  name=$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -n1)
  desc=$(printf '%s\n' "$fm" | sed -n 's/^description:[[:space:]]*//p' | head -n1)
  [[ "$name" == "$s" ]] || fail "$md: frontmatter name is '$name', expected '$s'"
  [[ "$desc" == "Use when"* ]] || fail "$md: description does not start with 'Use when'"
  [[ ${#desc} -le 1024 ]] || fail "$md: description is ${#desc} chars, max 1024"
  printf '%s\n' "$fm" | grep -q '^user-invocable' && fail "$md: has user-invocable line"
  grep -q '^## Activation' "$md" && fail "$md: has '## Activation' section"

  local hit
  while IFS= read -r hit; do
    fail "@-style file reference: $hit"
  done < <(grep -rnE '@[A-Za-z0-9_-]+\.md' "$dir")

  # Backticked bare *.md filenames in SKILL.md must exist in the skill dir
  local f
  while IFS= read -r f; do
    [[ -f "$dir/$f" ]] || fail "$md: references \`$f\` which does not exist in $dir"
  done < <(grep -oE '`[A-Za-z0-9_.-]+\.md`' "$md" | tr -d '`' | sort -u)

  case "$s" in
    # Skill-specific extras are added here by later tasks.
    designing-frontend-ui)
      grep -q '^### Gate already satisfied' "$md" || fail "$md: missing '### Gate already satisfied' heading"
      grep -i 'not installed' "$md" | grep -q 'writing-frontend-code' \
        || fail "$md: no 'not installed' fallback line mentioning writing-frontend-code"
      ;;
    evaluating-frontend-readiness)
      grep -q 'vmlpowers-frontend:frontend-auditor' "$md" || fail "$md: does not mention vmlpowers-frontend:frontend-auditor"
      grep -q '^## How to Score a Category' "$md" && fail "$md: scoring procedure must live in the agent, not the skill"
      ;;
    writing-frontend-code|writing-e2e-tests) ;;
  esac
}

# Checks that span the whole plugin tree (run once for any skill/all mode).
check_tree_wide() {
  [[ -d "$P" ]] || return 0
  local hit
  while IFS= read -r hit; do
    fail "old skill name in $hit"
  done < <(grep -rnE "$OLD_NAMES" "$P" 2>/dev/null)

  if [[ -d "$P/skills" ]]; then
    while IFS= read -r hit; do
      fail "forbidden app-specific string in $hit"
    done < <(grep -rnE "$FORBIDDEN" "$P/skills" 2>/dev/null)
  fi

  # `<skill>/<file>.md` mentions must resolve
  local ref
  while IFS= read -r ref; do
    [[ -f "$P/skills/$ref" ]] || fail "reference \`$ref\` does not resolve to $P/skills/$ref"
  done < <(grep -rhoE '`[a-z0-9-]+/[A-Za-z0-9_.-]+\.md`' "$P" 2>/dev/null | tr -d '`' | sort -u)
}

check_core() {
  local files="skills/brainstorming/SKILL.md skills/using-vmlpowers/SKILL.md agents/code-reviewer.md skills/requesting-code-review/code-reviewer.md agents/test-writer.md skills/subagent-driven-development/implementer-prompt.md skills/executing-plans/SKILL.md skills/writing-plans/SKILL.md"
  local f hit
  for f in $files; do
    [[ -f "$f" ]] || { fail "core file $f missing"; continue; }
    [[ "$(grep -c 'vmlpowers-frontend:' "$f")" -ge 1 ]] || fail "$f: no 'vmlpowers-frontend:' reference"
  done

  # Every core line naming a vmlpowers-frontend: skill must say 'installed'.
  while IFS= read -r hit; do
    fail "core line mentions vmlpowers-frontend: without 'installed': $hit"
  done < <(grep -rn 'vmlpowers-frontend:' skills agents 2>/dev/null | grep -v 'installed')

  local b=skills/brainstorming/SKILL.md
  grep -q 'Do NOT invoke frontend-design' "$b" && fail "$b: still contains 'Do NOT invoke frontend-design'"
  grep -q 'designing-frontend-ui' "$b" || fail "$b: missing designing-frontend-ui"
  grep -q 'evaluating-frontend-readiness' "$b" || fail "$b: missing evaluating-frontend-readiness"

  local ip=skills/subagent-driven-development/implementer-prompt.md
  grep -q 'Gate already satisfied' "$ip" || fail "$ip: missing 'Gate already satisfied'"
  grep -q 'stop and report' "$ip" || fail "$ip: missing 'stop and report'"

  local bump_out
  bump_out=$(bash scripts/bump-version.sh --check 2>&1)
  grep -q 'All declared files are in sync at' <<<"$bump_out" || fail "bump-version.sh --check does not report in-sync"
}

check_agent() {
  local a="$P/agents/frontend-auditor.md"
  if [[ ! -f "$a" ]]; then
    fail "$a missing"
    return
  fi
  grep -q '^name: frontend-auditor[[:space:]]*$' "$a" || fail "$a: missing 'name: frontend-auditor'"
  grep -q '^model: inherit[[:space:]]*$' "$a" || fail "$a: missing 'model: inherit'"
}

mode="${1:---all}"
case "$mode" in
  --core)
    check_core
    ;;
  --all)
    check_plugin_level
    for s in $SKILLS; do check_skill "$s"; done
    check_tree_wide
    check_agent
    check_core
    ;;
  -*)
    echo "Usage: $0 [<skill-name>|--core|--all]" >&2
    exit 2
    ;;
  *)
    if [[ " $SKILLS " != *" $mode "* ]]; then
      echo "Unknown skill: $mode" >&2
      exit 2
    fi
    check_plugin_level
    check_skill "$mode"
    check_tree_wide
    [[ "$mode" == "evaluating-frontend-readiness" ]] && check_agent
    ;;
esac

if [[ "$FAILURES" -gt 0 ]]; then
  exit 1
fi
echo "OK"
