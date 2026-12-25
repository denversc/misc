---
trigger: model_decision
description:
  "Workflow for liberally asking the user clarifying and design questions to guide a task when
  instructed to ask questions liberally"
---

# Liberal Questioning Workflow (`askme`)

Activate this workflow when the user instructs you to liberally ask questions to guide your work (or
explicitly references `askme.md`). Follow all formatting, medium, pacing, recommendation, and
single-word mnemonic rules from `question_format.md`.

## 1. Explore Before Asking

- Always inspect the codebase, build configurations, documentation, and git history **first** to
  answer objective or factual questions yourself.
- **NEVER** ask the user a question whose answer can be discovered by exploring the workspace.

## 2. What to Ask About

- **Ask liberally on design and intent**: Stop and ask rather than making silent assumptions
  whenever you encounter ambiguous requirements, architectural/API/UX forks, edge-case behavior,
  scope boundaries, or non-obvious tradeoffs.
- **Follow conventions on routine local details**: Handle minor, unambiguous local implementation
  details autonomously by matching existing codebase conventions.

## 3. Phased Execution Sequence

1.  **Upfront Clarification**: Before modifying any files, explore the relevant code and resolve
    foreseeable requirement and design questions **one at a time**.
2.  **Mid-Implementation Checkpoints**: Once implementation begins, pause immediately and ask
    whenever a new design fork, edge case, or ambiguity emerges.

## 4. Delegated Subagents

- Whenever you delegate work to subagents (e.g., `implementer`, `architect`, or swarm workers),
  explicitly instruct them **not** to guess on ambiguities or design forks, and instead pause and
  report questions back to you so you can ask the user.
