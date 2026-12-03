# Claude Code agent mixin

Installs the [Claude Code](https://code.claude.com/) agent CLI and configures its defaults for Docker Sandbox shell workloads.

## Usage

```bash
sbx run shell \
  --name sbx-claude \
  --kit ./agents/claude \
  --kit ./credentials/llm \
  /Users/user/Dev/project
```

Claude Code ships as a native executable, so it does not need the Node runtime kit at run time. Run `claude` for the interactive interface or `claude -p "Your task"` for a one-shot task.

## Arguments

| Argument | Default | Purpose |
| --- | --- | --- |
| `version` | `2.1.335` | Claude Code npm package version installed at build time |
| `model` | `opus` | Default model: an alias (`opus`, `sonnet`, `haiku`) or a full model ID. Empty keeps the Claude Code default |
| `permissionMode` | `bypassPermissions` | Default permission mode: `default`, `acceptEdits`, `plan`, or `bypassPermissions` |

The arguments are passed to the sandbox lifecycle and written to `~/.claude/settings.json`. `bypassPermissions` is the default because the sandbox is the isolation boundary and a permission prompt nobody answers stalls a non-interactive session.

## Authentication

Compose with the [`credentials/llm`](../../credentials/llm/) kit. It exposes `ANTHROPIC_API_KEY` as a proxy-managed sentinel, and the sandbox proxy injects the real key on requests to `api.anthropic.com`. The settings file configures an `apiKeyHelper` that hands Claude Code the sentinel, so it neither asks to approve the key nor asks you to log in. Never add a real API key to the kit or image.

## Other configuration

- Auto-updates are disabled; change the `version` argument to upgrade.
- The first-run onboarding wizard is skipped.
- Shared skills are available at `~/.agents/skills`, linked as `~/.claude/skills` where Claude Code reads them.
- Agent instructions are installed at `~/.claude/CLAUDE.md`.
