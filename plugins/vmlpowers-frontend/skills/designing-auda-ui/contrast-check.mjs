#!/usr/bin/env node
// Auda contrast checker. Usage:
//   node contrast-check.mjs <fg> <bg> [--size <px|type-token>] [--ui] [--focus]
//   node contrast-check.mjs --all
import { readFileSync, realpathSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const base = [
  { fg: 'ink', bg: 'surface', ref: 16.9, expect: 'small' },
  { fg: 'grey-2', bg: 'surface', ref: 12.1, expect: 'small' },
  { fg: 'text-muted', bg: 'surface', ref: 5.6, expect: 'small' },
  { fg: 'text-muted', bg: 'surface-subtle', ref: 5.0, expect: 'small' },
  { fg: 'grey-3', bg: 'surface', ref: 8.2, expect: 'small' },
  { fg: 'grey-5', bg: 'surface', ref: 3.9, expect: 'fail' },
  { fg: 'grey-6', bg: 'surface', ref: 2.1, expect: 'fail' },
  { fg: 'blue-7', bg: 'blue-3', ref: 4.18, expect: 'large' },
  { fg: 'grey-8', bg: 'blue-3', ref: 4.7, expect: 'small' },
  { fg: 'ink', bg: 'green-7', ref: 13.6, expect: 'small' },
  { fg: 'ink', bg: 'blue-3', ref: 3.2, expect: 'fail' },
];

// Per hue step: [ink on it, white on it, ink expect, white expect]. The white-on-it ratios are printed on
// the palette page of the guidelines 1.0 (p. 16); the ink-on-it ratios come from the earlier manual v2.
const stepRows = {
  2: [2.0, 8.5, 'fail', 'small'],
  3: [3.2, 5.2, 'fail', 'small'],
  4: [4.6, 3.7, 'fail', 'large'],
  5: [6.8, 2.5, 'small', 'fail'],
  6: [9.9, 1.7, 'small', 'fail'],
  8: [15.3, 1.1, 'small', 'fail'],
};
// Per-hue deviations in the printed ink numbers.
const inkOverride = {
  yellow: { 3: 3.3, 6: 10.0 },
  green: { 5: 6.7, 6: 10.0 },
  blue: { 8: 15.4 },
};

const hueSteps = [];
for (const h of ['blue', 'green', 'yellow', 'red']) {
  for (const [s, [ink, white, inkExp, whiteExp]] of Object.entries(stepRows)) {
    const o = inkOverride[h]?.[s];
    hueSteps.push({ fg: 'ink', bg: `${h}-${s}`, ref: o ?? ink, expect: inkExp });
    hueSteps.push({ fg: 'surface', bg: `${h}-${s}`, ref: white, expect: whiteExp });
  }
}

export const PAIRS = [...base, ...hueSteps];

function runAll() {
  let bad = 0;
  for (const p of PAIRS) {
    const r = verdict(p.fg, p.bg, {});
    const got = r.small && r.halves ? 'small' : r.large && r.halves ? 'large' : 'fail';
    const ok = got === p.expect && Math.abs(r.ratio - p.ref) <= 0.05;
    if (!ok) bad++;
    console.log(`${ok ? 'ok  ' : 'FAIL'} ${p.fg} on ${p.bg}: computed ${r.ratio.toFixed(2)} reference ${p.ref} expect ${p.expect} got ${got}`);
  }
  console.log(`${PAIRS.length - bad}/${PAIRS.length} ok`);
  return bad ? 1 : 0;
}

const tokensText = () => readFileSync(new URL('./tokens.css', import.meta.url), 'utf8');

// Custom property name (no leading dashes) -> raw value text.
function rawTokens(css) {
  const m = new Map();
  for (const [, k, v] of css.matchAll(/--([\w-]+)\s*:\s*([^;]+);/g)) m.set(k, v.trim());
  return m;
}

// Name -> hex, resolving var() alias chains. Non-colour tokens are skipped.
export function parseTokens(css) {
  const raw = rawTokens(css);
  const out = new Map();
  for (const name of raw.keys()) {
    let v = raw.get(name);
    const seen = new Set([name]);
    for (let m; (m = /^var\(--([\w-]+)\)$/.exec(v)); ) {
      if (seen.has(m[1]) || !raw.has(m[1])) { v = null; break; }
      seen.add(m[1]);
      v = raw.get(m[1]);
    }
    if (v && /^#[0-9a-fA-F]{6}$/.test(v)) out.set(name, v.toUpperCase());
  }
  return out;
}

// Follows aliases to a ramp token like grey-1; null for off-ramp names.
export function stepOf(name, css = tokensText()) {
  const raw = rawTokens(css);
  let n = name;
  for (let i = 0; i < 10 && raw.has(n); i++) {
    const m = /^(grey|blue|green|yellow|red)-(\d)$/.exec(n);
    if (m) return { ramp: m[1], step: Number(m[2]) };
    const a = /^var\(--([\w-]+)\)$/.exec(raw.get(n));
    if (!a) return null;
    n = a[1];
  }
  return null;
}

function luminance(hex) {
  const c = [1, 3, 5].map((i) => {
    const v = parseInt(hex.slice(i, i + 2), 16) / 255;
    return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}

export function ratio(a, b) {
  const [x, y] = [luminance(a), luminance(b)].sort((p, q) => q - p);
  return (x + 0.05) / (y + 0.05);
}

class InputError extends Error {}

function resolve(input, tokens, css) {
  if (/^#[0-9a-fA-F]{6}$/.test(input)) return { name: input, hex: input.toUpperCase(), step: null, isHex: true };
  if (input.startsWith('#')) throw new InputError(`bad hex: ${input}`);
  const hex = tokens.get(input);
  if (!hex) throw new InputError(`unknown token: ${input}`);
  return { name: input, hex, step: stepOf(input, css), isHex: false };
}

const half = (s) => (s.step <= 4 ? 'dark' : 'light');

// Core decision. fg/bg are token names or hex. size is px; ui picks the 3:1 non-text rule.
export function verdict(fg, bg, { size = 0, ui = false, focus = false } = {}, css = tokensText()) {
  const tokens = parseTokens(css);
  const f = resolve(fg, tokens, css);
  const b = resolve(bg, tokens, css);
  const r = ratio(f.hex, b.hex);
  const checked = !!(f.step && b.step);
  // A named colour token with no ramp step is never text or focus.
  const offRamp = [f, b].some((s) => !s.isHex && !s.step);
  const halves = checked ? half(f.step) !== half(b.step) : !offRamp;
  const floored = Math.floor(r * 100) / 100;
  const small = halves && r >= 4.5;
  const large = halves && r >= 3;
  const uiPass = r >= 3;
  const focusPass = halves && r >= 3;
  const isLarge = size >= 24;
  const pass = focus ? focusPass : ui ? uiPass : isLarge ? large : small;
  return { ratio: r, floored, halves, checked, offRamp, f, b, small, large, ui: uiPass, focus: focusPass, pass };
}

function sizeOf(arg, css) {
  if (/^\d+(\.\d+)?$/.test(arg)) return Number(arg);
  const v = rawTokens(css).get(`text-${arg}-size`);
  const m = v && /^clamp\(\s*([\d.]+)px/.exec(v);
  if (!m) throw new InputError(`unknown size: ${arg}`);
  return Number(m[1]);
}

function runPair(argv) {
  const pos = [];
  let sizeArg = null, ui = false, focus = false;
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === '--size') sizeArg = argv[++i];
    else if (argv[i] === '--ui') ui = true;
    else if (argv[i] === '--focus') focus = true;
    else pos.push(argv[i].replace(/^--(?=[a-z])/, ''));
  }
  if (ui && focus) throw new InputError('--ui and --focus cannot be combined: pick one tier');
  if (pos.length !== 2 || (argv.includes('--size') && sizeArg === undefined)) throw new InputError('usage: contrast-check.mjs <fg> <bg> [--size <px|type-token>] [--ui] [--focus] | --all');
  const css = tokensText();
  const size = sizeArg ? sizeOf(sizeArg, css) : 0;
  const v = verdict(pos[0], pos[1], { size, ui, focus }, css);
  const pf = (x) => (x ? 'PASS' : 'FAIL');
  const line = (s) => (s.step ? `${s.name} step ${s.step.step} (${half(s.step)} half)` : `${s.name} (no ramp step)`);
  const tier = focus ? 'focus' : ui ? 'ui' : size >= 24 ? 'large text' : 'small text';
  const nr = (t) => (t === tier ? '' : ' (not requested)');
  console.log(`ratio ${v.floored.toFixed(2)}:1`);
  console.log(`fg ${line(v.f)}`);
  console.log(`bg ${line(v.b)}`);
  if (sizeArg) console.log(`size: ${sizeArg} → ${size}px${/^\d/.test(sizeArg) ? '' : ' at 375'} (${size >= 24 ? 'large' : 'small'} text)`);
  console.log(`opposite halves: ${v.checked ? (v.halves ? 'yes' : 'no') : v.offRamp ? 'not checked (no ramp step)' : 'not checked (hex input)'}`);
  console.log(`small text 4.5:1: ${pf(v.small)}${nr('small text')}`);
  console.log(`large text ≥24px 3:1: ${pf(v.large)}${nr('large text')}`);
  console.log(`ui 3:1: ${pf(v.ui)}${nr('ui')}`);
  console.log(`focus ring (halves + 3:1): ${pf(v.focus)}${nr('focus')}`);
  if (v.offRamp) console.log('warning: token has no ramp step: text, large text and focus fail; only --ui is checked');
  else if (!v.checked) console.log('warning: half rule not checked (hex input); use token names');
  console.log(`verdict (${tier}): ${pf(v.pass)}`);
  return v.pass ? 0 : 1;
}

const isCli = (() => {
  try { return !!process.argv[1] && fileURLToPath(import.meta.url) === realpathSync(process.argv[1]); } catch { return false; }
})();

if (isCli) {
  try {
    process.exit(process.argv[2] === '--all' ? runAll() : runPair(process.argv.slice(2)));
  } catch (e) {
    if (!(e instanceof InputError)) throw e;
    console.error(`error: ${e.message}`);
    process.exit(2);
  }
}
