import fs from 'node:fs';
import path from 'node:path';
import { load as yamlLoad } from 'js-yaml';
import { DOCS_DIR, ROOT, listFiles, loadConfig, parseFrontmatter, relPath, reportAndExit } from './lib.mjs';

const config = loadConfig();
const validSurfaces = new Set((config.governed_surfaces || []).map((s) => s.id));
const validAzureDep = new Set(config.supporting_azure_services?.azure_dependency_values || []);
const validNecessity = new Set(config.supporting_azure_services?.necessity_values || []);
const validObligationTiers = new Set(config.regulatory_classification?.obligation_tiers || []);
const validLegalStatus = new Set(config.regulatory_classification?.legal_status_values || []);
const validPageKinds = new Set(['hub', 'control', 'guide', 'regulatory', 'assessment', 'roadmap', 'retired']);
const isoDateRe = /^\d{4}-\d{2}-\d{2}$/;

const files = listFiles(DOCS_DIR, ['.md', '.mdx']);
const failures = [];

if (files.length === 0) {
  failures.push({
    target: 'src/content/docs/',
    evidence: 'No Markdown documentation files found.',
    rerun: 'npm run check:schema',
  });
}

for (const file of files) {
  const rel = relPath(file);
  const raw = fs.readFileSync(file, 'utf8');
  const { data, error } = parseFrontmatter(raw);
  if (error || !data) {
    failures.push({
      target: rel,
      evidence: error || 'Unable to parse frontmatter.',
      rerun: 'npm run check:schema',
    });
    continue;
  }

  for (const reqField of ['title', 'description', 'page_kind', 'cutoff_date', 'last_reviewed']) {
    if (typeof data[reqField] !== 'string' || data[reqField].trim().length === 0) {
      failures.push({
        target: `${rel} (frontmatter.${reqField})`,
        evidence: `Missing or empty required string field "${reqField}".`,
        rerun: 'npm run check:schema',
      });
    }
  }

  if (data.page_kind && !validPageKinds.has(data.page_kind)) {
    failures.push({
      target: `${rel} (frontmatter.page_kind="${data.page_kind}")`,
      evidence: `Allowed page_kind values: ${[...validPageKinds].join(', ')}.`,
      rerun: 'npm run check:schema',
    });
  }

  if (data.cutoff_date && data.cutoff_date !== config.evidence_cutoff) {
    failures.push({
      target: `${rel} (frontmatter.cutoff_date="${data.cutoff_date}")`,
      evidence: `Must match locked trailwright.yml evidence_cutoff "${config.evidence_cutoff}".`,
      rerun: 'npm run check:schema',
    });
  }

  if (data.last_reviewed && !isoDateRe.test(data.last_reviewed)) {
    failures.push({
      target: `${rel} (frontmatter.last_reviewed="${data.last_reviewed}")`,
      evidence: 'Must be an ISO YYYY-MM-DD date string.',
      rerun: 'npm run check:schema',
    });
  }

  if (data.surfaces !== undefined) {
    if (!Array.isArray(data.surfaces) || data.surfaces.length === 0) {
      failures.push({
        target: `${rel} (frontmatter.surfaces)`,
        evidence: 'surfaces must be a non-empty array when provided.',
        rerun: 'npm run check:schema',
      });
    } else {
      for (const s of data.surfaces) {
        if (!validSurfaces.has(s)) {
          failures.push({
            target: `${rel} (frontmatter.surfaces contains "${s}")`,
            evidence: `Allowed governed_surfaces in trailwright.yml: ${[...validSurfaces].join(', ')}.`,
            rerun: 'npm run check:schema',
          });
        }
      }
    }
  }

  if (data.page_kind === 'control' || data.page_kind === 'guide') {
    if (!data.azure_dependency || !validAzureDep.has(data.azure_dependency)) {
      failures.push({
        target: `${rel} (frontmatter.azure_dependency="${data.azure_dependency ?? ''}")`,
        evidence: `Control/guide pages require azure_dependency in: ${[...validAzureDep].join(', ')}.`,
        rerun: 'npm run check:schema',
      });
    }
    if (!data.necessity || !validNecessity.has(data.necessity)) {
      failures.push({
        target: `${rel} (frontmatter.necessity="${data.necessity ?? ''}")`,
        evidence: `Control/guide pages require necessity in: ${[...validNecessity].join(', ')}.`,
        rerun: 'npm run check:schema',
      });
    }
  }

  if (data.obligation_tiers !== undefined) {
    if (!Array.isArray(data.obligation_tiers) || data.obligation_tiers.length === 0) {
      failures.push({
        target: `${rel} (frontmatter.obligation_tiers)`,
        evidence: 'obligation_tiers must be a non-empty array when provided.',
        rerun: 'npm run check:schema',
      });
    } else {
      for (const tier of data.obligation_tiers) {
        if (!validObligationTiers.has(tier)) {
          failures.push({
            target: `${rel} (frontmatter.obligation_tiers contains "${tier}")`,
            evidence: `Allowed obligation_tiers in trailwright.yml: ${[...validObligationTiers].join(', ')}.`,
            rerun: 'npm run check:schema',
          });
        }
      }
    }
  }

  if (data.page_kind === 'regulatory') {
    if (!data.legal_status || !validLegalStatus.has(data.legal_status)) {
      failures.push({
        target: `${rel} (frontmatter.legal_status="${data.legal_status ?? ''}")`,
        evidence: `Regulatory pages require legal_status in trailwright.yml: ${[...validLegalStatus].join(', ')}.`,
        rerun: 'npm run check:schema',
      });
    }
  } else if (data.legal_status !== undefined && !validLegalStatus.has(data.legal_status)) {
    failures.push({
      target: `${rel} (frontmatter.legal_status="${data.legal_status}")`,
      evidence: `Allowed legal_status_values in trailwright.yml: ${[...validLegalStatus].join(', ')}.`,
      rerun: 'npm run check:schema',
    });
  }

  const isClaimBearing =
    data.claim_bearing !== undefined
      ? Boolean(data.claim_bearing)
      : ['control', 'guide', 'regulatory'].includes(data.page_kind);

  if (isClaimBearing) {
    if (!Array.isArray(data.evidence_ids) || data.evidence_ids.length === 0) {
      failures.push({
        target: `${rel} (frontmatter.evidence_ids)`,
        evidence: 'Claim-bearing pages must declare at least one primary evidence_id from bundle-2026-12-13.',
        rerun: 'npm run check:schema',
      });
    }
  }

  // Enforce uniform proof-boundary heading on every individual solution doc
  const normalizedRel = rel.replace(/\\/g, '/');
  const solutionHubExceptions = new Set([
    'src/content/docs/solutions/index.md',
    'src/content/docs/solutions/control-evidence-matrix.md',
    'src/content/docs/solutions/drift-diff-and-pagination.md',
    'src/content/docs/solutions/roadmap.md',
  ]);
  if (
    normalizedRel.startsWith('src/content/docs/solutions/') &&
    !solutionHubExceptions.has(normalizedRel) &&
    !/^##\s+What This Proves \/ What This Does Not Prove\b/m.test(raw)
  ) {
    failures.push({
      target: `${rel} (missing proof-boundary heading)`,
      evidence: 'Every individual solution page must include "## What This Proves / What This Does Not Prove".',
      rerun: 'npm run check:schema',
    });
  }
}

// Validate machine-readable preview-register.yml
const previewRegisterPath = path.join(ROOT, 'preview-register.yml');
if (!fs.existsSync(previewRegisterPath)) {
  failures.push({
    target: 'preview-register.yml',
    evidence: 'Missing required machine-readable preview-register.yml at repository root.',
    rerun: 'npm run check:schema',
  });
} else {
  try {
    const reg = yamlLoad(fs.readFileSync(previewRegisterPath, 'utf8'));
    const allowed = new Set(reg?.allowed_statuses || []);
    const features = Array.isArray(reg?.features) ? reg.features : [];
    if (features.length === 0) {
      failures.push({
        target: 'preview-register.yml',
        evidence: 'preview-register.yml must contain at least one feature entry.',
        rerun: 'npm run check:schema',
      });
    }
    for (const f of features) {
      if (!f.feature_id || !f.title || !f.status || !allowed.has(f.status)) {
        failures.push({
          target: `preview-register.yml (${f.feature_id || 'unnamed'})`,
          evidence: `Invalid or missing feature_id, title, or status "${f.status}".`,
          rerun: 'npm run check:schema',
        });
      }
      if (!f.status_source_url || !/^https:\/\//.test(f.status_source_url)) {
        failures.push({
          target: `preview-register.yml (${f.feature_id || 'unnamed'})`,
          evidence: 'Every feature entry requires an https:// status_source_url.',
          rerun: 'npm run check:schema',
        });
      }
      if (!f.last_verified_utc || !isoDateRe.test(f.last_verified_utc)) {
        failures.push({
          target: `preview-register.yml (${f.feature_id || 'unnamed'})`,
          evidence: 'Every feature entry requires an ISO YYYY-MM-DD last_verified_utc date.',
          rerun: 'npm run check:schema',
        });
      }
    }
  } catch (err) {
    failures.push({
      target: 'preview-register.yml',
      evidence: `Unable to parse preview-register.yml: ${err.message}`,
      rerun: 'npm run check:schema',
    });
  }
}

reportAndExit('schema', failures, `validated ${files.length} documentation files + preview-register.yml against trailwright.yml schema.`);
