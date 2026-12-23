#!/usr/bin/env node
// Validate Superpowers-style skill directories without third-party packages.
//
// Checks every SKILL.md for YAML frontmatter, required and spec-compliant
// name/description fields, the 20,000-byte compaction limit, duplicate skill
// names across roots, and relative Markdown links whose targets are missing.
// Style recommendations from writing-skills (descriptions starting with
// "Use when", staying under 500 characters) are warnings; pass --strict to
// make warnings fail the run as well.
//
// Usage:
//   node scripts/validate-skills.js [--strict] [--json] [root ...]
//
// Each root may be a skills directory (containing <skill>/SKILL.md) or one
// skill directory. With no roots, validates the repository's skills/ folder.

import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const DEFAULT_ROOT = path.resolve(SCRIPT_DIR, '..', 'skills');

const NAME_MAX = 64;
const DESCRIPTION_MAX = 1024;
const DESCRIPTION_RECOMMENDED = 500;
const SKILL_FILE_MAX_BYTES = 20000;

const USAGE = `Usage: node scripts/validate-skills.js [options] [root ...]

Validate SKILL.md frontmatter, size, name, description, and local links.

Arguments:
  root           Skills directory containing <skill>/SKILL.md, or an
                 individual skill directory. Defaults to the repository's
                 skills/ directory.

Options:
  --strict       Treat warnings as failures
  --json         Print a machine-readable JSON report
  -h, --help     Show this help

Exit codes:
  0  all skills are valid (warnings allowed unless --strict)
  1  one or more validation checks failed
  2  invalid usage or an unreadable root
`;

class UsageError extends Error {}

function parseArgs(argv) {
  let strict = false;
  let json = false;
  let help = false;
  const roots = [];
  let positionalOnly = false;

  for (const arg of argv) {
    if (positionalOnly) {
      roots.push(arg);
    } else if (arg === '--') {
      positionalOnly = true;
    } else if (arg === '--strict') {
      strict = true;
    } else if (arg === '--json') {
      json = true;
    } else if (arg === '-h' || arg === '--help') {
      help = true;
    } else if (arg.startsWith('-')) {
      throw new UsageError(`unknown option: ${arg}`);
    } else {
      roots.push(arg);
    }
  }

  return { strict, json, help, roots };
}

function isDirectory(target) {
  try {
    return fs.statSync(target).isDirectory();
  } catch {
    return false;
  }
}

function discoverSkills(rootArgs) {
  const roots = rootArgs.length > 0 ? rootArgs.map((root) => path.resolve(root)) : [DEFAULT_ROOT];
  const discovered = [];

  for (const root of roots) {
    if (!isDirectory(root)) {
      throw new UsageError(`root is not a directory: ${root}`);
    }

    if (fs.existsSync(path.join(root, 'SKILL.md'))) {
      discovered.push({
        dir: root,
        label: path.basename(root) || root,
        file: path.join(root, 'SKILL.md'),
      });
      continue;
    }

    const entries = fs.readdirSync(root, { withFileTypes: true })
      .filter((entry) => entry.isDirectory() && !entry.name.startsWith('.') && entry.name !== 'node_modules')
      .sort((a, b) => a.name.localeCompare(b.name, 'en'));

    if (entries.length === 0) {
      throw new UsageError(`no skill directories found in: ${root}`);
    }

    const parent = path.dirname(root);
    for (const entry of entries) {
      const dir = path.join(root, entry.name);
      discovered.push({
        dir,
        label: path.relative(parent, dir).split(path.sep).join('/'),
        file: path.join(dir, 'SKILL.md'),
      });
    }
  }

  return { roots, skills: discovered };
}

function stripIndent(lines) {
  const nonBlank = lines.filter((line) => line.trim() !== '');
  if (nonBlank.length === 0) return [];
  const indent = Math.min(...nonBlank.map((line) => /^[ \t]*/.exec(line)[0].length));
  return lines.map((line) => (line.trim() === '' ? '' : line.slice(indent)));
}

function parseBlockScalar(header, lines) {
  const style = header[0];
  const chomp = header.includes('-') ? 'strip' : header.includes('+') ? 'keep' : 'clip';
  const content = stripIndent(lines);
  let value;

  if (style === '|') {
    value = content.join('\n');
  } else {
    // Folded scalar: single newlines between non-blank lines become spaces;
    // blank lines remain paragraph breaks.
    value = '';
    let previousBlank = false;
    for (const line of content) {
      if (line === '') {
        value += '\n';
        previousBlank = true;
      } else {
        if (value !== '' && !previousBlank && !value.endsWith('\n')) value += ' ';
        value += line;
        previousBlank = false;
      }
    }
  }

  if (chomp === 'strip') return value.replace(/\n+$/, '');
  if (chomp === 'keep') return `${value}\n`;
  return value.replace(/\n*$/, '\n');
}

function isEscaped(value, index) {
  let backslashes = 0;
  for (let i = index - 1; i >= 0 && value[i] === '\\'; i -= 1) backslashes += 1;
  return backslashes % 2 === 1;
}

function parseScalar(raw) {
  const trimmed = raw.trim();
  if (trimmed.startsWith('"')) {
    if (
      trimmed.length < 2 ||
      !trimmed.endsWith('"') ||
      isEscaped(trimmed, trimmed.length - 1)
    ) {
      throw new Error('unterminated double-quoted value');
    }
    try {
      return JSON.parse(trimmed);
    } catch {
      return trimmed.slice(1, -1).replace(/\\"/g, '"').replace(/\\\\/g, '\\');
    }
  }
  if (trimmed.startsWith("'")) {
    if (trimmed.length < 2 || !trimmed.endsWith("'")) {
      throw new Error('unterminated single-quoted value');
    }
    return trimmed.slice(1, -1).replace(/''/g, "'");
  }
  return trimmed;
}

function parseFrontmatter(text) {
  const normalized = text.replace(/^\uFEFF/, '').replace(/\r\n?/g, '\n');
  const lines = normalized.split('\n');
  const errors = [];
  const data = Object.create(null);

  if (lines[0] !== '---') {
    return { data, body: normalized, errors: ['missing YAML frontmatter: first line must be ---'] };
  }

  let close = -1;
  for (let i = 1; i < lines.length; i += 1) {
    if (lines[i] === '---' || lines[i] === '...') {
      close = i;
      break;
    }
  }
  if (close === -1) {
    return { data, body: '', errors: ['unterminated YAML frontmatter: missing closing ---'] };
  }

  const keyPattern = /^([A-Za-z0-9_-]+):(?:[ \t]+(.*)|[ \t]*)$/;
  for (let i = 1; i < close; i += 1) {
    const line = lines[i];
    if (/^[ \t]*$/.test(line) || /^[ \t]*#/.test(line)) continue;

    const match = keyPattern.exec(line);
    if (!match) {
      errors.push(`invalid frontmatter line ${i + 1}: ${line}`);
      continue;
    }

    const key = match[1];
    const raw = (match[2] ?? '').trim();
    if (Object.prototype.hasOwnProperty.call(data, key)) {
      errors.push(`duplicate frontmatter key: ${key}`);
      continue;
    }

    let next = i + 1;
    const block = [];
    while (next < close && (/^[ \t]/.test(lines[next]) || /^[ \t]*$/.test(lines[next]))) {
      block.push(lines[next]);
      next += 1;
    }
    while (block.length > 0 && block[block.length - 1].trim() === '') block.pop();

    try {
      if (/^[|>](?:[+-]?\d*|\d*[+-]?)$/.test(raw)) {
        data[key] = parseBlockScalar(raw, block);
        i = next - 1;
      } else if (raw === '') {
        const content = stripIndent(block).filter((entry) => entry.trim() !== '');
        data[key] = content.join(' ');
        i = next - 1;
      } else if (block.length > 0) {
        const continuation = stripIndent(block).filter((entry) => entry.trim() !== '');
        data[key] = [parseScalar(raw), ...continuation].join(' ');
        i = next - 1;
      } else {
        data[key] = parseScalar(raw);
      }
    } catch (error) {
      errors.push(`invalid value for ${key}: ${error.message}`);
      i = next - 1;
    }
  }

  return { data, body: lines.slice(close + 1).join('\n'), errors };
}

function extractLocalLinks(body) {
  const links = [];
  let fence = null;

  for (const line of body.split('\n')) {
    const fenceMatch = /^[ \t]{0,3}(`{3,}|~{3,})/.exec(line);
    if (fenceMatch) {
      const marker = fenceMatch[1];
      if (fence === null) {
        fence = { char: marker[0], length: marker.length };
      } else if (marker[0] === fence.char && marker.length >= fence.length && /^[ \t]*$/.test(line.slice(fenceMatch[0].length))) {
        fence = null;
      }
      continue;
    }
    if (fence !== null) continue;

    // Ignore Markdown links shown as inline code.
    const withoutCode = line.replace(/(`+)(?!`)[\s\S]*?\1/g, '');
    const linkPattern = /!?\[[^\]]*\]\(\s*(<[^>]*>|[^)\s]+)(?:\s+["'][^"']*["'])?\s*\)/g;
    let match;
    while ((match = linkPattern.exec(withoutCode)) !== null) {
      let target = match[1].trim();
      if (target.startsWith('<') && target.endsWith('>')) target = target.slice(1, -1).trim();
      if (target === '' || target.startsWith('#') || target.startsWith('/')) continue;
      if (/^[A-Za-z][A-Za-z0-9+.-]*:/.test(target)) continue;
      links.push(target);
    }
  }

  return links;
}

function validateSkill(skill) {
  const result = {
    label: skill.label,
    file: skill.file,
    directory: path.basename(skill.dir),
    name: null,
    descriptionLength: 0,
    bytes: 0,
    errors: [],
    warnings: [],
  };

  let text;
  try {
    text = fs.readFileSync(skill.file, 'utf8');
    result.bytes = fs.statSync(skill.file).size;
  } catch {
    result.errors.push('missing or unreadable SKILL.md');
    return result;
  }

  if (result.bytes >= SKILL_FILE_MAX_BYTES) {
    result.errors.push(`SKILL.md is ${result.bytes} bytes (must be under ${SKILL_FILE_MAX_BYTES})`);
  }

  const { data, body, errors } = parseFrontmatter(text);
  result.errors.push(...errors);

  const name = typeof data.name === 'string' ? data.name.trim() : '';
  const description = typeof data.description === 'string' ? data.description.trim() : '';
  result.name = name || null;

  if (!name) {
    result.errors.push('frontmatter name is required');
  } else {
    if ([...name].length > NAME_MAX) {
      result.errors.push(`name is ${[...name].length} characters (max ${NAME_MAX})`);
    }
    if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(name)) {
      result.errors.push(`name "${name}" must be lowercase letters, digits, and single hyphens only`);
    }
    if (name !== path.basename(skill.dir)) {
      result.errors.push(`name "${name}" does not match directory "${path.basename(skill.dir)}"`);
    }
  }

  if (!description) {
    result.errors.push('frontmatter description is required');
  } else {
    result.descriptionLength = [...description].length;
    if (result.descriptionLength > DESCRIPTION_MAX) {
      result.errors.push(`description is ${result.descriptionLength} characters (max ${DESCRIPTION_MAX})`);
    }
    if (!/^use when\b/i.test(description)) {
      result.warnings.push('description does not start with "Use when"');
    }
    if (result.descriptionLength > DESCRIPTION_RECOMMENDED) {
      result.warnings.push(`description is ${result.descriptionLength} characters (recommended under ${DESCRIPTION_RECOMMENDED})`);
    }
  }

  const seenLinks = new Set();
  for (const target of extractLocalLinks(body)) {
    if (seenLinks.has(target)) continue;
    seenLinks.add(target);
    const targetPath = target.replace(/[?#].*$/, '');
    if (targetPath === '') continue;
    let decoded = targetPath;
    try {
      decoded = decodeURIComponent(targetPath);
    } catch {
      // Keep the raw target when percent-encoding is malformed.
    }
    const resolved = path.resolve(path.dirname(skill.file), decoded);
    if (!fs.existsSync(resolved)) {
      result.errors.push(`broken local link target "${target}"`);
    }
  }

  return result;
}

function main() {
  let options;
  try {
    options = parseArgs(process.argv.slice(2));
    if (options.help) {
      process.stdout.write(USAGE);
      return 0;
    }

    const { roots, skills } = discoverSkills(options.roots);
    const results = skills.map(validateSkill);

    const seenNames = new Map();
    for (const result of results) {
      if (!result.name) continue;
      if (seenNames.has(result.name)) {
        result.errors.push(`duplicate skill name "${result.name}" (also used by ${seenNames.get(result.name)})`);
      } else {
        seenNames.set(result.name, result.label);
      }
    }

    const errorCount = results.reduce((count, result) => count + result.errors.length, 0);
    const warningCount = results.reduce((count, result) => count + result.warnings.length, 0);
    const ok = errorCount === 0 && (!options.strict || warningCount === 0);
    const report = {
      ok,
      strict: options.strict,
      skillsChecked: results.length,
      errorCount,
      warningCount,
      roots,
      results,
    };

    if (options.json) {
      process.stdout.write(`${JSON.stringify(report, null, 2)}\n`);
    } else {
      process.stdout.write(`Validating ${results.length} skill(s) in ${roots.join(', ')}\n`);
      for (const result of results) {
        for (const error of result.errors) {
          process.stdout.write(`ERROR ${result.label}/SKILL.md: ${error}\n`);
        }
        for (const warning of result.warnings) {
          process.stdout.write(`WARN  ${result.label}/SKILL.md: ${warning}\n`);
        }
      }
      process.stdout.write(`\nChecked ${results.length} skill(s): ${errorCount} error(s), ${warningCount} warning(s)\n`);
    }

    return ok ? 0 : 1;
  } catch (error) {
    if (error instanceof UsageError) {
      process.stderr.write(`validate-skills: ${error.message}\n\n${USAGE}`);
      return 2;
    }
    process.stderr.write(`validate-skills: ${error.stack || error.message}\n`);
    return 2;
  }
}

process.exitCode = main();
