import fs from 'node:fs';
import path from 'node:path';
import {
  DOCS_DIR,
  ROOT,
  listFiles,
  loadConfig,
  parseFrontmatter,
  relPath,
  reportAndExit,
  stripNonProse,
} from './lib.mjs';

const config = loadConfig();
const failures = [];

const prohibitedPhrases = config.prohibited_assurance_phrases || [];
const approvedFinraNotice = (config.no_contact_policy?.rel_1_finra_approved_notice || '').replace(/\s+/g, ' ').trim();
const shot01CarveOut = (config.notices?.shot_01?.mit_carveout || '').replace(/\s+/g, ' ').trim();

// 1. Verify LICENSE and README.md both carry the mandatory SHOT-01 MIT screenshot carve-out
for (const docName of ['LICENSE', 'README.md']) {
  const fullPath = path.join(ROOT, docName);
  if (!fs.existsSync(fullPath)) {
    failures.push({
      target: docName,
      evidence: `Required file ${docName} is missing (must contain SHOT-01 MIT screenshot carve-out).`,
      rerun: 'npm run check:facts',
    });
    continue;
  }
  const normalized = fs.readFileSync(fullPath, 'utf8').replace(/\s+/g, ' ');
  if (!normalized.includes(shot01CarveOut)) {
    failures.push({
      target: docName,
      evidence: `Missing mandatory SHOT-01 MIT screenshot carve-out from trailwright.yml: "${shot01CarveOut}".`,
      rerun: 'npm run check:facts',
    });
  }
}

// 2. Load local evidence bundle manifest if present (private C:\dev\trailwright-checker\bundle-2026-12-13\manifest.json)
let bundleRecords = null;
const privateCheckerRoot = config.private_checker_root;
const manifestPath = privateCheckerRoot
  ? path.join(privateCheckerRoot, `bundle-${config.evidence_cutoff}`, 'manifest.json')
  : null;
if (manifestPath && fs.existsSync(manifestPath)) {
  try {
    const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
    bundleRecords = new Map((manifest.records || []).map((r) => [r.id, r]));
  } catch (err) {
    failures.push({
      target: manifestPath,
      evidence: `Private evidence bundle manifest is unreadable JSON: ${err.message}`,
      rerun: 'npm run check:facts',
    });
  }
}

// 3. Hard finra.org no-contact scan across all src/ and public/ files
const sourceFiles = [
  ...listFiles(path.join(ROOT, 'src')),
  ...listFiles(path.join(ROOT, 'public')),
];

for (const file of sourceFiles) {
  const rel = relPath(file);
  const raw = fs.readFileSync(file, 'utf8');
  if (/finra\.org/i.test(raw)) {
    // Reject ANY hyperlink/URL referencing finra.org unconditionally
    if (/https?:\/\/[^\s"'<>)]*finra\.org/i.test(raw) || /href\s*=\s*["'][^"']*finra\.org/i.test(raw)) {
      failures.push({
        target: rel,
        evidence: 'Hard no-contact violation: hyperlink or URL referencing finra.org is strictly prohibited.',
        rerun: 'npm run check:facts',
      });
      continue;
    }
    // Strip exact approved REL-1 FINRA notice and confirm zero residual finra.org references remain
    const normalized = raw.replace(/\s+/g, ' ');
    const stripped = approvedFinraNotice ? normalized.split(approvedFinraNotice).join('') : normalized;
    if (/finra\.org/i.test(stripped)) {
      failures.push({
        target: rel,
        evidence: 'Hard no-contact violation: finra.org text outside the exact approved rel_1_finra_approved_notice.',
        rerun: 'npm run check:facts',
      });
    }
  }
}

// 4. Scan all Markdown docs for prohibited assurance wording, disallowed M365 abbreviation, and evidence_ids
const docFiles = listFiles(DOCS_DIR, ['.md', '.mdx']);
for (const file of docFiles) {
  const rel = relPath(file);
  const raw = fs.readFileSync(file, 'utf8');
  const { data, body } = parseFrontmatter(raw);
  const prose = stripNonProse(body);

  for (const phrase of prohibitedPhrases) {
    if (prose.toLowerCase().includes(phrase.toLowerCase())) {
      failures.push({
        target: `${rel} (contains prohibited phrase "${phrase}")`,
        evidence: 'Listed in trailwright.yml prohibited_assurance_phrases.',
        rerun: 'npm run check:facts',
      });
    }
  }

  // Controlled naming: disallow truncated M365 in editorial prose (outside quoted verbatim titles/code/URLs)
  const proseWithoutQuotedTitles = prose.replace(/"[^"\n]+"/g, ' ');
  if (/\bM365\b/.test(proseWithoutQuotedTitles)) {
    failures.push({
      target: `${rel} (contains disallowed editorial abbreviation "M365")`,
      evidence: 'trailwright.yml controlled_product_names requires full "Microsoft 365" in editorial prose.',
      rerun: 'npm run check:facts',
    });
  }

  // Validate claim_bearing evidence_ids against local private bundle manifest when available
  const isClaimBearing =
    data && data.claim_bearing !== undefined
      ? Boolean(data.claim_bearing)
      : data && ['control', 'guide', 'regulatory'].includes(data.page_kind);

  if (isClaimBearing && Array.isArray(data?.evidence_ids) && bundleRecords) {
    for (const id of data.evidence_ids) {
      const rec = bundleRecords.get(id);
      if (!rec) {
        failures.push({
          target: `${rel} (evidence_id="${id}")`,
          evidence: `Evidence ID not found in ${manifestPath}.`,
          rerun: 'npm run check:facts',
        });
        continue;
      }
      for (const reqKey of ['cutoff_date', 'source_date', 'retrieved_on', 'sha256', 'legal_status', 'passage_locator']) {
        if (!rec[reqKey] || String(rec[reqKey]).trim().length === 0) {
          failures.push({
            target: `${rel} (evidence_id="${id}", missing "${reqKey}")`,
            evidence: `Evidence record in ${manifestPath} must store cutoff_date, source_date, retrieved_on, sha256, legal_status, and passage_locator.`,
            rerun: 'npm run check:facts',
          });
        }
      }
      if (rec.local_file) {
        const rawEvidencePath = path.isAbsolute(rec.local_file)
          ? rec.local_file
          : path.join(path.dirname(manifestPath), rec.local_file);
        if (!fs.existsSync(rawEvidencePath)) {
          failures.push({
            target: `${rel} (evidence_id="${id}")`,
            evidence: `Saved evidence file missing on disk: ${rawEvidencePath}`,
            rerun: 'npm run check:facts',
          });
        }
      }
    }
  }
}

reportAndExit(
  'facts',
  failures,
  `checked ${docFiles.length} docs, LICENSE/README carve-out, finra.org boundary, and ${bundleRecords ? `${bundleRecords.size} bundle records` : 'no local bundle manifest yet'}.`,
);
