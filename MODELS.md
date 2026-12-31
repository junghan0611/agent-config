# Models — sibling launch roster (2026-12-18)

For a sibling request, use the backend and selector in the table. Pi defaults to `medium` thinking; GLG may choose effort per session. Do not raise it automatically.

## Subscriptions

- Claude uses the work subscription. GPT is one ChatGPT subscription: native Codex CLI and Pi `openai-codex/` share that login. `./run.sh quota` reports it once as `codex-cli`.

## Subscription models

| Name                 | Backend       | Model selector               | Use                                               |
|----------------------|---------------|------------------------------|---------------------------------------------------|
| Opus                 | `claude-code` | `opus`                       | Native Claude Code on the work subscription       |
| Sonnet               | `claude-code` | `sonnet`                     | Native Claude Code on the work subscription       |
| Fable                | `claude-code` | `fable`                      | Latest Fable in native Claude Code when requested |
| Terra                | `pi`          | `openai-codex/gpt-6.1-terra` | ChatGPT subscription via Codex OAuth              |
| Sol                  | `pi`          | `openai-codex/gpt-6.2-sol`   | ChatGPT subscription via Codex OAuth              |
| Astra                | `pi`          | `openai-codex/gpt-6.3-astra` | ChatGPT subscription via Codex OAuth              |
| Luna                 | `pi`          | `openai-codex/gpt-6-luna`    | ChatGPT subscription via Codex OAuth              |

- For Fable, use native `claude --model fable --effort medium` (`ccf`). For a fresh sibling, pass `backend: claude-code` and `model: fable`.
- For Pi ACP launches through `entwurf_fresh_call`, pass the exact catalog ID without a thinking suffix. Pi's `defaultThinkingLevel` is `medium`. A project override or GLG's explicit session choice takes precedence.

**Pi Opus is a separate opt-in trial:** `claude-code/claude-opus-5-6` is a Pi provider selector with the `pi-claude-code` extension loaded. It does not replace the native `claude-code` / `opus` entry above and is not a fresh-call default. See the [pinned command and observed limits](docs/harness-surfaces.md#pi-with-claude-code-as-a-model-provider--opt-in-trial).

## OpenCode Go in Pi

| Name                | Exact model ID                    | Shell launcher | Launcher thinking | Use             |
|---------------------|-----------------------------------|----------------|-------------------|-----------------|
| Gemini 4 Hydrogen   | `opencode-go/gemini-4-hydrogen`   | `pioh`         | `medium`          | On request      |
| Gemini 4 Neon       | `opencode-go/gemini-4-neon`       | `pion`         | `medium`          | On request      |
| DeepSeek V4.1 Flash | `opencode-go/deepseek-v4.1-flash` | `piod`         | `high`            | Everyday coding |
| Grok 4.7            | `opencode-go/grok-4.7`            | `pior`         | `medium`          | On request      |
| GLM-5.3             | `opencode-go/glm-5.3`             | `piog`         | `medium`          | On request      |
| Kimi K3.1 Pro       | `opencode-go/kimi-k3.1-pro`       | `piok`         | `medium`          | On request      |

- The thinking column records the local shell launchers. For active Go models, fresh siblings use the exact model ID in the table with `backend: pi`.
- Only the listed rails are authorized. OpenRouter is not a sibling inference rail.
- `pi --list-models` / `./run.sh models` inspect the catalog; they do not expand this roster. Pi's `images` column refers to **input**, not generation.
- [OpenCode Go](https://opencode.ai/docs/go/) has its own subscription login/key, independent of Google, xAI, and OpenAI API keys. For subscription-only use, leave **Use balance** off in the Go Console: it is the optional pay-as-you-go fallback. This repo does not change the account setting.
- Raster generation is a separate capability. On 2026-12-21 the public [models.dev `opencode-go` catalog](https://models.dev/api.json) listed 53 entries, 40 accepting images and none advertising image output. For example, Gemini 4 Argon, Grok 4.7, and GPT-6 Luna accept image input and advertise text output. This is catalog evidence, not a restriction on what a Go-powered agent can do with local tools, nor a test of unpublished endpoints. Use [`glg-image`](skills/command-glgimage/SKILL.md) for verified ChatGPT-subscription raster generation; use [`draw`](skills/draw/SKILL.md) or [`system-diagram`](skills/system-diagram/SKILL.md) for local annotation and diagrams.
