import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

const TEST_DIR = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(TEST_DIR, '..', '..');
const SCRIPT = path.join(REPO_ROOT, 'scripts', 'validate-skills.js');

function runValidator(args, options = {}) {
  return spawnSync(process.execPath, [SCRIPT, ...args], {
    encoding: 'utf8',
    cwd: options.cwd || REPO_ROOT,
  });
}

function makeWorkspace(t) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'superpowers-skill-validator-'));
  t.after(() => fs.rmSync(root, { recursive: true, force: true }));
  return root;
}

function addSkill(root, dirName, content) {
  const dir = path.join(root, 'skills', dirName);
  fs.mkdirSync(dir, { recursive: true });
  fs.writeFileSync(path.join(dir, 'SKILL.md'), content);
  return dir;
}

function skillText(name, description = `Use when testing ${name}`, body = '# Skill\n') {
  return `---\nname: ${name}\ndescription: ${description}\n---\n\n${body}`;
}

function parseReport(result) {
  assert.equal(result.stderr, '', `unexpected stderr: ${result.stderr}`);
  return JSON.parse(result.stdout);
}

test('repository skills validate with zero errors', () => {
  const result = runValidator(['--json']);
  const report = parseReport(result);
  assert.equal(result.status, 0);
  assert.equal(report.ok, true);
  assert.equal(report.skillsChecked, 15);
  assert.equal(report.errorCount, 0);
  const names = report.results.map((entry) => entry.name);
  assert.ok(names.includes('using-superpowers'));
  assert.ok(names.includes('writing-skills'));
});

test('valid skills with quoted, folded, literal, CRLF, and BOM frontmatter pass', (t) => {
  const root = makeWorkspace(t);
  addSkill(root, 'alpha-skill', [
    '---',
    "name: 'alpha-skill'",
    'description: >-',
    '  Use when handling',
    '  folded descriptions',
    '---',
    '',
    '# Alpha',
    '',
  ].join('\n'));
  addSkill(root, 'beta-skill', [
    '---',
    'name: beta-skill',
    'description: "Use when quoted: with a colon and \\"quotes\\""',
    '---',
    '',
    '# Beta',
    '',
  ].join('\n'));
  addSkill(root, 'gamma-skill', '\uFEFF' + [
    '---',
    'name: gamma-skill',
    'description: |-',
    '  Use when a literal block',
    '  keeps its line break',
    '---',
    '',
    '# Gamma',
    '',
  ].join('\r\n'));

  const result = runValidator(['--json', path.join(root, 'skills')]);
  const report = parseReport(result);
  assert.equal(result.status, 0);
  assert.equal(report.ok, true);
  assert.equal(report.errorCount, 0);
  assert.equal(report.warningCount, 0);
  assert.deepEqual(report.results.map((entry) => entry.name).sort(), ['alpha-skill', 'beta-skill', 'gamma-skill']);
  const alpha = report.results.find((entry) => entry.name === 'alpha-skill');
  assert.equal(alpha.descriptionLength, 'Use when handling folded descriptions'.length);
  const beta = report.results.find((entry) => entry.name === 'beta-skill');
  assert.ok(beta.descriptionLength > 0);
});

test('invalid names, directory mismatches, and length limits are errors', (t) => {
  const root = makeWorkspace(t);
  addSkill(root, 'Bad_Name', skillText('Bad_Name'));
  addSkill(root, 'wrong-dir', skillText('other-name'));
  addSkill(root, 'bad--name', skillText('bad--name'));
  const longName = 'a'.repeat(65);
  addSkill(root, longName, skillText(longName));

  const result = runValidator(['--json', path.join(root, 'skills')]);
  const report = parseReport(result);
  assert.equal(result.status, 1);
  assert.equal(report.ok, false);

  const byDir = Object.fromEntries(report.results.map((entry) => [entry.directory, entry.errors.join('\n')]));
  assert.match(byDir.Bad_Name, /must be lowercase letters, digits, and single hyphens only/);
  assert.match(byDir['wrong-dir'], /does not match directory "wrong-dir"/);
  assert.match(byDir['bad--name'], /single hyphens only/);
  assert.match(byDir[longName], /name is 65 characters \(max 64\)/);
});

test('missing or malformed frontmatter, missing fields, and duplicates fail', (t) => {
  const root = makeWorkspace(t);
  addSkill(root, 'no-frontmatter', '# No frontmatter\n');
  addSkill(root, 'unterminated', '---\nname: unterminated\ndescription: Use when broken\n');
  addSkill(root, 'missing-description', '---\nname: missing-description\n---\n\n# Missing\n');
  addSkill(root, 'duplicate-key', '---\nname: duplicate-key\nname: duplicate-key\ndescription: Use when duplicate keys\n---\n');
  addSkill(root, 'first-copy', skillText('shared-skill'));
  addSkill(root, 'second-copy', skillText('shared-skill'));

  const result = runValidator(['--json', path.join(root, 'skills')]);
  const report = parseReport(result);
  assert.equal(result.status, 1);
  const byDir = Object.fromEntries(report.results.map((entry) => [entry.directory, entry.errors.join('\n')]));
  assert.match(byDir['no-frontmatter'], /missing YAML frontmatter/);
  assert.match(byDir.unterminated, /unterminated YAML frontmatter/);
  assert.match(byDir['missing-description'], /frontmatter description is required/);
  assert.match(byDir['duplicate-key'], /duplicate frontmatter key: name/);
  assert.match(byDir['second-copy'], /duplicate skill name "shared-skill" \(also used by skills\/first-copy\)/);
});

test('size ceiling and description limits are enforced, with style warnings under --strict', (t) => {
  const root = makeWorkspace(t);
  addSkill(root, 'too-long-description', skillText('too-long-description', `Use when ${'x'.repeat(1030)}`));
  addSkill(root, 'too-big', skillText('too-big', 'Use when testing size', `${'x'.repeat(20000)}\n`));
  addSkill(root, 'soft-warning', skillText('soft-warning', `Use when ${'y'.repeat(510)}`));
  addSkill(root, 'bad-opener', skillText('bad-opener', 'Helps with tests'));

  const normal = runValidator(['--json', path.join(root, 'skills')]);
  const normalReport = parseReport(normal);
  assert.equal(normal.status, 1);
  const byDir = Object.fromEntries(normalReport.results.map((entry) => [entry.directory, entry]));
  assert.match(byDir['too-long-description'].errors.join('\n'), /description is 1039 characters \(max 1024\)/);
  assert.match(byDir['too-big'].errors.join('\n'), /must be under 20000/);
  assert.deepEqual(byDir['soft-warning'].errors, []);
  assert.match(byDir['soft-warning'].warnings.join('\n'), /recommended under 500/);
  assert.deepEqual(byDir['bad-opener'].errors, []);
  assert.match(byDir['bad-opener'].warnings.join('\n'), /does not start with "Use when"/);

  const softRoot = makeWorkspace(t);
  addSkill(softRoot, 'soft-warning', skillText('soft-warning', `Use when ${'y'.repeat(510)}`));
  const nonStrict = runValidator([path.join(softRoot, 'skills')]);
  assert.equal(nonStrict.status, 0);
  assert.match(nonStrict.stdout, /WARN .*soft-warning/);
  assert.match(nonStrict.stdout, /0 error\(s\), 1 warning\(s\)/);

  const strict = runValidator(['--strict', path.join(softRoot, 'skills')]);
  assert.equal(strict.status, 1);
});

test('local links are checked while external, anchor, fenced, and inline-code targets are skipped', (t) => {
  const root = makeWorkspace(t);
  const body = [
    '# Links',
    '',
    '[guide](references/guide.md)',
    '[guide anchor](references/guide.md#section)',
    '[other skill](../other-skill/SKILL.md)',
    '[external](https://example.com/missing.md)',
    '[mail](mailto:test@example.com)',
    '[anchor](#local-section)',
    '![diagram](diagrams/flow.svg)',
    '',
    '```markdown',
    '[fenced](references/not-checked.md)',
    '```',
    '',
    'Inline `[code](references/not-checked-either.md)` is ignored.',
    '',
  ].join('\n');
  addSkill(root, 'linker', skillText('linker', 'Use when checking links', body));
  addSkill(root, 'other-skill', skillText('other-skill', 'Use when linked to'));
  const linkerDir = path.join(root, 'skills', 'linker');
  fs.mkdirSync(path.join(linkerDir, 'references'), { recursive: true });
  fs.mkdirSync(path.join(linkerDir, 'diagrams'), { recursive: true });
  fs.writeFileSync(path.join(linkerDir, 'references', 'guide.md'), '# Guide\n');
  fs.writeFileSync(path.join(linkerDir, 'diagrams', 'flow.svg'), '<svg/>\n');

  const valid = runValidator(['--json', path.join(root, 'skills')]);
  assert.equal(valid.status, 0, parseReport(valid).results.flatMap((entry) => entry.errors).join('\n'));

  fs.rmSync(path.join(linkerDir, 'references', 'guide.md'));
  const broken = runValidator(['--json', path.join(root, 'skills')]);
  const brokenReport = parseReport(broken);
  assert.equal(broken.status, 1);
  const linker = brokenReport.results.find((entry) => entry.name === 'linker');
  assert.match(linker.errors.join('\n'), /broken local link target "references\/guide\.md"/);
  assert.doesNotMatch(linker.errors.join('\n'), /not-checked|other-skill|diagrams/);
});

test('JSON report and human output describe the same failures', (t) => {
  const root = makeWorkspace(t);
  addSkill(root, 'good-skill', skillText('good-skill'));
  addSkill(root, 'bad-skill', '---\nname: bad-skill\n---\n');

  const jsonResult = runValidator(['--json', path.join(root, 'skills')]);
  const report = parseReport(jsonResult);
  assert.equal(jsonResult.status, 1);
  assert.equal(report.ok, false);
  assert.equal(report.skillsChecked, 2);
  assert.equal(report.errorCount, 1);
  assert.equal(report.results.find((entry) => entry.name === 'bad-skill').errors[0], 'frontmatter description is required');

  const humanResult = runValidator([path.join(root, 'skills')]);
  assert.equal(humanResult.status, 1);
  assert.match(humanResult.stdout, /ERROR .*bad-skill\/SKILL\.md: frontmatter description is required/);
  assert.match(humanResult.stdout, /Checked 2 skill\(s\): 1 error\(s\), 0 warning\(s\)/);
});

test('help, single-skill roots, and usage errors behave as documented', (t) => {
  const help = runValidator(['--help']);
  assert.equal(help.status, 0);
  assert.match(help.stdout, /^Usage: node scripts\/validate-skills\.js/);

  const root = makeWorkspace(t);
  const single = addSkill(root, 'solo-skill', skillText('solo-skill'));
  const singleJson = parseReport(runValidator(['--json', single]));
  assert.equal(singleJson.ok, true);
  assert.equal(singleJson.results[0].name, 'solo-skill');

  const unknown = runValidator(['--bogus']);
  assert.equal(unknown.status, 2);
  assert.match(unknown.stderr, /unknown option: --bogus/);

  const missing = runValidator([path.join(root, 'does-not-exist')]);
  assert.equal(missing.status, 2);
  assert.match(missing.stderr, /root is not a directory/);

  const emptyDir = path.join(root, 'empty-skills');
  fs.mkdirSync(emptyDir);
  const empty = runValidator([emptyDir]);
  assert.equal(empty.status, 2);
  assert.match(empty.stderr, /no skill directories found/);
});

test('unterminated quoted scalars and invalid description values are reported cleanly', (t) => {
  const root = makeWorkspace(t);
  addSkill(root, 'bad-quote', '---\nname: bad-quote\ndescription: "Use when unterminated\\"\n---\n');
  addSkill(root, 'bad-single', "---\nname: bad-single\ndescription: 'Use when unterminated\n---\n");
  addSkill(root, 'bad-line', '---\nname: bad-line\ndescription: Use when valid\nnot a key value line\n---\n');

  const result = runValidator(['--json', path.join(root, 'skills')]);
  const report = parseReport(result);
  assert.equal(result.status, 1);
  const byDir = Object.fromEntries(report.results.map((entry) => [entry.directory, entry.errors.join('\n')]));
  assert.match(byDir['bad-quote'], /invalid value for description: unterminated double-quoted value/);
  assert.match(byDir['bad-single'], /invalid value for description: unterminated single-quoted value/);
  assert.match(byDir['bad-line'], /invalid frontmatter line 4/);
});
