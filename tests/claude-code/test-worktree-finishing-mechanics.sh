#!/usr/bin/env bash
# Runs the shell snippets the worktree skills give an agent, in throwaway
# repositories. Each case extracts its snippet from the skill's fenced block,
# so it tests the exact commands an agent copies, with no post-filtering.
# To add a case, write a function that reports through pass and fail, and
# call it with run_case.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
USING_SKILL="$REPO_ROOT/skills/using-git-worktrees/SKILL.md"
FINISHING_SKILL="$REPO_ROOT/skills/finishing-a-development-branch/SKILL.md"

FAILURES=0
TEST_ROOT="$(mktemp -d)"
CASE_DIR=""

cleanup() {
    if [[ -n "$TEST_ROOT" && -d "$TEST_ROOT" ]]; then
        rm -rf "$TEST_ROOT"
    fi
}
trap cleanup EXIT

pass() { echo "  [PASS] $1"; }
fail() {
    echo "  [FAIL] $1"
    FAILURES=$((FAILURES + 1))
}

# Print the body of the first bash fence after the first line of FILE that
# starts with MARKER (a heading, or a paragraph's lead-in). Print nothing
# if the marker is missing or a heading comes before the fence.
skill_fence() {
    local file="$1"
    local marker="$2"
    awk -v m="$marker" '
        !found { if (index($0, m) == 1) found = 1; next }
        !in_code && /^#/ { exit }
        !in_code && /^[ \t]*```bash[ \t]*$/ { in_code = 1; next }
        in_code && /^[ \t]*```[ \t]*$/ { exit }
        in_code { print }
    ' "$file"
}

# True if OUTPUT has LINE as one of its lines.
has_line() {
    local output="$1"
    local line="$2"
    [[ $'\n'"$output"$'\n' == *$'\n'"$line"$'\n'* ]]
}

# Commit what is staged in DIR, allowing an empty commit.
fixture_commit() {
    local dir="$1"
    local message="$2"
    git -C "$dir" -c user.name=Test -c user.email=test@example.com \
        -c commit.gpgsign=false commit -q --allow-empty -m "$message"
}

# Run the case function NAME with CASE_DIR set to a fresh directory of its own.
run_case() {
    local name="$1"
    echo ""
    echo "--- $name"
    CASE_DIR="$TEST_ROOT/$name"
    mkdir "$CASE_DIR"
    "$name"
}

# #2515: Safety Verification checks only the project-local directory selected
# above, with a trailing slash so directory-only patterns such as `.worktrees/`
# match before the directory exists on disk. Paths outside the repository exit
# 128 (not 1), which is why Safety Verification skips external paths and keys
# .gitignore edits on exit 1.
ignore_check_uses_selected_dir() {
    local check repo outside out rc
    check="$(skill_fence "$USING_SKILL" '#### Safety Verification (project-local directories only)')"
    if [[ -z "$check" ]]; then
        fail "no bash fence under Safety Verification"
        return
    fi

    repo="$CASE_DIR/only-other-dir-ignored"
    git init -q -b main "$repo"
    # A global excludes file may list .worktrees/; this repository must not.
    git -C "$repo" config core.excludesFile /dev/null
    mkdir "$repo/.worktrees" "$repo/worktrees"
    printf 'worktrees/\n' >"$repo/.gitignore"
    rc=0
    out="$(cd "$repo" && bash -c "${check//"<project-local-worktree-dir>"/.worktrees}" 2>&1)" || rc=$?
    if [[ "$rc" -eq 1 && -z "$out" ]]; then
        pass "only worktrees/ is ignored: checking .worktrees exits 1"
    else
        fail "only worktrees/ is ignored: checking .worktrees exits 1 (got exit $rc, out '$out')"
    fi

    repo="$CASE_DIR/selected-dir-not-created"
    git init -q -b main "$repo"
    git -C "$repo" config core.excludesFile /dev/null
    printf '.worktrees/\n' >"$repo/.gitignore"
    rc=0
    out="$(cd "$repo" && bash -c "${check//"<project-local-worktree-dir>"/.worktrees}" 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 && -z "$out" ]]; then
        pass ".worktrees/ is ignored and not created yet: checking .worktrees exits 0"
    else
        fail ".worktrees/ is ignored and not created yet: checking .worktrees exits 0 (got exit $rc, out '$out')"
    fi

    outside="$CASE_DIR/outside-worktrees"
    rc=0
    out="$(cd "$repo" && bash -c "${check//"<project-local-worktree-dir>"/$outside}" 2>&1)" || rc=$?
    if [[ "$rc" -eq 128 ]]; then
        pass "path outside the repository: git check-ignore exits 128, not 1"
    else
        fail "path outside the repository: git check-ignore exits 128, not 1 (got exit $rc, out '$out')"
    fi
}

# Run the Step 1a base check in WORKTREE, with <START_HEAD> replaced by START.
run_base_check() {
    local check="$1"
    local worktree="$2"
    local start="$3"
    (cd "$worktree" && bash -c "${check//"<START_HEAD>"/$start}")
}

# #2245: a native tool may create the worktree from origin's default branch.
# Running the Step 1a fence in the new worktree leaves an equal or ahead
# worktree alone, fast-forwards a behind worktree to <START_HEAD>, and prints
# DIVERGED: without resetting when HEAD and <START_HEAD> diverged.
base_check_states() {
    local step0 check seed origin user a b c step0_out start_a start_b branch out rc
    step0="$(skill_fence "$USING_SKILL" '## Step 0: Detect Existing Isolation')"
    check="$(skill_fence "$USING_SKILL" '**Verify the base commit before Step 2.**')"
    if [[ -z "$check" ]]; then
        fail "no bash fence after \"Verify the base commit before Step 2.\""
        return
    fi

    # A is the common parent. origin/main moves on to C, and the user's main
    # gains B, an unpushed commit such as a plan.
    seed="$CASE_DIR/seed"
    origin="$CASE_DIR/origin.git"
    user="$CASE_DIR/user"
    git init -q -b main "$seed"
    fixture_commit "$seed" A
    a="$(git -C "$seed" rev-parse HEAD)"
    git clone -q --bare "$seed" "$origin"
    git clone -q "$origin" "$user"
    step0_out="$(cd "$user" && bash -c "$step0")"
    start_a="$(printf '%s\n' "$step0_out" | sed -n 's/^START_HEAD=//p')"
    branch="$(printf '%s\n' "$step0_out" | sed -n 's/^BRANCH=//p')"
    fixture_commit "$seed" C
    git -C "$seed" push -q "$origin" main
    git -C "$user" fetch -q origin
    c="$(git -C "$user" rev-parse origin/main)"
    fixture_commit "$user" B
    b="$(git -C "$user" rev-parse HEAD)"
    step0_out="$(cd "$user" && bash -c "$step0")"
    start_b="$(printf '%s\n' "$step0_out" | sed -n 's/^START_HEAD=//p')"
    if [[ "$start_a" == "$a" && "$start_b" == "$b" && "$branch" == "main" ]]; then
        pass "Step 0 prints the starting commit as START_HEAD and the branch as BRANCH"
    else
        fail "Step 0 prints the starting commit as START_HEAD and the branch as BRANCH"
        echo "    got START_HEAD '$start_a' then '$start_b', BRANCH '$branch'"
        return
    fi

    # Each worktree stands in for one that a native tool created.
    git -C "$user" worktree add -q -b at "$CASE_DIR/wt-at" "$a"
    git -C "$user" worktree add -q -b behind "$CASE_DIR/wt-behind" "$a"
    git -C "$user" worktree add -q -b ahead "$CASE_DIR/wt-ahead" "$c"
    git -C "$user" worktree add -q -b diverged "$CASE_DIR/wt-diverged" "$c"

    rc=0
    out="$(run_base_check "$check" "$CASE_DIR/wt-at" "$start_a" 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 && -z "$out" && "$(git -C "$CASE_DIR/wt-at" rev-parse HEAD)" == "$a" ]]; then
        pass "at the start commit: exits 0, prints nothing, HEAD stays at A"
    else
        fail "at the start commit: exits 0, prints nothing, HEAD stays at A (exit $rc)"
        echo "    got: $out"
    fi

    rc=0
    out="$(run_base_check "$check" "$CASE_DIR/wt-behind" "$start_b" 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 && "$(git -C "$CASE_DIR/wt-behind" rev-parse HEAD)" == "$b" ]]; then
        pass "behind the start commit: fast-forwards HEAD to B"
    else
        fail "behind the start commit: fast-forwards HEAD to B (exit $rc)"
        echo "    got: $out"
    fi

    rc=0
    out="$(run_base_check "$check" "$CASE_DIR/wt-ahead" "$start_a" 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 && -z "$out" && "$(git -C "$CASE_DIR/wt-ahead" rev-parse HEAD)" == "$c" ]]; then
        pass "ahead of the start commit: exits 0, prints nothing, HEAD stays at C"
    else
        fail "ahead of the start commit: exits 0, prints nothing, HEAD stays at C (exit $rc)"
        echo "    got: $out"
    fi

    rc=0
    out="$(run_base_check "$check" "$CASE_DIR/wt-diverged" "$start_b" 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 && "$out" == DIVERGED:* && "$(git -C "$CASE_DIR/wt-diverged" rev-parse HEAD)" == "$c" ]]; then
        pass "diverged from the start commit: exits 0, prints DIVERGED:, leaves HEAD at C"
    else
        fail "diverged from the start commit: exits 0, prints DIVERGED:, leaves HEAD at C (exit $rc)"
        echo "    got: $out"
    fi
}

# In zsh, `path` is tied to PATH, so a snippet that assigns `path` leaves git
# and every other command unfound in the agent's shell. Run the creation
# snippet under zsh, then git in the same shell.
creation_snippet_keeps_path_under_zsh() {
    local create repo out rc
    if ! command -v zsh >/dev/null 2>&1; then
        echo "  [SKIP] zsh is not installed"
        return
    fi
    create="$(skill_fence "$USING_SKILL" '#### Create the Worktree')"
    if [[ -z "$create" ]]; then
        fail "no bash fence under Create the Worktree"
        return
    fi

    repo="$CASE_DIR/repo"
    git init -q -b main "$repo"
    fixture_commit "$repo" initial
    rc=0
    out="$(cd "$repo" && LOCATION=.worktrees BRANCH_NAME=feature \
        zsh -f -c "$create"$'\n''git --version' 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 && "$out" == *"git version"* && -d "$repo/.worktrees/feature" ]]; then
        pass "the snippet creates the worktree, and git still runs after it"
    else
        fail "the snippet creates the worktree, and git still runs after it (exit $rc)"
        echo "    got: $out"
    fi
}

# Run Step 2's setup fence SETUP in the fixture directory DIR, with the poetry
# stub in BIN first on PATH. True if the fence called the stub.
setup_runs_poetry() {
    local setup="$1"
    local bin="$2"
    local dir="$3"
    (cd "$dir" && PATH="$bin:$PATH" POETRY_CALLS="$dir.calls" bash -c "$setup")
    [[ -e "$dir.calls" ]]
}

# #1108: a pyproject.toml does not mean the project uses Poetry; uv, hatch,
# pdm and setuptools projects have one too. Step 2 runs `poetry install`
# only beside a poetry.lock or for a [tool.poetry] table. Each fixture
# directory holds only the files named, so no other installer line in the
# fence runs.
poetry_install_only_for_poetry_projects() {
    local setup bin dir
    setup="$(skill_fence "$USING_SKILL" '## Step 2: Project Setup')"
    if [[ -z "$setup" ]]; then
        fail "no bash fence under Step 2: Project Setup"
        return
    fi

    # The stub records each call's arguments in the file POETRY_CALLS names.
    bin="$CASE_DIR/bin"
    mkdir "$bin"
    printf '#!/bin/sh\necho "$*" >>"$POETRY_CALLS"\n' >"$bin/poetry"
    chmod +x "$bin/poetry"

    dir="$CASE_DIR/no-poetry-table"
    mkdir "$dir"
    printf '[project]\nname = "app"\n' >"$dir/pyproject.toml"
    if ! setup_runs_poetry "$setup" "$bin" "$dir"; then
        pass "pyproject.toml with no [tool.poetry] table and no poetry.lock: poetry is not called"
    else
        fail "pyproject.toml with no [tool.poetry] table and no poetry.lock: poetry is not called"
        echo "    got: poetry $(cat "$dir.calls")"
    fi

    dir="$CASE_DIR/poetry-table"
    mkdir "$dir"
    printf '[tool.poetry]\nname = "app"\n' >"$dir/pyproject.toml"
    if setup_runs_poetry "$setup" "$bin" "$dir"; then
        pass "pyproject.toml with a [tool.poetry] table: poetry is called"
    else
        fail "pyproject.toml with a [tool.poetry] table: poetry is called"
    fi

    dir="$CASE_DIR/poetry-lock"
    mkdir "$dir"
    printf '[project]\nname = "app"\n' >"$dir/pyproject.toml"
    : >"$dir/poetry.lock"
    if setup_runs_poetry "$setup" "$bin" "$dir"; then
        pass "poetry.lock beside a pyproject.toml with no [tool.poetry] table: poetry is called"
    else
        fail "poetry.lock beside a pyproject.toml with no [tool.poetry] table: poetry is called"
    fi
}

# The two Step 2 checks in finishing-a-development-branch, by the line that
# leads into each: untracked/modified files, then surviving .superpowers/
# workspace and brainstorm directories.
UNTRACKED_CHECK='If `GIT_DIR != GIT_COMMON`, list files that exist only in this worktree:'
SUPERPOWERS_CHECK="Superpowers' own plan workspaces and persisted brainstorm sessions ignore"
# The section whose first bash fence is the plain `git worktree remove` block.
CLEANUP_HEADING='## Step 6: Cleanup Workspace'

# Make REPO with one commit whose .gitignore holds IGNORES, and a linked
# worktree for branch feat at REPO/.worktrees/feat.
finishing_fixture() {
    local repo="$1"
    local ignores="$2"
    git init -q -b main "$repo"
    # A global excludes file must not change what this repository ignores.
    git -C "$repo" config core.excludesFile /dev/null
    printf '%s' "$ignores" >"$repo/.gitignore"
    git -C "$repo" add .gitignore
    fixture_commit "$repo" initial
    git -C "$repo" worktree add -q -b feat "$repo/.worktrees/feat"
}

# Populate WT with routine ignored caches, local env files, and the bookkeeping
# files left behind after a completed SDD and brainstorm run.
add_completed_run_ignored_files() {
    local wt="$1"
    mkdir -p \
        "$wt/.pytest_cache" \
        "$wt/.next" \
        "$wt/node_modules" \
        "$wt/.superpowers/sdd" \
        "$wt/.superpowers/brainstorm"
    printf 'store\n' >"$wt/.DS_Store"
    printf 'cache\n' >"$wt/.pytest_cache/v"
    printf 'next\n' >"$wt/.next/cache"
    printf 'log\n' >"$wt/app.log"
    printf 'dependency\n' >"$wt/node_modules/x"
    printf 'SECRET=1\n' >"$wt/.env.local"
    printf '*\n' >"$wt/.superpowers/sdd/.gitignore"
    printf '52341\n' >"$wt/.superpowers/brainstorm/.last-port"
    printf 'token\n' >"$wt/.superpowers/brainstorm/.last-token"
}

# #2207: Step 2 runs two raw checks with no prose filtering. On a completed run
# full of ignored caches (.DS_Store, .pytest_cache, .next, *.log, node_modules,
# .env.local) and Superpowers bookkeeping (.gitignore, .last-port, .last-token),
# both fences print nothing. When untracked files or surviving .superpowers/sdd/*
# or .superpowers/brainstorm/* directories exist, the two fences print them
# directly — even under a root .gitignore for .superpowers/ and
# status.showUntrackedFiles=no.
step2_checks_untracked_and_superpowers_dirs() {
    local untracked superpowers repo wt out_u out_sp ignores
    untracked="$(skill_fence "$FINISHING_SKILL" "$UNTRACKED_CHECK")"
    superpowers="$(skill_fence "$FINISHING_SKILL" "$SUPERPOWERS_CHECK")"
    if [[ -z "$untracked" ]]; then
        fail "no bash fence after \"$UNTRACKED_CHECK\""
        return
    fi
    if [[ -z "$superpowers" ]]; then
        fail "no bash fence after \"$SUPERPOWERS_CHECK\""
        return
    fi

    ignores=$'.DS_Store\n.pytest_cache/\n.next/\n*.log\nnode_modules/\n.env.local\n.superpowers/\n.worktrees/\n'

    repo="$CASE_DIR/completed-run"
    finishing_fixture "$repo" "$ignores"
    wt="$repo/.worktrees/feat"
    add_completed_run_ignored_files "$wt"
    out_u="$(cd "$wt" && bash -c "$untracked")"
    out_sp="$(cd "$wt" && bash -c "$superpowers")"
    if [[ -z "$out_u" && -z "$out_sp" ]]; then
        pass "completed SDD + brainstorm run with ignored caches: both Step 2 fences output nothing"
    else
        fail "completed SDD + brainstorm run with ignored caches: both Step 2 fences output nothing"
        echo "    first fence: '$out_u'"
        echo "    second fence: '$out_sp'"
    fi

    repo="$CASE_DIR/surviving-work"
    finishing_fixture "$repo" "$ignores"
    git -C "$repo" config status.showUntrackedFiles no
    wt="$repo/.worktrees/feat"
    add_completed_run_ignored_files "$wt"
    mkdir -p \
        "$wt/build" \
        "$wt/.superpowers/sdd/plan-a" \
        "$wt/.superpowers/brainstorm/1-2/content"
    printf 'notes\n' >"$wt/NOTES.md"
    printf 'output\n' >"$wt/build/out.txt"
    printf '# SDD ledger\n' >"$wt/.superpowers/sdd/plan-a/progress.md"
    printf '<p>mockup</p>\n' >"$wt/.superpowers/brainstorm/1-2/content/mockup.html"

    out_u="$(cd "$wt" && bash -c "$untracked")"
    if has_line "$out_u" "?? NOTES.md" &&
        has_line "$out_u" "?? build/out.txt" &&
        [[ "$(printf '%s\n' "$out_u" | wc -l | tr -d ' ')" == "2" ]]; then
        pass "first Step 2 fence lists NOTES.md and build/out.txt even with status.showUntrackedFiles=no"
    else
        fail "first Step 2 fence lists NOTES.md and build/out.txt even with status.showUntrackedFiles=no"
        echo "    got: '$out_u'"
    fi

    out_sp="$(cd "$wt" && bash -c "$superpowers")"
    if has_line "$out_sp" ".superpowers/sdd/plan-a" &&
        has_line "$out_sp" ".superpowers/brainstorm/1-2" &&
        [[ "$out_sp" != *".gitignore"* && "$out_sp" != *".last-port"* && "$out_sp" != *".last-token"* ]] &&
        [[ "$(printf '%s\n' "$out_sp" | wc -l | tr -d ' ')" == "2" ]]; then
        pass "second Step 2 fence prints .superpowers/sdd/plan-a and .superpowers/brainstorm/1-2 and no bookkeeping files"
    else
        fail "second Step 2 fence prints .superpowers/sdd/plan-a and .superpowers/brainstorm/1-2 and no bookkeeping files"
        echo "    got: '$out_sp'"
    fi

    repo="$CASE_DIR/only-brainstorm-dir"
    finishing_fixture "$repo" $'.superpowers/\n.worktrees/\n'
    wt="$repo/.worktrees/feat"
    mkdir -p "$wt/.superpowers/brainstorm/1-2/content"
    printf '<p>mockup</p>\n' >"$wt/.superpowers/brainstorm/1-2/content/mockup.html"
    out_sp="$(cd "$wt" && bash -c "$superpowers")"
    if [[ "$out_sp" == ".superpowers/brainstorm/1-2" ]]; then
        pass "when .superpowers/sdd does not exist, second Step 2 fence still prints .superpowers/brainstorm/1-2"
    else
        fail "when .superpowers/sdd does not exist, second Step 2 fence still prints .superpowers/brainstorm/1-2"
        echo "    got: '$out_sp'"
    fi
}

# #2207: once untracked files are committed, a surviving self-ignored
# .superpowers/sdd/plan-a workspace is invisible to `git status --porcelain
# -uall`, and plain `git worktree remove` deletes it with exit 0 — which is why
# Step 6 runs removal only when both Step 2 checks print nothing.
removal_deletes_superpowers_without_gate() {
    local untracked superpowers remove repo wt out_u out_sp out rc
    untracked="$(skill_fence "$FINISHING_SKILL" "$UNTRACKED_CHECK")"
    superpowers="$(skill_fence "$FINISHING_SKILL" "$SUPERPOWERS_CHECK")"
    remove="$(skill_fence "$FINISHING_SKILL" "$CLEANUP_HEADING")"
    if [[ -z "$untracked" || -z "$superpowers" || -z "$remove" ]]; then
        fail "missing Step 2 or Step 6 bash fence in finishing-a-development-branch"
        return
    fi

    repo="$CASE_DIR/repo"
    finishing_fixture "$repo" $'.worktrees/\n'
    wt="$repo/.worktrees/feat"
    mkdir -p "$wt/.superpowers/sdd/plan-a"
    printf '*\n' >"$wt/.superpowers/sdd/.gitignore"
    printf '# SDD ledger\n' >"$wt/.superpowers/sdd/plan-a/progress.md"
    printf 'notes\n' >"$wt/NOTES.md"
    git -C "$wt" add NOTES.md
    fixture_commit "$wt" "add notes"

    out_u="$(cd "$wt" && bash -c "$untracked")"
    out_sp="$(cd "$wt" && bash -c "$superpowers")"
    if [[ -z "$out_u" && "$out_sp" == ".superpowers/sdd/plan-a" ]]; then
        pass "git status omits the self-ignored plan workspace, and the second Step 2 check catches it"
    else
        fail "git status omits the self-ignored plan workspace, and the second Step 2 check catches it"
        echo "    first fence: '$out_u', second fence: '$out_sp'"
    fi

    rc=0
    out="$(cd "$repo" && WORKTREE_PATH="$wt" bash -e -c "$remove" 2>&1)" || rc=$?
    if [[ "$rc" -eq 0 && -z "$out" && ! -e "$wt/.superpowers/sdd/plan-a/progress.md" ]]; then
        pass "plain git worktree remove exits 0 and deletes .superpowers/ without refusing"
    else
        fail "plain git worktree remove exits 0 and deletes .superpowers/ without refusing (exit $rc)"
        echo "    got: $out"
    fi
}

# Plain `git worktree remove` refuses while an untracked file is present, with
# the message Step 6 quotes, and leaves the file in place.
removal_refuses_untracked() {
    local remove repo wt out rc
    remove="$(skill_fence "$FINISHING_SKILL" "$CLEANUP_HEADING")"
    if [[ -z "$remove" ]]; then
        fail "no bash fence under $CLEANUP_HEADING"
        return
    fi

    repo="$CASE_DIR/repo"
    finishing_fixture "$repo" $'.worktrees/\n'
    wt="$repo/.worktrees/feat"
    printf 'notes\n' >"$wt/NOTES.md"
    rc=0
    out="$(cd "$repo" && WORKTREE_PATH="$wt" bash -e -c "$remove" 2>&1)" || rc=$?
    if [[ "$rc" -ne 0 && "$out" == *"contains modified or untracked files"* &&
        -f "$wt/NOTES.md" ]]; then
        pass "plain git worktree remove refuses, and NOTES.md remains"
    else
        fail "plain git worktree remove refuses, and NOTES.md remains (exit $rc)"
        echo "    got: $out"
    fi
}

echo "=== Test: worktree and finishing mechanics ==="

run_case ignore_check_uses_selected_dir
run_case base_check_states
run_case creation_snippet_keeps_path_under_zsh
run_case poetry_install_only_for_poetry_projects
run_case step2_checks_untracked_and_superpowers_dirs
run_case removal_deletes_superpowers_without_gate
run_case removal_refuses_untracked

echo ""
if [[ "$FAILURES" -gt 0 ]]; then
    echo "STATUS: FAILED ($FAILURES failures)"
    exit 1
fi
echo "STATUS: PASSED"
