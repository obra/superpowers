#!/usr/bin/env bash
# Tests for review-snapshot: one review's inputs are frozen before dispatch,
# so a reviewer never reads a report its implementer is still editing. The
# snapshot carries a hash manifest; --verify detects a report, diff, or
# snapshot changed after the freeze. A scoped re-review snapshots only the
# fix range, so its diff cannot include the already-reviewed task commits.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SDD_SCRIPTS="$REPO_ROOT/skills/subagent-driven-development/scripts"
SNAP_SCRIPT="$SDD_SCRIPTS/review-snapshot"

FAILURES=0
TEST_ROOT=""

pass() { echo "  [PASS] $1"; }
fail() {
    echo "  [FAIL] $1"
    FAILURES=$((FAILURES + 1))
}

cleanup() {
    if [[ -n "$TEST_ROOT" && -d "$TEST_ROOT" ]]; then
        rm -rf "$TEST_ROOT"
    fi
}

main() {
    echo "=== Test: review-snapshot ==="

    TEST_ROOT="$(mktemp -d)"
    trap cleanup EXIT

    local repo
    git init -q -b main "$TEST_ROOT/repo"
    repo="$(cd "$TEST_ROOT/repo" && pwd -P)"
    local git_id=(-c user.email=t@example.com -c user.name=t -c commit.gpgsign=false)

    cat > "$repo/plan.md" <<'PLAN'
# Plan

## Task 1: First thing

Do the first thing.
PLAN
    ( cd "$repo" && git "${git_id[@]}" add plan.md && git "${git_id[@]}" commit -qm plan )

    # --- Task work, then a report the implementer owns ---
    local base task_head
    base="$(cd "$repo" && git rev-parse HEAD)"
    printf 'task only\n' > "$repo/task.txt"
    ( cd "$repo" && git "${git_id[@]}" add task.txt && git "${git_id[@]}" commit -qm "task: add task.txt" )
    task_head="$(cd "$repo" && git rev-parse HEAD)"

    local dir report
    dir="$(cd "$repo" && "$SDD_SCRIPTS/sdd-workspace" plan.md)"
    report="$dir/task-1-report.md"
    printf 'report v1\n' > "$report"

    # --- freeze ---
    local rc=0 out manifest snap diff
    out="$(cd "$repo" && "$SNAP_SCRIPT" plan.md "$base" "$task_head" "$report" 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 && "$out" == *".sha256"* ]]; then
        pass "review-snapshot freezes a review and prints its manifest"
    else
        fail "review-snapshot freezes a review and prints its manifest"
        echo "    rc: $rc"
        echo "    out: $out"
    fi

    manifest="$(printf '%s\n' "$out" | sed -n 's/^froze \(.*\.sha256\):.*$/\1/p')"
    snap="$dir/review-$(cd "$repo" && git rev-parse --short "$base")..$(cd "$repo" && git rev-parse --short "$task_head").report.md"
    diff="$dir/review-$(cd "$repo" && git rev-parse --short "$base")..$(cd "$repo" && git rev-parse --short "$task_head").diff"

    if [[ -f "$manifest" && -f "$snap" && -f "$diff" ]]; then
        pass "manifest, frozen report, and diff exist under the plan workspace"
    else
        fail "manifest, frozen report, and diff exist under the plan workspace"
        echo "    manifest: $manifest"
        echo "    snap: $snap"
        echo "    diff: $diff"
    fi

    if [[ "$(cat "$snap" 2>/dev/null)" == "report v1" ]]; then
        pass "frozen report is a byte copy of the implementer's report"
    else
        fail "frozen report is a byte copy of the implementer's report"
        echo "    got: $(cat "$snap" 2>/dev/null)"
    fi

    if [[ -f "$snap" && ! -w "$snap" ]]; then
        pass "frozen report is read-only"
    else
        fail "frozen report is read-only"
    fi

    # --- verification passes on an untouched freeze ---
    rc=0
    out="$(cd "$repo" && "$SNAP_SCRIPT" --verify "$manifest" 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 ]]; then
        pass "verify passes on an untouched freeze"
    else
        fail "verify passes on an untouched freeze"
        echo "    rc: $rc"
        echo "    out: $out"
    fi

    # --- implementer edits the live report after dispatch ---
    printf 'report v1\nlate edit by implementer\n' > "$report"
    rc=0
    out="$(cd "$repo" && "$SNAP_SCRIPT" --verify "$manifest" 2>&1)" || rc=$?
    if [[ "$rc" -eq 4 && "$out" == *"$report"* ]]; then
        pass "verify detects a live report mutated after the freeze"
    else
        fail "verify detects a live report mutated after the freeze"
        echo "    rc: $rc"
        echo "    out: $out"
    fi
    if [[ "$(cat "$snap" 2>/dev/null)" == "report v1" ]]; then
        pass "frozen report keeps the bytes the reviewer read"
    else
        fail "frozen report keeps the bytes the reviewer read"
    fi

    # --- frozen snapshot tampered on disk ---
    if [[ -f "$snap" ]]; then
        chmod u+w "$snap"
        printf 'tampered\n' >> "$snap"
    fi
    rc=0
    out="$(cd "$repo" && "$SNAP_SCRIPT" --verify "$manifest" 2>&1)" || rc=$?
    if [[ "$rc" -eq 4 ]]; then
        pass "verify detects a tampered frozen report"
    else
        fail "verify detects a tampered frozen report"
        echo "    rc: $rc"
        echo "    out: $out"
    fi

    # --- scoped fix round: the diff covers the fix range only ---
    printf 'fix only\n' > "$repo/fix.txt"
    ( cd "$repo" && git "${git_id[@]}" add fix.txt && git "${git_id[@]}" commit -qm "fix: address review" )
    local fix_head
    fix_head="$(cd "$repo" && git rev-parse HEAD)"

    rc=0
    out="$(cd "$repo" && "$SNAP_SCRIPT" plan.md "$task_head" "$fix_head" "$report" 2>&1)" || rc=$?
    local fix_diff
    fix_diff="$dir/review-$(cd "$repo" && git rev-parse --short "$task_head")..$(cd "$repo" && git rev-parse --short "$fix_head").diff"
    if [[ "$rc" -eq 0 && -f "$fix_diff" ]]; then
        pass "re-review freeze writes a distinct diff for the fix range"
    else
        fail "re-review freeze writes a distinct diff for the fix range"
        echo "    rc: $rc"
        echo "    out: $out"
        echo "    fix_diff: $fix_diff"
    fi
    if grep -Fq "fix: address review" "$fix_diff" 2>/dev/null \
        && ! grep -Fq "task: add task.txt" "$fix_diff" 2>/dev/null \
        && ! grep -Fq "+task only" "$fix_diff" 2>/dev/null; then
        pass "fix-range diff contains only the fix commit, not already-reviewed task work"
    else
        fail "fix-range diff contains only the fix commit, not already-reviewed task work"
        echo "    fix_diff contents:"
        sed 's/^/      /' "$fix_diff" 2>/dev/null
    fi

    # --- re-freezing the same range cannot overwrite a dispatched review ---
    rc=0
    out="$(cd "$repo" && "$SNAP_SCRIPT" plan.md "$task_head" "$fix_head" "$report" 2>&1)" || rc=$?
    if [[ "$rc" -eq 3 && "$out" == *"already frozen"* ]]; then
        pass "re-freezing an existing review range is refused with exit 3"
    else
        fail "re-freezing an existing review range is refused with exit 3"
        echo "    rc: $rc"
        echo "    out: $out"
    fi

    # --- missing report is an argument error ---
    printf 'fix two\n' > "$repo/fix2.txt"
    ( cd "$repo" && git "${git_id[@]}" add fix2.txt && git "${git_id[@]}" commit -qm "fix: second round" )
    rc=0
    out="$(cd "$repo" && "$SNAP_SCRIPT" plan.md "$fix_head" HEAD "$dir/no-such-report.md" 2>&1)" || rc=$?
    if [[ "$rc" -eq 2 ]]; then
        pass "missing report file errors with exit 2"
    else
        fail "missing report file errors with exit 2"
        echo "    rc: $rc"
        echo "    out: $out"
    fi

    echo ""
    if [[ "$FAILURES" -ne 0 ]]; then
        echo "FAILED: $FAILURES assertion(s)."
        exit 1
    fi
    echo "PASS"
}

main "$@"
