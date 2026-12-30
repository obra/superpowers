#!/usr/bin/env bash
# Validate the native Antigravity plugin: the Marketplace manifest, the skill
# description agy relies on to bootstrap using-superpowers, and the repo layout
# agy depends on. CI-safe; when `agy` is on PATH, also runs `agy plugin validate`.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo "test-plugin-manifest: checking Antigravity plugin"

python3 - "$REPO_ROOT" <<'PY'
import json
import re
import shutil
import struct
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1])

def fail(message):
    raise SystemExit(f"FAIL: {message}")

manifest_path = root / ".antigravity-plugin" / "plugin.json"
if not manifest_path.is_file():
    fail(f"manifest missing at {manifest_path}")
manifest = json.loads(manifest_path.read_text(encoding="utf-8"))

# --- Marketplace-required fields -------------------------------------------
for field in ["name", "description", "displayName", "logo",
              "suggestedPrompts", "version", "author"]:
    if not manifest.get(field):
        fail(f"manifest field {field!r} is missing or empty")

if manifest["name"] != "superpowers":
    fail(f"name must be 'superpowers', got {manifest['name']!r}")
if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", manifest["name"]):
    fail("name is not kebab-case")

description_length = len(manifest["description"])
# The guide recommends 120-160 characters for Marketplace cards; we use a
# shorter tagline by choice, so enforce only the upper bound.
if description_length > 160:
    fail(f"description is {description_length} characters; Marketplace cards fit at most 160")

prompts = manifest["suggestedPrompts"]
if not isinstance(prompts, list) or not 1 <= len(prompts) <= 3:
    fail("suggestedPrompts must be a list of 1-3 prompts")
if not all(isinstance(p, str) and p.strip() for p in prompts):
    fail("suggestedPrompts entries must be non-empty strings")

claude_manifest = json.loads(
    (root / ".claude-plugin" / "plugin.json").read_text(encoding="utf-8"))
if manifest["version"] != claude_manifest["version"]:
    fail(f"version {manifest['version']!r} != .claude-plugin version "
         f"{claude_manifest['version']!r}")
if manifest["author"] != claude_manifest["author"]:
    fail("author does not match .claude-plugin/plugin.json")

# --- Logo ------------------------------------------------------------------
logo = root / manifest["logo"]
if not logo.is_file():
    fail(f"logo {manifest['logo']!r} does not exist")
header = logo.read_bytes()[:26]
if header[:8] != b"\x89PNG\r\n\x1a\n":
    fail("logo is not a PNG")
width, height = struct.unpack(">II", header[16:24])
if width != height or width < 128:
    fail(f"logo must be square and at least 128x128, got {width}x{height}")

# --- Version bumps ---------------------------------------------------------
version_config = json.loads((root / ".version-bump.json").read_text(encoding="utf-8"))
if not any(entry.get("path") == ".antigravity-plugin/plugin.json"
           and entry.get("field") == "version"
           for entry in version_config.get("files", [])):
    fail(".version-bump.json does not register .antigravity-plugin/plugin.json")

# --- Bootstrap: agy lists each skill's description, and using-superpowers'
# description is what gets the model to load it at the start of a session.
skill_md = (root / "skills" / "using-superpowers" / "SKILL.md").read_text(encoding="utf-8")
frontmatter = re.match(r"---\n(.*?)\n---\n", skill_md, re.DOTALL)
description = frontmatter and re.search(r"^description:(.*)$", frontmatter.group(1), re.MULTILINE)
if not description or "Use when starting any conversation" not in description.group(1):
    fail("using-superpowers description no longer says 'Use when starting any "
         "conversation'; Antigravity relies on it to bootstrap")

# --- Layout agy depends on -------------------------------------------------
# A root plugin.json would be read instead of .antigravity-plugin/plugin.json,
# and Cursor loads any rules/*.md shipped in a plugin.
# The root hooks.json is the Antigravity SessionStart bootstrap (agy 1.5.16+).
for stray in ["plugin.json", "rules"]:
    if (root / stray).exists():
        fail(f"root {stray} must not exist")

# --- Root hooks.json (Antigravity SessionStart bootstrap) --------------------
# agy 1.5.16+ reads hooks.json from the plugin root and supports SessionStart.
hooks_json = root / "hooks.json"
if not hooks_json.is_file():
    fail("root hooks.json missing; Antigravity SessionStart bootstrap requires it")
hooks = json.loads(hooks_json.read_text(encoding="utf-8"))
# Antigravity native format: named top-level hooks with SessionStart list
if "superpowers-session-start" not in hooks:
    fail("hooks.json missing 'superpowers-session-start' hook")
session_start = hooks["superpowers-session-start"].get("SessionStart")
if not isinstance(session_start, list) or len(session_start) != 1:
    fail("hooks.json 'superpowers-session-start'.SessionStart must be a single-element list")
handler = session_start[0]
if handler.get("type") != "command":
    fail("hooks.json SessionStart handler type must be 'command'")
command = handler.get("command")
if command != "./hooks/run-hook.cmd session-start":
    fail(f"hooks.json SessionStart command must be './hooks/run-hook.cmd session-start', got {command!r}")

if shutil.which("agy"):
    result = subprocess.run(["agy", "plugin", "validate", str(root), "--json"],
                            stdout=subprocess.PIPE, text=True)
    if result.returncode:
        fail(f"agy plugin validate failed: {result.stdout}")
    found = json.loads(result.stdout)["components"]["skills"]
    expected = len(list((root / "skills").glob("*/SKILL.md")))
    if found != expected:
        fail(f"agy found {found} of {expected} skills")
else:
    print("SKIP: agy not on PATH; not running agy plugin validate")
PY

echo "PASS: Antigravity plugin manifest and layout valid"
