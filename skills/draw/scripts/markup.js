"use strict";

const $ = (id) => document.getElementById(id);
const canvas = $("canvas");
const ctx = canvas.getContext("2d");
const kinds = new Set(["image/png", "image/jpeg", "image/webp"]);
const marks = [];
const history = [];
let image = null;
let draft = null;
let drag = null;
let textPoint = null;
let generation = 0;
let busy = false;
let finished = false;
const token = location.protocol === "http:" && location.hostname === "127.0.0.1" ? location.hash.slice(1) : "";
$("cancel").hidden = !token;

function status(text) { $("status").textContent = text; }
function hasContent() { return image !== null || marks.length > 0; }

function closeText() {
	textPoint = null;
	$("label-text").value = "";
	$("label-form").hidden = true;
}

function reset(next) {
	image?.close();
	image = next;
	marks.length = 0;
	history.length = 0;
	draft = null;
	drag = null;
	closeText();
	canvas.width = next?.width ?? 1280;
	canvas.height = next?.height ?? 720;
	$("shape").value = next ? "box" : "pen";
	$("color").value = next ? "#ff4038" : "#242936";
	render();
}

async function openImage(file) {
	if (busy) return;
	if (!file || !kinds.has(file.type) || file.size > 32 * 1024 * 1024) {
		status("Choose a PNG, JPEG, or WebP no larger than 32 MiB.");
		return;
	}
	const id = ++generation;
	try {
		const next = await createImageBitmap(file);
		if (id !== generation || busy) { next.close(); return; }
		if (next.width * next.height > 24_000_000 || Math.max(next.width, next.height) > 8192) {
			next.close();
			throw new Error("Image exceeds 24 megapixels or 8192 pixels per side.");
		}
		if ((marks.length || textPoint || draft) && !window.confirm("Replace the current drawing with this image?")) {
			next.close();
			return;
		}
		reset(next);
		status(`${image.width} × ${image.height}. Mark the image; export keeps the original unchanged.`);
	} catch (error) {
		if (id === generation) status(`Could not open image: ${error.message}`);
	}
}

function render() {
	ctx.clearRect(0, 0, canvas.width, canvas.height);
	if (image) {
		ctx.drawImage(image, 0, 0);
	} else {
		ctx.fillStyle = "#fff";
		ctx.fillRect(0, 0, canvas.width, canvas.height);
	}
	for (const mark of marks) paint(mark);
	if (draft) paint(draft);
	$("undo").disabled = busy || !history.length;
	$("copy").disabled = busy || !!textPoint || !hasContent();
	$("save").disabled = busy || !!textPoint || finished || !hasContent();
	$("cancel").disabled = busy || finished;
	$("blank").disabled = busy;
}

function layoutText(text) {
	const font = Math.min(80, Math.max(14, Math.round(canvas.width / 55)));
	const padding = Math.ceil(font / 3);
	const lineHeight = Math.ceil(font * 1.25);
	const limit = Math.min(font * 24, canvas.width - padding * 2);
	if (limit < font) return null;
	ctx.font = `600 ${font}px system-ui, sans-serif`;
	const lines = [];
	for (const paragraph of text.split("\n")) {
		let line = "";
		for (const char of paragraph) {
			if (line && ctx.measureText(line + char).width > limit) {
				lines.push(line);
				line = "";
			}
			line += char;
		}
		lines.push(line);
	}
	const width = Math.ceil(Math.max(...lines.map((line) => ctx.measureText(line).width))) + padding * 2;
	const height = lines.length * lineHeight + padding * 2;
	if (height > canvas.height || width > canvas.width) return null;
	return { width, height, lines, font, lineHeight, padding };
}

function textBox({ x, y, layout }) {
	const { width, height } = layout;
	return {
		x: Math.max(0, Math.min(x, canvas.width - width)),
		y: Math.max(0, Math.min(y, canvas.height - height)),
		width,
		height,
	};
}

function paintText(mark) {
	const { lines, font, lineHeight, padding } = mark.layout;
	const { x, y, width, height } = textBox(mark);
	ctx.fillStyle = "#fff";
	ctx.fillRect(x, y, width, height);
	ctx.strokeStyle = "#242936";
	ctx.lineWidth = 1;
	ctx.strokeRect(x + .5, y + .5, width - 1, height - 1);
	ctx.fillStyle = "#171a22";
	ctx.font = `600 ${font}px system-ui, sans-serif`;
	ctx.textBaseline = "middle";
	lines.forEach((line, i) => ctx.fillText(line, x + padding, y + padding + lineHeight * (i + .5)));
}

function paint(mark) {
	const { x, y, endX, endY, shape, color, points } = mark;
	if (shape === "text") return paintText(mark);
	const width = Math.max(2, Math.round(Math.max(canvas.width, canvas.height) / 400));
	ctx.lineWidth = width;
	ctx.lineJoin = ctx.lineCap = "round";
	ctx.strokeStyle = color;
	ctx.beginPath();
	if (shape === "pen") {
		if (points.length === 1) {
			ctx.arc(x, y, width / 2, 0, Math.PI * 2);
			ctx.fillStyle = color;
			ctx.fill();
			return;
		}
		ctx.moveTo(x, y);
		for (const [px, py] of points.slice(1)) ctx.lineTo(px, py);
	} else if (shape === "box") {
		ctx.rect(x, y, endX - x, endY - y);
	} else {
		const angle = Math.atan2(endY - y, endX - x);
		const head = Math.min(width * 5, Math.hypot(endX - x, endY - y) * 0.45);
		ctx.moveTo(x, y);
		ctx.lineTo(endX, endY);
		ctx.moveTo(endX - head * Math.cos(angle - 0.55), endY - head * Math.sin(angle - 0.55));
		ctx.lineTo(endX, endY);
		ctx.lineTo(endX - head * Math.cos(angle + 0.55), endY - head * Math.sin(angle + 0.55));
	}
	ctx.stroke();
}

function bounds(mark) {
	if (mark.shape === "text") return textBox(mark);
	const xs = mark.shape === "pen" ? mark.points.map((p) => p[0]) : [mark.x, mark.endX];
	const ys = mark.shape === "pen" ? mark.points.map((p) => p[1]) : [mark.y, mark.endY];
	const pad = Math.max(8, Math.round(Math.max(canvas.width, canvas.height) / 150));
	const x = Math.min(...xs) - pad;
	const y = Math.min(...ys) - pad;
	return { x, y, width: Math.max(...xs) + pad - x, height: Math.max(...ys) + pad - y };
}

// Topmost mark under (x, y); textOnly limits the search to text boxes.
function hit(x, y, textOnly) {
	for (let i = marks.length - 1; i >= 0; i--) {
		if (textOnly && marks[i].shape !== "text") continue;
		const b = bounds(marks[i]);
		if (x >= b.x && x <= b.x + b.width && y >= b.y && y <= b.y + b.height) return marks[i];
	}
	return null;
}

function translate(mark, dx, dy) {
	if (mark.shape === "text") {
		// Start from the clamped position so a box pinned to an edge moves at once.
		const b = textBox(mark);
		mark.x = b.x + dx;
		mark.y = b.y + dy;
		return;
	}
	mark.x += dx;
	mark.y += dy;
	mark.endX += dx;
	mark.endY += dy;
	if (mark.points) for (const p of mark.points) { p[0] += dx; p[1] += dy; }
}

function point(ev) {
	const rect = canvas.getBoundingClientRect();
	return [
		Math.max(0, Math.min(canvas.width, (ev.clientX - rect.left) * canvas.width / rect.width)),
		Math.max(0, Math.min(canvas.height, (ev.clientY - rect.top) * canvas.height / rect.height)),
	];
}

canvas.addEventListener("pointerdown", (ev) => {
	if (busy || draft || drag || ev.button !== 0) return;
	const [x, y] = point(ev);
	const shape = $("shape").value;
	// Move, or Ctrl/Cmd with any tool, drags any mark; Text drags an existing text box
	// instead of opening a new one.
	const moving = shape === "move" || ev.ctrlKey || ev.metaKey;
	const target = textPoint ? null : moving ? hit(x, y, false) : shape === "text" ? hit(x, y, true) : null;
	if (target) {
		canvas.setPointerCapture(ev.pointerId);
		drag = { mark: target, pointer: ev.pointerId, lastX: x, lastY: y, dx: 0, dy: 0 };
		return;
	}
	if (moving) return;
	if (shape === "text") {
		textPoint = { x, y };
		$("label-form").hidden = false;
		$("label-text").focus();
		render();
		return;
	}
	if (textPoint) return;
	canvas.setPointerCapture(ev.pointerId);
	draft = { x, y, endX: x, endY: y, pointer: ev.pointerId, shape, color: $("color").value };
	if (shape === "pen") draft.points = [[x, y]];
	render();
});
function extendDraft(ev) {
	const [x, y] = point(ev);
	if (draft.shape === "pen" && (x !== draft.endX || y !== draft.endY)) draft.points.push([x, y]);
	draft.endX = x;
	draft.endY = y;
}
function endDrag(ev) {
	if (drag?.pointer !== ev.pointerId) return false;
	if (drag.dx || drag.dy) history.push({ type: "move", mark: drag.mark, dx: drag.dx, dy: drag.dy });
	drag = null;
	render();
	return true;
}
canvas.addEventListener("pointermove", (ev) => {
	if (drag?.pointer === ev.pointerId) {
		const [x, y] = point(ev);
		const before = { x: drag.mark.x, y: drag.mark.y };
		translate(drag.mark, x - drag.lastX, y - drag.lastY);
		drag.dx += drag.mark.x - before.x;
		drag.dy += drag.mark.y - before.y;
		drag.lastX = x;
		drag.lastY = y;
		render();
		return;
	}
	if (draft?.pointer !== ev.pointerId) return;
	extendDraft(ev);
	render();
});
canvas.addEventListener("pointerup", (ev) => {
	if (endDrag(ev)) return;
	if (draft?.pointer !== ev.pointerId) return;
	extendDraft(ev);
	if (draft.shape === "pen" || Math.hypot(draft.endX - draft.x, draft.endY - draft.y) >= 3) add(draft);
	draft = null;
	render();
});
for (const type of ["pointercancel", "lostpointercapture"]) {
	canvas.addEventListener(type, (ev) => {
		if (endDrag(ev)) return;
		if (draft?.pointer !== ev.pointerId) return;
		draft = null;
		render();
	});
}

$("file").addEventListener("change", (ev) => {
	const file = ev.target.files[0];
	if (file) void openImage(file);
	ev.target.value = "";
});
document.addEventListener("paste", (ev) => {
	const file = [...ev.clipboardData.files].find((f) => kinds.has(f.type));
	if (!file) return;
	ev.preventDefault();
	void openImage(file);
});
document.addEventListener("dragover", (ev) => {
	if (ev.dataTransfer.types.includes("Files")) ev.preventDefault();
});
document.addEventListener("drop", (ev) => {
	if (!ev.dataTransfer.files.length) return;
	ev.preventDefault();
	void openImage(ev.dataTransfer.files[0]);
});
function add(mark) {
	marks.push(mark);
	history.push({ type: "add", mark });
}
$("undo").addEventListener("click", () => {
	const step = history.pop();
	if (!step) return;
	if (step.type === "add") marks.splice(marks.indexOf(step.mark), 1);
	else translate(step.mark, -step.dx, -step.dy);
	render();
});
$("blank").addEventListener("click", () => {
	if ((marks.length || textPoint || draft) && !window.confirm("Discard the current drawing and start a blank canvas?")) return;
	++generation;
	reset(null);
	status("Draw on the white canvas, or open, drop, or paste an image.");
});
function updateCursor(ev) {
	canvas.style.cursor = $("shape").value === "move" || ev?.ctrlKey || ev?.metaKey ? "move" : "";
}
$("shape").addEventListener("change", () => {
	if ($("shape").value !== "text") { closeText(); render(); }
	updateCursor();
});
document.addEventListener("keyup", updateCursor);
window.addEventListener("blur", () => updateCursor());
document.addEventListener("keydown", (ev) => {
	updateCursor(ev);
	// Ctrl/Cmd+Z undoes on the canvas; inside the text box it stays the browser's text undo.
	if ((ev.ctrlKey || ev.metaKey) && !ev.shiftKey && !ev.altKey && ev.key.toLowerCase() === "z"
		&& ev.target.tagName !== "TEXTAREA" && ev.target.tagName !== "INPUT" && !$("undo").disabled) {
		ev.preventDefault();
		$("undo").click();
	}
});
$("label-form").addEventListener("submit", (ev) => {
	ev.preventDefault();
	if (!textPoint || busy) return;
	const text = $("label-text").value.trim();
	if (!text) return;
	const layout = layoutText(text);
	if (!layout) { status("Text does not fit this canvas. Try a shorter label."); return; }
	add({ ...textPoint, shape: "text", layout });
	closeText();
	status("Text added. Drag a text box to move it, click elsewhere for another label, or choose a drawing tool.");
	render();
});
$("label-cancel").addEventListener("click", () => { closeText(); render(); });

function png() {
	return new Promise((resolve, reject) => {
		canvas.toBlob((blob) => blob ? resolve(blob) : reject(new Error("PNG encoding failed")), "image/png");
	});
}

async function request(endpoint, blob) {
	const headers = { "X-Draw-Token": token };
	if (blob) headers["Content-Type"] = "image/png";
	const response = await fetch(endpoint, { method: "POST", headers, body: blob });
	const result = await response.json();
	if (!response.ok) throw new Error(result.error);
	return result;
}

async function exportPng(copy) {
	if (busy || textPoint || !hasContent() || (!copy && finished)) return;
	busy = true;
	draft = null;
	render();
	try {
		if (copy) {
			if (!navigator.clipboard?.write || !window.ClipboardItem) throw new Error("PNG clipboard unavailable");
			// Invoke write during the click; browsers may expire activation while PNG encoding runs.
			const blob = png();
			await Promise.all([blob, navigator.clipboard.write([new ClipboardItem({ "image/png": blob })])]);
			status("PNG copied. Paste it into the target draft, then submit there when ready.");
		} else if (token) {
			const result = await request("/save", await png());
			finished = true;
			status(`Saved: ${result.path}. You can close this window.`);
		} else {
			const url = URL.createObjectURL(await png());
			const link = document.createElement("a");
			link.href = url;
			link.download = "annotated-image.png";
			link.click();
			setTimeout(() => URL.revokeObjectURL(url), 30_000);
			status("PNG download requested.");
		}
	} catch (error) {
		status(copy ? `Copy failed: ${error.message}. Use Save PNG instead.` : `Save failed: ${error.message}. If the window expired, reopen draw or copy the image.`);
	} finally {
		busy = false;
		render();
	}
}

$("copy").addEventListener("click", () => void exportPng(true));
$("save").addEventListener("click", () => void exportPng(false));
$("cancel").addEventListener("click", async () => {
	if (busy || finished) return;
	busy = true;
	render();
	try {
		await request("/cancel");
		finished = true;
		status("Cancelled. No image saved; you can close this window.");
	} catch (error) {
		status(`Could not cancel: ${error.message}.`);
	} finally {
		busy = false;
		render();
	}
});

render();
