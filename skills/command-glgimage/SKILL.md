---
name: glg-image
description: "이미지 생성과 로컬 저장. ChatGPT 로그인 Codex 내장 image_gen만 사용하며 API 키나 유료 폴백 없이 실행한다. Denote 파일명 __brand_codex. '이미지 생성', '그림 뽑아', 'glg-image'."
compatibility: "Codex CLI with an existing ChatGPT login and built-in image generation"
---

# Image generation — subscription only

| Task | Use |
| --- | --- |
| Generate one raster image | Codex built-in `image_gen` with ChatGPT login. Use the approved prompt verbatim. |
| Save the result | Verify the new file in the current Codex thread's image cache; copy it without overwriting to `~/screenshot/YYYYMMDDTHHMMSS--<slug>__brand_codex.<actual-ext>` (KST). |
| Tool, login, quota, or save failure | Stop and report. No automatic retries, API-key route, paid fallback, or provider switch. |
| Use OpenCode Go | Use it for discussion, prompt drafting, and model-dependent image input. Do not mistake image input for generation. See [model roster](../../MODELS.md#opencode-go-in-pi). |

## Run with Codex

[Codex authentication](https://developers.openai.com/codex/auth/) distinguishes ChatGPT plan access from usage-based API-key access. Require `codex login status` to report ChatGPT login. The installed Codex `imagegen` skill documents built-in generation and its `$CODEX_HOME/generated_images/` cache; do not use its API-key fallback script.

Run from a private scratch directory outside project or journal trees, using only the prompt file approved for this provider:

```bash
{
  printf '%s\n' 'Call the built-in image_gen once with the exact prompt below; do not rewrite it or use scripts, a shell, an API key, or any fallback. Return only the saved local image path, or report unavailable.' '--- prompt ---'
  cat -- "$PROMPT_FILE"
} | env -u OPENAI_API_KEY -u CODEX_API_KEY -u OPENAI_BASE_URL \
  codex exec --ignore-user-config --ephemeral --skip-git-repo-check \
  --sandbox read-only --enable image_generation -c 'forced_login_method="chatgpt"' --json -
```

Check the reported path against the `thread.started` ID in the JSON events. Require a newly created regular file under that thread's `generated_images` directory. Verify the format and dimensions (`file`, `magick identify`) and use the actual extension. A text report without a matching file is not success. If the tool does not expose an image model ID, record `Codex built-in image_gen; exact image model undisclosed`. Do not report the CLI's text model as the image model or claim unlimited/free use.

Cyborg acceptance (2026-12-21, Codex CLI 0.172.0): the existing ChatGPT login produced one decoded 1254×1254 PNG with a synthetic prompt and no API key or fallback. This does not measure subscription usage charges or quota consumption.

## Autholog and GLGMAN

Use the existing `:PROMPT:` body as supplied, not the rest of the note or unrelated material. Open the output and check the prompt's visual constraints before reporting delivery. GLGMAN world context is needed only when composing a **new** scene; see [`commands/glg-image.md`](../../commands/glg-image.md). Keep the existing maker tags on historical images; do not relabel them.
