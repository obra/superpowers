#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SCRIPT_UNDER_TEST="$REPO_ROOT/skills/writing-skills/render-graphs.js"
# Resolve the real binary: version-manager shims (mise, asdf) can't find node
# under the empty PATH used for the missing-Graphviz case.
NODE_BIN="$(node -p 'process.execPath')"

PASSES=0
FAILURES=0
TEST_ROOT="$(mktemp -d)"

cleanup() {
  rm -rf "$TEST_ROOT"
}
trap cleanup EXIT

pass() {
  echo "  [PASS] $1"
  PASSES=$((PASSES + 1))
}

fail() {
  echo "  [FAIL] $1"
  FAILURES=$((FAILURES + 1))
}

assert_contains() {
  local haystack="$1"
  local needle="$2"
  local description="$3"

  if printf '%s' "$haystack" | grep -Fq -- "$needle"; then
    pass "$description"
  else
    fail "$description"
    echo "    expected to find: $needle"
  fi
}

assert_not_contains() {
  local haystack="$1"
  local needle="$2"
  local description="$3"

  if printf '%s' "$haystack" | grep -Fq -- "$needle"; then
    fail "$description"
    echo "    did not expect to find: $needle"
  else
    pass "$description"
  fi
}

fixture="$TEST_ROOT/fixture-skill"
mkdir -p "$fixture" "$TEST_ROOT/empty-path"
cat >"$fixture/SKILL.md" <<'EOF'
---
name: fixture-skill
---

# Fixture Skill

```dot
digraph fixture_graph {
  start -> end;
}
```
EOF

echo "Writing-skills render-graphs tests"

missing_dot_output="$(PATH="$TEST_ROOT/empty-path" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$fixture" 2>&1)"
missing_dot_status=$?

if [[ "$missing_dot_status" -ne 0 ]]; then
  pass "missing Graphviz exits non-zero"
else
  fail "missing Graphviz exits non-zero"
fi
assert_contains "$missing_dot_output" "Error: graphviz (dot) not found." "missing Graphviz reports install guidance"
assert_not_contains "$missing_dot_output" "ReferenceError: require is not defined" "script runs as an ES module"

render_output="$("$NODE_BIN" "$SCRIPT_UNDER_TEST" "$fixture" 2>&1)"
render_status=$?

if [[ "$render_status" -eq 0 ]]; then
  pass "fixture diagram renders"
else
  fail "fixture diagram renders"
  printf '%s\n' "$render_output"
fi

assert_contains "$render_output" "Found 1 diagram(s)" "reports discovered diagram"
assert_contains "$render_output" "Rendered: fixture_graph.svg" "reports rendered SVG"

if [[ -f "$fixture/diagrams/fixture_graph.svg" ]]; then
  pass "writes SVG output"
else
  fail "writes SVG output"
fi

if [[ -f "$fixture/diagrams/fixture_graph.svg" ]] && grep -Fq "<svg" "$fixture/diagrams/fixture_graph.svg"; then
  pass "SVG output has SVG markup"
else
  fail "SVG output has SVG markup"
fi

# Stub dot binaries for deterministic CRLF and render-failure checks (work even without system dot)
mkdir -p "$TEST_ROOT/fake-dot" "$TEST_ROOT/fail-dot" "$TEST_ROOT/selective-dot"
cat >"$TEST_ROOT/fake-dot/dot" <<'EOF'
#!/usr/bin/env bash
case "${1:-}" in
  -V)
    exit 0
    ;;
  -Tsvg)
    cat >/dev/null
    printf '<svg xmlns="http://www.w3.org/2000/svg"><g/></svg>\n'
    exit 0
    ;;
  *)
    exit 1
    ;;
esac
EOF
chmod +x "$TEST_ROOT/fake-dot/dot"

cat >"$TEST_ROOT/fail-dot/dot" <<'EOF'
#!/usr/bin/env bash
case "${1:-}" in
  -V)
    exit 0
    ;;
  -Tsvg)
    echo "Error: <stdin>: syntax error" >&2
    exit 1
    ;;
  *)
    exit 1
    ;;
esac
EOF
chmod +x "$TEST_ROOT/fail-dot/dot"

cat >"$TEST_ROOT/selective-dot/dot" <<'EOF'
#!/usr/bin/env bash
case "${1:-}" in
  -V)
    exit 0
    ;;
  -Tsvg)
    input="$(cat)"
    if printf '%s' "$input" | grep -Fq "good_graph"; then
      printf '<svg xmlns="http://www.w3.org/2000/svg"><g/></svg>\n'
      exit 0
    fi
    echo "Error: <stdin>: syntax error" >&2
    exit 1
    ;;
  *)
    exit 1
    ;;
esac
EOF
chmod +x "$TEST_ROOT/selective-dot/dot"

# 1. CRLF SKILL.md extraction
crlf_fixture="$TEST_ROOT/crlf-skill"
mkdir -p "$crlf_fixture"
printf -- '---\r\nname: crlf-skill\r\n---\r\n\r\n# CRLF Skill\r\n\r\n```dot\r\ndigraph crlf_graph {\r\n  start -> end;\r\n}\r\n```\r\n' >"$crlf_fixture/SKILL.md"

crlf_output="$(PATH="$TEST_ROOT/fake-dot:$PATH" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$crlf_fixture" 2>&1)"
crlf_status=$?

if [[ "$crlf_status" -eq 0 ]]; then
  pass "CRLF SKILL.md exits zero"
else
  fail "CRLF SKILL.md exits zero"
  printf '%s\n' "$crlf_output"
fi
assert_contains "$crlf_output" "Found 1 diagram(s)" "CRLF SKILL.md extracts diagram"

if [[ -f "$crlf_fixture/diagrams/crlf_graph.svg" ]] && grep -Fq "<svg" "$crlf_fixture/diagrams/crlf_graph.svg"; then
  pass "CRLF SKILL.md writes valid SVG"
else
  fail "CRLF SKILL.md writes valid SVG"
fi

# 2. Invalid DOT / render failure exits non-zero in normal and --combine modes
broken_fixture="$TEST_ROOT/broken-skill"
mkdir -p "$broken_fixture"
cat >"$broken_fixture/SKILL.md" <<'EOF'
---
name: broken-skill
---

# Broken Skill

```dot
digraph broken { -> ; }
```
EOF

broken_dot_path="$TEST_ROOT/fail-dot:$PATH"
if command -v dot >/dev/null 2>&1; then
  broken_dot_path="$PATH"
fi

broken_output="$(PATH="$broken_dot_path" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$broken_fixture" 2>&1)"
broken_status=$?

if [[ "$broken_status" -ne 0 ]]; then
  pass "broken DOT exits non-zero in normal mode"
else
  fail "broken DOT exits non-zero in normal mode"
  printf '%s\n' "$broken_output"
fi

broken_combine_output="$(PATH="$broken_dot_path" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$broken_fixture" --combine 2>&1)"
broken_combine_status=$?

if [[ "$broken_combine_status" -ne 0 ]]; then
  pass "broken DOT exits non-zero in --combine mode"
else
  fail "broken DOT exits non-zero in --combine mode"
  printf '%s\n' "$broken_combine_output"
fi

# 3. Mixed invalid + valid DOT blocks: continues rendering valid blocks and still exits non-zero
mixed_fixture="$TEST_ROOT/mixed-skill"
mkdir -p "$mixed_fixture"
cat >"$mixed_fixture/SKILL.md" <<'EOF'
---
name: mixed-skill
---

# Mixed Skill

```dot
digraph bad_graph { -> ; }
```

```dot
digraph good_graph {
  a -> b;
}
```
EOF

mixed_dot_path="$TEST_ROOT/selective-dot:$PATH"
if command -v dot >/dev/null 2>&1; then
  mixed_dot_path="$PATH"
fi

mixed_output="$(PATH="$mixed_dot_path" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$mixed_fixture" 2>&1)"
mixed_status=$?

if [[ "$mixed_status" -ne 0 ]]; then
  pass "mixed DOT exits non-zero in normal mode"
else
  fail "mixed DOT exits non-zero in normal mode"
  printf '%s\n' "$mixed_output"
fi

assert_contains "$mixed_output" "Failed: bad_graph" "mixed DOT reports failed block"
assert_contains "$mixed_output" "Rendered: good_graph.svg" "mixed DOT continues and renders valid block"

if [[ -f "$mixed_fixture/diagrams/good_graph.svg" ]] && grep -Fq "<svg" "$mixed_fixture/diagrams/good_graph.svg"; then
  pass "mixed DOT writes valid SVG for good_graph"
else
  fail "mixed DOT writes valid SVG for good_graph"
fi

if [[ ! -e "$mixed_fixture/diagrams/bad_graph.svg" ]]; then
  pass "mixed DOT does not write SVG for bad_graph"
else
  fail "mixed DOT does not write SVG for bad_graph"
fi

# 4. Supporting Markdown files are rendered with source-prefixed, collision-safe names
support_fixture="$TEST_ROOT/support-skill"
mkdir -p "$support_fixture/references" "$support_fixture/notes" \
  "$support_fixture/diagrams" "$support_fixture/node_modules/pkg"
cat >"$support_fixture/SKILL.md" <<'EOF'
---
name: support-skill
---

# Support Skill

```dot
digraph main_graph {
  start -> end;
}
```
EOF
cat >"$support_fixture/references/flowcharts.md" <<'EOF'
# Flowcharts

```dot
digraph when_flowchart {
  flow_a -> flow_b;
}
```
EOF
cat >"$support_fixture/a-b.md" <<'EOF'
```dot
digraph when_to_use {
  first_copy -> done;
}
```
EOF
cat >"$support_fixture/a_b.md" <<'EOF'
```dot
digraph when_to_use {
  second_copy -> done;
}
```
EOF
cat >"$support_fixture/notes/condition-based-waiting.md" <<'EOF'
# Waiting

```dot
digraph when_to_use {
  wait_copy -> done;
}
```
EOF
cat >"$support_fixture/diagrams/old.md" <<'EOF'
```dot
digraph stale_graph {
  old -> old;
}
```
EOF
cat >"$support_fixture/node_modules/pkg/README.md" <<'EOF'
```dot
digraph ignored_graph {
  dep -> dep;
}
```
EOF

support_output="$(PATH="$TEST_ROOT/fake-dot:$PATH" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$support_fixture" 2>&1)"
support_status=$?

if [[ "$support_status" -eq 0 ]]; then
  pass "supporting Markdown diagrams render"
else
  fail "supporting Markdown diagrams render"
  printf '%s\n' "$support_output"
fi
assert_contains "$support_output" "Found 5 diagram(s)" "counts SKILL.md and supporting-file diagrams"
assert_contains "$support_output" "references/flowcharts.md" "lists the supporting source file"
assert_contains "$support_output" "Rendered: main_graph.svg" "keeps SKILL.md graph names unchanged"
assert_contains "$support_output" "Rendered: references_flowcharts_when_flowchart.svg" "prefixes supporting-file graph names"
assert_contains "$support_output" "Rendered: a_b_when_to_use.svg" "normalizes punctuation in supporting-file prefixes"
assert_contains "$support_output" "Rendered: a_b_when_to_use_2.svg" "adds a numeric suffix when supporting-file prefixes collide"
assert_contains "$support_output" "Rendered: notes_condition_based_waiting_when_to_use.svg" "prefixes nested supporting-file graph names"
assert_not_contains "$support_output" "stale_graph" "skips Markdown under diagrams/"
assert_not_contains "$support_output" "ignored_graph" "skips Markdown under node_modules/"

for expected_svg in \
  main_graph.svg \
  references_flowcharts_when_flowchart.svg \
  a_b_when_to_use.svg \
  a_b_when_to_use_2.svg \
  notes_condition_based_waiting_when_to_use.svg
do
  if [[ -s "$support_fixture/diagrams/$expected_svg" ]]; then
    pass "writes supporting-file SVG: $expected_svg"
  else
    fail "writes supporting-file SVG: $expected_svg"
  fi
done

if [[ ! -e "$support_fixture/diagrams/stale_graph.svg" && ! -e "$support_fixture/diagrams/ignored_graph.svg" ]]; then
  pass "excluded directories produce no SVG files"
else
  fail "excluded directories produce no SVG files"
fi

# 5. --combine includes supporting-file diagrams
rm -rf "$support_fixture/diagrams"
combine_support_output="$(PATH="$TEST_ROOT/fake-dot:$PATH" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$support_fixture" --combine 2>&1)"
combine_support_status=$?

if [[ "$combine_support_status" -eq 0 ]]; then
  pass "--combine renders supporting-file diagrams"
else
  fail "--combine renders supporting-file diagrams"
  printf '%s\n' "$combine_support_output"
fi
assert_contains "$combine_support_output" "Found 5 diagram(s)" "--combine counts supporting-file diagrams"
if [[ -s "$support_fixture/diagrams/support_skill_combined.svg" && -s "$support_fixture/diagrams/support_skill_combined.dot" ]]; then
  pass "--combine writes the combined SVG and DOT files"
else
  fail "--combine writes the combined SVG and DOT files"
fi
combined_dot="$(cat "$support_fixture/diagrams/support_skill_combined.dot" 2>/dev/null || true)"
assert_contains "$combined_dot" 'label="references_flowcharts_when_flowchart"' "combined graph labels the supporting-file graph"
assert_contains "$combined_dot" 'label="a_b_when_to_use_2"' "combined graph keeps collision-suffixed labels"
assert_not_contains "$combined_dot" "stale_graph" "combined graph omits diagrams/ Markdown"
assert_not_contains "$combined_dot" "ignored_graph" "combined graph omits node_modules Markdown"

# 6. A skill with diagrams only in a supporting file still renders; none anywhere exits 0
support_only_fixture="$TEST_ROOT/support-only-skill"
mkdir -p "$support_only_fixture/references"
printf '# Support Only\n\nNo diagrams in the main file.\n' >"$support_only_fixture/SKILL.md"
cat >"$support_only_fixture/references/flow.md" <<'EOF'
```dot
digraph only_in_support {
  only -> support;
}
```
EOF
support_only_output="$(PATH="$TEST_ROOT/fake-dot:$PATH" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$support_only_fixture" 2>&1)"
support_only_status=$?
if [[ "$support_only_status" -eq 0 && -s "$support_only_fixture/diagrams/references_flow_only_in_support.svg" ]]; then
  pass "renders a diagram that lives only in a supporting file"
else
  fail "renders a diagram that lives only in a supporting file"
  printf '%s\n' "$support_only_output"
fi
assert_contains "$support_only_output" "Found 1 diagram(s)" "supporting-only skill reports one diagram"

no_dot_fixture="$TEST_ROOT/no-dot-skill"
mkdir -p "$no_dot_fixture/references"
printf '# No Dots\n\nJust prose.\n' >"$no_dot_fixture/SKILL.md"
printf '# Notes\n\nAlso prose.\n' >"$no_dot_fixture/references/notes.md"
no_dot_output="$(PATH="$TEST_ROOT/fake-dot:$PATH" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$no_dot_fixture" 2>&1)"
no_dot_status=$?
if [[ "$no_dot_status" -eq 0 ]]; then
  pass "skill without dot blocks in any Markdown file exits 0"
else
  fail "skill without dot blocks in any Markdown file exits 0"
  printf '%s\n' "$no_dot_output"
fi
assert_contains "$no_dot_output" "No \`\`\`dot blocks found in" "empty skill explains that no diagrams were found"

# 7. A failing diagram in a supporting file exits non-zero after rendering valid blocks
support_fail_fixture="$TEST_ROOT/support-fail-skill"
mkdir -p "$support_fail_fixture/references"
cat >"$support_fail_fixture/SKILL.md" <<'EOF'
```dot
digraph good_graph {
  good -> graph;
}
```
EOF
cat >"$support_fail_fixture/references/bad.md" <<'EOF'
```dot
digraph bad_graph { -> ; }
```
EOF
support_fail_output="$(PATH="$TEST_ROOT/selective-dot:$PATH" "$NODE_BIN" "$SCRIPT_UNDER_TEST" "$support_fail_fixture" 2>&1)"
support_fail_status=$?
if [[ "$support_fail_status" -ne 0 ]]; then
  pass "failing supporting-file diagram exits non-zero"
else
  fail "failing supporting-file diagram exits non-zero"
  printf '%s\n' "$support_fail_output"
fi
assert_contains "$support_fail_output" "Rendered: good_graph.svg" "valid SKILL.md diagram still renders when a supporting diagram fails"
assert_contains "$support_fail_output" "Failed: references_bad_bad_graph" "failed supporting-file diagram is named with its source prefix"
if [[ -s "$support_fail_fixture/diagrams/good_graph.svg" && ! -e "$support_fail_fixture/diagrams/references_bad_bad_graph.svg" ]]; then
  pass "only the valid diagram is written when a supporting diagram fails"
else
  fail "only the valid diagram is written when a supporting diagram fails"
fi

echo
echo "Results: $PASSES passed, $FAILURES failed"

if [[ "$FAILURES" -gt 0 ]]; then
  exit 1
fi
