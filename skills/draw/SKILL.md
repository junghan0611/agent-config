---
name: draw
description: "draw, 그려서 보여줄게, 이미지·스크린샷에 박스나 화살표 표시. 로컬 편집창을 열고 저장 예정인 Denote 스타일 PNG 경로를 먼저 알려준다."
---

# Draw

| Task | Action |
| --- | --- |
| GLG asks to draw or mark an image | On the graphical desktop, run `python3 "{baseDir}/scripts/draw.py"` once. Tell GLG the `Planned PNG:` path and that **Save PNG** writes it. Return the turn; do not wait or poll while GLG edits. |
| GLG says it is saved | Read that exact path if asked. A planned path is not a receipt; if it does not exist, ask GLG to save or cancel. Do not guess based on the newest file. |
| No graphical display | Explain that the window must open on GLG's desktop. Do not open a remote listener, start a new sibling, or copy files between machines automatically. |

The window starts on a white canvas. Drag with **Pen** to sketch, or choose **Text**, click a position, type, and press **Add text**. Drag a placed text box to move it; Ctrl+drag (or **Move**) moves any mark, and Ctrl+Z undoes. An image is optional: open, drop, or paste one to annotate with the same tools, **Box**, or **Arrow**. **Save PNG** saves once to `~/sync/screenshot/YYYYMMDDTHHMMSS--draw.png` (KST). **Cancel without saving** ends the session without writing. Closing the window is not a save; an unfinished session expires after 30 minutes. No draft injection, model call, or upload by this tool; the screenshot folder may already sync between devices. Only save images approved for that folder. Pass the path explicitly in Pi, pi-durable or Claude Code. See [implementation and tests](scripts/README.md).
