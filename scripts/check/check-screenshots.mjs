import fs from 'node:fs';
import path from 'node:path';
import { DOCS_DIR, ROOT, listFiles, loadConfig, relPath, reportAndExit } from './lib.mjs';

const config = loadConfig();
const failures = [];
const imageExts = config.notices?.shot_01?.allowed_extensions || ['.png', '.jpg', '.jpeg', '.webp'];
const permissionText = config.notices?.shot_01?.permission_text || 'Used with permission from Microsoft.';

// 1. Discover any local raster image files under public/ or src/
const localImages = [
  ...listFiles(path.join(ROOT, 'public'), imageExts),
  ...listFiles(path.join(ROOT, 'src'), imageExts),
];

// 2. Reject any external image embeds in Markdown or Astro files
const contentFiles = [
  ...listFiles(DOCS_DIR, ['.md', '.mdx']),
  ...listFiles(path.join(ROOT, 'src'), ['.astro']),
];

for (const file of contentFiles) {
  const rel = relPath(file);
  const raw = fs.readFileSync(file, 'utf8');
  for (const m of raw.matchAll(/!\[[^\]]*\]\((https?:\/\/[^)]+)\)/gi)) {
    failures.push({
      target: `${rel} -> ${m[1]}`,
      evidence: 'SHOT-01 & zero-external-fetch policy prohibits remote image URLs.',
      rerun: 'npm run check:screenshots',
    });
  }
  for (const m of raw.matchAll(/<img[^>]+src=["'](https?:\/\/[^"']+)["']/gi)) {
    failures.push({
      target: `${rel} -> ${m[1]}`,
      evidence: 'SHOT-01 & zero-external-fetch policy prohibits remote <img> URLs.',
      rerun: 'npm run check:screenshots',
    });
  }
}

// 3. If any local screenshots exist, require a valid SHOT-01 manifest entry, disciplined naming/budget, and page attribution
const MAX_SITE_SCREENSHOTS = 12;
const MAX_PAGE_SCREENSHOTS = 2;
const FILENAME_RE = /^tw-[a-z0-9]+-[a-z0-9-]+-\d{4}-\d{2}-\d{2}-[a-z0-9-]+-\d{2}\.(png|webp|jpg|jpeg)$/;

if (localImages.length > MAX_SITE_SCREENSHOTS) {
  failures.push({
    target: 'public/ & src/ screenshots',
    evidence: `Found ${localImages.length} local screenshots; site budget is capped at ${MAX_SITE_SCREENSHOTS} curated synthetic-lab captures.`,
    rerun: 'npm run check:screenshots',
  });
}

if (localImages.length > 0) {
  const manifestPath = path.join(ROOT, 'screenshots-manifest.json');
  if (!fs.existsSync(manifestPath)) {
    failures.push({
      target: 'screenshots-manifest.json',
      evidence: `Found ${localImages.length} local image(s) without SHOT-01 screenshots-manifest.json.`,
      rerun: 'npm run check:screenshots',
    });
  } else {
    let manifest;
    try {
      manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
    } catch (err) {
      failures.push({
        target: 'screenshots-manifest.json',
        evidence: `Invalid JSON: ${err.message}`,
        rerun: 'npm run check:screenshots',
      });
      manifest = { screenshots: [] };
    }
    const byFile = new Map((manifest.screenshots || []).map((s) => [s.file, s]));
    const docsTextByPath = new Map(
      listFiles(DOCS_DIR, ['.md', '.mdx']).map((f) => [relPath(f), fs.readFileSync(f, 'utf8')]),
    );
    const pageCounts = new Map();

    for (const imgPath of localImages) {
      const rel = relPath(imgPath);
      const base = path.basename(imgPath);
      if (!FILENAME_RE.test(base)) {
        failures.push({
          target: rel,
          evidence: `Screenshot filename "${base}" must match tw-{surface}-{control}-{yyyy-mm-dd}-{state}-{nn}.png.`,
          rerun: 'npm run check:screenshots',
        });
      }
      const entry = byFile.get(rel);
      if (!entry) {
        failures.push({
          target: rel,
          evidence: 'Image file is missing from screenshots-manifest.json (SHOT-01 compliance required).',
          rerun: 'npm run check:screenshots',
        });
        continue;
      }
      if (entry.used_in_page) {
        const nextCount = (pageCounts.get(entry.used_in_page) || 0) + 1;
        pageCounts.set(entry.used_in_page, nextCount);
        if (nextCount > MAX_PAGE_SCREENSHOTS) {
          failures.push({
            target: `${entry.used_in_page} (${rel})`,
            evidence: `Page exceeds maximum of ${MAX_PAGE_SCREENSHOTS} screenshots per page (${nextCount}).`,
            rerun: 'npm run check:screenshots',
          });
        }
      }
      for (const boolField of ['full_frame_unaltered', 'synthetic_ga_lab', 'no_third_party_or_pii']) {
        if (entry[boolField] !== true) {
          failures.push({
            target: `${rel} (${boolField})`,
            evidence: `SHOT-01 requires ${boolField} === true in screenshots-manifest.json.`,
            rerun: 'npm run check:screenshots',
          });
        }
      }
      for (const strField of ['product_name', 'learn_url', 'human_visual_check_date', 'used_in_page']) {
        if (!entry[strField] || String(entry[strField]).trim().length === 0) {
          failures.push({
            target: `${rel} (${strField})`,
            evidence: `SHOT-01 requires non-empty "${strField}" in screenshots-manifest.json.`,
            rerun: 'npm run check:screenshots',
          });
        }
      }
      if (entry.used_in_page) {
        const pageContent = docsTextByPath.get(entry.used_in_page);
        if (!pageContent) {
          failures.push({
            target: `${rel} (used_in_page="${entry.used_in_page}")`,
            evidence: 'Referenced documentation page does not exist.',
            rerun: 'npm run check:screenshots',
          });
        } else {
          if (!pageContent.includes(permissionText)) {
            failures.push({
              target: `${entry.used_in_page} (for ${rel})`,
              evidence: `SHOT-01 requires "${permissionText}" beside included Microsoft product screenshots.`,
              rerun: 'npm run check:screenshots',
            });
          }
          if (entry.product_name && !pageContent.includes(entry.product_name)) {
            failures.push({
              target: `${entry.used_in_page} (for ${rel})`,
              evidence: `SHOT-01 requires full product name "${entry.product_name}" on the referencing page.`,
              rerun: 'npm run check:screenshots',
            });
          }
        }
      }
    }
  }
}

reportAndExit(
  'screenshots',
  failures,
  `${localImages.length} local screenshot(s) verified under SHOT-01 (REL-1 quota=0; zero external image embeds).`,
);
