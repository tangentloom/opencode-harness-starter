# Model, spending and orchestration policy

Last verified: 2026-12-26 (policy; model names, prices and quotas change and are not listed here on purpose)

This policy keeps agent work capable, affordable and predictable. The first setup session records your actual choices in [setup.md](setup.md).

## Model tiers - choose in this order

1. **Existing local tools/scripts.** If a script, search or deterministic tool can answer, use it. It is cheapest and most reliable.
2. **An already-available local model when suitable.** Use only if a local runtime is already set up and healthy, the task fits its ability, and it does not need secrets or broad tool access. Check the service read-only first. Never switch GPU/hardware modes or change sharing just to make it available.
3. **Included or free tier, while quota lasts.** Fine for short read-only work. Stop on quota/provider errors - do not retry repeatedly or hop to another free provider automatically.
4. **Low-cost paid plan already covered by the user.** Prefer a strong default model for planning/edits and a cheaper model for bounded review or routine subtasks when the provider offers one.
5. **Pay-as-you-go or overage** is last and needs the explicit approval gate below.

Discover what is actually available in OpenCode:

```bash
opencode models
```

Model IDs, prices, quotas and plan names change quickly. Do not hard-code them in this repo from memory. Check the provider's console or current docs, and record only your chosen default, optional cheaper subagent model, and budget rule in [setup.md](setup.md) with the date.

## Paid-model approval gate (mandatory)

Get explicit approval through the `question` tool **before** any of these:

- calling a pay-as-you-go / usage-billed model outside an already-covered plan;
- turning on paid overage, extra usage, "use balance", automatic top-ups or an upgraded plan;
- adding a new provider that can bill you;
- letting an agent enable training-data sharing / contributor settings to unlock a model;
- retrying a failed paid run with a different or larger paid model.

The approval request must state:

1. the exact model and provider;
2. which cheaper tiers were tried or why they are unsuitable;
3. call scope (one bounded call, an agent with a step cap, or a small batch);
4. an honest cost estimate, or "unknown" plus why;
5. a hard cap in calls/tokens/USD if the provider supports one;
6. what you will record afterward.

No paid swarms, no "just try a few" retries. Record actual usage/cost after the call if the provider or OpenCode reports it. If it is not reported, say so honestly instead of inventing a number.

Never enable paid overage, extra-usage balance or training-data sharing silently. If an error says a free/plan quota is exhausted, stop and report it; the user decides what is next.

## Default model choice in the first session

- Pick a default model that fits the provider/subscription the user already has and a budget they state. If they have no paid plan, start with a free/included model or local model and treat paid options as an explicit upgrade decision.
- If the provider offers a cheaper capable model for bounded review or extraction, the user may choose it as the subagent/utility model. Keep the selected IDs in [setup.md](setup.md).
- Record a rule like "No paid calls without approval; hard cap $X" in [setup.md](setup.md). If no cap is set, the effective cap for pay-as-you-go is **zero** until the user sets one.
- Re-check `opencode models` when a model fails or disappears; do not keep retrying a stale model ID.

## Subagents

Subagents are for independent work that can run in parallel or isolated context. They start fresh and are not cheaper by themselves - the model and task size decide cost.

- Give each subagent all context it needs (paths, goal, constraints, output format) because it cannot see the parent conversation.
- One tight task per subagent; no open-ended "explore everything".
- Use a fixed model appropriate for the task. A cheaper read-only auditor is useful for review; an implementation worker can be bounded to a worktree or temp copy.
- Suggested limits unless the user sets different ones: at most 3 active subagents, step cap, read-only where possible, final reply under 450 words plus artifact paths, no full logs or file dumps.
- Subagents must not call other subagents or switch models/providers. Stop immediately on quota/provider errors and report them.
- A subagent never inherits permission to spend money. Any paid subagent call must be included in the approved scope of a paid-call gate, or use an already-covered plan the user approved for that use.

## Context hygiene

Long sessions cost more and get less accurate. Keep context clean:

- Orient with `docs/INDEX.md`; read only the topic docs needed for the task.
- Search before reading whole files; read slices and cap large outputs.
- When a command can produce thousands of lines, write output to a file and return the path plus a summary. Keep short excerpts only.
- Do not print common secret-bearing files: `.env`, auth stores, private keys, provider tokens, session exports containing credentials.
- Use a fresh session for a new topic, and leave state in `docs/journal/` or a short handoff artifact so the next session can orient.
- Batch independent read-only checks where the client supports it. Narrate before and after - speed is not a reason for silence.

## Local models and downloads

- A local model is optional and should be chosen for privacy, offline use or cost reasons - not because it is fashionable.
- Before proposing a download, check CPU, RAM/VRAM, free disk on persistent storage, and whether the hardware is shared with VMs/containers. Do not assume it is free.
- State model/quantization, download size, memory needed, runtime route (Docker/native) and how to remove it. Ask for approval; a large download is never part of the silent baseline.
- Store weights outside the repo on persistent array storage, with a named volume or bind mount. Never commit weights or place them in `/boot` or volatile `/root`.
- Bind local model servers to localhost/LAN/tailnet only. Do not expose an unauthenticated model server to the public internet.
- Verify with a real smoke prompt and record what worked in [setup.md](setup.md). If the machine cannot run it well, say so and stop - do not keep pulling larger models.

## Remote and hosted model caution

- Sending private source code or personal data to a hosted provider is a data-sharing decision. Prefer local models for sensitive material and do not paste secrets into any model prompt.
- Use provider auth flows (`opencode auth login`) rather than copying keys into repo files or chat.
- For subagents or tools that can reach the network, give the minimum access required. Review new MCP servers/tools before enabling.

## Policy changes

If a provider changes pricing, limits or model availability, note the verified change and date in [setup.md](setup.md) or the journal, and ask the user before changing the default model or budget rule.
