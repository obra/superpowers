#!/usr/bin/env bash
# Skill markdown must keep its blocks apart (#2780).
#
# A label line (bold lead-in) directly under another label line, and a list
# item directly under a paragraph line, both need a blank line above them.
# Without it a renderer joins them: GitHub folds back-to-back label lines into
# one paragraph, and Python-Markdown folds the list into the paragraph above.
# Both lose the structure the file is trying to show.
#
# Usage: tests/skill-markdown/test-markdown-blocks.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

python3 - "$REPO_ROOT" <<'PY'
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1])

LABEL = re.compile(r"^\*\*[^*]+\*\*")
LIST = re.compile(r"^\s*([-*+]|\d+[.)])\s")
BLOCK_STOP = re.compile(r"^(#|>|\||<|```|~~~|    |\t)")

passed = 0
failed = 0


def check(ok, label, detail=""):
    global passed, failed
    if ok:
        passed += 1
        print(f"  [PASS] {label}")
    else:
        failed += 1
        print(f"  [FAIL] {label}{(': ' + detail) if detail else ''}")


def defects(text):
    """Lines a renderer would join onto the block above them.

    Only a paragraph block that is followed by a label line or a list item is a
    defect. A continuing list block is left alone: an item after a wrapped
    item's prose is already a new item, and a blank line there would turn a
    tight list loose.
    """
    hits = []
    fence = None
    in_block = False
    block_is_list = False
    prev = ""
    for line in text.splitlines():
        s = line.strip()
        m = re.match(r"^\s*(```+|~~~+)", line)
        if m:
            tok = m.group(1)
            if fence is None:
                fence = tok
            elif s.startswith(fence):
                fence = None
            in_block = False
            prev = s
            continue
        if fence is None:
            if not s or BLOCK_STOP.match(s):
                in_block, block_is_list, prev = False, False, s
                continue
            if not in_block:
                in_block = True
                block_is_list = bool(LIST.match(s))
            elif not block_is_list and (
                (LABEL.match(s) and LABEL.match(prev))
                or (LIST.match(s) and not LIST.match(prev))
            ):
                hits.append(s)
        prev = s
    return hits


# The shape from the issue: a label line, body text, then a list.
BUGGY = """**Related failures:** Fixing one might fix others
**Need full context:** Understanding requires seeing entire system

Some body text that introduces the list.
- first item
- second item
"""
FIXED = """**Related failures:** Fixing one might fix others

**Need full context:** Understanding requires seeing entire system

Some body text that introduces the list.

- first item
- second item
"""

check(len(defects(BUGGY)) == 2, "detector flags the reported shape", f"got {defects(BUGGY)}")
check(defects(FIXED) == [], "detector accepts the separated shape", f"got {defects(FIXED)}")

TIGHT_LIST = """- **A test step:** the test's name and its assertions, as code, with the
  spec's exact values in them.
- **A code step:** the exact signature, the file it lives in.
"""
check(defects(TIGHT_LIST) == [], "detector leaves a wrapped list item alone",
      f"got {defects(TIGHT_LIST)}")

try:
    import markdown
except ImportError:
    print("  [SKIP] rendered-output check (python markdown package not installed)")
else:
    buggy_html = markdown.markdown(BUGGY)
    fixed_html = markdown.markdown(FIXED)
    check(
        "<ul>" not in buggy_html
        and buggy_html.count("<p>") == 2
        and "\n<strong>Need full context:</strong>" in buggy_html,
        "reported shape renders joined",
        buggy_html,
    )
    check(
        "<ul>" in fixed_html
        and fixed_html.count("<p>") == 3
        and "<strong>Related failures:</strong>" in fixed_html,
        "separated shape renders as three blocks plus a list",
        fixed_html,
    )

skill_files = sorted((ROOT / "skills").rglob("*.md"))
bad = [(p.relative_to(ROOT), defects(p.read_text(encoding="utf-8"))) for p in skill_files]
bad = [(p, h) for p, h in bad if h]
for path, hits in bad:
    print(f"  [FAIL] {path}: {len(hits)} joined line(s)")
    for h in hits[:5]:
        print(f"         {h[:80]}")
check(not bad, f"{len(skill_files)} skill markdown files keep blocks apart",
      f"{sum(len(h) for _, h in bad)} joined lines in {len(bad)} files")

print(f"\n{passed} passed, {failed} failed")
sys.exit(1 if failed else 0)
PY
