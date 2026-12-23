#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SCRIPT_UNDER_TEST="$REPO_ROOT/scripts/lint-shell.sh"

FAILURES=0
TEST_ROOT="$(mktemp -d)"

cleanup() {
  rm -rf "$TEST_ROOT"
}
trap cleanup EXIT

pass() {
  echo "  [PASS] $1"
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
    echo "    in:"
    printf '%s\n' "$haystack" | sed 's/^/      /'
  fi
}

assert_not_contains() {
  local haystack="$1"
  local needle="$2"
  local description="$3"

  if printf '%s' "$haystack" | grep -Fq -- "$needle"; then
    fail "$description"
    echo "    did not expect to find: $needle"
    echo "    in:"
    printf '%s\n' "$haystack" | sed 's/^/      /'
  else
    pass "$description"
  fi
}

assert_files_equal() {
  local actual_file="$1"
  local expected_file="$2"
  local description="$3"

  if cmp -s "$actual_file" "$expected_file"; then
    pass "$description"
  else
    fail "$description"
    echo "    expected:"
    sed 's/^/      /' "$expected_file"
    echo "    got:"
    sed 's/^/      /' "$actual_file"
  fi
}

assert_file_empty() {
  local actual_file="$1"
  local description="$2"

  if [[ ! -s "$actual_file" ]]; then
    pass "$description"
  else
    fail "$description"
    echo "    expected empty output, got:"
    sed 's/^/      /' "$actual_file"
  fi
}

configure_git_identity() {
  local repo="$1"

  git -C "$repo" config user.name "Test Bot"
  git -C "$repo" config user.email "test@example.com"
}

write_stub_tool() {
  local path="$1"
  local name="$2"

  cat >"$path" <<EOF
#!/usr/bin/env bash
{
  printf '${name}:'
  for arg in "\$@"; do
    printf ' <%s>' "\$arg"
  done
  printf '\n'
} >> "\$SUPERPOWERS_SHELL_LINT_TEST_LOG"
exit 0
EOF
  chmod +x "$path"
}

make_fixture_repo() {
  local repo="$1"

  git init -q -b main "$repo"
  configure_git_identity "$repo"

  mkdir -p "$repo/hooks"
  cat >"$repo/tracked.sh" <<'EOF'
#!/usr/bin/env bash
echo "tracked"
EOF
  cat >"$repo/hooks/session-start" <<'EOF'
#!/bin/sh
echo "extensionless"
EOF
  cat >"$repo/README.md" <<'EOF'
# Fixture

```bash
echo "not a shell script"
```
EOF
  cat >"$repo/untracked.sh" <<'EOF'
#!/usr/bin/env bash
echo "untracked"
EOF

  git -C "$repo" add tracked.sh hooks/session-start README.md
  git -C "$repo" commit -q -m "fixture"

  printf '\necho "changed"\n' >>"$repo/tracked.sh"
  printf '\necho "changed extensionless"\n' >>"$repo/hooks/session-start"
}

run_lint_shell() {
  local repo="$1"
  local fakebin="$2"
  local log="$3"
  shift 3

  (
    cd "$repo"
    PATH="$fakebin:$PATH" \
      SUPERPOWERS_SHELL_LINT_TEST_LOG="$log" \
      bash "$SCRIPT_UNDER_TEST" "$@"
  )
}

echo "Shell lint script tests"

expected_usage_file="$TEST_ROOT/expected-usage.txt"
awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$SCRIPT_UNDER_TEST" >"$expected_usage_file"

for help_flag in --help -h; do
  help_stdout_file="$TEST_ROOT/help$help_flag.out"
  help_stderr_file="$TEST_ROOT/help$help_flag.err"
  if bash "$SCRIPT_UNDER_TEST" "$help_flag" >"$help_stdout_file" 2>"$help_stderr_file"; then
    pass "lint-shell $help_flag exits successfully"
  else
    fail "lint-shell $help_flag exits successfully"
    sed 's/^/      /' "$help_stderr_file"
  fi
  assert_file_empty "$help_stderr_file" "lint-shell $help_flag writes nothing to stderr"
  assert_files_equal "$help_stdout_file" "$expected_usage_file" "lint-shell $help_flag prints full header comment block"
done

extended_script="$TEST_ROOT/lint-shell-extended.sh"
awk '
  !inserted && /^set -euo pipefail$/ {
    print "# Extra header line for multi-line usage test."
    inserted = 1
  }
  { print }
' "$SCRIPT_UNDER_TEST" >"$extended_script"

extended_stdout_file="$TEST_ROOT/help-extended.out"
extended_stderr_file="$TEST_ROOT/help-extended.err"
if bash "$extended_script" --help >"$extended_stdout_file" 2>"$extended_stderr_file"; then
  pass "extended-header lint-shell --help exits successfully"
else
  fail "extended-header lint-shell --help exits successfully"
  sed 's/^/      /' "$extended_stderr_file"
fi
assert_file_empty "$extended_stderr_file" "extended-header lint-shell --help writes nothing to stderr"
extended_help_stdout="$(cat "$extended_stdout_file")"
assert_contains "$extended_help_stdout" "Extra header line for multi-line usage test." "--help includes header comments beyond line 10"
assert_not_contains "$extended_help_stdout" "set -euo pipefail" "--help omits code after header comments"

fixture="$TEST_ROOT/repo"
fakebin="$TEST_ROOT/bin"
log="$TEST_ROOT/tool.log"
mkdir -p "$fixture" "$fakebin"
: >"$log"
write_stub_tool "$fakebin/shellcheck" "shellcheck"
write_stub_tool "$fakebin/shfmt" "shfmt"
make_fixture_repo "$fixture"

if output="$(run_lint_shell "$fixture" "$fakebin" "$log" 2>&1)"; then
  pass "lint-shell check mode exits successfully with stub tools"
else
  fail "lint-shell check mode exits successfully with stub tools"
  printf '%s\n' "$output" | sed 's/^/      /'
fi

tool_log="$(cat "$log")"
assert_contains "$output" "Linting 3 shell files" "reports changed shell file count"
assert_not_contains "$tool_log" "shfmt:" "does not run shfmt in lint mode"
assert_contains "$tool_log" "shellcheck:" "runs ShellCheck"
assert_contains "$tool_log" "<--severity=warning>" "uses warning severity as the baseline"
assert_contains "$tool_log" "<--external-sources>" "allows ShellCheck to follow sourced files"
assert_contains "$tool_log" "<--source-path=SCRIPTDIR>" "resolves ShellCheck sources relative to each script"
assert_contains "$tool_log" "<hooks/session-start>" "includes changed extensionless shell shebang file"
assert_contains "$tool_log" "<tracked.sh>" "includes changed tracked .sh file"
assert_contains "$tool_log" "<untracked.sh>" "includes untracked shell files by default"
assert_not_contains "$tool_log" "README.md" "ignores Markdown with shell snippets"

: >"$log"
if output="$(run_lint_shell "$fixture" "$fakebin" "$log" --all --format 2>&1)"; then
  pass "lint-shell --format exits successfully with stub tools"
else
  fail "lint-shell --format exits successfully with stub tools"
  printf '%s\n' "$output" | sed 's/^/      /'
fi

tool_log="$(cat "$log")"
assert_contains "$tool_log" "<-w>" "uses shfmt write mode with --format"
assert_contains "$tool_log" "shellcheck:" "runs ShellCheck after --format"
assert_contains "$tool_log" "<--severity=warning>" "keeps warning severity after --format"
assert_contains "$tool_log" "<hooks/session-start>" "--all includes tracked extensionless shell shebang file"
assert_contains "$tool_log" "<tracked.sh>" "--all includes tracked .sh file"
assert_not_contains "$tool_log" "untracked.sh" "--all ignores untracked shell files"

# --- --syntax-only runs sh/bash -n without ShellCheck or shfmt on PATH ---
syntax_bin="$TEST_ROOT/syntax-bin"
syntax_log="$TEST_ROOT/syntax-tools.log"
mkdir -p "$syntax_bin"
: >"$syntax_log"
real_bash="$(command -v bash)"
real_sh="$(command -v sh)"

write_shell_wrapper() {
  local name="$1"
  local target="$2"

  cat >"$syntax_bin/$name" <<EOF
#!/bin/sh
printf '$name %s\\n' "\$*" >> "\$SUPERPOWERS_SYNTAX_TOOL_LOG"
exec "$target" "\$@"
EOF
  chmod +x "$syntax_bin/$name"
}
write_shell_wrapper bash "$real_bash"
write_shell_wrapper sh "$real_sh"

syntax_rc=0
syntax_output="$(cd "$fixture" && PATH="$syntax_bin" \
  SUPERPOWERS_SYNTAX_TOOL_LOG="$syntax_log" \
  "$real_bash" "$SCRIPT_UNDER_TEST" --syntax-only hooks/session-start tracked.sh README.md untracked.sh 2>&1)" || syntax_rc=$?
if [[ "$syntax_rc" -eq 0 ]]; then
  pass "--syntax-only exits 0 without shellcheck or shfmt on PATH"
else
  fail "--syntax-only exits 0 without shellcheck or shfmt on PATH (rc=$syntax_rc)"
  printf '%s\n' "$syntax_output" | sed 's/^/      /'
fi
assert_contains "$syntax_output" "Checking syntax of 3 shell files" "--syntax-only reports the shell file count"
assert_not_contains "$syntax_output" "Linting" "--syntax-only does not claim to run ShellCheck"
assert_not_contains "$syntax_output" "shfmt:" "--syntax-only does not run shfmt"

syntax_tool_log="$(cat "$syntax_log")"
assert_contains "$syntax_tool_log" "sh -n hooks/session-start" "--syntax-only uses sh -n for a POSIX sh shebang"
assert_contains "$syntax_tool_log" "bash -n tracked.sh" "--syntax-only uses bash -n for a bash shebang"
assert_contains "$syntax_tool_log" "bash -n untracked.sh" "--syntax-only includes untracked shell files by default"
assert_not_contains "$syntax_tool_log" "README.md" "--syntax-only ignores non-shell files"

printf '#!/usr/bin/env bash\nif then\nfi\n' >"$fixture/broken.sh"
: >"$syntax_log"
broken_syntax_rc=0
broken_syntax_output="$(cd "$fixture" && PATH="$syntax_bin" \
  SUPERPOWERS_SYNTAX_TOOL_LOG="$syntax_log" \
  "$real_bash" "$SCRIPT_UNDER_TEST" --syntax-only broken.sh 2>&1)" || broken_syntax_rc=$?
if [[ "$broken_syntax_rc" -ne 0 ]]; then
  pass "--syntax-only exits non-zero on a syntax error"
else
  fail "--syntax-only exits non-zero on a syntax error"
fi
assert_contains "$broken_syntax_output" "broken.sh" "--syntax-only names the file with a syntax error"
rm -f "$fixture/broken.sh"

all_syntax_rc=0
all_syntax_output="$(cd "$fixture" && PATH="$syntax_bin:$PATH" \
  SUPERPOWERS_SYNTAX_TOOL_LOG="$syntax_log" \
  "$real_bash" "$SCRIPT_UNDER_TEST" --syntax-only --all 2>&1)" || all_syntax_rc=$?
if [[ "$all_syntax_rc" -eq 0 ]]; then
  pass "--syntax-only --all checks tracked shell files"
else
  fail "--syntax-only --all checks tracked shell files (rc=$all_syntax_rc)"
  printf '%s\n' "$all_syntax_output" | sed 's/^/      /'
fi
assert_contains "$all_syntax_output" "Checking syntax of 2 shell files" "--syntax-only --all counts only tracked shell files"

format_conflict_rc=0
format_conflict_output="$(bash "$SCRIPT_UNDER_TEST" --syntax-only --format 2>&1)" || format_conflict_rc=$?
if [[ "$format_conflict_rc" -ne 0 ]]; then
  pass "--syntax-only --format exits non-zero"
else
  fail "--syntax-only --format exits non-zero"
fi
assert_contains "$format_conflict_output" "--format cannot be combined with --syntax-only" \
  "--syntax-only --format explains the conflict"

strict_conflict_rc=0
strict_conflict_output="$(bash "$SCRIPT_UNDER_TEST" --syntax-only --strict 2>&1)" || strict_conflict_rc=$?
if [[ "$strict_conflict_rc" -ne 0 ]]; then
  pass "--syntax-only --strict exits non-zero"
else
  fail "--syntax-only --strict exits non-zero"
fi
assert_contains "$strict_conflict_output" "--strict cannot be combined with --syntax-only" \
  "--syntax-only --strict explains the conflict"

syntax_help_output="$(bash "$SCRIPT_UNDER_TEST" --help 2>&1)"
assert_contains "$syntax_help_output" "--syntax-only" "--help documents --syntax-only"

if [[ "$FAILURES" -eq 0 ]]; then
  echo "All shell lint script tests passed"
else
  echo "$FAILURES shell lint script test(s) failed"
  exit 1
fi
