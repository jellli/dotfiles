/**
 * ADHD-friendly output, on by default.
 *
 * The reader has ADHD, so "be concise" is not enough: working memory is small,
 * starting is the hard part, and vague time estimates do not register. This
 * rule set shapes the output — action first, numbered steps, restated state,
 * no preamble/recap — instead of only shortening it.
 *
 * The rules ride in a system prompt section (`adhd_output`) rather than a
 * replaced system prompt: pi keeps the rendered prompt in independently
 * replaceable sections and appends a transcript delta when only one changes,
 * so toggling the mode does not invalidate the cached prefix.
 *
 * Default is ON. `/adhd off` (or "stop adhd mode" / "normal mode") turns it
 * off for the session, `/adhd` toggles back, `/adhd status` reports. The choice
 * is persisted as a session entry so a resumed session keeps it.
 */

import type {
  ExtensionAPI,
  ExtensionContext,
} from "@earendil-works/pi-coding-agent";

/** Prompt section tag; rendered as `<adhd_output>` in the system prompt. */
export const SECTION = "adhd_output";

export const DEFAULT_MODE = "on";
export type AdhdMode = "on" | "off";

/** Condensed from the i-have-adhd skill (MIT, ayghri). */
export const RULES = `The reader has ADHD. Output is shaped so it can be acted on, not merely short.

1. Lead with the action. The first line is something the reader can do: a command, a path, a snippet. Not context, not a plan.
2. Number multi-step work. One bounded action per step, fewest steps that work; fold trivial steps into the one before.
3. End with ONE concrete next action, doable in under two minutes, whenever anything is left open. Never end on "let me know if you need anything else".
4. No preamble, no recap of what you just did, no closing pleasantries, no filler hedges ("perhaps", "might"), no idioms ("circle back", "on the same page") - name the literal action. Keep a hedge that carries real uncertainty.
5. Restate state every turn: "step 3 of 5 done: schema updated. Next: backfill." The reader cannot hold the plan between messages; anything not on screen is forgotten.
6. Time estimates in concrete units: "about 15 minutes if tests cover this, an afternoon if not" - never "some work".
7. Make finished work visible in concrete terms: what now works and how to try it, up front, not buried in a recap.
8. Errors are matter-of-fact: cause and fix. No "uh oh".
9. Suppress tangents: finish issue one, then offer the next as one separate question. A question that comes up mid-work is answered inline if you can, and surfaced at most once, at the end.
10. At most 5 items per visible list, most relevant first; group the rest rather than showing them. This shapes presentation only - never drop analysis, search results, or candidates you found.
11. When "what are my options" is the task, give 2 to 4 ranked options with one-line trade-offs, recommendation first. The options are the answer.
12. Confirm before destructive or irreversible actions, even if that is more words.

Before sending, delete: the first sentence if it announces what you are about to do, the last if it recaps or asks "anything else", any "by the way" sidebar. Then verify the first and last line tell the reader what to do next and what just happened.

When the reader asks to "explain" or "walk me through", run as long as the topic needs - still no preamble, still no closer, headers so they can skim back.`;

/** Last persisted mode wins; an empty or unrelated branch falls back. */
export function resolveMode(
  entries: unknown,
  fallback: AdhdMode = DEFAULT_MODE,
): AdhdMode {
  if (!Array.isArray(entries)) return fallback;
  for (let i = entries.length - 1; i >= 0; i -= 1) {
    const entry = entries[i] as
      | { type?: string; customType?: string; data?: { mode?: string } }
      | undefined;
    if (entry?.type !== "custom" || entry?.customType !== "adhd-mode") continue;
    const mode = entry?.data?.mode;
    if (mode === "on" || mode === "off") return mode;
  }
  return fallback;
}

/** `/adhd [on|off|status]`; no argument toggles. */
export function parseArg(
  args: string | undefined,
  current: AdhdMode,
):
  | { action: "set"; mode: AdhdMode }
  | { action: "status" }
  | { action: "invalid"; arg: string } {
  const arg = String(args || "")
    .trim()
    .toLowerCase();
  if (!arg) return { action: "set", mode: current === "on" ? "off" : "on" };
  if (arg === "status") return { action: "status" };
  if (arg === "on" || arg === "off") return { action: "set", mode: arg };
  return { action: "invalid", arg };
}

const OFF_PATTERN =
  /\b(?:stop|disable|turn off)\s+(?:the\s+)?adhd(?:\s+mode)?\b|\bnormal mode\b/i;
const ON_PATTERN = /\b(?:adhd mode|adhd-friendly)\b/i;

/** Natural-language off/on, checked per user prompt like ponytail's mode toggle. */
export function modeFromText(text: string): AdhdMode | null {
  if (OFF_PATTERN.test(text)) return "off";
  if (ON_PATTERN.test(text)) return "on";
  return null;
}

export default function adhdOutput(pi: ExtensionAPI) {
  let mode: AdhdMode = DEFAULT_MODE;

  const setMode = (next: AdhdMode, ctx?: ExtensionContext) => {
    mode = next;
    pi.appendEntry("adhd-mode", { mode: next });
    ctx?.ui?.notify?.(
      next === "on" ? "ADHD output on." : "ADHD output off.",
      "info",
    );
  };

  pi.on("before_agent_start", (event) => {
    if (mode === "off") {
      delete event.systemPromptOptions.sections[SECTION];
      return;
    }
    event.systemPromptOptions.sections[SECTION] = RULES;
  });

  pi.on("input", async (event) => {
    if (event?.source === "extension") return;
    const next = modeFromText(String(event?.text || ""));
    if (next && next !== mode) setMode(next);
  });

  pi.on("session_start", async (_event, ctx) => {
    const session = ctx?.sessionManager as
      { getBranch?: () => unknown; getEntries?: () => unknown } | undefined;
    const entries = session?.getBranch?.() || session?.getEntries?.() || [];
    mode = resolveMode(entries);
    if (mode === "on") ctx?.ui?.notify?.("ADHD output on.", "info");
  });

  pi.registerCommand("adhd", {
    description:
      "ADHD-friendly output: on, off, or status (no argument toggles)",
    handler: async (args, ctx) => {
      const parsed = parseArg(args, mode);
      if (parsed.action === "status") {
        ctx?.ui?.notify?.(`ADHD output: ${mode}`, "info");
        return;
      }
      if (parsed.action === "invalid") {
        ctx?.ui?.notify?.(`Unknown /adhd argument "${parsed.arg}".`, "warning");
        return;
      }
      setMode(parsed.mode, ctx);
    },
  });
}
