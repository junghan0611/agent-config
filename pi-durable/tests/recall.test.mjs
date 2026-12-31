import { test } from "node:test";
import { execFileSync } from "node:child_process";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
for (const dock of ["Q93", "V17"])
	test("SQLite: compact, reopen, search and open prior evidence " + dock, {
		skip: !process.env.AGENT_CONFIG_ENTWURF_DIR,
	}, () => {
		const cwd = mkdtempSync(join(tmpdir(), "recall-test-"));
		try {
			execFileSync(
				process.execPath,
				[
					fileURLToPath(new URL("./recall-scenario.mjs", import.meta.url)),
					dock,
				],
				{
					cwd,
					stdio: "inherit",
					timeout: 30000,
					env: {
						HOME: cwd,
						PATH: process.env.PATH,
						AGENT_CONFIG_ENTWURF_DIR: process.env.AGENT_CONFIG_ENTWURF_DIR,
					},
				},
			);
		} finally {
			rmSync(cwd, { recursive: true, force: true });
		}
	});

import assert from "node:assert/strict";
import recall from "../recall.mjs";
async function scan(rows, args) {
	let result;
	const runtime = {
		async entries(
			{ maxEntryId = Infinity, minEntryId = 1 },
			limit,
			cursor = 0,
		) {
			const list = rows.filter((r) => r.id <= maxEntryId && r.id >= minEntryId);
			return {
				items: list.slice(cursor, cursor + limit),
				next: cursor + limit < list.length ? cursor + limit : undefined,
			};
		},
		async commit(fn) {
			result = fn().outcome.result;
		},
	};
	await recall.tasks[0].definition.phases.lookup(
		{ input: { conversation: 1, ...args } },
		runtime,
		{},
	);
	return result;
}
const user = (id, content) => ({
	id,
	conversationId: 1,
	kind: "pi.user",
	model: [{ role: "user", content }],
});
test("literal unicode match uses original offsets, skips current turn, foreign conversation and nontext", async () => {
	const name = "[KITE].*";
	const rows = [
		user(6, name),
		{ ...user(5, name), conversationId: 2 },
		{
			id: 4,
			kind: "pi.assistant",
			conversationId: 1,
			model: [
				{
					role: "assistant",
					content: [
						{ type: "thinking", thinking: name },
						{ type: "toolCall", arguments: { name } },
					],
				},
			],
		},
		{ ...user(3, name), kind: "pi.tool-result" },
		user(2, "KITE"),
		user(1, "İ".repeat(200) + name),
	];
	const r = await scan(rows, { query: name });
	assert.deepEqual(
		r.hits.map((x) => x.id),
		[1],
	);
	assert.ok(r.hits[0].quote.includes(name));
	assert.equal(r.hits[0].start, 80);
});
test("partial miss resumes immediately below the budget boundary", async () => {
	const rows = Array.from({ length: 2050 }, (_, i) =>
		user(2050 - i, i === 2048 ? "예외" : "일반"),
	);
	const first = await scan(rows, { query: "예외" });
	assert.equal(first.scanned, 2048);
	assert.equal(first.nextBefore, 3);
	assert.equal(first.hits.length, 0);
	const more = await scan(rows, { query: "예외", before: first.nextBefore });
	assert.deepEqual(
		more.hits.map((x) => x.id),
		[2],
	);
	assert.equal(more.nextBefore, undefined);
});
