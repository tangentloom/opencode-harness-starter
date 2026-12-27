---
name: session-protocol
description: Standard start-to-finish workflow for non-trivial work - orient in the docs, plan, narrate, execute, verify with evidence, journal, and close with decisions.
---

# Session protocol

Use this for any non-trivial task in this workspace.

## 1. Orient before acting

- Tell the user in one or two lines what you are checking and why.
- Read `docs/INDEX.md`, then the relevant topic doc(s), `docs/toolbox.md`, and the latest `docs/journal/` entry for state.
- Check tools live (`command -v`, version, or a small test) instead of trusting an old note.
- If a decision, missing prerequisite or credential blocks you, ask with the `question` tool. Never ask the user to paste a secret into chat.

## 2. Plan in chat

Post a short plan:

- goal and constraints;
- definition of done;
- steps, each with its verification command;
- anything that would need destructive or external action (and therefore explicit approval).

Ask with the `question` tool only if a choice or assumption genuinely blocks the plan. Put the recommended option first.

## 3. Execute in the open

- Before each tool call or batch, say in one sentence what it will check or change.
- After each batch or milestone, give a one- or two-line update: found, changed, next. Surface failures immediately.
- Batch independent read-only checks where the client supports it; do not batch unrelated state changes.
- For long jobs, use background execution or the client's progress tool. Never poll or sleep in a loop.
- For remote work, write a script and pipe it over SSH or copy it; avoid fragile nested quoting. Use non-interactive flags.
- Edit on Ubuntu, run heavy or long work on Unraid in containers where that is the documented path. Respect any shared hardware or single-consumer rules the user records.

## 4. Verify with evidence

- Code change: run the relevant tests/build/lint and quote the result.
- Service or deployment: check the actual endpoint/status and quote it.
- File/config change: show `git diff` and validate syntax where possible.
- Documentation only: check links and claims against a live source; mark unknown items as not checked.
- If verification fails, fix and re-verify before reporting success. Never report "done" from a successful tool call alone.

## 5. Journal and finish

- Append to `docs/journal/YYYY-MM-DD.md` (create it from `docs/templates/journal-entry.md` if needed): done, decisions, gotchas, evidence, next steps.
- Update the affected topic doc and add any new doc to `docs/INDEX.md`. Update `docs/toolbox.md` only when a tool's installed state was actually checked.
- Do not commit or push unless the user approves; if approved, commit source and docs together and keep secrets/artifacts out.
- Finish with a concise summary of what changed, how it was verified, and what remains. If anything actionable remains, close with a `question` tool call with concrete options (recommended first) rather than a prose to-do list.
