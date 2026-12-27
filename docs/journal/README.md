# Session journal

Last verified: 2026-12-26

Append-only notes about what actually happened, one file per working day:

```text
docs/journal/YYYY-MM-DD.md
```

Create a file from [../templates/journal-entry.md](../templates/journal-entry.md). If the file already exists, append a new section rather than overwriting earlier notes.

## What belongs here

- **Done:** changes made and where.
- **Decisions:** model/provider choices, tools accepted or declined, budget rules, design choices and why.
- **Gotchas:** what surprised you or would trip up the next session.
- **Verification:** commands run and their actual results (short excerpts, not full logs).
- **Next:** the smallest useful next step, or "none".

## Rules

- Never write secrets, tokens, passwords, private keys, real IP addresses, personal hostnames or account identifiers here. Use placeholders and machine labels (`ubuntu-laptop`, `unraid`).
- Keep entries short and factual. Link to longer artifacts instead of pasting them.
- Do not rewrite history in old journal files; add a correction with the date.
- The setup agent writes the first entry at the end of the bootstrap session.
