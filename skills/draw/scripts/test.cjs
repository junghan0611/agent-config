// Offline browser smoke test; run with an existing Playwright install.
const assert = require("node:assert/strict");
const { join, dirname, basename } = require("node:path");
const { mkdtemp, readdir, readFile, writeFile, rm } = require("node:fs/promises");
const { tmpdir } = require("node:os");
const { spawn } = require("node:child_process");
const { once } = require("node:events");
const { createInterface } = require("node:readline");
const { pathToFileURL } = require("node:url");
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || "playwright");

async function withServer(folder, run) {
	const proc = spawn("python3", [join(__dirname, "draw.py"), "--serve", "--dir", folder], {
		stdio: ["ignore", "pipe", "inherit"],
	});
	const exited = once(proc, "exit");
	const lines = createInterface({ input: proc.stdout });
	try {
		const { value } = await lines[Symbol.asyncIterator]().next();
		assert(value, "draw server did not announce a path");
		const receipt = JSON.parse(value);
		assert.equal(dirname(receipt.path), folder);
		assert.match(basename(receipt.path), /^\d{8}T\d{6}--draw\.png$/);
		await run(receipt, exited);
	} finally {
		proc.kill();
		lines.close();
		await exited;
	}
}

(async () => {
	const browser = await chromium.launch({ executablePath: process.env.EDGE_BIN || "microsoft-edge" });
	try {
		const context = await browser.newContext({ offline: true, acceptDownloads: true });
		const page = await context.newPage();
		const errors = [];
		const network = [];
		page.on("pageerror", (error) => errors.push(error.message));
		page.on("request", (request) => { if (/^https?:/.test(request.url())) network.push(request.url()); });
		await page.goto(pathToFileURL(join(__dirname, "index.html")).href);
		const canvas = page.locator("canvas");
		assert(await canvas.isVisible());
		assert(await page.locator("#save").isDisabled(), "an untouched blank canvas is not a drawing yet");
		assert.deepEqual(await canvas.evaluate((c) => [...c.getContext("2d").getImageData(0, 0, 1, 1).data]), [255, 255, 255, 255]);
		const blank = await canvas.evaluate((c) => c.toDataURL());
		await canvas.hover({ position: { x: 20, y: 20 } });
		await page.mouse.down();
		await canvas.hover({ position: { x: 80, y: 50 } });
		await page.mouse.up();
		const pen = await canvas.evaluate((c) => c.toDataURL());
		assert.notEqual(pen, blank);
		await page.selectOption("#shape", "text");
		await canvas.click({ position: { x: 120, y: 90 } });
		assert(await page.locator("#save").isDisabled(), "finish the text box before exporting");
		const text = page.locator("#label-text");
		await text.fill("모터 정지\nCheck limit");
		await page.getByRole("button", { name: "Add text" }).click();
		const labeled = await canvas.evaluate((c) => c.toDataURL());
		assert.notEqual(labeled, pen);
		const blankDownload = page.waitForEvent("download");
		await page.click("#save");
		const blankStream = await (await blankDownload).createReadStream();
		const blankBytes = [];
		for await (const chunk of blankStream) blankBytes.push(chunk);
		assert.equal(Buffer.concat(blankBytes).toString("base64"), labeled.split(",")[1]);
		const drag = async (x1, y1, x2, y2) => {
			await canvas.hover({ position: { x: x1, y: y1 } });
			await page.mouse.down();
			await canvas.hover({ position: { x: x2, y: y2 } });
			await page.mouse.up();
		};
		await drag(130, 100, 400, 300);
		const moved = await canvas.evaluate((c) => c.toDataURL());
		assert.notEqual(moved, labeled, "dragging a text box with the Text tool moves it");
		assert(await page.locator("#label-form").isHidden(), "dragging a text box does not open a new one");
		await page.click("#undo");
		assert.equal(await canvas.evaluate((c) => c.toDataURL()), labeled, "undo returns the text box");
		await page.selectOption("#shape", "move");
		await drag(50, 35, 250, 400);
		assert.notEqual(await canvas.evaluate((c) => c.toDataURL()), labeled, "Move drags a pen stroke");
		await page.click("#undo");
		assert.equal(await canvas.evaluate((c) => c.toDataURL()), labeled);
		await page.selectOption("#shape", "pen");
		await page.keyboard.down("Control");
		await drag(50, 35, 250, 400);
		await page.keyboard.up("Control");
		const ctrlMoved = await canvas.evaluate((c) => c.toDataURL());
		assert.notEqual(ctrlMoved, labeled, "Ctrl+drag with Pen moves the stroke");
		await page.keyboard.down("Control");
		await drag(700, 500, 760, 560);
		await page.keyboard.up("Control");
		assert.equal(await canvas.evaluate((c) => c.toDataURL()), ctrlMoved, "Ctrl+drag on empty canvas draws nothing");
		await page.keyboard.press("Control+z");
		assert.equal(await canvas.evaluate((c) => c.toDataURL()), labeled, "Ctrl+Z undoes the move");
		await page.selectOption("#shape", "text");
		await page.click("#undo");
		assert.equal(await canvas.evaluate((c) => c.toDataURL()), pen);
		await page.click("#undo");
		assert.equal(await canvas.evaluate((c) => c.toDataURL()), blank);
		console.log("PASS: white blank canvas, freehand pen, typed Korean and English labels, export, move text and marks, Ctrl+drag, Ctrl+Z");
		const input = page.locator("#file");
		const fixture = await page.evaluate(() => {
			const c = document.createElement("canvas");
			c.width = 240;
			c.height = 140;
			const ctx = c.getContext("2d");
			ctx.fillStyle = "white";
			ctx.fillRect(0, 0, c.width, c.height);
			return c.toDataURL("image/png").split(",")[1];
		});
		await input.setInputFiles({ name: "synthetic.png", mimeType: "image/png", buffer: Buffer.from(fixture, "base64") });
		await page.waitForFunction(() => document.querySelector("canvas").width === 240);
		const box = await canvas.boundingBox();
		const draw = async (x1, y1, x2, y2) => {
			await page.mouse.move(box.x + x1, box.y + y1);
			await page.mouse.down();
			await page.mouse.move(box.x + x2, box.y + y2);
			await page.mouse.up();
		};
		const pixels = () => canvas.evaluate((c) => c.toDataURL());
		const original = await pixels();
		await draw(20, 20, 85, 75);
		const marked = await pixels();
		assert.notEqual(original, marked);
		await page.selectOption("#shape", "arrow");
		await draw(120, 20, 190, 75);
		assert.notEqual(await pixels(), marked);
		await page.click("#undo");
		assert.equal(await pixels(), marked);
		const downloadPromise = page.waitForEvent("download");
		await page.click("#save");
		const download = await downloadPromise;
		assert.equal(download.suggestedFilename(), "annotated-image.png");
		const stream = await download.createReadStream();
		const bytes = [];
		for await (const chunk of stream) bytes.push(chunk);
		assert.equal(Buffer.concat(bytes).toString("base64"), marked.split(",")[1]);
		await page.click("#copy");
		await page.waitForFunction(() => /PNG copied|Copy failed/.test(document.getElementById("status").textContent));
		assert.match(await page.locator("#status").textContent(), /PNG copied/);
		assert.deepEqual(errors, []);
		assert.deepEqual(network, []);
		console.log("PASS: offline file, PNG open, box, arrow, undo, download bytes, clipboard write, no HTTP requests");

		const folder = await mkdtemp(join(tmpdir(), "draw-test-"));
		try {
			const managed = await browser.newPage();
			await withServer(folder, async ({ url, path }, exited) => {
				assert.deepEqual(await readdir(folder), [], "opening must not create a file");
				await managed.goto(url);
				assert.equal(await managed.evaluate(async () => (await fetch("/save", { method: "POST" })).status), 403);
				await managed.locator("#file").setInputFiles({ name: "synthetic.png", mimeType: "image/png", buffer: Buffer.from(fixture, "base64") });
				await managed.waitForFunction(() => document.querySelector("canvas").width === 240);
				await managed.locator("canvas").hover({ position: { x: 20, y: 20 } });
				await managed.mouse.down();
				await managed.locator("canvas").hover({ position: { x: 85, y: 75 } });
				await managed.mouse.up();
				await managed.click("#save");
				await managed.waitForFunction(() => document.getElementById("status").textContent.startsWith("Saved:"));
				assert.equal((await readFile(path)).toString("base64"), marked.split(",")[1]);
				assert.deepEqual(await exited, [0, null]);
			});
			await withServer(folder, async ({ url, path }, exited) => {
				await writeFile(path, "do not overwrite", { flag: "wx" });
				await managed.goto(url);
				await managed.locator("#file").setInputFiles({ name: "synthetic.png", mimeType: "image/png", buffer: Buffer.from(fixture, "base64") });
				await managed.waitForFunction(() => document.querySelector("canvas").width === 240);
				await managed.click("#save");
				await managed.waitForFunction(() => document.getElementById("status").textContent.includes("Destination already exists"));
				assert.equal(await readFile(path, "utf8"), "do not overwrite");
				await managed.click("#cancel");
				await managed.waitForFunction(() => document.getElementById("status").textContent.startsWith("Cancelled."));
				assert.deepEqual(await exited, [0, null]);
			});
			await withServer(folder, async ({ url, path }, exited) => {
				await managed.goto(url);
				await managed.click("#cancel");
				assert.deepEqual(await exited, [0, null]);
				await assert.rejects(readFile(path), { code: "ENOENT" });
			});
			console.log("PASS: managed save path, unauthenticated refusal, no overwrite, cancel without a file");
		} finally {
			await rm(folder, { recursive: true, force: true });
		}
	} finally {
		await browser.close();
	}
})().catch((error) => { console.error(error); process.exitCode = 1; });
