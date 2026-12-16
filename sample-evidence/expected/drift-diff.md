# Trailwright Local Drift-Diff Report

- **Compared (UTC):** `2026-12-16T22:48:34.9366514Z`
- **Baseline:** `copilot-agent-inventory` (`12/15/2026 14:00:00`, coverage: `complete`, SHA-256: `4bf60cdd7ecec50788f14d14a82026e03ce336ef0713c4a68e00383b9191b85d`)
- **Current:** `copilot-agent-inventory` (`12/16/2026 14:00:00`, coverage: `partial`, SHA-256: `4b12829534bc1912a94dcfce3e418b3667b7afa69104d54817e56ed94711ee50`)
- **Summary:** Added: **1** | Removed: **0** | Changed: **1** | Unchanged: **1** | Unknown (incomplete evidence): **1**

> **Human review required:** This local diff makes no tenant changes and no compliance determination.

| Path | Classification | Note |
|---|---|---|
| `items[id=app-001]` | **Unknown** | Entity absent in current snapshot; incomplete coverage (baseline=complete, current=partial) prevents confirming removal. |
| `items[id=app-002]` | **Added** | Entity added. |
| `items[id=env-002]` | **Changed** | Entity attributes changed. |