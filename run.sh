#!/usr/bin/env bash
# Startet Kyphi. Fehlende 3D-Räume werden vorher geladen, neue oder geänderte Assets importiert.
set -euo pipefail
cd "$(dirname "$0")"

# 3D-Räume laden, wenn die Liste neuer ist als beim letzten Mal
rooms=.godot/last_rooms
if [[ ! -f $rooms || assets/rooms3d/rooms.json -nt $rooms ]]; then
	godot --headless --path . --script res://tools/fetch_rooms.gd
	mkdir -p .godot
	touch "$rooms"
fi

marker=.godot/last_import
if [[ ! -f $marker ]] || [[ -n $(find assets game -newer "$marker" -print -quit) ]]; then
	godot --headless --path . --import >/dev/null 2>&1 || true
	touch "$marker"
fi

exec godot --path . "$@"
