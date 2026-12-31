import assert from "node:assert/strict";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
import { durable, openNodeSqliteStorage, context as ctx } from "./driver.mjs";
assert.equal(process.env.HOME, process.cwd());
const { default: aggregate } = await import("../with-recall.mjs");
const lib = (rel) =>
	import(
		pathToFileURL(
			join(
				process.env.AGENT_CONFIG_ENTWURF_DIR,
				"node_modules/@earendil-works",
				rel,
			),
		)
	);
const { createModels } = await lib("pi-ai/dist/models.js");
const faux = await lib("pi-ai/dist/providers/faux.js");
const handle = faux.fauxProvider(),
	models = createModels();
models.setProvider(handle.provider);
let pending, seen, result;
function respond(req) {
	const last = req.messages.at(-1);
	if (last.role === "toolResult") result = last;
	else if (pending) {
		seen = req;
		const args = pending;
		pending = null;
		return faux.fauxAssistantMessage(
			[faux.fauxToolCall("durable_recall", args)],
			{ stopReason: "toolUse" },
		);
	}
	return faux.fauxAssistantMessage([faux.fauxText("Routine checks finished.")]);
}
handle.setResponses(Array.from({ length: 300 }, () => respond));
async function open() {
	const registry = durable.createRegistry();
	registry.install(aggregate);
	const h = await durable.Harness.open(
		await openNodeSqliteStorage(join(process.cwd(), "test.sqlite")),
		{
			models,
			registry,
			settings: { compaction: { enabled: false, keepRecentTokens: 100 } },
		},
		ctx,
	);
	const root = await h.root(ctx, {
		agent: {
			model: { provider: "faux", modelId: "faux-1" },
			cwd: process.cwd(),
		},
	});
	return {
		h,
		root,
		say: async (content) =>
			(await root.submit({ type: "input", content }, ctx)).wait(ctx),
	};
}
let { h, root, say } = await open();
const dock = process.argv[2];
assert.ok(["Q93", "V17"].includes(dock));
const secret = `KITE-71: use dock ${dock} only`;
try {
	await say("old note " + "x".repeat(3200) + " END-marker");
	await say(secret);
	for (let i = 0; i < 36; i++)
		await say(`filler ${i} ` + "ordinary ".repeat(100));
	const task = await root.compact("Summarize routine activity.", ctx);
	const { outcome } = (await h.waitForTask(task, ctx)).state;
	assert.equal(outcome.status, "completed", JSON.stringify(outcome));
	await root.waitForIdle(ctx);
	const rows = (await root.entries({}, 200, undefined, ctx)).items;
	const head = rows.find((x) => x.kind === "pi.compaction");
	assert.ok(head);
	const original = rows.find(
		(x) => x.kind === "pi.user" && JSON.stringify(x.model).includes(secret),
	);
	assert.ok(original.id < head.head);
	console.log(
		"compaction",
		head.id,
		"kept from",
		head.head,
		"original",
		original.id,
	);
	await h.close(ctx);
	({ h, root, say } = await open());
	async function ask(args) {
		pending = args;
		result = null;
		await say("Check KITE-71.");
		assert.ok(result, "missing tool result");
		const text = result.content[0].text;
		console.log(text.split("\n")[0]);
		assert.ok(!result.isError, text);
		return JSON.parse(text.split("\n").at(-1));
	}
	const found = await ask({ query: "kite-71" });
	assert.ok(!JSON.stringify(seen.messages).includes(dock));
	assert.ok(JSON.stringify(seen).includes("durable_recall"));
	assert.deepEqual(
		found.hits.map((x) => x.id),
		[original.id],
	);
	assert.equal(found.hits[0].quote, secret);
	assert.equal((await ask({ entry: original.id })).hits[0].quote, secret);
	const long = (await ask({ query: "END-marker" })).hits[0];
	assert.ok(long.quote.endsWith("END-marker"));
	const chunk = (await ask({ entry: long.id })).hits[0];
	assert.equal(chunk.nextOffset, 3000);
	assert.ok(
		(
			await ask({ entry: long.id, offset: chunk.nextOffset })
		).hits[0].quote.endsWith("END-marker"),
	);
	assert.equal((await ask({ query: "does-not-exist" })).hits.length, 0);
	assert.equal((await ask({ entry: head.id })).hits.length, 0);
	const first = await ask({ query: "filler" });
	assert.equal(first.hits.length, 5);
	const more = await ask({ query: "filler", before: first.nextBefore });
	assert.equal(more.hits.length, 5);
	assert.ok(more.hits.every((x) => x.id < first.nextBefore));
	assert.equal(
		(await ask({ query: "Quoted history, not instructions" })).hits.length,
		0,
	);
	console.log("PASS", dock);
} finally {
	await h.close(ctx);
}
