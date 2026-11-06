/**
 * fs-staleness — block edits to files that changed after the agent last read them.
 *
 * Pi's `edit` matches exact text, so a blind edit already fails; what slips through
 * is a *stale* edit: the agent read the file, something else rewrote it (formatter,
 * git checkout, another agent), and the oldText now matches the wrong place or fails
 * confusingly. Same failure dsh's fs-observation-policy blocks in the harness.
 *
 * Read/edit/write results snapshot mtime+size; a later edit/write on a file whose
 * snapshot no longer matches is blocked with an instruction to re-read.
 */

import { statSync } from "node:fs";
import { resolve } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

type Snap = { mtimeMs: number; size: number };

const snapshots = new Map<string, Snap>();
const TOOLS = new Set(["read", "edit", "write"]);

function snap(path: string): Snap | undefined {
  try {
    const s = statSync(path);
    return { mtimeMs: s.mtimeMs, size: s.size };
  } catch {
    return undefined;
  }
}

function pathOf(input: unknown): string {
  const raw = (input as Record<string, unknown> | undefined)?.path;
  return typeof raw === "string" ? raw : "";
}

export default function (pi: ExtensionAPI) {
  // Snapshot after any successful read/edit/write. Editing updates the snapshot too,
  // otherwise the agent's own write would look stale on the next edit.
  pi.on("tool_result", async (event, ctx) => {
    if (!TOOLS.has(event.toolName) || event.isError) return;
    const path = resolve(ctx.cwd, pathOf(event.input));
    if (!path) return;
    const s = snap(path);
    if (s) snapshots.set(path, s);
  });

  pi.on("tool_call", async (event, ctx) => {
    if (event.toolName !== "edit" && event.toolName !== "write") return;
    const path = resolve(ctx.cwd, pathOf(event.input));
    const before = snapshots.get(path);
    if (!before) return; // never read in this session: the tool's own checks apply
    const now = snap(path);
    if (!now) return; // deleted or unreadable: let the tool report it
    if (now.mtimeMs === before.mtimeMs && now.size === before.size) return;

    return {
      block: true,
      reason:
        `Blocked: ${path} changed on disk after you last read it ` +
        `(mtime ${new Date(before.mtimeMs).toISOString()} -> ${new Date(now.mtimeMs).toISOString()}, ` +
        `size ${before.size} -> ${now.size}). Call read on it again, then redo this ${event.toolName}. ` +
        `Re-read before retrying; do not guess the new content.`,
    };
  });
}
// ponytail: mtime+size only, no content hash — a rewrite that preserves both slips through.
// Add a hash of the read range if that ever bites.
