#!/usr/bin/env node
// Auda brand lint: scans CSS and HTML for the mechanical brand rules in SKILL.md.
// Usage: node brand-lint.mjs <file or dir> [...]   (dirs are scanned for .css, .html, .htm; tokens.css is skipped)
// Exit 0 = no errors (warnings may print), 1 = at least one error, 2 = bad input.
// It checks what a regex can check. Contrast still needs contrast-check.mjs; layout and judgement still need a read.
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, basename, extname } from "node:path";

const RULES = [
  // [id, level, test(line) -> message | null]
  ["font-weight", "error", (l) => {
    const m = /font-weight\s*:\s*(\d{3}|bold|bolder|lighter)/i.exec(l);
    if (!m) return null;
    const v = m[1].toLowerCase();
    if (v === "400" || v === "500" || v === "600") return null;
    return `font-weight ${m[1]}: only 400 (body), 500 (large titles) and 600 (small titles) (rule 8)`;
  }],
  ["typeface", "error", (l) => (/font(-family)?\s*:[^;]*\bFraunces\b/i.test(l) || /--font-diagram\b/.test(l)
    ? "Fraunces: Auda uses two typefaces, Geist and Platypi Italic; diagram labels are Platypi Italic (rule 8)" : null)],
  ["typeface-mono", "error", (l) => (/font(-family)?\s*:[^;]*(Geist Mono|var\(--font-mono\))/i.test(l)
    ? "Geist Mono: Auda uses two typefaces, Geist and Platypi Italic (rule 8)" : null)],
  ["letter-spacing", "error", (l) => {
    const m = /letter-spacing\s*:\s*([^;"}]+)/i.exec(l);
    if (!m) return null;
    return /^\s*(0|0px|0em|normal)\s*$/i.test(m[1]) ? null : `letter-spacing ${m[1].trim()}: tracking is 0 (rule 9)`;
  }],
  ["radius", "error", (l) => {
    const m = /border-radius\s*:\s*([^;"}]+)/i.exec(l);
    if (!m) return null;
    const v = m[1].trim();
    // 0, the radius token, and the line-end cap token (rounded ends that face dots) in any combination.
    if (v.split(/\s+/).every((t) => /^(0|0px|var\(--radius\)|var\(--line-cap\))$/i.test(t))) return null;
    if (v === "50%") return null; // allowed for circles in illustrations and swatches; reported by the "circle" warning
    return `border-radius ${v}: radius is 0; 8px only on container nodes of layered diagrams (rule 12)`;
  }],
  ["circle", "warning", (l) => (/border-radius\s*:\s*50%/i.test(l)
    ? "border-radius 50%: only dots and circles in illustrations, diagrams, badges and swatches; never a spinner or a radio (rule 12)" : null)],
  ["dotted", "error", (l) => (/border(-[a-z-]+)?(-style)?\s*:[^;]*\bdotted\b/i.test(l) || /outline(-style)?\s*:[^;]*\bdotted\b/i.test(l)
    ? "dotted border: use radial-gradient or SVG dots at the documented size and pitch (rule 12)" : null)],
  ["raw-spacing", "error", (l) => {
    // Every margin/padding/gap declaration on the line; var() and calc() are token arithmetic and pass.
    const bad = [];
    for (const m of l.matchAll(/(?<![\w-])(margin|padding|gap|row-gap|column-gap)(-[a-z-]+)?\s*:\s*([^;"}]+)/gi)) {
      const raw = m[3].replace(/var\([^)]*\)/g, "").replace(/calc\([^)]*\)/g, "");
      const units = raw.match(/-?\d*\.?\d+(px|rem|em)\b/g)?.filter((t) => !/^-?0(px|rem|em)$/.test(t));
      if (units?.length) bad.push(`${m[1]}${m[2] ?? ""} ${units.join(" ")}`);
    }
    return bad.length ? `${bad.join(", ")}: only --space-* tokens (rule 13)` : null;
  }],
  ["raw-type", "error", (l) => {
    const m = /\bfont-size\s*:\s*([^;"}]+)/i.exec(l);
    if (!m) return null;
    const v = m[1].trim();
    return /^(var\(--text-[a-z0-9-]+-size\)|inherit)$/.test(v) ? null : `font-size ${v}: use a --text-*-size token (rule 9)`;
  }],
  ["raw-line-height", "error", (l) => {
    const m = /\bline-height\s*:\s*([^;"}]+)/i.exec(l);
    if (!m) return null;
    const v = m[1].trim();
    return /^(var\(--text-[a-z0-9-]+-lh\)|inherit)$/.test(v) ? null : `line-height ${v}: use a --text-*-lh token (rule 9)`;
  }],
  ["raw-hex", "error", (l) => {
    const hits = l.replace(/url\([^)]*\)/g, "").match(/#[0-9a-f]{3,8}\b/gi);
    return hits ? `colour ${hits.join(" ")}: use a token from tokens.css (never retype hex)` : null;
  }],
  ["gradient", "warning", (l) => (/(linear|conic)-gradient\(/i.test(l)
    ? "gradient: allowed only as the solid-fill technique in corporate-id.md; never a visible colour gradient or shimmer (rule 14)" : null)],
  ["opacity-disabled", "warning", (l) => (/:disabled[^{]*\{[^}]*opacity\s*:/i.test(l) || /\[disabled\][^{]*\{[^}]*opacity\s*:/i.test(l)
    ? "opacity on a disabled state: use a dashed grey-5 border and a text-muted label (states.md)" : null)],
  ["google-fonts", "error", (l) => (/fonts\.(googleapis|gstatic)\.com/i.test(l)
    ? "Google Fonts link: self-host the faces (typography.md, \"Loading the faces\"; EU data residency)" : null)],
  ["text-transform", "warning", (l) => (/text-transform\s*:\s*uppercase/i.test(l)
    ? "uppercase: headings and labels are sentence case (rule 9)" : null)],
];

const EXTS = new Set([".css", ".html", ".htm"]);

function collect(path, out) {
  let st;
  try { st = statSync(path); } catch { console.error(`not found: ${path}`); process.exit(2); }
  if (st.isDirectory()) {
    for (const name of readdirSync(path)) {
      if (name === "node_modules" || name.startsWith(".")) continue;
      collect(join(path, name), out);
    }
  } else if (EXTS.has(extname(path).toLowerCase()) && basename(path) !== "tokens.css") {
    out.push(path);
  }
  return out;
}

function lint(file) {
  const findings = [];
  const lines = readFileSync(file, "utf8").split("\n");
  let inComment = false;
  lines.forEach((raw, i) => {
    let line = raw;
    // Drop CSS comments (single- and multi-line) so rule text in comments is not reported.
    if (inComment) {
      const end = line.indexOf("*/");
      if (end === -1) return;
      line = line.slice(end + 2);
      inComment = false;
    }
    line = line.replace(/\/\*.*?\*\//g, "");
    const start = line.indexOf("/*");
    if (start !== -1) { line = line.slice(0, start); inComment = true; }
    for (const [id, level, test] of RULES) {
      const msg = test(line);
      if (msg) findings.push({ file, line: i + 1, id, level, msg });
    }
  });
  return findings;
}

const args = process.argv.slice(2);
if (args.length === 0 || args.includes("--help")) {
  console.error("usage: node brand-lint.mjs <file or dir> [...]");
  process.exit(2);
}

const files = args.flatMap((a) => collect(a, []));
const findings = files.flatMap(lint);
for (const f of findings) console.log(`${f.file}:${f.line}  ${f.level}  ${f.id}  ${f.msg}`);
const errors = findings.filter((f) => f.level === "error").length;
const warnings = findings.length - errors;
console.log(`${files.length} file(s), ${errors} error(s), ${warnings} warning(s)`);
console.log(`verdict: ${errors ? "FAIL" : "PASS"}`);
process.exit(errors ? 1 : 0);
