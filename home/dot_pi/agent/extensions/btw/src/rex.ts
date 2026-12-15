import { accessSync, constants, statSync } from "node:fs";
import { delimiter, isAbsolute, join } from "node:path";
import type { BtwSplit } from "./config.ts";

/**
 * Rex launcher. Everything Rex-specific lives here; the rest of the
 * extension only needs "split a pane running a command", "focus a pane",
 * and "close a pane".
 */

export const REX_COMMAND = "rex";

export type RexSplitOptions = {
	/** Block to split; the parent pane ($REX_BLOCK). */
	anchorBlockId: string;
	cwd: string;
	split: BtwSplit;
	label: string;
	/** Saved with the terminal by Rex; never pass secrets here. */
	env: Record<string, string>;
	/** Program and arguments to run in the new pane. */
	command: string[];
};

/** `rex split` arguments. The new pane takes focus (the Rex default). */
export function buildRexSplitArgs(options: RexSplitOptions): string[] {
	const envArgs = Object.entries(options.env).flatMap(([name, value]) => ["--env", `${name}=${value}`]);
	return [
		"split",
		"-b",
		options.anchorBlockId,
		`--split=${options.split}`,
		"-c",
		options.cwd,
		...envArgs,
		"--label",
		options.label,
		"--json",
		"--",
		...options.command,
	];
}

/** Extract the new block ID from `rex split --json` output. */
export function parseRexSplitBlockId(stdout: string): string | null {
	try {
		const parsed = JSON.parse(stdout) as { block_ids?: unknown };
		const blockId = Array.isArray(parsed?.block_ids) ? parsed.block_ids[0] : undefined;
		return typeof blockId === "string" && blockId.length > 0 ? blockId : null;
	} catch {
		return null;
	}
}

/** Without `-s`, Rex resolves the block in the caller's own session ($REX_BLOCK). */
export function buildRexFocusArgs(blockId: string): string[] {
	return ["focus", blockId];
}

export function buildRexCloseArgs(blockId: string): string[] {
	return ["block", "close", blockId];
}

/** Rex CLI failures print `Error: <message>` on stderr. */
export function rexErrorText(stdout: string, stderr: string): string {
	const raw = stderr.trim() || stdout.trim() || "Rex failed to create the side pane";
	return raw.replace(/^Error:\s*/, "").slice(0, 500);
}

/**
 * Resolve a program on the parent's PATH so the side pane starts the same
 * executable even if the login shell's PATH that Rex uses differs.
 * Falls back to the bare name.
 */
export function resolveExecutable(name: string, pathEnv: string = process.env.PATH ?? ""): string {
	if (name.includes("/")) return name;
	for (const directory of pathEnv.split(delimiter)) {
		if (!directory || !isAbsolute(directory)) continue;
		const candidate = join(directory, name);
		try {
			accessSync(candidate, constants.X_OK);
			if (statSync(candidate).isFile()) return candidate;
		} catch {
			// not here; keep looking
		}
	}
	return name;
}
