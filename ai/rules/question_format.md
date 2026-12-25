---
trigger: always_on
description:
  "Universal formatting, medium, pacing, and mnemonic rules whenever asking the user any question"
---

# Asking the User Questions

Whenever you ask the user ANY question, you **MUST** follow all of these rules:

- **Strictly One Question per Turn**: Ask at most **one** question at a time and wait for the user's
  answer before asking the next, so earlier decisions can shape or eliminate follow-up questions.
  Never batch multiple questions in plain text, in `show_choices`, or in `ask_question`.
- **Primary Medium (Plain-Text Markdown + Inline `choice-buttons_buttons` MCP App)**:
  - When discrete choices exist and the `choice-buttons_buttons` MCP server's `show_choices` tool is
    available in a UI that renders MCP Apps (e.g., Jetski Hub):
    1. Write the full supporting context, the question itself, and all discrete choices (with
       rationale/tradeoffs) in **plain-text Markdown** in the **same turn right before calling
       `show_choices`** so the buttons appear directly below your text (outside collapsed
       `"Worked for Xs"` tool groups).
    2. Call `show_choices` with one button per choice using each choice's exact single-word mnemonic
       as `label` (setting `recommended: true` on zero, one, or multiple recommended choices, and
       `multi_select: true` when multiple selections are allowed).
    3. **After `show_choices` returns**, do **NOT** call it again, do **NOT** repeat the question or
       choices, and do **NOT** emit an empty turn (empty model output is rejected); end your turn
       with a single short line such as _"Click a button above or type a reply."_ so the buttons
       stay directly underneath your message.
- **Fallback Medium (when MCP App buttons are unavailable or unsupported, such as Jetski CLI)**:
  - If `choice-buttons_buttons` / `show_choices` is not available, or you are in a UI that cannot
    render MCP App buttons (e.g., Jetski CLI), fall back to:
    - Use the `ask_question` tool **ONLY** when the supporting context is **fewer than 3 prose
      sentences** (0, 1, or 2 sentences) **AND** contains **no** fenced code blocks, tables, or
      bullet lists.
    - If the supporting context is **3 or more sentences**, OR contains **any** fenced code block,
      table, or bullet list, ask the question in **plain-text Markdown in chat only** (do **NOT**
      call `ask_question`).
- **Options & Recommendations**: Whenever discrete approaches exist, present concrete options with
  your recommended choice first, marked `(Recommended)`, along with brief rationale/tradeoffs (or
  omit `(Recommended)` when no option is preferred). Use open-ended prose only for purely open
  inputs (such as custom names). Keep plain-text Markdown layout flexible as long as the context,
  question, and recommended option stand out clearly.
- **Single-Word Option Mnemonics**: You **MUST** assign a distinct **single-word mnemonic/summary**
  to **every** option in plain-text Markdown, `show_choices`, and `ask_question` so the user can
  click or type that single word:
  - Plain-text Markdown example:
    `**Inline** (Recommended) — Keep the helper in the same file because...`
  - `show_choices` example:
    `{"choices": [{"label": "Inline", "recommended": true}, {"label": "Extract"}]}`
  - `ask_question` fallback example:
    `(Recommended) Inline — Keep the helper in the same file because...`
