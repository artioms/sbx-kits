# OpenCode agent mixin

Installs the [OpenCode](https://opencode.ai/) 2 coding agent CLI and configures its default model for Docker Sandbox shell workloads.

## Usage

```bash
sbx run shell \
  --name sbx-opencode \
  --kit ./agents/opencode \
  /Users/user/Dev/project
```

OpenCode 2 is a standalone executable and needs no Node runtime kit. Run `opencode` for the interactive interface or `opencode run "Your task"` for a one-shot task. Compose with [`providers/local`](../../providers/local/) to use models from a server on the host.

## Arguments

| Argument | Default | Purpose |
| --- | --- | --- |
| `version` | `2.6.6` | OpenCode release installed at build time from GitHub releases |
| `model` | `openai/gpt-6-luna` | Default model in `provider/model` form; `local/<model>` selects a model from [`providers/local`](../../providers/local/) |

OpenCode 2 is published on GitHub releases rather than npm. The build downloads the Linux archive for the target architecture and verifies it against the release's `SHA256SUMS` before installing it.

The model value is passed to the sandbox lifecycle and written to `~/.config/opencode/opencode.json`, along with `"update": "disable"` because the kit pins the version. Docker Sandbox manages optional OpenAI and Anthropic credentials; do not add real API keys to the kit or image.

The mixin also makes shared skills available at `~/.agents/skills` and installs its agent instructions at `~/.config/opencode/AGENTS.md`.
