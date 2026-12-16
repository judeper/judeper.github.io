# Security Policy & Support Boundary

## Support Boundary

Project Trailwright is an **unofficial, open-source community project** maintained in a personal capacity.

- **Not Microsoft Support:** Do not report Microsoft 365 tenant outages, Purview service bugs, licensing disputes, or Microsoft product vulnerabilities here. Report Microsoft product security issues to the [Microsoft Security Response Center (MSRC)](https://msrc.microsoft.com/report/).
- **Informational only — not legal, regulatory, audit, or compliance advice:** No SLA is offered, and nothing in this repository certifies regulatory compliance.
- **Read-only by design:** All Trailwright collector scripts are strictly read-only and do not store credentials or transmit tenant data to any third-party endpoint.

## Reporting a Vulnerability or Accidental Data Disclosure

If you discover:
1. A security flaw in a Trailwright PowerShell collector, CI script, or static site build (for example, unintended write permissions, command injection, or external asset fetch), or
2. Accidental exposure of a real tenant ID, UPN, domain, or credential in a public issue, pull request, or commit,

please **do not open a public GitHub issue**. Instead, use GitHub's private **Security Advisories** feature (`Security` → `Advisories` → `Report a vulnerability`) on `judeper/judeper.github.io`.

## Scope

- **In scope:** `solutions/**/*.ps1`, `scripts/**/*.mjs`, `.github/workflows/*.yml`, static site templates (`src/`), and published content under `src/content/docs/`.
- **Out of scope:** Microsoft cloud services themselves (report to MSRC), third-party dependencies upstream (report to their maintainers), or institution-specific tenant misconfigurations.
