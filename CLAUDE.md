# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repository is

A personal collection of Claude Code customizations — subagent definitions (`agents/`) and skills (`skills/`). There is no application code, build system, test suite, or dependency manifest. The artifacts are Markdown files consumed by Claude Code itself, typically copied or symlinked into `~/.claude/agents/` and `~/.claude/skills/`.

Because there is nothing to build or run, work here is almost entirely authoring and editing Markdown. "Verification" means checking each file's frontmatter and content for correctness and consistency — not running a test suite. A quick frontmatter sanity check is worthwhile after edits (valid YAML, `name` matches filename, `description` within the cap); see the conventions below.

## Layout

- `agents/*.md` — 11 top-level subagents (general-purpose specialists).
- `agents/shadcn/*.md` — a 4-agent pipeline for building shadcn/ui UIs: `shadcn-requirements-analyser` → `shadcn-component-researcher` → `shadcn-component-builder`, plus a standalone `shadcn-quick-helper`. These depend on the shadcn MCP server (`mcp__shadcn__*` tools) and pass work through `design-docs/[task-name]/` files.
- `skills/<name>/SKILL.md` — reusable pattern/standards skills (`react-patterns`, `python-patterns`).
- `skills/review-loop/` — a *distributable* skill with extra nesting: the actual skill folder is `skills/review-loop/review-loop/` (SKILL.md + `personas/` reviewer briefs + `stacks/` idiom supplements), alongside `review-loop-skill.zip`, the shareable archive. After editing anything under `review-loop/review-loop/`, rebuild the zip: `cd skills/review-loop && rm review-loop-skill.zip && zip -r review-loop-skill.zip review-loop`.

## Agent file format (`agents/**/*.md`)

Each agent is a single Markdown file: YAML frontmatter, then the system prompt body. Frontmatter fields used here (in this order):

- `name` (required) — kebab-case, **must exactly equal the filename without `.md`**. Agents are referenced by `name`, so a mismatch is a real bug.
- `description` (required) — when Claude should delegate to this agent. **Keep it under 1,536 characters** (Claude Code truncates the combined description in the agent listing past that). Lead with the use case ("Use this agent when…"), use natural trigger phrases, and keep a "Use proactively…" clause where proactive dispatch is intended. Written as a `>-` folded YAML scalar. Do **not** embed `<example>`/`<commentary>` blocks or literal `\n` escapes — that older auto-generated style blows past the cap and gets truncated anyway.
- `tools` (optional) — comma-separated allowlist. **Omitting it inherits every tool.** Scope focused agents (e.g. `git-committer`: `Bash, Read, Edit, Glob, Grep`; the shadcn agents list their `mcp__shadcn__*` tools). Leave broad engineering agents (`staff-engineer`, `senior-python-engineer`, `frontend-engineer`, …) unscoped so they inherit all.
- `model` — `haiku`, `sonnet`, `opus`, a full model id, or `inherit`. Pick the cheapest tier that meets the task (`git-committer`/`code-refactorer`/`unit-test-generator` use `haiku`; most specialists use `sonnet`).
- `color` — display color (`cyan`, `blue`, `purple`, …).
- `memory: user` — opt-in to persistent cross-conversation agent memory (only `git-committer` uses it).

The body is the full system prompt: identity, non-negotiable rules, step-by-step workflow, and a self-check/completion checklist.

## Skill file format (`skills/<name>/SKILL.md`)

Directory name sets the invocation name (so `name:` must match the skill's own folder, e.g. `review-loop`); `SKILL.md` holds frontmatter (`name`, `description`) + body. Keep the body under ~500 lines and the `description` trigger-focused. None of the current skills restricts tools, so no `allowed-tools` is needed.

`review-loop` is procedural rather than a reference doc: it orchestrates a panel of reviewer subagents, loading each persona from its bundled `personas/*.md` and appending a `stacks/*.md` supplement. It is deliberately **self-contained and portable** — no machine-specific paths, no dependency on custom agents — and its learnings memory lives *outside* the skill folder (`.claude/review-loop-memory/`) so distributing the folder never ships accumulated memory. Preserve those properties when editing it. Adding a stack = new `stacks/<name>.md` + a row in SKILL.md's stack table.

## Conventions baked into the agents

When creating or editing agents, mirror the patterns already established — they encode the user's standing preferences:

- **Never bypass git pre-commit hooks** (`--no-verify` / `-n` is prohibited). On hook failure, fix the issues and retry.
- **Tooling:** prefer `fd` over `find`, `rg` over `grep`. Note: `fd` is not installed in every shell — fall back to `find` on a command-not-found.
- **Communication:** direct and honest, no flattery.
- **Portability:** agents are written to be project-agnostic — generic guidance, no hardcoded project names/libraries. Keep them that way unless an agent is deliberately project-specific.
- **Persistent-memory agents** include a "Persistent Agent Memory" section pointing at `~/.claude/agent-memory/<agent-name>/` and explain the `MEMORY.md` + topic-file convention.
