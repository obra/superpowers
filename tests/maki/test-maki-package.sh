#!/usr/bin/env bash
# Loads this checkout as a Maki package in a throwaway HOME and checks the
# prompts that `maki prompt` renders. Needs the `maki` CLI, but no login and no
# model call. Usage: tests/maki/test-maki-package.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
MARKER="superpowers:using-superpowers bootstrap for maki"

if ! command -v maki >/dev/null 2>&1; then
  echo "SKIP: maki is not installed"
  exit 0
fi

TEST_ROOT="$(mktemp -d)"
trap 'rm -rf "$TEST_ROOT"' EXIT
failed=0

pass() { echo "PASS: $1"; }
fail() {
  echo "FAIL: $1" >&2
  failed=1
}
expect_contains() {
  if grep -qF -- "$2" "$1"; then pass "$3"; else fail "$3"; fi
}
expect_absent() {
  if grep -qF -- "$2" "$1"; then fail "$3"; else pass "$3"; fi
}

# Copies only the files the package uses into <home>'s package directory.
install_package() {
  local package="$1/.local/share/maki/site/pack/test/start/superpowers"
  mkdir -p "$package" "$1/project"
  cp -R "$REPO_ROOT/plugin" "$REPO_ROOT/plugin.toml" "$REPO_ROOT/skills" "$package/"
}

render() {
  local home="$1" variant="$2"
  (cd "$home/project" && env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_STATE_HOME \
    HOME="$home" maki prompt "$variant") 2>&1
}

home="$TEST_ROOT/home"
install_package "$home"
for variant in system research general; do
  render "$home" "$variant" >"$TEST_ROOT/$variant"
done
system="$TEST_ROOT/system"

if [[ "$(grep -cF "$MARKER" "$system")" == 1 ]]; then
  pass "main agent gets the bootstrap exactly once"
else
  fail "main agent gets the bootstrap exactly once"
fi
expect_absent "$TEST_ROOT/research" "$MARKER" "research subagent gets no bootstrap"
expect_absent "$TEST_ROOT/general" "$MARKER" "general subagent gets no bootstrap"

expect_contains "$system" "## The Rule" "bootstrap has the using-superpowers body"
expect_absent "$system" "name: using-superpowers" "using-superpowers frontmatter is stripped"
expect_contains "$system" "# Maki Tool Mapping" "bootstrap has the tool mapping"

skills_dir="$(sed -n 's/^Skills directory: `\(.*\)`$/\1/p' "$system")"
for skill in "$REPO_ROOT"/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$skill")")"
  [[ "$name" == using-superpowers ]] && continue
  if [[ -f "$skills_dir/$name/SKILL.md" ]] && grep -qE "^- superpowers:$name: .+" "$system"; then
    pass "$name is listed with a description and a readable path"
  else
    fail "$name is listed with a description and a readable path"
  fi
done

broken="$TEST_ROOT/broken"
install_package "$broken"
rm "$broken/.local/share/maki/site/pack/test/start/superpowers/skills/using-superpowers/SKILL.md"
render "$broken" system >"$TEST_ROOT/broken-output" || true
expect_contains "$TEST_ROOT/broken-output" "superpowers: cannot read" "a broken install reports an error"
expect_absent "$TEST_ROOT/broken-output" "$MARKER" "a broken install injects no partial bootstrap"

exit "$failed"
