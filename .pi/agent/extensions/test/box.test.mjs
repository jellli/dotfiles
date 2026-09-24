// The result box interface: borders, the state label, the top stats, the
// narrow-column fallback, and the colour rule (state on the left edge, dim on
// the right). Every assertion goes through `drawBox` only.
// Run: node .pi/agent/extensions/test/box.test.mjs
import assert from "node:assert/strict";
import { join } from "node:path";
import { createTestJiti, here } from "./jiti-setup.mjs";

const extensionsDir = join(here, "..");
const jiti = createTestJiti(extensionsDir);
const mod = await jiti(join(extensionsDir, "card/box.ts"));

const theme = {
  fg: (_color, text) => text,
  bg: (_color, text) => text,
  bold: (text) => text,
};

assert.deepEqual(
  mod.drawBox({ width: 10, theme, rows: ["hi"], border: "dim" }),
  ["┌────────┐", "│hi      │", "└────────┘"],
  "a bare box frames its rows and pads them to the inner width",
);

assert.deepEqual(
  mod.drawBox({ width: 12, theme, rows: [], border: "dim", edge: "exit 0" }),
  ["┌──────────┐", "└─ exit 0 ─┘"],
  "the bottom edge carries the state label and closes with dashes",
);

assert.deepEqual(
  mod.drawBox({
    width: 14,
    theme,
    rows: ["x"],
    border: "dim",
    top: "a.ts",
  }),
  ["┌─ a.ts ─────┐", "│x           │", "└────────────┘"],
  "the top edge carries the stats",
);

// Truncation may leave pi-tui's trailing reset; the contract is the shape.
const dropAnsi = (line) => line.replace(/\x1b\[[0-9;]*m/g, "");
assert.deepEqual(
  mod
    .drawBox({
      width: 3,
      theme,
      rows: ["abcdef"],
      border: "dim",
      edge: "x",
    })
    .map(dropAnsi),
  ["abc", "└─ "],
  "a column too narrow for borders carries only the rows and the label",
);

// A marking theme (SGR, invisible to the width math) shows the colour rule:
// 35 marks the state colour, 2 the dim right border.
const marked = {
  fg: (color, text) => `\x1b[${color === "dim" ? "2" : "35"}m${text}\x1b[0m`,
  bg: (_color, text) => text,
  bold: (text) => text,
};
assert.deepEqual(
  mod.drawBox({ width: 6, theme: marked, rows: ["a"], border: "accent" }),
  [
    "\x1b[35m┌────┐\x1b[0m",
    "\x1b[35m│\x1b[0ma   \x1b[2m│\x1b[0m",
    "\x1b[35m└────┘\x1b[0m",
  ],
  "the frame takes the state colour, the right border stays dim",
);

console.log(
  "PASS result box (borders, state label, top stats, narrow fallback)",
);
