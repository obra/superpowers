#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SCRIPT_UNDER_TEST="$REPO_ROOT/scripts/package-codex-plugin.sh"

FAILURES=0
TEST_ROOT="$(mktemp -d)"

cleanup() {
  git -C "$REPO_ROOT" worktree remove --force "$TEST_ROOT/linked-worktree" >/dev/null 2>&1 || true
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

assert_equals() {
  local actual="$1"
  local expected="$2"
  local description="$3"

  if [[ "$actual" == "$expected" ]]; then
    pass "$description"
  else
    fail "$description"
    echo "    expected: $expected"
    echo "    actual:   $actual"
  fi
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

assert_not_matches() {
  local haystack="$1"
  local pattern="$2"
  local description="$3"

  if printf '%s' "$haystack" | grep -Eq -- "$pattern"; then
    fail "$description"
    echo "    did not expect to match: $pattern"
  else
    pass "$description"
  fi
}

list_archive() {
  local archive_path="$1"

  case "$archive_path" in
    *.tar.gz|*.tgz)
      tar -tzf "$archive_path"
      ;;
    *.zip)
      unzip -Z1 "$archive_path"
      ;;
    *)
      unzip -Z1 "$archive_path"
      ;;
  esac
}

normalize_archive_paths() {
  sed 's#/$##' | LC_ALL=C sort
}

extract_archive() {
  local archive_path="$1"
  local destination="$2"

  mkdir -p "$destination"
  case "$archive_path" in
    *.tar.gz|*.tgz)
      tar -xzf "$archive_path" -C "$destination"
      ;;
    *.zip)
      unzip -q "$archive_path" -d "$destination"
      ;;
    *)
      unzip -q "$archive_path" -d "$destination"
      ;;
  esac
}

read_archive_file() {
  local archive_path="$1"
  local file_path="$2"

  case "$archive_path" in
    *.tar.gz|*.tgz)
      tar -xOf "$archive_path" "$file_path"
      ;;
    *.zip)
      unzip -p "$archive_path" "$file_path"
      ;;
    *)
      unzip -p "$archive_path" "$file_path"
      ;;
  esac
}

assert_packaged_manifest() {
  local archive_path="$1"
  local description="archive omits only hooks and interface.screenshots from the manifest"

  if read_archive_file "$archive_path" .codex-plugin/plugin.json | python3 -c '
import json
import subprocess
import sys

source = json.loads(subprocess.check_output(
    ["git", "show", "HEAD:.codex-plugin/plugin.json"], cwd=sys.argv[1]
))
manifest = json.load(sys.stdin)
assert "hooks" not in manifest, "packaged manifest must omit hook declarations"
assert "screenshots" not in manifest["interface"], "packaged manifest must omit interface.screenshots"
source.pop("hooks", None)
source["interface"].pop("screenshots", None)
assert manifest == source, "packaging must preserve all other manifest fields"
' "$REPO_ROOT"; then
    pass "$description"
  else
    fail "$description"
  fi
}

echo "Codex package archive tests"

archive="$TEST_ROOT/superpowers"
tar_archive="$TEST_ROOT/superpowers.tar.gz"
extracted="$TEST_ROOT/extracted"
tar_extracted="$TEST_ROOT/tar-extracted"
worktree_archive="$TEST_ROOT/superpowers-from-worktree.zip"
linked_worktree="$TEST_ROOT/linked-worktree"
worktree_script="$linked_worktree/scripts/package-codex-plugin.sh"

source_hooks="$(python3 -c 'import json; print(json.load(open("'"$REPO_ROOT"'/.codex-plugin/plugin.json")).get("hooks"))')"
assert_equals "$source_hooks" "{}" "source Codex manifest suppresses local hook auto-discovery"
source_manifest_checksum="$(shasum -a 256 "$REPO_ROOT/.codex-plugin/plugin.json" | awk '{print $1}')"

if output="$("$SCRIPT_UNDER_TEST" --allow-dirty --output "$archive" 2>&1)"; then
  pass "package script builds from Git without a prior package"
else
  fail "package script builds from Git without a prior package"
  printf '%s\n' "$output" | sed 's/^/      /'
  exit 1
fi

if [[ -f "$archive" ]]; then
  pass "package script writes archive"
else
  fail "package script writes archive"
fi

assert_contains "$output" "Archive:" "reports archive path"
assert_contains "$output" "Format:  zip" "reports default zip format"
assert_contains "$output" "SHA-256:" "reports archive checksum"

if ! git -C "$REPO_ROOT" worktree add -q --detach "$linked_worktree" HEAD; then
  fail "create linked worktree fixture"
  exit 1
fi
# The worktree is checked out at HEAD, so copy in the script under test
# (it may have uncommitted edits); that dirties the tree, hence --allow-dirty.
cp "$SCRIPT_UNDER_TEST" "$worktree_script"
if output="$("$worktree_script" --allow-dirty --output "$worktree_archive" 2>&1)" &&
  [[ -f "$worktree_archive" ]]; then
  pass "package script builds an archive from a linked worktree"
else
  fail "package script builds an archive from a linked worktree"
  printf '%s\n' "$output" | sed 's/^/      /'
  exit 1
fi

stale_agents="$TEST_ROOT/_tmp/sup-codex-packaging/superpowers/skills/brainstorming/agents"
mkdir -p "$stale_agents"
printf '%s\n' 'interface:' '  display_name: Old' '  short_description: Stale' >"$stale_agents/openai.yaml"
rebuilt="$TEST_ROOT/rebuilt.zip"
if output="$("$worktree_script" --allow-dirty --output "$rebuilt" 2>&1)" &&
  cmp -s "$worktree_archive" "$rebuilt"; then
  pass "a stale package beside the checkout cannot change the archive"
else
  fail "a stale package beside the checkout cannot change the archive"
  printf '%s\n' "$output" | sed 's/^/      /'
fi

extract_archive "$archive" "$extracted"

archive_paths="$(list_archive "$archive" | normalize_archive_paths)"
unexpected_pattern='(^superpowers/|^\.agents/|^hooks/|package\.json$|^\.git|^\.pytest_cache|^\.ruff_cache|^scripts/|^tests/|^docs/|^evals/|^lib/|^\.claude|^\.cursor|^\.kimi|^\.opencode|^\.pi|^AGENTS\.md$|^CLAUDE\.md$|^GEMINI\.md$|^RELEASE-NOTES\.md$|^CHANGELOG\.md$)'
assert_not_matches "$archive_paths" "$unexpected_pattern" "archive excludes source-only paths"
assert_contains "$archive_paths" ".codex-plugin/plugin.json" "archive includes Codex manifest"
assert_contains "$archive_paths" "skills/brainstorming/SKILL.md" "archive includes skills"
assert_contains "$archive_paths" "assets/app-icon.png" "archive includes app icon"
assert_contains "$archive_paths" "assets/superpowers-small.svg" "archive includes composer icon"

assert_packaged_manifest "$archive"

if diff -qr "$linked_worktree/skills" "$extracted/skills"; then
  pass "archive contains exactly the committed skill files"
else
  fail "archive contains exactly the committed skill files"
fi

if [[ -x "$extracted/skills/subagent-driven-development/scripts/task-brief" ]]; then
  pass "archive preserves executable script mode"
else
  fail "archive preserves executable script mode"
fi

zip_times="$(python3 - "$archive" <<'PY'
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1]) as archive:
    print("\n".join(sorted({str(info.date_time) for info in archive.infolist()})))
PY
)"
assert_equals "$zip_times" "(1980, 1, 1, 0, 0, 0)" "zip archive normalizes entry timestamps"

restrictive_archive="$TEST_ROOT/superpowers-restrictive.zip"
(
  umask 077
  "$SCRIPT_UNDER_TEST" --allow-dirty --output "$restrictive_archive" >/dev/null
)
restrictive_manifest_mode="$(python3 - "$restrictive_archive" <<'PY'
import stat
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1]) as archive:
    manifest = archive.getinfo(".codex-plugin/plugin.json")
    print(oct(stat.S_IMODE(manifest.external_attr >> 16)))
PY
)"
assert_equals "$restrictive_manifest_mode" "0o644" "manifest preserves its mode under a restrictive umask"

if tar_output="$("$SCRIPT_UNDER_TEST" --allow-dirty --format tar.gz --output "$tar_archive" 2>&1)"; then
  pass "package script writes explicit tar.gz archive"
else
  fail "package script writes explicit tar.gz archive"
  printf '%s\n' "$tar_output" | sed 's/^/      /'
fi
assert_contains "$tar_output" "Format:  tar.gz" "reports explicit tar.gz format"

extract_archive "$tar_archive" "$tar_extracted"
tar_archive_paths="$(list_archive "$tar_archive" | normalize_archive_paths)"
assert_equals "$tar_archive_paths" "$archive_paths" "zip and tar.gz archives contain the same paths"
assert_packaged_manifest "$tar_archive"

tar_task_brief_mode="$(tar -tzvf "$tar_archive" skills/subagent-driven-development/scripts/task-brief | awk '{print $1}')"
assert_equals "$tar_task_brief_mode" "-rwxr-xr-x" "tar.gz archive preserves executable script mode"

tar_metadata_times="$(python3 - "$tar_archive" <<'PY'
import sys, tarfile
with tarfile.open(sys.argv[1]) as archive:
    print(sorted({member.mtime for member in archive.getmembers()}))
PY
)"
assert_equals "$tar_metadata_times" "[0]" "tar.gz archive normalizes entry timestamps"

checkout="$TEST_ROOT/checkout"
git clone -q --no-local "$REPO_ROOT" "$checkout"
version="$(jq -r .version "$checkout/.codex-plugin/plugin.json")"
# Run from outside the checkout. The first build must leave it clean for the second.
for format in zip tar.gz; do
  if output="$("$checkout/scripts/package-codex-plugin.sh" --format "$format" 2>&1)" &&
    [[ -f "$checkout/dist/superpowers-$version.$format" ]]; then
    pass "default $format output goes in the checkout's dist directory"
  else
    fail "default $format output goes in the checkout's dist directory"
    printf '%s\n' "$output" | sed 's/^/      /'
  fi
done

printf '\n# dirty fixture\n' >>"$checkout/README.md"
set +e
dirty_output="$(
  cd "$checkout"
  scripts/package-codex-plugin.sh --output "$TEST_ROOT/dirty.zip" 2>&1
)"
dirty_status=$?
set -e
if [[ "$dirty_status" -ne 0 ]]; then
  pass "package script rejects dirty worktree by default"
else
  fail "package script rejects dirty worktree by default"
fi
assert_contains "$dirty_output" "Working tree has uncommitted changes:" "dirty worktree reports changed files"

assert_equals "$(shasum -a 256 "$REPO_ROOT/.codex-plugin/plugin.json" | awk '{print $1}')" \
  "$source_manifest_checksum" "packaging leaves the repository manifest unchanged"

if [[ "$FAILURES" -eq 0 ]]; then
  echo "All Codex package archive tests passed"
else
  echo "$FAILURES Codex package archive test(s) failed"
  exit 1
fi
