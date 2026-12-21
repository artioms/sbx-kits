# Cline agent mixin

Installs the [Cline](https://cline.bot/) CLI and configures its default provider and model for Docker Sandbox shell workloads.

## Usage

```bash
sbx run shell \
  --name sbx-cline \
  --kit ./agents/cline \
  --kit ./runtimes/node \
  --kit ./credentials/llm \
  --kit-arg node.version=24 \
  /Users/user/Dev/project
```

The `cline` launcher is a Node.js script. Omit the Node runtime kit only if the workload already provides Node.js 22.15 or newer, which the launcher needs to trust the operating system's certificates. Run `cline` for the interactive interface or `cline "Your task"` for a one-shot task. Cline auto-approves tools by default; pass `--auto-approve false` to review them.

## Arguments

| Argument | Default | Purpose |
| --- | --- | --- |
| `version` | `3.0.76` | Cline npm package version installed at build time |
| `model` | `openai/gpt-6-luna` | Default model in `provider/model` form; `openai` maps to Cline's `openai-codex` provider on `api.openai.com`, which sends the `store: false` that ChatGPT subscription credentials require; `local/<model>` maps to Cline's `openai-compatible` provider, which [`providers/local`](../../providers/local/) points at a model server on the host |
| `thinkingLevel` | `medium` | `low`, `medium`, `high`, or `xhigh`; empty keeps the provider default |

The values are written to `~/.cline/data/settings/providers.json`. No real API key is stored there (OpenAI models get the `proxy-managed` placeholder, which keeps the interactive UI from showing its sign-in screen): compose with [`credentials/llm`](../../credentials/llm/), which exposes `OPENAI_API_KEY` and `ANTHROPIC_API_KEY` as proxy-managed credentials.

The mixin disables auto-updates, makes shared skills available at `~/.agents/skills`, and installs its agent instructions at `~/.cline/rules/sandbox.md`.
