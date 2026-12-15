import fs from 'node:fs';
import path from 'node:path';
import { DIST_DIR, DOCS_DIR, listFiles, reportAndExit } from './lib.mjs';

const failures = [];
const pagefindDir = path.join(DIST_DIR, 'pagefind');
const entryPath = path.join(pagefindDir, 'pagefind-entry.json');
const jsPath = path.join(pagefindDir, 'pagefind.js');

const expectedDocsCount = listFiles(DOCS_DIR, ['.md', '.mdx']).length;

if (!fs.existsSync(jsPath)) {
  failures.push({
    target: 'dist/pagefind/pagefind.js',
    evidence: 'Self-hosted Pagefind runtime missing from dist/pagefind/. Run npm run build first.',
    rerun: 'npm run check:pagefind',
  });
}

if (!fs.existsSync(entryPath)) {
  failures.push({
    target: 'dist/pagefind/pagefind-entry.json',
    evidence: 'Pagefind index manifest missing from dist/pagefind/. Run npm run build first.',
    rerun: 'npm run check:pagefind',
  });
  reportAndExit('pagefind', failures, '');
}

let entry;
try {
  entry = JSON.parse(fs.readFileSync(entryPath, 'utf8'));
} catch (err) {
  failures.push({
    target: 'dist/pagefind/pagefind-entry.json',
    evidence: `Invalid JSON in Pagefind manifest: ${err.message}`,
    rerun: 'npm run check:pagefind',
  });
  reportAndExit('pagefind', failures, '');
}

const langCounts = Object.values(entry.languages || {}).map((l) => l.page_count || 0);
const totalIndexed = langCounts.reduce((acc, n) => acc + n, 0);

if (totalIndexed < expectedDocsCount) {
  failures.push({
    target: `dist/pagefind/pagefind-entry.json (page_count=${totalIndexed})`,
    evidence: `Expected at least ${expectedDocsCount} indexed docs pages (one per src/content/docs file).`,
    rerun: 'npm run check:pagefind',
  });
}

if (totalIndexed > expectedDocsCount) {
  failures.push({
    target: `dist/pagefind/pagefind-entry.json (page_count=${totalIndexed})`,
    evidence: `Indexed ${totalIndexed} pages > ${expectedDocsCount} docs pages — redirect stubs or 404.html must NOT be indexed by Pagefind.`,
    rerun: 'npm run check:pagefind',
  });
}

const fragmentFiles = listFiles(path.join(pagefindDir, 'fragment'), ['.pf_fragment']);
if (fragmentFiles.length < expectedDocsCount) {
  failures.push({
    target: `dist/pagefind/fragment/ (${fragmentFiles.length} fragments)`,
    evidence: `Expected ${expectedDocsCount} Pagefind fragment files matching docs pages.`,
    rerun: 'npm run check:pagefind',
  });
}

reportAndExit(
  'pagefind',
  failures,
  `Pagefind v${entry.version || 'unknown'} indexed exactly ${totalIndexed}/${expectedDocsCount} docs pages (${fragmentFiles.length} fragments; 404 & redirects excluded).`,
);
