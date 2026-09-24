/**
 * Notify Extension
 *
 * Fires a terminal desktop notification when pi finishes a run and waits
 * for input. Uses each terminal's own notification escape code:
 * - OSC 99: kitty (KITTY_WINDOW_ID marks kitty)
 * - OSC 777: Ghostty, iTerm2, WezTerm, ...
 *
 * Skipped when stdout is piped (rpc/json/print modes) so reports and
 * machine output stay clean.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

function notify(title: string, body: string): void {
  if (process.env.KITTY_WINDOW_ID) {
    // kitty OSC 99: i=id, d=0 starts the notification, p=body carries the text
    process.stdout.write(`\x1b]99;i=1:d=0;${title}\x1b\\`);
    process.stdout.write(`\x1b]99;i=1:p=body;${body}\x1b\\`);
  } else {
    process.stdout.write(`\x1b]777;notify;${title};${body}\x07`);
  }
}

export default function (pi: ExtensionAPI) {
  // agent_end fires after each low-level run; pi may still retry, compact,
  // or pick up queued follow-ups. Notify only once everything settles.
  pi.on("agent_settled", (_event, ctx) => {
    if (ctx.mode !== "tui") return;
    notify("Pi", "任务完成，等待输入");
  });
}
