# ai_stuffs

A personal collection of [Claude Code](https://claude.com/claude-code) customizations — subagents and skills.

There's no application code here, nothing to build, and no tests. The artifacts are Markdown files that Claude Code consumes, typically copied or symlinked into `~/.claude/`.

## Agents (`agents/`)

Subagent definitions. Each is a single Markdown file: YAML frontmatter (`name`, `description`, optional `tools`, `model`, `color`, optional `memory`) followed by the agent's system prompt.

| Agent | Model | What it does |
|-------|-------|--------------|
| `staff-engineer` | sonnet | Production-grade full-stack design and implementation; architecture and scalability decisions |
| `senior-python-engineer` | sonnet | Senior Python work: architecture, security, performance, tooling (UV/pytest/ruff/black), real tests |
| `frontend-engineer` | sonnet | React/Next.js/CSS/UX — builds and reviews front-end code |
| `react-native-expert` | sonnet | Cross-platform mobile (iOS/Android), native modules, performance |
| `code-refactorer` | haiku | Improves readability, maintainability, and performance of existing code |
| `unit-test-generator` | haiku | Comprehensive unit tests for TypeScript/React/Next.js/Electron |
| `git-committer` | haiku | Stages changes, writes Conventional Commits messages, commits/pushes — never bypasses hooks |
| `ux-designer` | sonnet | Premium UI polish plus UX flow / conversion optimization |
| `product-analytics-expert` | sonnet | GA4 & Amplitude instrumentation, funnels, retention, experimentation |
| `adtech-integration-specialist` | sonnet | Ad platform integration (AdSense/Ad Manager), placement, policy compliance, monetization |
| `video-tech-engineer` | sonnet | Video encoding/streaming, FFmpeg, transcoding pipelines, quality optimization |

### `agents/shadcn/` — shadcn/ui pipeline

A set of agents for building [shadcn/ui](https://ui.shadcn.com) interfaces. They depend on the shadcn MCP server and hand work off through `design-docs/[task-name]/` files:

`shadcn-requirements-analyser` (break a UI feature into components) → `shadcn-component-researcher` (gather APIs, examples, install commands) → `shadcn-component-builder` (produce the production component). `shadcn-quick-helper` is a standalone fast-path for adding a single component.

## Skills (`skills/`)

Reusable coding standards, loaded on demand. Each is a `<name>/SKILL.md` file.

- **`react-patterns`** — React/TypeScript conventions: layered engine/hooks/components architecture, JSDoc `@fileoverview`, typed prop interfaces, `React.memo`, the `cn()` utility, and Jest/RTL test structure.
- **`python-patterns`** — Python standards: type hints, Google-style docstrings, result-dict error handling, pytest layout, and Click CLI conventions.

## Usage

Copy or symlink an artifact into your Claude Code config to make it available:

```bash
ln -s "$PWD/agents/git-committer.md" ~/.claude/agents/git-committer.md
ln -s "$PWD/skills/python-patterns" ~/.claude/skills/python-patterns
```

See [CLAUDE.md](CLAUDE.md) for the agent/skill file formats and the conventions these definitions follow.
