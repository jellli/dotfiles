---
name: orca-cli
description: >-
  Operate Orca-managed worktrees, folder contexts, terminals, repos, automations, worktree
  comments, and Orca's embedded browser through the `orca` CLI. Use when the user says
  "$orca-cli", "Orca worktree", "child worktree", "spawn codex/claude in a worktree",
  "read/wait/send Orca terminal", "handoff" / "handover" / "give this to another agent", or
  "Orca browser". Prefer it over raw git worktree, ad hoc PTYs, or Computer Use when Orca
  state is involved. Use Computer Use only when a visible window needs GUI control that a
  CLI, filesystem, or API cannot do.
---

# Orca CLI

This discovery stub loads the version-matched guide from the Orca executable used for this session.

## Resolve the CLI for this session

Choose the executable once and reuse it for every later command:

- If the `ORCA_CLI_COMMAND` environment variable is set, use its value. Orca exports this
  for managed WSL sessions.
- Otherwise, in a dev checkout whose session exposes `ORCA_DEV_REPO_ROOT`, use `orca-dev`.
- Otherwise, on Linux outside an Orca-managed terminal, use `orca-ide`. Never run bare
  `orca` there — outside Orca's terminals it normally resolves to the
  GNOME Orca screen reader (`/usr/bin/orca`) and starts speech on the user's machine.
- Otherwise, use `orca`.

Below, `ORCA` is a placeholder for the executable you resolved. Substitute it before
running anything; do not create a shell variable or run `ORCA` literally. This works the
same way in POSIX shells, PowerShell, and cmd.exe.

If the selected executable cannot run, report its exact error and stop. Do not fall through
to another executable, which could silently target a different Orca build.

## Remote headless host (Linux box ← Mac / phone)

A Linux box runs Orca without a GUI as `orca serve`; clients pair into it.

Server side — systemd user unit so it survives logout (`loginctl enable-linger <user>`):

```ini
[Service]
ExecStart=/usr/bin/orca-ide serve --port 6768 --pairing-address <tailscale-ip> --mobile-pairing --json
Restart=always
```

- `--supervise` suppresses the pairing URL outright ("hidden because this supervised server is not writing to a terminal"). Use plain `Restart=always` instead.
- Even without `--supervise`, tool wrappers may redact the code in displayed output (`orca://pair?code=eyJ2Ij...J9fQ`). The real code is intact — get it on a pty: run serve inside `tmux`, then `tmux capture-pane -p -J -t orca -S -400 | grep -oE "orca://pair\?code=[A-Za-z0-9_.%=-]+"`. `-J` matters: without it the URL is split at the pane width and `grep -o` returns a truncated tail.
- Restarting the unit while the previous orcad is still alive fails with `orcad_instance_lock_held` (exit 78, `Another orcad (pid N) already owns the data root`). Kill that pid first. `--reclaim-stale-lock` only covers lock files written by another machine sharing the home.
- Leaving serve in tmux and later switching back to systemd always hits that lock — kill the tmux-spawned `orcad` (it reparents and outlives the session) before `systemctl --user start`.

Client side:

- `orca environment add --name <name> --pairing-code "<orca://pair?...>"` then `orca --environment <name> <cmd>`. `orca host list` shows it as `orca server <name>`.
- Phone: `--mobile-pairing` yields a `scope: mobile` code; the phone must be on Tailscale to reach the advertised address. Paired devices persist in `~/.config/orca/orca-devices.json`, so rotating the code on restart does not require re-pairing.

## Load the version-matched guide before running Orca commands

```text
ORCA skills get orca-cli
```

Prefer `--json`. Use the selected executable's `--help` for commands or flags the guide does
not cover. If a command reports that Orca is not running, start it with `ORCA open --json`
and retry. If it fails with `runtime_access_denied`, your sandbox blocked the connection:
re-run it with escalated permissions, and do not run `ORCA open` or restart Orca. If
`skills get` is unknown, explain that updating Orca restores the guide; use `--help` for
read-only discovery and do not guess unsupported commands.
