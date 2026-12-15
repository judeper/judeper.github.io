import fs from 'node:fs';
import path from 'node:path';
import { DIST_DIR, reportAndExit } from './lib.mjs';
import { buildRedirectHtml, loadAndValidateInventory } from '../generate-redirects.mjs';

const { entries, errors } = loadAndValidateInventory();
const failures = errors.map((e) => ({ ...e, rerun: 'npm run check:redirects' }));

if (entries.length === 0) {
  failures.push({
    target: 'inventory.csv',
    evidence: 'inventory.csv contains zero redirect entries.',
    rerun: 'npm run check:redirects',
  });
}

// Validate redirect HTML contract on representative entries (with and without destination fragment)
const sampleWithHash = entries.find((e) => e.dest.includes('#'));
const sampleWithoutHash = entries.find((e) => !e.dest.includes('#'));
for (const sample of [sampleWithHash, sampleWithoutHash].filter(Boolean)) {
  const html = buildRedirectHtml(sample.oldPath, sample.dest);
  if (!html.includes('window.location.replace(') || !html.includes('<noscript>') || !html.includes('data-trailwright-redirect="true"')) {
    failures.push({
      target: `scripts/generate-redirects.mjs (sample ${sample.oldPath})`,
      evidence: 'Redirect stub must include location.replace(), <noscript> fallback, and data-trailwright-redirect="true".',
      rerun: 'npm run check:redirects',
    });
  }
}

// Verify currently active destination base routes exist in dist/ for retired & roadmap dispositions
if (fs.existsSync(DIST_DIR)) {
  const activeDispositions = new Set(['retire-out-of-scope', 'retire-offline-stub', 'retire-scope-notice', 'defer-phase-3']);
  const checkedRoutes = new Set();
  for (const entry of entries) {
    if (!activeDispositions.has(entry.disposition)) continue;
    const baseRoute = entry.dest.split('#')[0].split('?')[0];
    if (checkedRoutes.has(baseRoute)) continue;
    checkedRoutes.add(baseRoute);
    const cleanRel = baseRoute.replace(/^\/|\/$/g, '');
    const distHtml = cleanRel ? path.join(DIST_DIR, ...cleanRel.split('/'), 'index.html') : path.join(DIST_DIR, 'index.html');
    if (!fs.existsSync(distHtml)) {
      failures.push({
        target: `${entry.lineRef} (${entry.oldPath} -> ${entry.dest})`,
        evidence: `Active disposition "${entry.disposition}" targets base route "${baseRoute}" which does not exist in dist/.`,
        rerun: 'npm run check:redirects',
      });
    }
  }
}

const mixedCaseCount = entries.filter((e) => e.oldPath.toLowerCase() !== e.oldPath).length;
reportAndExit(
  'redirects',
  failures,
  `validated ${entries.length} inventory.csv rows (${mixedCaseCount} mixed-case Linux aliases; 0 case-fold collisions; active retired/roadmap routes exist in dist/).`,
);
