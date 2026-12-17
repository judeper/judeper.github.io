import fs from 'node:fs';
import path from 'node:path';
import {
  DIST_DIR,
  DOCS_DIR,
  ROOT,
  docFileToRoute,
  listFiles,
  parseFrontmatter,
  relPath,
  reportAndExit,
} from './lib.mjs';

const failures = [];
const blockedExternalHosts = ['finra.org', 'web.archive.org', 'archive.is', 'archive.ph', 'archive.today'];
const bannedCdnSubstrings = ['fonts.googleapis.com', 'fonts.gstatic.com', 'cdn.jsdelivr.net', 'unpkg.com'];

const docFiles = listFiles(DOCS_DIR, ['.md', '.mdx']);
const knownRoutes = new Set(docFiles.map(docFileToRoute));

// Collect actual rendered anchor IDs from dist/ HTML if available, else approximate from markdown
const routeAnchors = new Map();
const slugify = (s) =>
  s
    .toLowerCase()
    .trim()
    .replace(/<[^>]+>/g, '')
    .replace(/[^a-z0-9\s-]/g, '')
    .replace(/\s+/g, '-')
    .replace(/-+/g, '-');

for (const file of docFiles) {
  const route = docFileToRoute(file);
  const anchors = new Set();
  const distHtml =
    route === '/'
      ? path.join(DIST_DIR, 'index.html')
      : path.join(DIST_DIR, route.replace(/^\/|\/$/g, ''), 'index.html');

  if (fs.existsSync(distHtml)) {
    const html = fs.readFileSync(distHtml, 'utf8');
    for (const m of html.matchAll(/\sid=["']([^"']+)["']/g)) {
      anchors.add(m[1]);
    }
  } else {
    const raw = fs.readFileSync(file, 'utf8');
    for (const m of raw.matchAll(/^#{1,6}\s+(.+)$/gm)) {
      anchors.add(slugify(m[1]));
    }
    for (const m of raw.matchAll(/\sid=["']([^"']+)["']/g)) {
      anchors.add(m[1]);
    }
  }
  routeAnchors.set(route, anchors);
}

const mdLinkRe = /(!?)\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)/g;

for (const file of docFiles) {
  const rel = relPath(file);
  const raw = fs.readFileSync(file, 'utf8');
  const { body } = parseFrontmatter(raw);
  // Strip fenced code blocks so example snippets are not treated as live links
  const withoutCode = body.replace(/```[\s\S]*?```/g, '').replace(/~~~[\s\S]*?~~~/g, '');

  for (const m of withoutCode.matchAll(mdLinkRe)) {
    const isImage = m[1] === '!';
    const href = m[2].trim();
    if (!href || href.startsWith('mailto:')) continue;

    if (/^http:\/\//i.test(href)) {
      failures.push({
        target: `${rel} -> ${href}`,
        evidence: 'Non-HTTPS external link is prohibited; use https:// only.',
        rerun: 'npm run check:links',
      });
      continue;
    }

    if (/^https:\/\//i.test(href)) {
      let parsed;
      try {
        parsed = new URL(href);
      } catch {
        failures.push({
          target: `${rel} -> ${href}`,
          evidence: 'Malformed external URL.',
          rerun: 'npm run check:links',
        });
        continue;
      }
      const host = parsed.hostname.toLowerCase();
      for (const blocked of blockedExternalHosts) {
        if (host === blocked || host.endsWith(`.${blocked}`)) {
          failures.push({
            target: `${rel} -> ${href}`,
            evidence: `Host "${host}" violates hard no-contact / no-archive-mirror policy.`,
            rerun: 'npm run check:links',
          });
        }
      }
      continue;
    }

    // Internal link or fragment
    const currentRoute = docFileToRoute(file);
    let targetPath;
    let fragment = '';
    if (href.startsWith('#')) {
      targetPath = currentRoute;
      fragment = href.slice(1);
    } else {
      const [pPart, fPart] = href.split('#');
      fragment = fPart || '';
      const cleanPath = pPart.split('?')[0];
      if (isImage || /\.(png|webp|jpg|jpeg|svg|gif|pdf|json|csv)$/i.test(cleanPath)) {
        const assetRel = cleanPath.replace(/^\/+/, '');
        const publicAsset = path.join(ROOT, 'public', assetRel);
        if (!fs.existsSync(publicAsset)) {
          failures.push({
            target: `${rel} -> ${href}`,
            evidence: `Static asset "public/${assetRel}" does not exist.`,
            rerun: 'npm run check:links',
          });
        }
        continue;
      }
      targetPath = cleanPath.startsWith('/')
        ? cleanPath
        : path.posix.resolve(currentRoute, cleanPath);
      if (!targetPath.endsWith('/')) targetPath += '/';
    }

    if (!knownRoutes.has(targetPath)) {
      failures.push({
        target: `${rel} -> ${href}`,
        evidence: `Internal destination route "${targetPath}" does not exist in src/content/docs/.`,
        rerun: 'npm run check:links',
      });
      continue;
    }

    if (fragment) {
      const anchors = routeAnchors.get(targetPath);
      if (anchors && !anchors.has(fragment)) {
        failures.push({
          target: `${rel} -> ${href}`,
          evidence: `Fragment anchor "#${fragment}" not found on route "${targetPath}".`,
          rerun: 'npm run check:links',
        });
      }
    }
  }
}

// Scan src/ for any external CDN runtime fetches
const allSrcFiles = listFiles(path.join(ROOT, 'src'));
for (const file of allSrcFiles) {
  const rel = relPath(file);
  const raw = fs.readFileSync(file, 'utf8');
  for (const cdn of bannedCdnSubstrings) {
    if (raw.toLowerCase().includes(cdn)) {
      failures.push({
        target: `${rel} (references "${cdn}")`,
        evidence: 'Zero external runtime fetches allowed (system fonts & local assets only).',
        rerun: 'npm run check:links',
      });
    }
  }
}

reportAndExit('links', failures, `verified internal routes, anchors, HTTPS-only links, and zero-CDN sources across ${docFiles.length} docs.`);
