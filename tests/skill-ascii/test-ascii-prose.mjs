#!/usr/bin/env node
// Fails when the prose in any skill's SKILL.md body contains a non-ASCII
// character. Some tokenizers spend many tokens on a single emoji or symbol,
// so skill prose sticks to ASCII. Two things are exempt:
//   - YAML frontmatter, which harnesses parse for skill discovery.
//   - Code spans and fenced blocks. Templates, ledger lines and other strings
//     an agent must reproduce exactly keep their original characters.
// Files next to SKILL.md (references, prompts, scripts) are not checked.
//
// Usage: node tests/skill-ascii/test-ascii-prose.mjs
import { readdirSync, readFileSync, existsSync } from "node:fs";
import { dirname, join, relative } from "node:path";
import { fileURLToPath } from "node:url";

const repoRoot = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const skillsDir = join(repoRoot, "skills");
const allowed = /[\t\n\x20-\x7E]/g;
const frontmatter = /^---\n[\s\S]*?\n---\n/;
const fence = /^[ \t]*(`{3,})[^\n]*\n[\s\S]*?^[ \t]*\1[ \t]*$/gm;
const codeSpan = /(?<!`)(`+)(?!`)[^\n]*?[^`\n]\1(?!`)/g;
const blankOut = (code) => code.replace(/[^\n]/g, " ");

let failed = false;
const fail = (message) => {
  console.error(`FAIL: ${message}`);
  failed = true;
};

const skillFiles = readdirSync(skillsDir)
  .map((name) => join(skillsDir, name, "SKILL.md"))
  .filter(existsSync);
if (skillFiles.length === 0) fail("no SKILL.md files found under skills/");

for (const file of skillFiles) {
  const name = relative(repoRoot, file);
  const text = readFileSync(file, "utf8");
  const header = text.match(frontmatter)?.[0];
  if (!header) {
    fail(`${name} has no YAML frontmatter`);
    continue;
  }
  const body = text.slice(header.length).replace(fence, blankOut).replace(codeSpan, blankOut);
  if (body.trim() === "") fail(`${name} has an empty body`);

  const firstBodyLine = header.split("\n").length;
  const badLines = body
    .split("\n")
    .map((line, i) => ({ number: firstBodyLine + i, rest: line.replace(allowed, "") }))
    .filter(({ rest }) => rest !== "");
  if (badLines.length > 0) {
    const { number, rest } = badLines[0];
    const codePoints = [...rest].slice(0, 5).map((c) => `U+${c.codePointAt(0).toString(16).toUpperCase()}`);
    fail(`${name}: ${badLines.length} lines with non-ASCII prose, first at line ${number}: ${codePoints.join(" ")}`);
  }
}

if (failed) process.exit(1);
console.log(`PASS: ${skillFiles.length} SKILL.md bodies have ASCII-only prose`);
