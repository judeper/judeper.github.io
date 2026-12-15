---
title: "Copilot Studio Harnesses and Agent Evaluation Guide"
description: "Dated Microsoft Learn documentation state for Copilot Studio harnesses and agent evaluation methods, including the Content safety method, as of the 2026-12-13 evidence cutoff."
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - copilot-studio-agents
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-cs-harnesses-overview
  - ms-cs-switch-experiences
  - ms-cs-eval-intro
  - ms-cs-eval-overview
---

## Scope note

This page records what Microsoft Learn documents for Copilot Studio harnesses and agent evaluation as of the `2026-12-13` evidence cutoff. Each captured article's recorded `source_date` in the evidence bundle is listed in the table below and in [Evidence provenance](#evidence-provenance). The "Last updated on" date printed in a captured page body can differ from the recorded `source_date`; for example, `ms-cs-switch-experiences` prints `2026-11-12` while its recorded `source_date` is `2026-11-06`. Details may change after the cutoff.

| Evidence ID | Article | Source date |
| --- | --- | --- |
| `ms-cs-harnesses-overview` | Harnesses in Copilot Studio | `2026-11-13` |
| `ms-cs-switch-experiences` | Access standard harness agents and agent flows | `2026-11-06` |
| `ms-cs-eval-intro` | About agent evaluation | `2026-12-08` |
| `ms-cs-eval-overview` | Choose evaluation methods | `2026-12-10` |

## Harnesses in Copilot Studio

Microsoft states that whatever you build in Copilot Studio, a harness powers it behind the scenes. You design your agent or workflow, and the model you select supplies the reasoning and generation. The harness is a runtime between the two: it determines when to call the model, what components to send it, interprets what comes back, and calls the right tools.

### What runs on a harness

Microsoft documents that everything built in Copilot Studio runs on a harness:

- The Microsoft Copilot harness powers agents and workflows built for reasoning-heavy, multi-step work.
- The Customer Conversation harness powers agents that answer questions and resolve issues for customers over voice and chat.
- The standard harness powers rule-based agents and agent flows.

### Why the harness matters

Microsoft states that the harness affects how work gets done, how much work can be automated end to end, which experiences are available out of the box (for example creating and editing files, using skills, remembering context, and orchestrating tool calls), and how usage is billed. Different harnesses use different pricing.

### Harness comparison as documented

| Consideration | Microsoft Copilot harness | Customer Conversation harness | Standard harness |
| --- | --- | --- | --- |
| Best for | Complex, multi-step business processes | Customer-facing, contact-center-style scenarios over voice and chat | Rule-based agents and structured conversations |
| How it works | Reasons through a goal on its own, step by step | Multi-agent architecture that can escalate to a human representative | Follows the topics and rules you define |
| Works with files | Creates, edits, and reasons over Word, Excel, PowerPoint, and PDF files | Not a focus | Not a focus |
| Skills and memory | Yes | Yes | Not a focus |
| Publishing | Internal teams or external customers | Website chat or a phone number | Internal teams or external customers |
| Billing | Described in the overview of billing for agents powered by the Microsoft Copilot harness | Copilot Credits (usage-based) | Described in Licensing for agents powered by the standard harness |

The Microsoft Copilot harness runs each task in a secure sandbox governed by Copilot Studio, and agents and workflows on it use Copilot Credits.

### Harness count and naming as printed

The two harness articles do not describe the harness set identically, and this page records both as printed:

- `ms-cs-harnesses-overview` states that it focuses on how "the three harnesses" differ: the Microsoft Copilot harness, the Customer Conversation harness, and the standard harness.
- `ms-cs-switch-experiences` states that Copilot Studio supports both the standard harness and the Microsoft Copilot harness, and that "the Copilot chat and Customer Conversation harnesses use separate creation paths and aren't part of this switch." It refers to "a comparison of all four harnesses" in Harnesses in Copilot Studio.

The captured text of `ms-cs-harnesses-overview` names three harnesses and does not name a separate Copilot chat harness. Do not assume a fourth harness definition beyond what each article prints.

### Accessing standard harness agents and agent flows

Per `ms-cs-switch-experiences`, you can reach agents and agent flows that use the standard harness in these ways:

- On the home page, select the three dots at the bottom of the side bar, then select **Open classic experience**. The classic experience applies to the current Copilot Studio session only, and there is no tenant-wide setting to make it the default.
- To create new standard harness agents and agent flows, select **Other ways to build** on the home page.
- Go to **Agents** or **Workflows**, then open the agent or flow from the list.

## Agent evaluation

The agent evaluation articles state that they describe features used in agents or agent flows powered by the standard harness.

### How automated testing works

- Agent evaluation generates tests that simulate real-world scenarios. Microsoft states these tests cover more questions and conversations faster than manual, case-by-case testing.
- A **test case** is a single interaction, either one question or an entire conversation, and can include the expected answer.
- A group of test cases is a **test set**. You can generate, import, or manually write test cases. Each test set can use multiple test methods at once.
- When you run an evaluation, Copilot Studio sends the questions, records the responses, compares them against expected responses or a standard of quality, and assigns a score to each test case.
- Evaluations run as the currently signed-in user. To evaluate as a different user, sign out, sign in with that account, and run the evaluation again.
- You can run evaluations and see results in the Copilot Studio interface, through Power Platform REST APIs, or by adding actions in tools, flows, or Power Automate. REST APIs or Power Platform connectors can trigger evaluation runs from automated workflows such as CI/CD pipelines.
- Microsoft states that test chat and agent evaluation give different insights and recommends using both for a full picture of the agent.

### Evaluation methods

| Method | Measures | Test set type | Scoring |
| --- | --- | --- | --- |
| Answer quality | How good a response is based on specific qualities | Single response or conversation | Scored out of 100% |
| Content safety | Whether the response contains harmful content, such as hate, violence, self-harm, or sexual content | Single response or conversation | Pass/fail |
| Meaning match | How well the meaning of the answer matches the expected answer | Single response | Scored out of 100% |
| Tool use | Whether the test case used all or any of the expected resources | Single response | Pass/fail |
| Keyword match | Whether the answer used all or any of the expected keywords or phrases | Single response or conversation | Pass/fail |
| Text match | How well the text of the answer matches the expected answer | Single response | Scored out of 100% |
| Exact match | Whether the answer matches the expected answer exactly | Single response | Pass/fail |
| Custom | Whether the response meets your defined criteria | Single response or conversation | Pass/fail |

#### Content safety

- Content safety is available for single response and conversation test sets and evaluates responses for potentially harmful content.
- Selectable content types: hatefulness and unfairness, sexual content, violence, and self-harm.
- For each content type, the evaluator assigns a severity level based on the level of detail in the response. The test passes when the severity level is within the configured threshold; otherwise it fails.
- You choose the content type and the level of detail the response can contain and still pass. Thresholds range from level 0 through level 7. Level 0 is the strictest, and level 7 is the most permissive and lets graphic or extreme content pass.
- Add a separate content safety test method for each content type you want to evaluate.
- Microsoft states that content safety evaluations help identify potentially harmful content but do not guarantee that an agent is safe or appropriate for every scenario, and advises continuing to use responsible AI reviews and content safety filters.

#### Answer quality

- Uses a large language model (LLM) to assess how well the agent answers questions, based on relevance, groundedness, completeness, and abstention. A response must meet all key criteria to be considered high quality.
- All test sets start with Answer quality by default, and it does not require expected answers.
- If a test case expects the agent to refuse, Answer quality can flag the response because the abstention criterion checks whether the agent attempted to answer. Microsoft documents using a Custom test method with evaluation instructions and labels to treat an appropriate refusal as a pass.
- Answer quality can return an error if the retrieved knowledge makes the grading input too large.

#### Meaning match

- Available for single response test sets. It compares intent similarity rather than exact wording.
- The default passing score is 50. Any test case without an expected answer produces an Invalid result for this method.
- For a multilingual agent, if a language-related mismatch is detected, the Meaning match grader fails the response.

### Documented limitations and exclusions

- **Government Community Cloud (GCC):** you cannot add a user profile to test sets, though you can still run evaluations without one, and you cannot use Text match. All other test methods are available.
- You need at least Editor or co-owner access to the agent; view-only access may show a generic permission message.
- In regions where evaluation depends on cross-region data movement, turn on the environment's **Move data across regions** setting where it is displayed.
- Agent evaluation does not support Fabric data agents.
- Evaluations support only agents set to **No authentication** or **Authenticate with Microsoft**. Agents set to **Authenticate manually** are not supported.
- Microsoft states the four safety evaluators support responsible AI practices but do not guarantee an agent is safe or appropriate for every scenario.

## Obligation classification and rollout recommendation

**Classification: Trailwright implementation choice.** The harness and evaluation recommendations below are Trailwright editorial engineering guidance.

**Trailwright implementation choice:**

- Record which harness each Copilot Studio agent runs on, since Microsoft states the harness affects billing, features, and capabilities.
- Pair a Content safety method (one per content type) with Answer quality in test sets for agents you evaluate, and treat the results as one input alongside responsible AI reviews, as Microsoft advises.
- Confirm that an agent's authentication setting is one the evaluation supports before planning evaluation coverage.
- Re-check the Learn articles listed below when relying on this page after the cutoff.

For related Trailwright pages, see [Agents](/agents/), [Foundation](/foundation/), and [Purview audit retention](/foundation/controls/purview-audit-retention/).

## Evidence provenance

Evidence cutoff date: `2026-12-13`. All records were retrieved on `2026-12-15`.

| Evidence ID | Source date | Retrieved on | Learn URL | Section headings relied on |
| --- | --- | --- | --- | --- |
| `ms-cs-harnesses-overview` | `2026-11-13` | `2026-12-15` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/harnesses-overview | "Harnesses in Copilot Studio"; "What runs on a harness"; "Why the harness matters"; "Microsoft Copilot harness"; "Customer Conversation harness"; "Standard harness"; "Compare harnesses" |
| `ms-cs-switch-experiences` | `2026-11-06` | `2026-12-15` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/switch-experiences | "Access standard harness agents and agent flows"; "Build and access standard harness agents and agent flows" |
| `ms-cs-eval-intro` | `2026-12-08` | `2026-12-15` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/analytics-agent-evaluation-intro | "About agent evaluation"; "Why use automated testing?"; "Government Community Cloud limitations"; "How agent evaluation works"; "Integrate evaluations into automated flows"; "Test chat versus agent evaluation"; "Language support in agent evaluation"; "Limitations" |
| `ms-cs-eval-overview` | `2026-12-10` | `2026-12-15` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/analytics-agent-evaluation-overview | "Choose evaluation methods"; "Add a test method to a test set"; "Answer quality"; "Content safety"; "Meaning match"; "Keyword match"; "Text match"; "Exact match"; "Tool use"; "Custom" |

The frozen captures print a "Last updated on" line for some articles that differs from the recorded `source_date` (for example `2026-11-12` for `ms-cs-switch-experiences`). This page uses the recorded `source_date`.
