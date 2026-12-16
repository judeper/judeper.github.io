---
title: "US FSI Regulatory Baseline"
description: "Dated US financial-services regulatory records as of the 13 December 2026 evidence cutoff, separated into legally required, supervisory guidance, and Trailwright implementation choice."
page_kind: regulatory
legal_status: supervisory-guidance
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
obligation_tiers:
  - legally-required
  - supervisory-guidance
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - reg-occ-2026-13-mrm
  - reg-fed-sr26-2-mrm
  - reg-fdic-fil15-2026-mrm
  - reg-occ-2026-54-super-intel
  - reg-occ-2023-17-tprm
  - reg-occ-2026-46-tprm-prop
  - reg-fdic-fil58-2026-tprm-prop
  - reg-fdic-tprm-comment-ext
  - reg-fdic-fil74-2021-36h
  - reg-ncua-23-cu-07
  - reg-nydfs-500-landing
  - reg-nydfs-il20260910-cra
  - reg-nydfs-cl2024-07-ai
---

## Scope and how to read this page

This page records only what the frozen evidence records state, as of the evidence cutoff of 13 December 2026. It is informational and is not legal advice. It does not cover every regulator or every rule that may apply to your firm. For FINRA scope, see the [FINRA scope notice](/foundation/regulatory/finra-scope-notice/).

## Obligation tiers

| Tier | Meaning on this site | Instruments on this page |
| --- | --- | --- |
| `legally required` | Binding rules documented in the evidence records. | FDIC FIL-74-2021 computer-security incident notification rule; NCUA Letter 23-CU-07 (part 748 cyber incident notification rule); 23 NYCRR Part 500 (to the extent described on the NYDFS landing page). |
| `supervisory guidance` | Agency guidance that the records themselves describe as non-binding or as not setting enforceable standards, plus proposals and examiner resources. | Interagency Model Risk Management guidance; 2023 and proposed 2026 Third-Party Risk Management guidance; OCC Bulletin 2026-54; NYDFS Industry Letter of September 10, 2026; NYDFS Insurance Circular Letter No. 7 (2024). |
| `Trailwright implementation choice` | Operational patterns Trailwright suggests. They are not mandated by any instrument below. | See [Recommended checks](#recommended-checks-not-regulatory-requirements). |

## Incident-notification deadlines (legally required)

| Instrument | Legal status | Who | Notifies whom | After what trigger | By when |
| --- | --- | --- | --- | --- | --- |
| FDIC FIL-74-2021, Computer-Security Incident Notification Final Rule (joint final rule of the FDIC, the Federal Reserve Board, and the OCC) | `binding-rule` | FDIC-supervised banking organizations | The appropriate FDIC supervisory office or FDIC-designated point of contact, by email, telephone, or other similar methods the FDIC may prescribe | The banking organization determines that a computer-security incident that rises to the level of a notification incident has occurred | As soon as possible and no later than 36 hours after that determination |
| FDIC FIL-74-2021, bank service provider notice | `binding-rule` | A bank service provider | At least one bank-designated point of contact at each affected customer banking organization. If none was previously designated, the customer's chief executive officer and chief information officer, or two individuals of comparable responsibilities | The bank service provider determines it has experienced a computer-security incident that has materially disrupted or degraded, or is reasonably likely to disrupt or degrade, covered services provided to the banking organization for four or more hours | As soon as possible |
| NCUA Letter 23-CU-07, Cyber Incident Notification Requirements (part 748) | `binding-rule` | Federally insured credit unions | The NCUA, by calling 1.833.CYBERCU (1.833.292.3728) and leaving a voicemail, or through the NCUA Secure Email Message Center | The credit union reasonably believes it has experienced a reportable cyber incident, or receives a notification from a third party about one (whichever is sooner) | As soon as possible and no later than 72 hours. Applies beginning September 1, 2023 |
| 23 NYCRR Part 500 (NYDFS Cybersecurity Regulation) | `binding-rule` | Covered Entities operating under a NY Banking, Insurance, or Financial Services Law license/charter | New York Department of Financial Services (NYDFS Cybersecurity Portal) | Determination that a reportable cybersecurity event has occurred (23 NYCRR 500.17(a)) | As soon as possible and no later than **72 hours** after determination (annual executive/CISO compliance certifications require supporting documentation retained for **5 years**) |
| SEC Regulation S-P (2024 Amendments) | `binding-rule` | Covered broker-dealers, registered investment advisers, investment companies, and transfer agents | Affected individuals (with service-provider notice to covered institution within 72 hours under written policies) | Determination that unauthorized access to or use of sensitive customer information has occurred or is reasonably likely to have occurred | As soon as practicable, generally no later than **30 days** after becoming aware (subject to rule conditions and exceptions; larger entities: Dec 3, 2025; smaller entities: June 3, 2026) |
| FTC Safeguards Rule (16 CFR Part 314) | `binding-rule` | Nonbank financial institutions under FTC jurisdiction (distinct from SEC Regulation S-P) | Federal Trade Commission (FTC) | Discovery of a notification event involving unencrypted customer information of at least 500 consumers | As soon as possible and no later than **30 days** after discovery |

Notes drawn from the records:

- FIL-74-2021 defines a computer-security incident as an occurrence that results in actual harm to the confidentiality, integrity, or availability of an information system or the information it processes, stores, or transmits. The rule took effect April 1, 2022, with full compliance extended to May 1, 2022.
- For NCUA, the 72 hours begins when the credit union forms a reasonable belief that a reportable cyber incident has taken place. The letter states it pertains only to reporting under this rule, and that credit unions should be aware of other state or federal reporting requirements.
- For NYDFS, the retrieved landing page states that Covered Entities must implement and maintain risk-informed cybersecurity policies and programs, with specific requirements in 23 NYCRR Part 500. The page does not state an incident-notification deadline, so none is given here. Consult Part 500 and counsel for the deadline.

## Supervisory guidance

### Interagency Model Risk Management (April 17, 2026)

OCC Bulletin 2026-13, Federal Reserve SR 26-2, and FDIC FIL-15-2026 are each tagged `supervisory-guidance`. On April 17, 2026 the agencies issued revised model risk management guidance and rescinded existing guidance.

| Agency record | Rescinds or supersedes |
| --- | --- |
| OCC Bulletin 2026-13 | The "Model Risk Management" booklet of the Comptroller's Handbook; OCC Bulletin 1997-24, "Credit Scoring Models: Examination Guidance," including its Appendix; OCC Bulletin 2011-12, "Sound Practices for Model Risk Management: Supervisory Guidance on Model Risk Management"; OCC Bulletin 2021-19 (BSA/AML Interagency Statement on Model Risk Management and Request for Information) |
| Federal Reserve SR 26-2 | Supersedes and replaces SR 11-7, "Guidance on Model Risk Management" (April 4, 2011), and SR 21-8, "Interagency Statement on Model Risk Management for Bank Systems Supporting Bank Secrecy Act/Anti-Money Laundering Compliance" (April 9, 2021) |
| FDIC FIL-15-2026 | FIL-22-2017 and FIL-27-2021 |

Scope as printed in the records:

- OCC Bulletin 2026-13 states that generative AI and agentic AI models are novel and rapidly evolving and are not within the scope of the guidance. It also states that the agencies plan to issue in the near future a request for information that addresses model risk management generally and considers banks' use of AI, including generative AI and agentic AI.
- **Asset-size scope:** Most relevant to banking organizations with over \$30 billion in total assets (including Federal Reserve-regulated institutions under SR 26-2). OCC notes it may also be relevant to banks with \$30 billion or less that have significant model risk exposure; FDIC states FIL-15-2026 applies to all FDIC-supervised institutions but generally does not apply to models at banks with \$30 billion or less lacking significant model risk exposure.
- **Non-binding legal status:** The guidance does not set forth enforceable standards or prescriptive requirements. OCC states that non-compliance with it will not result in supervisory criticism; FDIC states that non-compliance with it alone will not.

### OCC Bulletin 2026-54, "Super Intelligence: Supervisory Framework" (November 4, 2026)

Tagged `examiner-resource`. Per the bulletin, the OCC issued a supervisory framework designed to support OCC examiners in evaluating banks' use of super intelligence (SI) in normal-course business activities.

- It does not establish supervisory expectations for banks. Banks are not expected to use it to assess their use of SI or their SI risk management, and it does not establish new regulatory expectations or enforceable standards.
- Examiners are instructed to tailor examinations to the materiality of the SI use case. Examiners may use the framework for community banks, tailored to size, complexity, and risk profile.
- It clarifies that examiners should not treat SI as a separate and distinct risk category and that banks are not required to define a separate SI risk appetite. Risk classification of SI use cases may be based on potential consequences, transfer of agency, and degree of human oversight rather than technical sophistication.
- The bulletin's footnote defines "Super Intelligence" as the technologies and systems previously encompassed by the term "Artificial Intelligence" as defined in 15 USC 9401(3), as well as the promise, potential, and rapidly advancing capabilities of those technologies.

### Third-Party Risk Management

| Instrument | Date | Status | What the record states |
| --- | --- | --- | --- |
| Interagency Guidance on Third-Party Relationships: Risk Management (OCC Bulletin 2023-17) | June 6, 2023 | `supervisory-guidance` (operative) | Issued by the OCC, the Federal Reserve Board, and the FDIC. Rescinds OCC Bulletin 2013-29 and OCC Bulletin 2020-10. OCC Bulletin 2002-16 and other OCC issuances are not rescinded and supplement the guidance. Applies to all OCC-supervised banks (national banks, federal savings associations, covered savings associations, and federal branches and agencies of foreign banking organizations) with third-party relationships. |
| Proposed Interagency TPRM Guidance (OCC Bulletin 2026-46; FDIC FIL-58-2026) | September 11, 2026 | `proposal` | Issued for public comment by the agencies (including the NCUA) to revise and replace existing third-party risk management guidance. The proposed guidance will not set forth enforceable standards or prescriptive requirements. Any finalized guidance would replace the 2023 guidance and certain supplemental resources. FDIC and OCC also issued a Joint Statement on Community Banks' Engagement with Core Service Providers with the FRB. |
| Comment period extension (joint release) | November 13, 2026 | `proposal` | The FDIC, Federal Reserve Board, NCUA, and OCC extended the comment period until December 16. Comments were originally due November 16. The release states that the proposal, like all supervisory guidance, is non-binding, and that when finalized the federal bank regulatory agencies plan to rescind existing third-party risk management guidance. NCUA also plans to rescind its existing guidance. |

Until a proposal is finalized, the 2023 guidance is the operative interagency guidance recorded here; the proposal is not.

### NYDFS supervisory guidance

- **Industry Letter, September 10, 2026** (`reg-nydfs-il20260910-cra`), tagged `supervisory-guidance`. Addressed to all entities regulated by NYDFS, it provides guidance on how to conduct and use the Risk Assessments required by the DFS Cybersecurity Regulation. The letter states that it does not create new obligations. It states that Risk Assessments must be reviewed and updated at least annually and whenever a change in business or technology causes a material change to cyber risk, and that Risk Assessments should consider emerging technologies such as the adoption or use of artificial intelligence.
- **Insurance Circular Letter No. 7, July 11, 2024** (`reg-nydfs-cl2024-07-ai`), tagged `supervisory-guidance`. Addressed to insurers authorized to write insurance in New York State and related entities, on the use of artificial intelligence systems and external consumer data and information sources in insurance underwriting and pricing. It states that it does not apply to Child Health Plus, Essential Plan, and Medicaid managed care coverage. It identifies the Department's expectations and states that it does not address phases of the insurance product lifecycle other than underwriting and pricing.

## Recommended checks (not regulatory requirements)

The following are operational patterns suggested by Trailwright. They are not required by any instrument above.

- Maintain a dated register of the instruments above with their legal status tag (`binding-rule`, `supervisory-guidance`, `proposal`, `examiner-resource`) so non-binding guidance and proposals are never conflated with binding law.
- Map each applicable incident-notification deadline to a named legal/incident owner using the [Responsibility Matrix](/foundation/responsibility-matrix/), separating technical alert evidence from institutional reportability determinations.
- Re-check proposed third-party risk management guidance, SEC recordkeeping proposals, and state AI rules in the [Post-Cutoff Watch Register](/foundation/regulatory/post-cutoff-watch/) before relying on them.

## Evidence provenance

Evidence cutoff date: `2026-12-13`. All records were retrieved on `2026-12-15`.

| Evidence ID | Source date | Retrieved on | URL | Section headings relied on |
| --- | --- | --- | --- | --- |
| `reg-occ-2026-13-mrm` | `2026-04-17` | `2026-12-15` | https://www.occ.gov/news-issuances/bulletins/2026/bulletin-2026-13.html | "Summary"; "Rescissions"; "Note for Community Banks"; "Highlights"; "Background" |
| `reg-fed-sr26-2-mrm` | `2026-04-17` | `2026-12-15` | https://www.federalreserve.gov/supervisionreg/srletters/SR2602.htm | "SR 26-2: Revised Guidance on Model Risk Management"; "Supersedes" |
| `reg-fdic-fil15-2026-mrm` | `2026-04-17` | `2026-12-15` | https://www.fdic.gov/news/financial-institution-letters/2026/agencies-revise-interagency-model-risk-management-guidance | "Summary"; "Highlights" |
| `reg-occ-2026-54-super-intel` | `2026-11-04` | `2026-12-15` | https://www.occ.gov/news-issuances/bulletins/2026/bulletin-2026-54.html | "Summary"; "Note for Community Banks"; "Highlights" |
| `reg-occ-2023-17-tprm` | `2023-06-06` | `2026-12-15` | https://www.occ.gov/news-issuances/bulletins/2023/bulletin-2023-17.html | "Summary"; "Rescissions"; "Note for Community Banks"; "Highlights" |
| `reg-occ-2026-46-tprm-prop` | `2026-09-11` | `2026-12-15` | https://www.occ.gov/news-issuances/bulletins/2026/bulletin-2026-46.html | "Summary"; "Note for Community Banks"; "Highlights" |
| `reg-fdic-fil58-2026-tprm-prop` | `2026-09-11` | `2026-12-15` | https://www.fdic.gov/news/financial-institution-letters/2026/proposed-interagency-third-party-risk-management-guidance | "Summary"; "Highlights" |
| `reg-fdic-tprm-comment-ext` | `2026-11-13` | `2026-12-15` | https://www.fdic.gov/news/press-releases/2026/agencies-extend-comment-period-proposed-third-party-risk-management | "Agencies Extend Comment Period for Proposed Third-Party Risk Management Guidance" |
| `reg-fdic-fil74-2021-36h` | `2021-11-18` | `2026-12-15` | https://www.fdic.gov/news/financial-institution-letters/2021/fil21074.html | "Summary"; "Highlights" |
| `reg-ncua-23-cu-07` | `2026-07-09` | `2026-12-15` | https://ncua.gov/regulation-supervision/letters-credit-unions-other-guidance/cyber-incident-notification-requirements | "Summary"; "Notification Framework"; "Timeframe" |
| `reg-nydfs-500-landing` | `2026-12-10` | `2026-12-15` | https://www.dfs.ny.gov/cybersecurity | "Cybersecurity Resource Center"; "Cybersecurity Resources"; "Cybersecurity Submissions"; "Featured Guidance" |
| `reg-nydfs-il20260910-cra` | `2026-09-10` | `2026-12-15` | https://www.dfs.ny.gov/industry_guidance/industry_letters/il20260910-cyber-risk-assessment | "Industry Letter"; "3. Scope and Coverage"; "5. Integration and Updates to Risk Assessments" |
| `reg-nydfs-cl2024-07-ai` | `2024-07-11` | `2026-12-15` | https://www.dfs.ny.gov/industry-guidance/circular-letters/cl2024-07 | "Insurance Circular Letter No. 7 (2024): Use of AI Systems in Insurance Underwriting"; "I. Purpose and Background" |
