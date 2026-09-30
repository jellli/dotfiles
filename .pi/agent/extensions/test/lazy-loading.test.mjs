// Regression tests for startup-only imports and provider route fallbacks.
import assert from "node:assert/strict";
import Module from "node:module";
import { createTestJiti, here } from "./jiti-setup.mjs";

const jiti = createTestJiti(`${here}/..`);
const originalLoad = Module._load;
let codegraphLoads = 0;
let undiciLoads = 0;
Module._load = function (request, ...args) {
  if (request === "@colbymchenry/codegraph") codegraphLoads++;
  if (request === "undici") undiciLoads++;
  return originalLoad.call(this, request, ...args);
};

try {
  const codegraphTools = jiti("../codegraph/tools.ts");
  assert.equal(
    codegraphLoads,
    0,
    "CodeGraph SDK must not load during extension import",
  );

  const registeredTools = [];
  const pi = {
    on() {},
    registerTool(tool) {
      registeredTools.push(tool.name);
    },
    registerCommand() {},
  };
  codegraphTools.registerTools(pi);
  codegraphTools.registerInitCommand(pi);
  assert.deepEqual(registeredTools, [
    "codegraph_explore",
    "codegraph_query",
    "codegraph_impact",
    "codegraph_status",
  ]);

  const brave = jiti("../brave-search/index.ts");
  assert.equal(undiciLoads, 0, "undici must not load during extension import");
  const braveRegistered = [];
  brave.default({
    on() {},
    registerTool(tool) {
      braveRegistered.push(tool.name);
    },
    registerCommand() {},
  });
  assert.deepEqual(braveRegistered, ["brave_web_search"]);

  console.log("ALL PASS");
} finally {
  Module._load = originalLoad;
}
