---
title: Immutable Blob Storage and Purview Preservation Lock
description: Supporting immutability controls contrasting Azure Storage Immutable Blob with Microsoft Purview Preservation Lock.
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: azure-supporting-service
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-azure-immutable-blob
  - ms-purview-preservation-lock
---

## Scope note

This page contrasts two separate Microsoft mechanisms. They protect different objects and are configured in different products. Product behavior below is drawn from the two cited Microsoft Learn pages; items labeled **Trailwright implementation choice** are editorial. Neither mechanism is required by this page's evidence for any specific Copilot or agent surface.

Source dates: the Azure page has Learn `ms.date` metadata of 2026-08-18, while its body prints "Last updated on 2026-08-25". The Purview page has `ms.date` metadata of 2024-06-10, while its body prints "Last updated on 2025-09-26".

## Azure Storage Immutable Blob

Immutable storage for Azure Blob Storage stores blob data in a write once, read many (WORM) state. While in that state, data can't be modified or deleted for a user-specified interval. It protects blob data in a storage account (an Azure supporting service); it does not govern Microsoft Purview retention policies.

### Policy types

- **Time-based retention policy**: objects can be created and read but not modified or deleted. After the retention period expires, objects can be deleted but not overwritten. Minimum interval is one day; maximum is 146,000 days (400 years).
- **Legal hold**: stores immutable data until the hold is explicitly cleared. A container-level legal hold requires one or more user-defined alphanumeric tags, such as a case ID or event name.

Both can be set together at the same level.

### Unlocked versus locked state

- A time-based retention policy is **unlocked** when first configured, for testing. An unlocked policy still protects against deletes and overwrites, but can be shortened, extended, or deleted.
- A **locked** policy can't be deleted. The retention period can be extended but not decreased. For a container-level locked policy, a maximum of five increases is allowed over its lifetime; version-level policies have no limit on increases.
- Microsoft states a time-based policy must be locked for the blob to be in a compliant immutable state for SEC 17a-4(f) and other regulatory compliance, recommends locking in a reasonable time (typically less than 24 hours), and does not recommend the unlocked state for anything other than short-term testing.

### Container-level versus version-level WORM

| Category | Container-level WORM | Version-level WORM |
| --- | --- | --- |
| Granularity | Container only; all blobs inherit the policy | Account, container, or blob version; precedence is Blob, then Container, then Account |
| Policy types | Time-based retention and legal holds | Account/container: time-based retention only. Blob level: both |
| Dependency | None | Versioning required |
| Hierarchical namespace (Azure Data Lake Storage) | Supported | Not yet supported |

### Other documented behavior

- Microsoft recommends immutability policies mainly for block blobs and append blobs, and recommends enabling blob soft delete before applying immutability policies.
- The feature is incompatible with point-in-time restore and last access tracking, and isn't supported in accounts with NFS 3.0 or SFTP enabled.
- Each container with a time-based retention policy or legal hold provides a policy audit log. Changes at the version level aren't audited. Microsoft states you are responsible for persistently storing Azure Activity log and resource log data as regulatory or other purposes may require.
- Microsoft states that Cohasset Associates evaluated immutable storage for blobs against financial services requirements, and that the report is in the Microsoft Service Trust Center. This page treats that as Microsoft's statement and does not adopt it as a compliance conclusion.

## Microsoft Purview Preservation Lock

Preservation Lock locks a retention policy or retention label policy so that no one, including a global admin, can turn off the policy, delete it, or make it less restrictive.

- **Locked retention policy**: can't be disabled or deleted; locations can be added but not removed; the retention period can be extended but not decreased.
- **Locked retention label policy**: can't be disabled or deleted; locations and labels can be added but not removed.
- A retention label policy can be locked only if it contains only labels that mark items as regulatory records.
- Adaptive policy scopes don't currently support Preservation Lock.
- Applying the lock requires PowerShell (`Set-RetentionCompliancePolicy` with `RestrictiveRetention` set to true); it isn't available in the UI. Administrators can't disable or delete the policy afterward, so Microsoft advises understanding the impact before locking.

## Keeping the two controls distinct

| Question | Azure Storage Immutable Blob | Purview Preservation Lock |
| --- | --- | --- |
| What is protected | Blob data in an Azure storage account | A retention policy or retention label policy |
| What is prevented | Modification and deletion of blobs during the interval or hold | Disabling, deleting, or reducing the policy |
| "Locked" means | A time-based retention policy that can't be deleted or shortened | A policy that can only be extended or increased |

Applying one does not configure the other.

## Trailwright implementation choice

- **Trailwright implementation choice:** treat neither control alone as establishing SEC Rule 17a-4(f) or CFTC compliance. Legal counsel must validate the recordkeeping architecture as a whole.
- **Trailwright implementation choice:** test in a non-production scope first, and document the owner and rollback expectations before any lock, since locked policies in both products can't be reversed.

## Related pages

- [Purview Audit Log Retention](/foundation/controls/purview-audit-retention/)
- [US FSI Regulatory Baseline](/foundation/regulatory/us-fsi-baseline/)
