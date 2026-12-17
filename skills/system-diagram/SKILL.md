---
name: system-diagram
description: 복잡한 일·시스템·프로젝트를 한 장으로 설명한다. 역할·핵심·근거·미확인을 구분한 정적 구조도, 또는 실물 사진·신호 흐름·구성 전환·클릭 근거가 있는 대화형 HTML 계측/장비 지도를 만든다. 구성도, 도식화, 업무·데이터 흐름, 관계도, 권한 경계, 실사·사진형 다이어그램에 사용. 정적 그림은 좌표 없는 JSON이 기본이고 Mermaid를 기본으로 삼지 않는다.
---

# System diagram — one question, one view

| Want | Do |
|---|---|
| Start a figure | Copy `{baseDir}/examples/library.json`. Replace the question, nodes and relations. No coordinates or colors to write. |
| Render locally | `python3 {baseDir}/render.py input.json output.svg` (Graphviz `dot` on PATH). Use `output.dot` for a stdlib-only draft. No external service. |
| Identify and compare physical setups | Follow [the local photo map recipe](references/physical-photo-map.md): actual photographs, top-to-bottom signal path, scenario switch, and evidence on click. Use HTML when those interactions answer the question better than a static figure. |
| Check before handing over | Open the rendered image or each HTML scenario at the size the reader will use. Check ownership, direction, evidence and unknowns independently of the layout. |

1. **Ask one question.** Map the main structure at the level needed for the decision, with neighboring dependencies that matter. Don't combine a physical map, permission model and state machine merely because they share names. Group repeated components rather than shrinking the text.
2. **Mark two different things.** `mine: true` means the named reader/owner is actually responsible for this node, not merely interested in it. Say whose perspective it is in the title or notes if ambiguous. `core: true` means the node is central to the question. Neither implies the other; both can apply, or neither. The renderer uses a text badge for ownership and a thicker border plus text for core so the distinction survives grayscale. Don't guess ownership: write it under `unknown` when it matters.
3. **Put the small print next to its subject.** `detail` holds up to two short lines of known information that change the reader's understanding, not full logs or payloads. `unknown` holds up to two specific questions the reader needs answered (e.g. `복구 승인자`), displayed as `모름:`. Leave out unknowns that don't affect the question. Put a missing relationship on an edge only when naming both endpoints is meaningful; uncertain direction defaults to no arrow. Never promote a document claim to an observation or use `none` to mean proven absence.
4. **Make evidence and direction readable without color.** Node colors map to `actor`, `system` (default), or `data`; badges carry ownership/focus separately. Each edge states `observed`, `documented`, `proposed` or `unknown`; use a short `basis` for each observed or documented edge (source, date or compact source reference). Name the flow, medium or permission where helpful. Use `direction: "none"` for association, `"both"` only for genuine two-way flow; where command and status are distinct, label them separately. Use `notes` for scope/date and resolves for short references.
5. **Read the image, not the render exit code.** Confirm the answer, owner and key unknowns are visible at a glance and the arrows and source claims match the original. If the labels overlap or sight lines become confusing, shorten or regroup first; switch to a hand-tuned SVG when layout needs it. If the embedding document needs alt text, name the responsible actor, the central relationship and any decision-critical uncertainty without overstating the evidence. Keep JSON with the SVG for future edits; use PNG only when the destination needs it. Keep private inputs and any derived diagrams local unless publication is approved.

If `dot` is absent on a Nix host, run `nix shell nixpkgs#graphviz -c python3 {baseDir}/render.py input.json output.svg` when fetching the package is acceptable. `output.dot` needs neither Graphviz nor a fetch.

The local renderer is a convenient default, not a required output format. The same ownership, evidence and unknown rules apply to a hand-tuned or differently rendered figure.
