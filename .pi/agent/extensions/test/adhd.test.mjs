// ADHD output mode: on by default, injected as one prompt section, toggled by
// command or by "stop adhd mode" / "adhd mode". Run:
// node .pi/agent/extensions/test/adhd.test.mjs

import assert from "node:assert/strict";

import { createTestJiti, here } from "./jiti-setup.mjs";

const jiti = createTestJiti(`${here}/..`);
const {
  default: adhdExt,
  RULES,
  SECTION,
  resolveMode,
  parseArg,
  modeFromText,
} = await jiti("../adhd.ts");

// -- pure helpers --

assert.equal(resolveMode([], "on"), "on", "empty branch falls back");
assert.equal(
  resolveMode(
    [
      { type: "custom", customType: "adhd-mode", data: { mode: "off" } },
      { type: "custom", customType: "other", data: { mode: "on" } },
      { type: "custom", customType: "adhd-mode", data: { mode: "on" } },
    ],
    "off",
  ),
  "on",
  "last persisted mode wins",
);
assert.equal(
  resolveMode("nonsense", "on"),
  "on",
  "malformed entries fall back",
);
assert.deepEqual(parseArg("", "on"), { action: "set", mode: "off" });
assert.deepEqual(parseArg("", "off"), { action: "set", mode: "on" });
assert.deepEqual(parseArg(" status ", "on"), { action: "status" });
assert.equal(parseArg("maybe", "on").action, "invalid");
assert.equal(modeFromText("stop adhd mode"), "off");
assert.equal(modeFromText("normal mode"), "off");
assert.equal(modeFromText("use adhd mode"), "on");
assert.equal(
  modeFromText("what does this function do?"),
  null,
  "no false trigger",
);

// -- wiring --

const handlers = {};
const commands = {};
const entries = [];
const notices = [];
const ctx = { ui: { notify: (m) => notices.push(m) } };

adhdExt({
  on: (event, handler) => (handlers[event] = handler),
  registerCommand: (name, def) => (commands[name] = def),
  appendEntry: (customType, data) =>
    entries.push({ type: "custom", customType, data }),
});

const sections = () => {
  const event = { systemPromptOptions: { sections: {} } };
  handlers.before_agent_start(event);
  return event.systemPromptOptions.sections;
};

// on by default
assert.equal(
  sections()[SECTION],
  RULES,
  "rules injected without a session entry",
);
assert.match(
  RULES,
  /Lead with the action/,
  "rules carry the action-first rule",
);

// /adhd off removes the section, /adhd restores it
commands.adhd.handler("off", ctx);
assert.deepEqual(sections(), {}, "no section while off");
assert.deepEqual(entries.at(-1), {
  type: "custom",
  customType: "adhd-mode",
  data: { mode: "off" },
});
commands.adhd.handler("", ctx);
assert.equal(sections()[SECTION], RULES, "toggle back on");
commands.adhd.handler("status", ctx);
assert.ok(notices.includes("ADHD output: on"), "status reports the mode");
commands.adhd.handler("maybe", ctx);
assert.ok(
  notices.some((n) => n.includes("Unknown /adhd")),
  "bad argument is reported",
);

// natural language off/on
await handlers.input({ text: "stop adhd mode" });
assert.deepEqual(sections(), {}, "phrases turn the mode off");
await handlers.input({ text: "adhd mode" });
assert.equal(sections()[SECTION], RULES, "phrases turn it back on");
await handlers.input({ source: "extension", text: "stop adhd mode" });
assert.equal(sections()[SECTION], RULES, "extension-sourced input is ignored");

// a resumed session restores the persisted mode
notices.length = 0;
commands.adhd.handler("off", ctx);
await handlers.session_start(
  {},
  {
    ...ctx,
    sessionManager: { getBranch: () => entries.slice() },
  },
);
assert.deepEqual(sections(), {}, "resumed session keeps off");
await handlers.session_start(
  {},
  {
    ...ctx,
    sessionManager: { getBranch: () => [] },
  },
);
assert.equal(sections()[SECTION], RULES, "fresh session defaults to on");
assert.ok(
  notices.includes("ADHD output on."),
  "fresh session announces the mode",
);

console.log("adhd: ok");
