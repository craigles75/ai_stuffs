# review-loop

A [Claude Code](https://claude.com/claude-code) skill that gates your commits
behind a panel of independent AI reviewers.

Run `/review-loop` before committing and Claude spawns three reviewer
subagents in parallel — **code correctness**, **security**, and **UX** — each
scoring the uncommitted diff 1–10. Anything below 9 gets fixed and re-scored by
the same reviewer until the whole panel is at 9+. Only then does it hand off to
commit (it never pushes). Independent passes catch what a single reviewer — or
the author's own bias — misses.

What makes it worth keeping around:

- **Stack-aware.** A language-agnostic base review, plus bundled idiom
  supplements for TypeScript/React, PHP/Laravel, Python, and Go, auto-detected
  from your repo — so the review speaks your stack.
- **It learns.** Each reviewer lens keeps a memory of what it's seen (project
  conventions, accepted trade-offs, false positives to stop raising), so
  reviews get sharper the more you run them. Memory is stored *outside* the
  skill folder — installing or sharing the skill never ships anyone's
  accumulated learnings.
- **Self-contained.** The reviewer personas and stack supplements are bundled
  files loaded into generic subagents at review time. No custom agents to
  install, no machine- or project-specific paths. Copy the folder and it works
  anywhere.

## Install

Grab **`review-loop-skill.zip`** (or copy the `review-loop/` folder directly)
and extract it into one of:

```sh
# personal — available in all your projects
unzip review-loop-skill.zip -d ~/.claude/skills/

# per-repo — shared with your team via the repo
unzip review-loop-skill.zip -d <repo>/.claude/skills/
```

You should end up with `.../skills/review-loop/SKILL.md` plus its `personas/`
and `stacks/` subfolders. No restart needed — Claude Code picks up skills on
the next session (run `/help` to confirm it's listed).

Working from a clone of this repo? Run `./install-home.sh` instead. It symlinks
`review-loop/` into `~/.claude/skills/`, so the installed skill follows the
checkout and a `git pull` updates it. Only do this with a repo you trust.

## Use

```
/review-loop
```

or just ask: *"run the review loop before committing."*

Claude then:

1. **Self-reviews first** — runs your typecheck, tests, linter, and
   live-verifies anything with a runtime surface, so the panel reviews real
   quality instead of catching obvious breakage.
2. **Spawns the panel in parallel**, each reviewer primed with its persona,
   your stack's idiom supplement, and prior learnings. Reviewers that have
   nothing to judge are skipped (a backend-only diff skips the UX reviewer).
3. **Fixes and re-scores** — findings below the bar get fixed and sent back to
   the *same* reviewer, keeping its context, until every score is ≥ 9.
4. **Records learnings and hands off to commit.** It won't push.

## What's in this folder

```
review-loop-skill.zip     the shareable archive — this is what you distribute
install-home.sh           symlinks the skill into ~/.claude/skills from a clone
review-loop/              the skill itself
├── SKILL.md              the procedure (panel, gate, memory protocol)
├── README.md             docs that travel with the skill
├── personas/             reviewer briefs: code, security, ux
└── stacks/               idiom supplements: ts-react, php-laravel, python, go
```

## Memory

The panel reads prior learnings before each review and records durable ones
after, one file per lens, created lazily on first use:

- `<repo>/.claude/review-loop-memory/{code,security,ux}.md` — this repo's
  conventions, recurring findings, accepted trade-offs. Commit these if you
  want the team to share a memory; gitignore them if not.
- `~/.claude/review-loop-memory/{code,security,ux}.md` — general reviewing
  wisdom, across all your projects.

## Customize

- **Change the bar:** edit "9 or above" in `SKILL.md`.
- **Add a stack:** drop a `stacks/<name>.md` and add a row to the stack table
  in `SKILL.md`.
- **Sharpen or add a reviewer:** edit `personas/*.md`, or add a new persona
  plus a panel-table row in `SKILL.md`.
- **Use your own tuned agents:** point the panel at their `subagent_type`
  instead of the generic default — the procedure is unchanged.

## Maintaining this folder

Everything under `review-loop/` is the distributable, so after editing any
file in there, rebuild the archive:

```sh
rm review-loop-skill.zip && zip -r review-loop-skill.zip review-loop
```

Keep the skill portable: no dependencies on custom agents, no machine- or
project-specific paths, and memory stays outside the skill folder.
