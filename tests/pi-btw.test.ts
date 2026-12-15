// Run with: node --test tests/pi-btw.test.ts
// Covers the pure modules of the Pi /btw extension (no Pi runtime needed).
import assert from "node:assert/strict";
import { chmod, mkdtemp, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import { applyConfigCommand, DEFAULT_CONFIG, parseConfig } from "../home/dot_pi/agent/extensions/btw/src/config.ts";
import { ContextStore } from "../home/dot_pi/agent/extensions/btw/src/context-store.ts";
import {
	buildPiArgs,
	createPayload,
	isBtwPayload,
	LAUNCH_DRAFT_COMMAND,
} from "../home/dot_pi/agent/extensions/btw/src/core.ts";
import { MERGE_PROTOCOL_VERSION, MergeCoordinator } from "../home/dot_pi/agent/extensions/btw/src/merge.ts";
import {
	buildRexCloseArgs,
	buildRexFocusArgs,
	buildRexSplitArgs,
	parseRexSplitBlockId,
	resolveExecutable,
	rexErrorText,
} from "../home/dot_pi/agent/extensions/btw/src/rex.ts";
import { parseBtwCommand } from "../home/dot_pi/agent/extensions/btw/src/router.ts";

function samplePayload(overrides: Record<string, unknown> = {}) {
	return createPayload({
		createdAt: "2026-01-01T00:00:00.000Z",
		parentSessionId: "parent-session",
		parentBlockId: "block:parent",
		metadata: { generatedAt: "2026-01-01T00:00:00.000Z", cwd: "/tmp", session: "ephemeral", model: "p/m" },
		parentSystemPrompt: "system",
		parentActiveTools: ["read", "bash"],
		parentThinkingLevel: "high",
		messages: [{ role: "user", content: [{ type: "text", text: "hi" }], timestamp: 1 }],
		draftQuestion: "why?",
		config: { ...DEFAULT_CONFIG },
		...overrides,
	});
}

test("router keeps questions whole and recognizes reserved words", () => {
	assert.deepEqual(parseBtwCommand(""), { kind: "open" });
	assert.deepEqual(parseBtwCommand("what about x"), { kind: "ask", question: "what about x" });
	assert.deepEqual(parseBtwCommand("ask merge conflicts?"), { kind: "ask", question: "merge conflicts?" });
	assert.deepEqual(parseBtwCommand("merge carry on"), { kind: "merge", text: "carry on" });
	assert.deepEqual(parseBtwCommand("config split below"), { kind: "config", args: "split below" });
});

test("config accepts Rex split directions only", () => {
	assert.equal(applyConfigCommand(DEFAULT_CONFIG, "split below").config.split, "below");
	assert.equal(applyConfigCommand(DEFAULT_CONFIG, "split left").config.split, "left");
	assert.throws(() => applyConfigCommand(DEFAULT_CONFIG, "split down"));
	assert.throws(() => parseConfig({ split: "down" }));
	assert.equal(parseConfig({ split: "above" }).split, "above");
});

test("pi args inherit tools and put the launch sentinel after --", () => {
	assert.deepEqual(
		buildPiArgs({ model: "p/m", thinkingLevel: "high", toolMode: "inherit", activeTools: ["read", "bash"] }),
		["--no-session", "--model", "p/m", "--thinking", "high", "--tools", "read,bash"],
	);
	assert.deepEqual(
		buildPiArgs({
			model: "p/m",
			thinkingLevel: "off",
			toolMode: "none",
			activeTools: ["read"],
			initialMessage: LAUNCH_DRAFT_COMMAND,
		}).slice(-3),
		["--no-tools", "--", "/btw --launch-draft"],
	);
});

test("payloads round-trip through validation", () => {
	assert.ok(isBtwPayload(samplePayload()));
	assert.ok(isBtwPayload(samplePayload({ parentBlockId: null })));
	assert.ok(!isBtwPayload({ ...samplePayload(), config: { ...DEFAULT_CONFIG, split: "down" } }));
});

test("rex split arguments anchor on the parent and carry the payload env", () => {
	assert.deepEqual(
		buildRexSplitArgs({
			anchorBlockId: "block:parent",
			cwd: "/work dir",
			split: "below",
			label: "btw",
			env: { PI_BTW_PAYLOAD: "/tmp/x/payload.json" },
			command: ["/bin/pi", "--no-session", "--", "/btw --launch-draft"],
		}),
		[
			"split",
			"-b",
			"block:parent",
			"--split=below",
			"-c",
			"/work dir",
			"--env",
			"PI_BTW_PAYLOAD=/tmp/x/payload.json",
			"--label",
			"btw",
			"--json",
			"--",
			"/bin/pi",
			"--no-session",
			"--",
			"/btw --launch-draft",
		],
	);
	assert.deepEqual(buildRexFocusArgs("block:a"), ["focus", "block:a"]);
	assert.deepEqual(buildRexCloseArgs("block:b"), ["block", "close", "block:b"]);
});

test("rex output parsing", () => {
	const stdout = JSON.stringify({ anchor_id: "block:a", block_ids: ["block:new"], split_ids: ["split:s"], revision: 2 });
	assert.equal(parseRexSplitBlockId(stdout), "block:new");
	assert.equal(parseRexSplitBlockId("not json"), null);
	assert.equal(parseRexSplitBlockId("{}"), null);
	assert.equal(rexErrorText("", 'Error: block target "x" not found\n'), 'block target "x" not found');
});

test("resolveExecutable searches PATH and falls back to the name", async () => {
	const dir = await mkdtemp(join(tmpdir(), "btw-bin-"));
	try {
		const bin = join(dir, "fake-pi");
		await writeFile(bin, "#!/bin/sh\n");
		await chmod(bin, 0o755);
		assert.equal(resolveExecutable("fake-pi", `relative:${dir}`), bin);
		assert.equal(resolveExecutable("missing-pi", dir), "missing-pi");
		assert.equal(resolveExecutable("/abs/pi", ""), "/abs/pi");
	} finally {
		await rm(dir, { recursive: true, force: true });
	}
});

test("merge requests are delivered once to the bound parent session", async () => {
	const root = await mkdtemp(join(tmpdir(), "btw-store-"));
	try {
		const store = new ContextStore(join(root, "store"));
		const payload = samplePayload();
		const payloadPath = await store.create(payload);
		assert.deepEqual((await store.read(payloadPath)).launchId, payload.launchId);

		await store.writeMergeRequest(payloadPath, {
			protocolVersion: MERGE_PROTOCOL_VERSION,
			requestId: "req-1",
			launchId: payload.launchId,
			parentSessionId: payload.parentSessionId,
			capability: payload.capability,
			createdAt: new Date().toISOString(),
			summary: "User:\nq\n\nAssistant:\na",
			prompt: "continue",
		});
		assert.equal(await store.removeIfNoPendingMerge(payloadPath), false);

		const sent: unknown[] = [];
		const prompts: string[] = [];
		const session = {
			getSessionId: () => "parent-session",
			isIdle: () => true,
			getEntries: () => [],
			sendMergeMessage: (content: string, details: unknown) => sent.push({ content, details }),
			submitPrompt: (prompt: string) => prompts.push(prompt),
			notify: () => undefined,
		};
		const other = new MergeCoordinator(store, { ...session, getSessionId: () => "someone-else" });
		assert.deepEqual(await other.scan(), { delivered: 0, deferred: 0, rejected: 0 });

		const coordinator = new MergeCoordinator(store, session);
		assert.equal((await coordinator.scan()).delivered, 1);
		assert.equal((await coordinator.scan()).delivered, 0);
		assert.equal(sent.length, 1);
		assert.deepEqual(prompts, ["continue"]);
		assert.equal(await store.removeIfNoPendingMerge(payloadPath), true);
	} finally {
		await rm(root, { recursive: true, force: true });
	}
});
