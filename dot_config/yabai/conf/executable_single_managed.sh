# Apps that only get one managed (tiled) window at a time.
# All their windows open floating; the helper tiles one when none is tiled.
# Optional second argument: a regex the main window's title matches, so only
# those windows are ever tiled.
# See ~/.config/skhd/helpers/singlemanage.sh

SINGLE_MANAGE_HELPER="${HOME}/.config/skhd/helpers/singlemanage.sh"
SINGLE_MANAGE_APPS=""

single_manage() {
  label="single-manage-$(printf "%s" "$1" | tr '[:upper:]' '[:lower:]' | tr -c '[:alnum:]' '-')"
  helper="$SINGLE_MANAGE_HELPER '$1'"
  main_title="'${2:-}'"

  yabai -m rule --add label="$label" app="^$1\$" manage=off
  yabai -m signal --add event=window_created app="^$1\$" action="$helper created $main_title"
  yabai -m signal --add event=window_destroyed app="^$1\$" action="$helper destroyed $main_title"
  yabai -m signal --add event=window_title_changed app="^$1\$" action="$helper renamed $main_title"
  yabai -m signal --add event=application_terminated app="^$1\$" action="$helper terminated $main_title"

  SINGLE_MANAGE_APPS="${SINGLE_MANAGE_APPS}$1	${2:-}
"
}

# Called from yabairc after `rule --apply`, which floats every open window of these apps
single_manage_sync() {
  printf "%s" "$SINGLE_MANAGE_APPS" | while IFS="	" read -r app main_title; do
    "$SINGLE_MANAGE_HELPER" "$app" sync "$main_title"
  done
}

single_manage "Godot" " - Godot Engine$"
