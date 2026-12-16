import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { DIST_DIR, ROOT, listFiles, loadConfig, relPath, reportAndExit } from './lib.mjs';

const config = loadConfig();
const failures = [];
const skipBuild = process.argv.includes('--no-build');

if (!skipBuild) {
  try {
    const astroBin = path.join(ROOT, 'node_modules', '.bin', process.platform === 'win32' ? 'astro.cmd' : 'astro');
    execFileSync(astroBin, ['build'], {
      cwd: ROOT,
      env: { ...process.env, ASTRO_TELEMETRY_DISABLED: '1' },
      stdio: 'pipe',
      shell: process.platform === 'win32',
    });
  } catch (err) {
    const stderr = err.stderr ? String(err.stderr).trim() : err.message;
    failures.push({
      target: 'astro build',
      evidence: `Build exited non-zero: ${stderr.split('\n').slice(-5).join(' | ')}`,
      rerun: 'npm run check:build',
    });
    reportAndExit('build', failures, '');
  }
}

// 1. Assert custom 404.html rendered (Starlight default 404 disabled)
const notFoundPath = path.join(DIST_DIR, '404.html');
if (!fs.existsSync(notFoundPath)) {
  failures.push({
    target: 'dist/404.html',
    evidence: 'Custom 404 page missing after astro build.',
    rerun: 'npm run check:build',
  });
} else {
  const html404 = fs.readFileSync(notFoundPath, 'utf8');
  if (!html404.includes('data-trailwright-404="true"')) {
    failures.push({
      target: 'dist/404.html',
      evidence: 'Built dist/404.html does not contain custom marker data-trailwright-404="true" (ensure disable404Route: true).',
      rerun: 'npm run check:build',
    });
  }
}

// 2. Verify every non-redirect HTML file contains all required non-advice / Microsoft / MIT / SHOT-01 notices
const requiredSubstrings = config.notices?.footer_required_substrings || [];
const shot01CarveOut = (config.notices?.shot_01?.mit_carveout || '').replace(/\s+/g, ' ').trim();
const htmlFiles = listFiles(DIST_DIR, ['.html']);
let contentHtmlCount = 0;

for (const file of htmlFiles) {
  const rel = relPath(file);
  const html = fs.readFileSync(file, 'utf8');
  if (html.includes('data-trailwright-redirect="true"')) continue;
  contentHtmlCount += 1;

  const normalized = html.replace(/\s+/g, ' ');
  for (const sub of requiredSubstrings) {
    if (!normalized.toLowerCase().includes(sub.toLowerCase())) {
      failures.push({
        target: `${rel} (missing required notice substring "${sub}")`,
        evidence: 'trailwright.yml notices.footer_required_substrings must render on every HTML page.',
        rerun: 'npm run check:build',
      });
    }
  }
  if (shot01CarveOut && !normalized.includes(shot01CarveOut)) {
    failures.push({
      target: `${rel} (missing SHOT-01 MIT screenshot carve-out)`,
      evidence: `Required carve-out from trailwright.yml: "${shot01CarveOut}".`,
      rerun: 'npm run check:build',
    });
  }

  // 3. Assert ZERO external runtime asset fetches (scripts, stylesheets, preload, icons, images)
  // Explicit single-URL Conditional GO allowlist for cookieless Cloudflare Web Analytics when enabled via env.
  const cfAnalyticsEnabled = Boolean((process.env.CLOUDFLARE_WEB_ANALYTICS_TOKEN || '').trim());
  const allowedExternalScripts = new Set(
    cfAnalyticsEnabled ? ['https://static.cloudflareinsights.com/beacon.min.js'] : [],
  );
  for (const m of html.matchAll(/<script[^>]+src=["'](https?:\/\/[^"']+)["']/gi)) {
    if (allowedExternalScripts.has(m[1])) continue;
    failures.push({
      target: `${rel} -> <script src="${m[1]}">`,
      evidence: 'Zero external runtime script fetches allowed (except allowlisted Cloudflare Web Analytics beacon when configured).',
      rerun: 'npm run check:build',
    });
  }
  for (const m of html.matchAll(/<img[^>]+src=["'](https?:\/\/[^"']+)["']/gi)) {
    failures.push({
      target: `${rel} -> <img src="${m[1]}">`,
      evidence: 'Zero external runtime image fetches allowed.',
      rerun: 'npm run check:build',
    });
  }
  for (const m of html.matchAll(/<link[^>]+rel=["'](stylesheet|preload|modulepreload|icon|preconnect)["'][^>]+href=["'](https?:\/\/[^"']+)["']/gi)) {
    failures.push({
      target: `${rel} -> <link rel="${m[1]}" href="${m[2]}">`,
      evidence: 'Zero external runtime stylesheet/font/icon fetches allowed.',
      rerun: 'npm run check:build',
    });
  }
}

// Check built CSS files for external url(http...) or @import url(http...)
const cssFiles = listFiles(DIST_DIR, ['.css']);
for (const file of cssFiles) {
  const rel = relPath(file);
  const css = fs.readFileSync(file, 'utf8');
  for (const m of css.matchAll(/url\(\s*["']?(https?:\/\/[^)"']+)["']?\s*\)/gi)) {
    failures.push({
      target: `${rel} -> url(${m[1]})`,
      evidence: 'Zero external runtime CSS asset/font fetches allowed.',
      rerun: 'npm run check:build',
    });
  }
}

// 4. Verify sitemap exists and excludes /404
const sitemapIndex = path.join(DIST_DIR, 'sitemap-index.xml');
const sitemap0 = path.join(DIST_DIR, 'sitemap-0.xml');
if (!fs.existsSync(sitemapIndex) || !fs.existsSync(sitemap0)) {
  failures.push({
    target: 'dist/sitemap-index.xml',
    evidence: 'Expected Astro sitemap files dist/sitemap-index.xml and dist/sitemap-0.xml after build.',
    rerun: 'npm run check:build',
  });
} else {
  const sm = fs.readFileSync(sitemap0, 'utf8');
  if (sm.includes('/404')) {
    failures.push({
      target: 'dist/sitemap-0.xml',
      evidence: 'Sitemap must exclude /404.',
      rerun: 'npm run check:build',
    });
  }
}

reportAndExit(
  'build',
  failures,
  `verified custom 404.html, ${contentHtmlCount} rendered HTML pages (notices + zero external fetches), ${cssFiles.length} CSS files, and sitemap.`,
);
