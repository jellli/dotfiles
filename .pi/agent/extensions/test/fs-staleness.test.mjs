// Self-check for extensions/fs-staleness.ts: drives the handlers without a model.
// Run: node test/fs-staleness.test.mjs
import assert from "node:assert/strict";
import { mkdtempSync, writeFileSync, appendFileSync, utimesSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import register from "../fs-staleness.ts";

const dir = mkdtempSync(join(tmpdir(), "fs-staleness-"));
const file = join(dir, "f.txt");
writeFileSync(file, "alpha\n");

// Fake pi that captures handlers and lets us drive them like the real loop does.
const handlers = {};
const pi = { on: (name, fn) => { handlers[name] = fn; } };
register(pi);
const ctx = { cwd: dir };
const call = (toolName, input) => handlers.tool_call({ type: "tool_call", toolName, input }, ctx);
const result = (toolName, input, isError = false) =>
  handlers.tool_result({ type: "tool_result", toolName, input, isError, content: [] }, ctx);

// 1. Unread file: no snapshot, edit passes.
assert.equal(await call("edit", { path: "f.txt" }), undefined, "unread file should pass");

// 2. Read then edit unchanged: passes.
await result("read", { path: "f.txt" });
assert.equal(await call("edit", { path: "f.txt" }), undefined, "fresh read should pass");

// 3. File changes on disk after the read: blocked.
appendFileSync(file, "beta\n");
const blocked = await call("edit", { path: "f.txt" });
assert.equal(blocked?.block, true, "stale edit should be blocked");
assert.match(blocked.reason, /Call read/, "reason should tell the model to re-read");

// 4. Re-read then edit: passes again.
await result("read", { path: "f.txt" });
assert.equal(await call("edit", { path: "f.txt" }), undefined, "re-read should unblock");

// 5. A successful edit refreshes the snapshot, so the agent's own write is not "stale".
writeFileSync(file, "gamma\n"); // simulate the edit landing
await result("edit", { path: "f.txt" });
assert.equal(await call("edit", { path: "f.txt" }), undefined, "own edit must not self-block");

// 6. Same size, older mtime, different content: same mtime+size ceiling documented in the file.
utimesSync(file, new Date(2000, 0, 1), new Date(2000, 0, 1));
assert.equal((await call("edit", { path: "f.txt" }))?.block, true, "mtime change alone must block");

// 7. Absolute path resolves the same as relative.
assert.equal((await call("edit", { path: file }))?.block, true, "absolute path must share the snapshot");

console.log("fs-staleness: 7 checks passed");
