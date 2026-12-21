# Local model provider mixin

Connects the OpenCode, Cline, and Pi agent kits to an OpenAI-compatible model server running on the host, such as [oMLX](https://omlx.ai/), LM Studio, Ollama, llama.cpp, or vLLM. Each agent in the sandbox can use a different model from the same server at the same time.

## Usage

Start the model server on the host, then compose this kit with the agents you want:

```bash
sbx run shell \
  --name sbx-local \
  --kit ./providers/local \
  --kit ./agents/opencode \
  --kit ./agents/cline \
  --kit ./agents/pi \
  --kit ./runtimes/node \
  --kit-arg node.version=24 \
  /Users/user/Dev/project
```

The agents keep their usual default models. Pick a local model inside each agent: `/models` in OpenCode, the model picker after choosing the OpenAI Compatible provider in Cline, or `/model` in Pi. To start an agent on a local model, pass it as that agent's model with the `local/` prefix:

```bash
  --kit-arg opencode.model=local/Qwen3.6-35B-A3B-4bit \
  --kit-arg cline.model=local/gemma-4-27b-it-4bit \
  --kit-arg pi.model=local/Qwen3.6-35B-A3B-4bit \
```

Use the model IDs the server reports; `local-models list` prints them inside the sandbox.

## Arguments

| Argument | Default | Purpose |
| --- | --- | --- |
| `port` | `8000` | Port of the model server on the host. oMLX and vLLM default to `8000`, LM Studio to `1234`, Ollama to `11434` |

The kit allows `localhost:<port>` and `host.docker.internal:<port>` in the sandbox network policy; the sandbox proxy maps `host.docker.internal` to the host's `localhost`. Agents reach the server at `http://host.docker.internal:<port>/v1`. To switch servers, recreate the sandbox with a different `port`.

## API key

If the server requires an API key (oMLX does once a main API key is set), store it on the host before creating the sandbox:

```bash
# The server is plain HTTP; sbx injects secrets only into HTTPS requests unless
# this is on (sbx 0.56.0 or later). It applies to sandboxes created afterwards.
sbx settings set secret.allowPlaintextHTTP localhost

# Store the key as the local-llm service secret; it prompts for the value
sbx secret set local-llm
```

`sbx secret ls` then lists `local-llm` as a global service secret. Add `--sandbox <name>` to scope it to one sandbox.

The kit declares `local-llm` as an optional, inject-only credential. The key never enters the sandbox: the agents send the placeholder key `local`, and the sandbox proxy replaces the `Authorization` header with `Bearer <key>` on requests to `host.docker.internal:<port>`. Without the secret, the kit runs unauthenticated.

To check the key from inside the sandbox, send a request without one; the proxy adds it:

```bash
curl -s http://host.docker.internal:8000/v1/models
```

## How each agent finds the models

A startup hook runs `local-models sync` on every boot. It adds a provider to each installed agent's configuration:

| Agent | Provider | Model list |
| --- | --- | --- |
| OpenCode | `local` in `~/.config/opencode/opencode.json` | Discovered from the server's `/v1/models`; the current list is also written so a first `opencode run` does not wait on discovery |
| Cline | `openai-compatible` in `~/.cline/data/settings/providers.json` | Fetched from the server's `/v1/models` by Cline's model picker |
| Pi | `local` in `~/.pi/agent/models.json` | Written by `local-models sync`; Pi cannot list models itself |

After loading a new model on the host, run `local-models sync` again for Pi; it reloads the file when `/model` opens. OpenCode and Cline pick up new models on their own. If the server is down at boot, the sync keeps the previous model list and the sandbox starts anyway.

Models the server marks as embedding, reranking, or audio models are left out of the lists the kit writes. OpenCode's discovery still shows them in `/models`.

## Limitations

- Claude Code is not configured; this kit covers OpenAI-compatible agents.
- The model must support tool calls and the context length the agent needs.
