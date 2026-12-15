import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { load as yamlLoad } from 'js-yaml';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
export const ROOT = path.resolve(__dirname, '..', '..');
export const DOCS_DIR = path.join(ROOT, 'src', 'content', 'docs');
export const DIST_DIR = path.join(ROOT, 'dist');

export function loadConfig() {
  const cfgPath = path.join(ROOT, 'trailwright.yml');
  const raw = fs.readFileSync(cfgPath, 'utf8');
  return yamlLoad(raw);
}

export function listFiles(dir, extensions = null) {
  if (!fs.existsSync(dir)) return [];
  const results = [];
  const stack = [dir];
  while (stack.length > 0) {
    const current = stack.pop();
    const entries = fs.readdirSync(current, { withFileTypes: true });
    for (const entry of entries) {
      const full = path.join(current, entry.name);
      if (entry.isDirectory()) {
        stack.push(full);
      } else if (entry.isFile()) {
        if (!extensions || extensions.some((ext) => entry.name.toLowerCase().endsWith(ext))) {
          results.push(full);
        }
      }
    }
  }
  return results.sort();
}

export function relPath(absPath) {
  return path.relative(ROOT, absPath).replace(/\\/g, '/');
}

export function parseFrontmatter(raw) {
  const normalized = raw.replace(/\r\n/g, '\n');
  if (!normalized.startsWith('---\n')) {
    return { data: null, body: normalized, error: 'Missing opening YAML frontmatter delimiter (---)' };
  }
  const endIdx = normalized.indexOf('\n---\n', 4);
  const eofEndIdx = endIdx === -1 && normalized.endsWith('\n---') ? normalized.length - 4 : endIdx;
  if (eofEndIdx === -1) {
    return { data: null, body: normalized, error: 'Missing closing YAML frontmatter delimiter (---)' };
  }
  const fmText = normalized.slice(4, eofEndIdx);
  const body = normalized.slice(eofEndIdx + 5);
  try {
    const data = yamlLoad(fmText) ?? {};
    return { data, body, error: null };
  } catch (err) {
    return { data: null, body, error: `Invalid YAML frontmatter: ${err.message}` };
  }
}

export function stripNonProse(markdown) {
  let text = markdown.replace(/\r\n/g, '\n');
  // Remove fenced code blocks
  text = text.replace(/```[\s\S]*?```/g, ' ');
  text = text.replace(/~~~[\s\S]*?~~~/g, ' ');
  // Remove inline code spans
  text = text.replace(/`[^`\n]+`/g, ' ');
  // Replace markdown links [label](url) with just label
  text = text.replace(/\[([^\]]+)\]\([^)]+\)/g, '$1');
  // Remove bare URLs
  text = text.replace(/https?:\/\/\S+/g, ' ');
  return text;
}

export function parseCsv(raw) {
  const lines = raw.replace(/\r\n/g, '\n').split('\n').filter((l) => l.trim().length > 0);
  if (lines.length === 0) return { headers: [], rows: [] };
  const parseLine = (line) => {
    const fields = [];
    let current = '';
    let inQuotes = false;
    for (let i = 0; i < line.length; i += 1) {
      const ch = line[i];
      if (inQuotes) {
        if (ch === '"' && line[i + 1] === '"') {
          current += '"';
          i += 1;
        } else if (ch === '"') {
          inQuotes = false;
        } else {
          current += ch;
        }
      } else if (ch === '"') {
        inQuotes = true;
      } else if (ch === ',') {
        fields.push(current);
        current = '';
      } else {
        current += ch;
      }
    }
    fields.push(current);
    return fields;
  };
  const headers = parseLine(lines[0]);
  const rows = [];
  for (let i = 1; i < lines.length; i += 1) {
    const vals = parseLine(lines[i]);
    const row = {};
    for (let j = 0; j < headers.length; j += 1) {
      row[headers[j]] = vals[j] ?? '';
    }
    row.__line = i + 1;
    rows.push(row);
  }
  return { headers, rows };
}

export function docFileToRoute(absPath) {
  const rel = path.relative(DOCS_DIR, absPath).replace(/\\/g, '/');
  const noExt = rel.replace(/\.(md|mdx)$/i, '');
  if (noExt === 'index') return '/';
  if (noExt.endsWith('/index')) return `/${noExt.slice(0, -6)}/`;
  return `/${noExt}/`;
}

export function reportAndExit(checkName, failures, okSummary) {
  if (failures.length === 0) {
    console.log(`[PASS] check:${checkName} — ${okSummary}`);
    process.exit(0);
  }
  console.error(`[FAIL] check:${checkName} (${failures.length} failure${failures.length === 1 ? '' : 's'})`);
  for (const f of failures) {
    console.error(`  1. FAILED:   ${f.target}`);
    console.error(`  2. EVIDENCE: ${f.evidence}`);
    console.error(`  3. RERUN:    ${f.rerun || `npm run check:${checkName}`}`);
  }
  process.exit(1);
}
