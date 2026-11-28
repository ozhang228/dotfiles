#!/usr/bin/env bash
# Write a launcher entry for every AppImage in ~/apps so rofi's drun mode lists it.
set -euo pipefail

apps_dir="$HOME/apps"
data_dir="${XDG_DATA_HOME:-$HOME/.local/share}"
entries_dir="$data_dir/applications"
icons_dir="$data_dir/icons/appimage"

extract_icon() {
	local app=$1 icon=$2 work target
	work=$(mktemp -d)
	(
		cd "$work"
		"$app" --appimage-extract .DirIcon >/dev/null
		target=$(readlink squashfs-root/.DirIcon || true)
		if [[ -n $target ]]; then "$app" --appimage-extract "$target" >/dev/null; fi
		cp -L squashfs-root/.DirIcon "$icon"
	) || true
	rm -rf "$work"
}

mkdir -p "$entries_dir" "$icons_dir"
rm -f "$entries_dir"/appimage-*.desktop

shopt -s nullglob
apps=("$apps_dir"/*.AppImage)
if ((${#apps[@]} == 0)); then exit 0; fi

while IFS= read -r app; do
	file=$(basename "$app" .AppImage)
	name=${file%%-[0-9]*}
	id=appimage-${name,,}
	icon="$icons_dir/$id.png"
	if [[ ! -s $icon || $app -nt $icon ]]; then extract_icon "$app" "$icon"; fi
	[[ -s $icon ]] || icon=application-x-executable
	cat >"$entries_dir/$id.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$name
Exec="$app"
Icon=$icon
Terminal=false
EOF
done < <(printf '%s\n' "${apps[@]}" | sort -V)
