// The notify extension: kitty gets OSC 99, everyone else OSC 777, and
// non-TUI modes stay silent. Run: node .pi/agent/extensions/test/notify.test.mjs

import assert from "node:assert/strict";
import { createTestJiti, here } from "./jiti-setup.mjs";

const jiti = createTestJiti(`${here}/..`);
const { default: notifyExt } = await jiti("../notify.ts");

const handlers = {};
notifyExt({ on: (event, handler) => (handlers[event] = handler) });

assert.ok(handlers.agent_settled, "registers an agent_settled handler");

const writes = [];
const origWrite = process.stdout.write.bind(process.stdout);
const origKitty = process.env.KITTY_WINDOW_ID;
process.stdout.write = (chunk) => {
  writes.push(String(chunk));
  return true;
};

try {
  const settled = (ctx) => handlers.agent_settled({}, ctx);

  // kitty → OSC 99
  process.env.KITTY_WINDOW_ID = "1";
  writes.length = 0;
  await settled({ mode: "tui" });
  assert.deepEqual(writes, [
    "\x1b]99;i=1:d=0;Pi\x1b\\",
    "\x1b]99;i=1:p=body;任务完成，等待输入\x1b\\",
  ]);

  // Ghostty / others → OSC 777
  delete process.env.KITTY_WINDOW_ID;
  writes.length = 0;
  await settled({ mode: "tui" });
  assert.deepEqual(writes, ["\x1b]777;notify;Pi;任务完成，等待输入\x07"]);

  // piped output (rpc/json/print) stays clean
  writes.length = 0;
  await settled({ mode: "rpc" });
  assert.deepEqual(writes, []);
} finally {
  process.stdout.write = origWrite;
  if (origKitty === undefined) delete process.env.KITTY_WINDOW_ID;
  else process.env.KITTY_WINDOW_ID = origKitty;
}

console.log("notify: ok");
