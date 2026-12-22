---
name: council
description: >-
  Iterative multi-model quality review workflow using a 4-agent Council
  (Codex Sol, Codex Astra, Claude Opus, Gemini Neon). Use whenever the user asks
  to run a council, get council review/refinement, or iterate work against
  mockups/specs until all four models rate it 8/10 or higher (up to 10 rounds).
---

# Council Skill — 4-Agent Cross-Model Evaluation & Refinement Loop

Run an iterative build-and-critique loop where you perform the work, hand off the
result plus all reference materials (mockups, specs, live renders, diffs) to four
independent model evaluators, and refine until **all four** score the work
**8.0 / 10 or higher** (or until **10 rounds** complete).

## Council Roster

First call `orchestrator_capabilities` once to resolve the active
`providerInstanceId`, `driverKind`, and model IDs in this environment, then
delegate to all 4 seats in parallel via `delegate_task` (`role: "review"`,
`mode: "async"`, `isolation: "shared"`):

| Seat | Display Name | Target Model | Suggested `options` |
| :--- | :--- | :--- | :--- |
| 1 | **Codex Sol** | `gpt-6.2-sol` | `{ "reasoningEffort": "high" }` |
| 2 | **Codex Astra** | `gpt-6.2-astra` | `{ "reasoningEffort": "high" }` |
| 3 | **Claude Opus** | `claude-opus-5-5` | `{ "effort": "high" }` |
| 4 | **Gemini Neon** | `gemini-4-neon` | `{ "thought_level": "high" }` |

*(If any of those exact models aren't available in the user's setup, tell them
which seats are missing or substitute the closest available frontier models they
approve.)*

## Procedure

### 1. Execute the Work & Assemble Evidence
1. Complete the implementation, asset generation, build, and live verification.
2. Place **all reference materials** (target mockups, specs, design briefs) and
   **all current outputs** (live screenshots, renders, diffs, test reports) at
   readable absolute file paths inside the workspace or scratch directory so
   every cross-provider reviewer can inspect them directly.
3. Inspect the outputs yourself first to catch obvious defects before convening
   the Council.

### 2. Convene All Four Council Members in Parallel
In a single turn, launch all 4 evaluators via `delegate_task` (`mode: "async"`,
`role: "review"`, `isolation: "shared"`), giving each one:
- Clear context on what was built and what round this is (`Round K of 10`), plus
  prior-round context/diffs in Round 2+.
- Exact absolute paths to **every reference material** and **every current output**
  to evaluate against them.
- Explicit scoring instructions:
  - Inspect every reference file and current output file directly before scoring.
  - Score strictly on a **1–10 scale** (decimals allowed, e.g., `6.5 / 10`)
    against the reference materials and user goals — be honest and rigorous,
    never inflate scores.
  - Return:
    1. **Overall Score (`X.X / 10`)** (plus any variant sub-scores if relevant).
    2. **What Matches Well** (concise bullets).
    3. **Top Concrete Fixes Required to Reach 8.5–9.0+/10** (ranked by
       visual/functional impact, referencing exact files/systems where helpful).
  - Do **not** edit files — review only.

After launching all 4 tasks, end your turn (no polling) and wait for completion
notifications, then read any unread summaries with `task_status`. Use fresh
`delegate_task` reviews each round for unbiased scoring.

### 3. Check the Exit Gate
Track every round in a running ledger:

| Round | Codex Sol | Codex Astra | Claude Opus | Gemini Neon | Min | Avg | Gate (`All >= 8`) |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |

- **PASS (Done):** All four reviewers score **8.0 / 10 or higher**
  (`min >= 8.0`). Stop the loop and deliver the final report.
- **CONTINUE:** If **any** reviewer scores below `8.0` AND `round < 10`:
  1. Synthesize the consensus Top 3–6 highest-impact fixes (prioritizing issues
     flagged by multiple seats and anything dragging down the lowest score).
  2. Implement the fixes thoroughly.
  3. Rebuild, re-verify, and capture fresh round outputs (e.g., `council_r2_*`).
  4. Convene the next Council round (Step 2).
- **CAP (10 Rounds):** Stop after Round 10 if reached, and report the final
  scores, progression table, and remaining gaps transparently.

### 4. Final Report to User
Present:
- The full round-by-round **Council Score Ledger**.
- Key improvements made across rounds.
- Final verified outputs (screenshots and clickable links to modified files).
