#!/usr/bin/env bash
# Godot external editor hook: opens "{file}" at "{line},{col}" in a shared nvim.
# Based on https://github.com/niscolas/nvim-godot/blob/main/run.sh
#
# Godot: Editor Settings > Text Editor > External
#   Exec Path:  ~/.config/nvim/scripts/godot-run.sh (absolute path)
#   Exec Flags: "{file}" "{line},{col}"

# Godot doesn't launch this with your shell PATH, so use the full path
nvim_exec="/opt/homebrew/bin/nvim"
server_path="$HOME/.cache/nvim/godot-server.pipe"

server_is_running() {
    "$nvim_exec" --server "$server_path" --remote-expr 1 >/dev/null 2>&1
}

start_server() {
    mkdir -p "$(dirname "$server_path")"
    open -na Ghostty --args -e "$nvim_exec" --listen "$server_path"
}

open_file_in_server() {
    # - escape stuff because nvim will not
    filename=$(printf %q "$1")
    "$nvim_exec" --server "$server_path" --remote-send "<C-\><C-n>:n $filename<CR>:call cursor($2)<CR>"
}

if ! server_is_running; then
    # - remove a pipe left behind by an nvim that crashed or was killed
    rm -f "$server_path"
    start_server
    # - wait for the new nvim to start listening (up to ~5s)
    for _ in {1..50}; do
        server_is_running && break
        sleep 0.1
    done
fi

open_file_in_server "$1" "$2"
