import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const steps = [
  { name: 'schema', script: 'check-schema.mjs', args: [] },
  { name: 'facts', script: 'check-facts.mjs', args: [] },
  { name: 'screenshots', script: 'check-screenshots.mjs', args: [] },
  { name: 'build', script: 'check-build.mjs', args: [] },
  { name: 'links', script: 'check-links.mjs', args: [] },
  { name: 'pagefind', script: 'check-pagefind.mjs', args: [] },
  { name: 'redirects', script: 'check-redirects.mjs', args: [] },
];

let failed = false;
for (const step of steps) {
  try {
    execFileSync(process.execPath, [path.join(__dirname, step.script), ...step.args], {
      stdio: 'inherit',
    });
  } catch {
    failed = true;
  }
}

if (failed) {
  console.error('\n[FAIL] npm run check failed — see 3-line diagnostics above.');
  process.exit(1);
}

console.log(`\n[PASS] npm run check — all ${steps.length} deterministic checks passed.`);
