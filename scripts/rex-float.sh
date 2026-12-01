#!/usr/bin/env bash
# Run a command in a Rex floating layer over the window of the pane that calls this.
# Elsewhere: a tmux popup, else run the command directly. Exits with the command's status.
if [ $# -eq 0 ]; then
	echo "usage: $(basename "$0") COMMAND..." >&2
	exit 2
fi
if [ -n "$REX_SESSION" ] && [ -n "$REX_BLOCK" ] && command -v rex >/dev/null; then
	window=$(rex block inspect "$REX_BLOCK" --json | jq -r '.block.window_id') || exit 1
	payload=$(jq -cn --arg w "$window" --arg l "$(basename "$1")" --args '{
		window_id: $w,
		bounds: [0.06, 0.06, 0.88, 0.82],
		focus: true,
		layout: {"block": {
			flavor: "com.superlogical.terminal.shell",
			label: $l,
			options: {command: $ARGS.positional}
		}}
	}' -- "$@") || exit 1
	created=$(rex api call -s "$REX_SESSION" session.new_layer "$payload") || exit 1
	layer=$(printf '%s' "$created" | jq -r '.layer_id') || exit 1
	block=$(printf '%s' "$created" | jq -r '.block_ids[0]') || exit 1
	status=0
	rex wait "$block" || status=$?
	rex api call -s "$REX_SESSION" session.close_layer \
		"$(jq -cn --arg l "$layer" '{layer_id: $l}')" >/dev/null 2>&1 || true
	exit "$status"
fi
if [ -n "$TMUX" ]; then
	# shellcheck disable=SC2046
	exec tmux display-popup -w 90% -h 85% -d "#{pane_current_path}" -E "$(printf '%q ' "$@")"
fi
exec "$@"
