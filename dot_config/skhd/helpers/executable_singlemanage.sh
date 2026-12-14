#!/usr/bin/env bash
set -euo pipefail

# Keep exactly one managed (tiled) window per app.
# Every window of APP opens floating (manage=off rule, see
# ~/.config/yabai/conf/single_managed.sh). If APP has no tiled window,
# this tiles one:
#   created  -> the window that just opened
#   anything else (a window closed or was renamed, app quit, yabai start)
#            -> the biggest remaining normal window
#
# If MAIN_TITLE (a regex) is given, only windows whose title matches it
# are ever tiled, so dialogs stay floating even if the main window closes.
#
# Usage: singlemanage.sh <app> <event> [main-title-regex]

APP="$1"
EVENT="${2:-}"
MAIN_TITLE="${3:-}"

WINDOWS="$(yabai -m query --windows | jq --arg app "$APP" '[.[] | select(.app == $app)]')"

TILED="$(jq '[.[] | select(."is-floating" == false)] | length' <<<"$WINDOWS")"
[[ "$TILED" -gt 0 ]] && exit 0

# Only normal windows (with a main-window title, if given) are worth tiling.
# Skip minimized/hidden ones, and ones invisible on a space that is on screen
# (closed dialogs some apps keep around). Windows on other spaces always
# report invisible, so those still count.
VISIBLE_SPACES="$(yabai -m query --spaces | jq '[.[] | select(."is-visible") | .index]')"
CANDIDATES="$(jq --arg main "$MAIN_TITLE" --argjson shown "$VISIBLE_SPACES" '[.[] | select(
    .subrole == "AXStandardWindow"
    and (."is-minimized" | not) and (."is-hidden" | not)
    and (."is-visible" or (.space as $s | $shown | index($s) | not))
    and (.title | test($main))
  )]' <<<"$WINDOWS")"

if [[ "$EVENT" == "created" ]]; then
  TARGET="$(jq -r --argjson id "$YABAI_WINDOW_ID" '.[] | select(.id == $id) | .id' <<<"$CANDIDATES")"
else
  TARGET="$(jq -r 'max_by(.frame.w * .frame.h) | .id // empty' <<<"$CANDIDATES")"
fi

[[ -n "$TARGET" ]] && yabai -m window "$TARGET" --toggle float
exit 0
