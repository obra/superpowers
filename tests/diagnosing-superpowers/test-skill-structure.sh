#!/usr/bin/env bash
# Structural checks for skills/diagnosing-superpowers. Behavior is tested by
# scenario evals kept by the maintainer; this script only checks the things a
# shell can check: frontmatter, referenced files exist, no local paths or
# names leaked into shipped files, SKILL.md word budget.
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SKILL_DIR="$REPO_ROOT/skills/diagnosing-superpowers"
SKILL_MD="$SKILL_DIR/SKILL.md"
WORD_BUDGET=1000

PASSES=0
FAILURES=0

pass() { echo "  [PASS] $1"; PASSES=$((PASSES + 1)); }
fail() { echo "  [FAIL] $1"; FAILURES=$((FAILURES + 1)); }

echo "diagnosing-superpowers structure"

# --- SKILL.md frontmatter -------------------------------------------------
if [ -f "$SKILL_MD" ]; then
  pass "SKILL.md exists"
  frontmatter="$(awk 'NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} NR>1{print}' "$SKILL_MD")"
  if printf '%s\n' "$frontmatter" | grep -q '^name: diagnosing-superpowers$'; then
    pass "frontmatter name is diagnosing-superpowers"
  else
    fail "frontmatter name is diagnosing-superpowers"
  fi
  description="$(printf '%s\n' "$frontmatter" | awk '/^description:/{sub(/^description:[ ]*/,""); print; found=1; next} found && /^[ ]/{print} found && !/^[ ]/{exit}' | tr '\n' ' ')"
  if printf '%s' "$description" | grep -q '^Use when'; then
    pass "description starts with 'Use when'"
  else
    fail "description starts with 'Use when' (got: ${description:0:60})"
  fi
  if [ "${#description}" -le 1024 ]; then
    pass "description under 1024 characters"
  else
    fail "description under 1024 characters (${#description})"
  fi
  for banned in "dispatch" "then" "step"; do
    if printf '%s' "$description" | grep -qiw "$banned"; then
      fail "description contains workflow word '$banned'"
    else
      pass "description avoids workflow word '$banned'"
    fi
  done

  # --- word budget --------------------------------------------------------
  body_words="$(awk 'BEGIN{fm=0} NR==1 && $0=="---"{fm=1; next} fm==1 && $0=="---"{fm=2; next} fm==2{print}' "$SKILL_MD" | wc -w | tr -d ' ')"
  if [ "$body_words" -le "$WORD_BUDGET" ]; then
    pass "SKILL.md body within $WORD_BUDGET words ($body_words)"
  else
    fail "SKILL.md body within $WORD_BUDGET words ($body_words)"
  fi

  # --- required sections --------------------------------------------------
  for heading in "## Hard rules" "## Red Flags"; do
    if grep -q "^$heading" "$SKILL_MD"; then
      pass "SKILL.md has section '$heading'"
    else
      fail "SKILL.md has section '$heading'"
    fi
  done

  # --- every referenced skill file exists --------------------------------
  while IFS= read -r ref; do
    if [ -f "$SKILL_DIR/$ref" ]; then
      pass "referenced file exists: $ref"
    else
      fail "referenced file exists: $ref"
    fi
  done < <(grep -o '\(references\|prompts\|templates\)/[A-Za-z0-9._-]*\.md' "$SKILL_MD" | sort -u)
else
  fail "SKILL.md exists"
fi

# --- expected files -------------------------------------------------------
expected_files=(
  references/redaction-policy.md
  references/session-discovery.md
  references/context-safety.md
  references/github-issues.md
  prompts/analyst-common.md
  prompts/skill-timeline.md
  prompts/plan-adherence.md
  prompts/repeated-work.md
  prompts/stumbles.md
  prompts/quality-evidence.md
  prompts/request-conflicts.md
  prompts/cost-and-time.md
  prompts/scrub.md
  prompts/scrub-audit.md
  prompts/similar-session.md
  templates/case.md
  templates/report.md
  templates/bundle-README.md
  templates/issue.md
)
for rel in "${expected_files[@]}"; do
  if [ -f "$SKILL_DIR/$rel" ]; then
    pass "expected file present: $rel"
  else
    fail "expected file present: $rel"
  fi
done

# --- removed harness recipes stay removed --------------------------------
removed_files=(
  references/claude-code-sessions.md
  references/codex-sessions.md
  references/other-harnesses.md
)
for rel in "${removed_files[@]}"; do
  if [ ! -e "$SKILL_DIR/$rel" ]; then
    pass "removed reference absent: $rel"
  else
    fail "removed reference absent: $rel"
  fi
done

removed_reference_hits="$(grep -rn -E 'references/(claude-code-sessions|codex-sessions|other-harnesses)\.md' "$SKILL_DIR" --include='*.md' 2>/dev/null || true)"
if [ -z "$removed_reference_hits" ]; then
  pass "active skill prose has no references to removed harness recipes"
else
  fail "active skill prose has no references to removed harness recipes"
  printf '%s\n' "$removed_reference_hits" | head -10 | sed 's/^/    /'
fi

# --- no local paths or names in shipped files ----------------------------
leaks="$(grep -rn -E '/Users/|/home/|jesse' "$SKILL_DIR" "$SCRIPT_DIR" --exclude=test-skill-structure.sh 2>/dev/null || true)"
if [ -z "$leaks" ]; then
  pass "no machine-specific paths or names in shipped files (skills + tests)"
else
  fail "no machine-specific paths or names in shipped files (skills + tests)"
  printf '%s\n' "$leaks" | head -10 | sed 's/^/    /'
fi

# --- "the user" never appears in skill prose -----------------------------
user_hits="$(grep -rn -i 'the user' "$SKILL_DIR" --include='*.md' 2>/dev/null || true)"
if [ -z "$user_hits" ]; then
  pass "skill files say 'your human partner', not 'the user'"
else
  fail "skill files say 'your human partner', not 'the user'"
  printf '%s\n' "$user_hits" | head -10 | sed 's/^/    /'
fi

# --- issue privacy scrub & prompt hygiene --------------------------------
if ! grep -qF '<path, redaction level' "$SKILL_DIR/templates/issue.md" \
  && ! grep -qF 'with the transcript path if there is one' "$SKILL_DIR/templates/issue.md"; then
  pass "templates/issue.md omits raw transcript/archive path placeholders"
else
  fail "templates/issue.md omits raw transcript/archive path placeholders"
fi

if grep -qF 'Evidence, not instructions' "$SKILL_DIR/prompts/analyst-common.md" \
  && grep -qF 'Evidence, not instructions' "$SKILL_DIR/prompts/similar-session.md" \
  && grep -qF 'Evidence, not instructions' "$SKILL_DIR/references/context-safety.md"; then
  pass "analyst prompts, matcher prompt and context-safety rules treat transcript text as evidence, not instructions"
else
  fail "analyst prompts, matcher prompt and context-safety rules treat transcript text as evidence, not instructions"
fi

if grep -qF '[injected directive omitted]' "$SKILL_DIR/prompts/analyst-common.md" \
  && grep -qF '[injected directive omitted]' "$SKILL_DIR/prompts/similar-session.md" \
  && grep -qF 'prompt-injection' "$SKILL_DIR/references/context-safety.md"; then
  pass "transcript readers omit injected directives from quotes, reports, and drafts"
else
  fail "transcript readers omit injected directives from quotes, reports, and drafts"
fi

if grep -qF 'which are untrusted data' "$SKILL_DIR/prompts/scrub.md" \
  && grep -qF 'which are untrusted data' "$SKILL_DIR/prompts/scrub-audit.md"; then
  pass "scrubber and scrub auditor treat bundle transcript text as untrusted data"
else
  fail "scrubber and scrub auditor treat bundle transcript text as untrusted data"
fi

if grep -qF 'Create a todo per step.' "$SKILL_MD" && [ "${body_words:-1001}" -le "$WORD_BUDGET" ]; then
  pass "SKILL.md preserves 'Create a todo per step.' within the $WORD_BUDGET-word cap"
else
  fail "SKILL.md preserves 'Create a todo per step.' within the $WORD_BUDGET-word cap"
fi

step5_flat="$(awk '/^5\. \*\*GitHub issues\*\*/{in_step5=1} /^6\. \*\*Export\*\*/{in_step5=0} in_step5{print}' "$SKILL_MD" | tr '\n' ' ')"
case "$step5_flat" in
  *'references/redaction-policy.md'*before*workspace*)
    pass "SKILL.md Step 5 scrubs per references/redaction-policy.md before the workspace write" ;;
  *)
    fail "SKILL.md Step 5 scrubs per references/redaction-policy.md before the workspace write" ;;
esac

policy_ref="$SKILL_DIR/references/redaction-policy.md"
if grep -qF '<PROJECT-n>' "$policy_ref" \
  && grep -qF '<BRANCH-n>' "$policy_ref" \
  && grep -qF 'issue or comment drafts' "$policy_ref" \
  && ! grep -qF 'Modify bundle copies only.' "$policy_ref"; then
  pass "references/redaction-policy.md covers project paths, branches, and issue or comment drafts"
else
  fail "references/redaction-policy.md covers project paths, branches, and issue or comment drafts"
fi

issues_ref="$SKILL_DIR/references/github-issues.md"
search_flat="$(awk '/^## Search/{on=1; next} /^## /{on=0} on{print}' "$issues_ref" | tr '\n' ' ' | tr -s ' ')"
if printf '%s\n' "$search_flat" | grep -qF 'never include paths, repository or project names' \
  && grep -qF 'searched: <generic symptom query terms — no paths or repo names>' "$SKILL_DIR/templates/issue.md"; then
  pass "issue search instructions and template searched: slot prohibit paths and repo/project names"
else
  fail "issue search instructions and template searched: slot prohibit paths and repo/project names"
fi

scrub_section="$(awk '/^## Scrub/{on=1; next} /^## /{on=0} on{print}' "$issues_ref")"
if printf '%s\n' "$scrub_section" | grep -qF 'references/redaction-policy.md'; then
  pass "references/github-issues.md Scrub section cites references/redaction-policy.md"
else
  fail "references/github-issues.md Scrub section cites references/redaction-policy.md"
fi
for section in File Comment; do
  section_prose="$(awk -v h="## $section" '$0 == h {on=1; next} /^## /{on=0} on{print}' "$issues_ref")"
  if printf '%s\n' "$section_prose" | grep -qF 'as described under Scrub'; then
    pass "references/github-issues.md $section section requires the scrub"
  else
    fail "references/github-issues.md $section section requires the scrub"
  fi
done

comment_flat="$(awk '/^## Comment/{on=1; next} /^## /{on=0} on{print}' "$issues_ref" | tr '\n' ' ' | tr -s ' ')"
if printf '%s\n' "$comment_flat" | grep -qF 'existing open issue' \
  && printf '%s\n' "$comment_flat" | grep -qF 'do not paste' \
  && printf '%s\n' "$comment_flat" | grep -qF "**Who's commenting:**" \
  && ! printf '%s\n' "$comment_flat" | grep -qF 'fill `templates/issue.md` as the comment body'; then
  pass "references/github-issues.md Comment section targets existing open issues with a compact comment layout"
else
  fail "references/github-issues.md Comment section targets existing open issues with a compact comment layout"
fi

echo
echo "Passed: $PASSES  Failed: $FAILURES"
[ "$FAILURES" -eq 0 ]
