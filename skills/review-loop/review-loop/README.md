# review-loop

A portable Claude Code skill: a multi-agent code-review loop that runs before
you commit. It spawns independent reviewer subagents — code correctness,
security, and UX — in parallel, each scoring the change 1–10, and iterates until
every reviewer is at 9+.

Two things make it worth keeping around:

- **Stack-aware.** A language-agnostic base review, plus idiom supplements for
  TypeScript/React, PHP/Laravel, Python, and Go — so the review speaks your
  stack.
- **It learns.** Each lens keeps a memory of what it's seen; reviews get sharper
  the more you run them. Memory is stored outside the skill (it's yours), so
  sharing the skill never shares your learnings.

**Self-contained.** The reviewer expertise and stack supplements are bundled in
this folder and loaded into generic subagents at review time — no dependency on
any custom agent, no machine- or project-specific paths baked in. Copy the
folder and it works anywhere.

## Install

Copy the whole `review-loop/` folder into either:

- `~/.claude/skills/review-loop/` — available in **all** your projects, or
- `<repo>/.claude/skills/review-loop/` — shared with your **team** via the repo.

Keep the `personas/` and `stacks/` subfolders with it. No restart needed; Claude
Code picks up skills on the next session (or run `/help` to list them).

## Use

```
/review-loop
```

or just ask: *"run the review loop before committing."* Claude self-reviews,
detects your stack, spawns the panel with prior learnings, fixes anything below
9, records new learnings, and hands off to commit (it won't push).

## Files

```
review-loop/
├── SKILL.md                     the procedure
├── README.md                    this file
├── personas/                    language-agnostic reviewer briefs
│   ├── code-reviewer.md
│   ├── security-reviewer.md
│   └── ux-reviewer.md
└── stacks/                      idiom supplements (code + security)
    ├── ts-react.md
    ├── php-laravel.md
    ├── python.md
    └── go.md
```

## Memory (generated locally, not part of the distributable folder)

The panel reads before and writes after each gate, one file per lens:

```
<repo>/.claude/review-loop-memory/{code,security,ux}.md   project conventions, recurring findings, accepted trade-offs
~/.claude/review-loop-memory/{code,security,ux}.md        general reviewing wisdom, across all projects
```

Created lazily on first use. These are **not** inside the skill folder, so:
copying the skill to share it carries none of your accumulated memory, and each
person (and each repo) grows its own. Commit the project-scope files if you want
the team to share a memory; keep them gitignored if you don't.

## Customize

- **Change the bar:** edit "9 or above" in `SKILL.md`.
- **Add a stack:** drop a `stacks/<name>.md` and add a row to the SKILL.md stack
  table.
- **Sharpen a lens:** edit the relevant `personas/*.md`.
- **Add/remove a reviewer:** add a `personas/*.md` + a panel row, or drop one.
- **Use your own tuned agents:** point the panel at their `subagent_type`
  instead of the generic default — the procedure is unchanged.
