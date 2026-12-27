# Prompting guide - getting good work from agents

Last verified: 2026-12-26

An agent is only as good as the request, the context it can reach and the verification you ask for. This guide is short on purpose.

## Anatomy of a good request

A useful request says most of these, briefly:

1. **Goal** - what outcome you want, in one or two sentences.
2. **Where** - repo/folder, relevant files, server alias or environment.
3. **Constraints** - what must not change, budget/model limits, privacy, time, compatibility.
4. **Definition of done** - the behaviour or artifact you expect.
5. **Verification** - the command(s) or check that prove it works.

Example:

```text
Add a --json flag to scripts/report.py so it prints a single JSON object with
keys "date" and "count". Keep the existing text output unchanged. Test it with
sample data in tests/fixtures/report.csv and run pytest. No new dependencies.
```

For read-only work, say so: "Investigate first and report; do not edit." For a larger task, ask for a short plan before edits.

## Skills

Skills are reusable procedures loaded by description, not always-on instructions. Good skills have a narrow trigger and concrete steps.

- If a skill exists for the task, name it: "Use the bootstrap skill."
- Keep project rules in the project's `AGENTS.md`; keep step-by-step procedures in skills; keep reference facts in docs.
- If a skill is wrong or missing a step, fix it after the task so the next session is better.

## Tools and subagents

- Let the agent use the cheapest tool that can do the job: a search for locating, a file read for context, a test for verification.
- Use subagents for independent, bounded work such as a read-only review or a parallel search; do not use them to avoid thinking about the task.
- Give a subagent a complete brief: paths, goal, constraints, output format and length. It starts fresh and cannot see your conversation.
- Keep subagent output compact (for example, under 450 words plus artifact paths). No subagent chains.
- Batch independent read-only checks for speed, but ask for a short update after each batch so you can redirect early.

## Working rhythm

The harness uses "work in the open":

- plan first (one to three lines);
- one sentence before each tool call/batch saying what it will do;
- one-line-ish updates after each batch: found / changed / next;
- decisions through the `question` tool when available, with a recommended option first;
- final summary: what changed, how it was verified, what remains.

This is not ceremony. It lets you catch a wrong assumption before the agent spends ten minutes or real money on it.

## Context hygiene

- Start from `docs/INDEX.md`; read the relevant topic doc, not all docs.
- Prefer search and targeted slices over dumping whole files or logs.
- Save long command output to a file and pass the path plus a short summary.
- Keep a journal entry with decisions and next steps so a fresh session can resume.
- Start a new session for an unrelated task instead of carrying a huge history.
- Never paste secrets, tokens or private keys into any session.

## Local chat models vs coding agents

- **Local/chat model:** quick explanations, brainstorming, summarising short text, brainstorming names. No tools, no secrets, advisory only.
- **Coding agent:** multi-step work across files and tools, shell commands, tests, deployments. It needs clear scope, approvals and verification.
- Do not expect a small local model to drive a long tool-using task well; do not send sensitive code to a hosted model when it needs to stay local.

## Anti-patterns

- Vague goals with no "done" condition or test.
- Silent multi-step tool chains that hide what the agent is doing.
- Asking the agent to "install everything needed" without a plan or budget.
- Letting an agent use a paid model, overage or training-data opt-in without approval.
- Pasting credentials instead of using interactive login or environment variables.
- Trusting "it works" without a quoted command result.
- Huge context dumps "just in case"; they cost more and hide the important parts.
- Committing generated artifacts, model weights or `.env` files.

## Useful follow-up phrases

- "Show me the plan and the exact commands first; don't change anything yet."
- "What did you actually verify? Quote the command output."
- "Which cheaper model or existing tool could do this instead?"
- "What is unknown or still risky?"
- "Update the docs and journal, show `git diff`, and don't commit yet."
