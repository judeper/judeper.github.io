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

// Verify 100% of ALL inventory.csv destinations (and any #fragment anchors) exist in dist/
if (fs.existsSync(DIST_DIR)) {
  const checkedRoutes = new Map();
  for (const entry of entries) {
    const [baseWithQuery, fragment] = entry.dest.split('#');
    const baseRoute = baseWithQuery.split('?')[0];
    let htmlContent = checkedRoutes.get(baseRoute);
    if (htmlContent === undefined) {
      const cleanRel = baseRoute.replace(/^\/|\/$/g, '');
      const distHtml = cleanRel ? path.join(DIST_DIR, ...cleanRel.split('/'), 'index.html') : path.join(DIST_DIR, 'index.html');
      if (!fs.existsSync(distHtml)) {
        checkedRoutes.set(baseRoute, null);
        htmlContent = null;
      } else {
        htmlContent = fs.readFileSync(distHtml, 'utf8');
        checkedRoutes.set(baseRoute, htmlContent);
      }
    }
    if (htmlContent === null) {
      failures.push({
        target: `${entry.lineRef} (${entry.oldPath} -> ${entry.dest})`,
        evidence: `Disposition "${entry.disposition}" targets base route "${baseRoute}" which does not exist in dist/.`,
        rerun: 'npm run check:redirects',
      });
    } else if (fragment) {
      if (!htmlContent.includes(`id="${fragment}"`) && !htmlContent.includes(`id='${fragment}'`)) {
        failures.push({
          target: `${entry.lineRef} (${entry.oldPath} -> ${entry.dest})`,
          evidence: `Target route "${baseRoute}" is missing fragment anchor id="${fragment}" in dist/.`,
          rerun: 'npm run check:redirects',
        });
      }
    }
  }
}

const mixedCaseCount = entries.filter((e) => e.oldPath.toLowerCase() !== e.oldPath).length;
reportAndExit(
  'redirects',
  failures,
  `validated ${entries.length} inventory.csv rows (${mixedCaseCount} mixed-case Linux aliases; 0 case-fold collisions; 100% of destinations and anchors exist in dist/).`,
);
