# Models — sibling launch roster (2026-11-29)

Default: `backend: pi`, thinking `medium`. GLG adjusts effort per session; do not raise it automatically.
For a sibling request, resolve the model name below without asking again.

## Subscriptions

- Use the work subscriptions for GPT and Claude. Native Codex CLI uses the work account, and Pi uses the `openai-codex/` IDs below. `./run.sh quota` reports the Codex work account once as `codex-cli`.

## Work subscriptions and AGY ACP

| Name                 | Backend       | Model selector                 | Use                                                         |
|----------------------|---------------|--------------------------------|-------------------------------------------------------------|
| Opus                 | `pi`          | `entwurf/claude-opus-5-5`      | Claude work subscription via ACP                            |
| Sonnet               | `pi`          | `entwurf/claude-sonnet-5-5`    | Claude work subscription via ACP                            |
| Fable                | `claude-code` | `fable`                       | Latest Fable in native Claude Code when requested           |
| AGY Flash / Flash    | `pi`          | `entwurf/agy-gemini-3.8-flash` | Free AGY quota, primarily for ACP release smoke tests       |
| Terra / Terra (work) | `pi`          | `openai-codex/gpt-6.1-terra`   | Work subscription via Codex OAuth                           |
| Sol                  | `pi`          | `openai-codex/gpt-6.2-sol`     | Work subscription via Codex OAuth                           |
| Astra                | `pi`          | `openai-codex/gpt-6.2-astra`   | Work subscription via Codex OAuth                           |
| Luna                 | `pi`          | `openai-codex/gpt-6-luna`      | Work subscription via Codex OAuth                           |

- For Fable, use native `claude --model fable --effort medium` (`ccf`). For a fresh sibling, pass `backend: claude-code` and `model: fable`. Use the AGY Flash row for AGY ACP release smoke tests.
- For Pi ACP launches through `entwurf_fresh_call`, pass the exact catalog ID without a thinking suffix. Pi's `defaultThinkingLevel` is `medium`. A project override or GLG's explicit session choice takes precedence.

## OpenCode Go in Pi

| Name                | Exact model ID                    | Shell launcher | Launcher thinking | Use                            |
|---------------------|-----------------------------------|----------------|-------------------|--------------------------------|
| DeepSeek V4.1 Flash | `opencode-go/deepseek-v4.1-flash` | `piod`         | `high`            | Everyday coding                |
| Grok 4.7            | `opencode-go/grok-4.7`            | `pior`         | `medium`          | On request                     |
| GLM-5.3             | `opencode-go/glm-5.3`             | `piog`         | `low`             | On request                     |
| Kimi K3.1 Pro       | `opencode-go/kimi-k3.1-pro`       | `piok`         | `low`             | On request                     |
| MiniMax M3          | `opencode-go/minimax-m3`          | `piom`         | `low`             | On request                     |
| Qwen4 Max           | `opencode-go/qwen4-max`           | `pioq`         | `low`             | On request                     |
| Gemini 4 Argon      | `opencode-go/gemini-4-argon`      | `pioa`         | `low`             | Reference only because of cost |

- The thinking column records the local shell launchers. For active Go models, fresh siblings use the exact model ID in the table with `backend: pi`.
- Only the listed rails are authorized. OpenRouter is not a sibling inference rail.
- `pi --list-models` / `./run.sh models` inspect the catalog; they do not expand this roster.
