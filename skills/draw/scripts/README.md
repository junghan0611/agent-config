# Local Image Markup

Run `python3 skills/draw/scripts/draw.py` from the repository root. The launcher prints the intended path immediately and opens the markup page in an Edge app window (desktop `xdg-open` if Edge is unavailable). No account, CDN, package install, or Pi extension is needed. The managed window uses a private session token and a short-lived loopback-only Python server. The destination directory must already exist; use `--dir` for an alternate directory.

Opening [`index.html`](index.html) directly is also supported for offline copy or ordinary browser download, without the predictable screenshot path.

1. Start on the white canvas with **Pen**, or open, drop, or paste a PNG, JPEG, or WebP. The source file is not changed.
2. Drag with **Pen**, **Box**, or **Arrow**. To label something, choose **Text**, click a position, type (multiple lines are allowed), and select **Add text**. Text is rendered as dark type in a white callout. With **Text** still selected, drag an existing text box to move it; **Move**, or Ctrl+drag (Cmd+drag on macOS) with any tool, drags any mark. **Undo** or Ctrl+Z reverts the last mark, text box or move.
3. In the managed window, click **Save PNG** to write the announced `YYYYMMDDTHHMMSS--draw.png` under `~/sync/screenshot/` without overwriting anything. Then pass the path to the intended agent. Alternatively, **Copy PNG** writes the image to your clipboard; nothing is pasted or submitted automatically. Click **Cancel without saving** to end the session early; closing the window alone does not save and may leave the session open until it expires after 30 minutes.

The clipboard workflow is for a browser and target terminal that share an image clipboard. A remote tmux/SSH seat may not share it; export the PNG and use an approved file transfer instead. Copying does not automatically attach or submit to any conversation. The browser keeps no annotation history; reloading drops the canvas. Saved files and OS/browser clipboard history remain under the operator's control. Markup is not redaction. Input is capped at 32 MiB; decoded images larger than 24 megapixels or 8192 px on either side are rejected after decoding.

Inspired by [`mitsuhiko/pi-draw`](https://github.com/mitsuhiko/pi-draw/tree/6e3d4b17fa881f5835fd6b45e7793783f685bf38)'s draw-to-PNG workflow. This implementation is independent: it replaces the tldraw/CDN canvas and automatic Pi draft insertion with a local image canvas and explicit PNG export.

## Offline smoke test

With Node and an existing Playwright install:

```bash
EDGE_BIN="$(command -v microsoft-edge)" \
PLAYWRIGHT_MODULE="$HOME/repos/3rd/outlook-access/node_modules/playwright" \
node skills/draw/scripts/test.cjs
```

The test uses an isolated headless browser and synthetic PNG. It verifies the white canvas, freehand pen, typed labels, moving labels and marks, image annotations, clipboard and download, plus managed local save to the announced path, cancellation and overwrite refusal. It does not drive a live agent or write to the real screenshot folder.
