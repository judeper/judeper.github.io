import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { DIST_DIR, ROOT, parseCsv } from './check/lib.mjs';

export function buildRedirectHtml(oldPath, destination) {
  const safeDestJson = JSON.stringify(destination);
  const escHtml = (s) =>
    s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  const destEsc = escHtml(destination);
  const oldEsc = escHtml(oldPath);

  return `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="robots" content="noindex" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Redirecting — Project Trailwright</title>
    <script>
      (function () {
        var dest = ${safeDestJson};
        var hashIdx = dest.indexOf('#');
        var targetBase = hashIdx >= 0 ? dest.slice(0, hashIdx) : dest;
        var targetHash = hashIdx >= 0 ? dest.slice(hashIdx) : (window.location.hash || '');
        var search = window.location.search || '';
        window.location.replace(targetBase + search + targetHash);
      })();
    </script>
    <noscript>
      <meta http-equiv="refresh" content="0;url=${destEsc}" />
    </noscript>
  </head>
  <body data-trailwright-redirect="true" data-old-path="${oldEsc}">
    <main>
      <h1>Moved to Project Trailwright</h1>
      <p>The legacy path <code>${oldEsc}</code> now points to <a href="${destEsc}">${destEsc}</a>.</p>
      <noscript>
        <p>JavaScript is disabled. Follow the link above to continue.</p>
      </noscript>
    </main>
  </body>
</html>
`;
}

export function loadAndValidateInventory() {
  const csvPath = path.join(ROOT, 'inventory.csv');
  const raw = fs.readFileSync(csvPath, 'utf8');
  const { headers, rows } = parseCsv(raw);
  const errors = [];

  const requiredHeaders = ['old_path_or_id', 'disposition', 'new_destination', 'owner_decision'];
  for (const h of requiredHeaders) {
    if (!headers.includes(h)) {
      errors.push({
        target: 'inventory.csv (headers)',
        evidence: `Missing required header "${h}". Found: ${headers.join(', ')}`,
      });
    }
  }

  const validDispositions = new Set([
    'migrate',
    'consolidate',
    'defer-phase-3',
    'retire-out-of-scope',
    'retire-offline-stub',
    'retire-scope-notice',
  ]);

  const seenLower = new Map();
  const entries = [];

  for (const row of rows) {
    const oldPath = (row.old_path_or_id || '').trim();
    const disposition = (row.disposition || '').trim();
    const dest = (row.new_destination || '').trim();
    const lineRef = `inventory.csv:${row.__line}`;

    if (/EMF-1392/i.test(`${oldPath} ${dest} ${row.owner_decision || ''}`)) {
      errors.push({
        target: `${lineRef} (${oldPath})`,
        evidence: 'Forbidden EMF-1392 reference detected in inventory.csv.',
      });
      continue;
    }
    if (/finra\.org/i.test(`${oldPath} ${dest} ${row.owner_decision || ''}`)) {
      errors.push({
        target: `${lineRef} (${oldPath})`,
        evidence: 'Hard no-contact violation: finra.org reference detected in inventory.csv.',
      });
      continue;
    }
    if (!oldPath.startsWith('/') || !oldPath.endsWith('/')) {
      errors.push({
        target: `${lineRef} (old_path_or_id="${oldPath}")`,
        evidence: 'old_path_or_id must be a normalized leading-and-trailing-slash path.',
      });
      continue;
    }
    if (!validDispositions.has(disposition)) {
      errors.push({
        target: `${lineRef} (disposition="${disposition}")`,
        evidence: `Unsupported disposition. Allowed: ${[...validDispositions].join(', ')}.`,
      });
      continue;
    }
    if (!dest.startsWith('/') || /^\/\//.test(dest)) {
      errors.push({
        target: `${lineRef} (new_destination="${dest}")`,
        evidence: 'new_destination must be a fixed same-origin path starting with a single "/".',
      });
      continue;
    }

    const lowerKey = oldPath.toLowerCase();
    if (seenLower.has(lowerKey)) {
      const prev = seenLower.get(lowerKey);
      if (prev.dest !== dest) {
        errors.push({
          target: `${lineRef} ("${oldPath}" collides on case-fold with ${prev.lineRef} "${prev.oldPath}")`,
          evidence: `Case-fold collision with conflicting destinations: "${prev.dest}" vs "${dest}".`,
        });
      }
    } else {
      seenLower.set(lowerKey, { oldPath, dest, lineRef });
    }

    entries.push({ oldPath, disposition, dest, lineRef });
  }

  return { entries, errors };
}

function writeStub(relRoute, html) {
  const cleanRel = relRoute.replace(/^\/|\/$/g, '');
  const outDir = path.join(DIST_DIR, ...cleanRel.split('/'));
  fs.mkdirSync(outDir, { recursive: true });
  fs.writeFileSync(path.join(outDir, 'index.html'), html, 'utf8');
}

const isMain = process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (isMain) {
  const doWrite = process.argv.includes('--write');
  const lowercaseAliases = process.argv.includes('--lowercase-aliases');
  const { entries, errors } = loadAndValidateInventory();

  if (errors.length > 0) {
    for (const e of errors) {
      console.error(`  1. FAILED:   ${e.target}`);
      console.error(`  2. EVIDENCE: ${e.evidence}`);
      console.error(`  3. RERUN:    npm run check:redirects`);
    }
    process.exit(1);
  }

  let writtenCanonical = 0;
  let writtenLowercase = 0;

  if (doWrite) {
    if (!fs.existsSync(DIST_DIR)) {
      console.error('dist/ does not exist; run npm run build before generating redirects.');
      process.exit(1);
    }
    for (const entry of entries) {
      const html = buildRedirectHtml(entry.oldPath, entry.dest);
      writeStub(entry.oldPath, html);
      writtenCanonical += 1;

      const lower = entry.oldPath.toLowerCase();
      if (lowercaseAliases && lower !== entry.oldPath) {
        if (process.platform === 'win32') {
          // On case-insensitive NTFS, avoid overwriting the mixed-case directory
          continue;
        }
        writeStub(lower, html);
        writtenLowercase += 1;
      }
    }
    console.log(
      `Generated ${writtenCanonical} canonical redirect stubs + ${writtenLowercase} lowercase aliases into dist/.`,
    );
  } else {
    const aliasCount = entries.filter((e) => e.oldPath.toLowerCase() !== e.oldPath).length;
    console.log(
      `[DRY-RUN] Validated ${entries.length} inventory redirect entries (${aliasCount} mixed-case Linux aliases; 0 collisions).`,
    );
  }
}
