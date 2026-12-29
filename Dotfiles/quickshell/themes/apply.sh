#!/usr/bin/env bash
# usage: apply.sh <theme-name>   (reads ~/Themes/<theme-name>/colors.json)
set -euo pipefail

name=${1:?theme name}
src="$HOME/Themes/$name/colors.json"
out="$HOME/.cache/theme"

fail() { echo "theme: $1" >&2; notify-send "Theme failed" "$1" 2>/dev/null || true; exit 1; }

[ -f "$src" ] || fail "missing $src"
# every colour must be #rrggbb and there must be 16 terminal colours
jq -e '([.background,.foreground,.accent,.hover,.red,.inactive] + .colors)
       | length == 22 and all(type == "string" and test("^#[0-9a-fA-F]{6}$"))' \
   "$src" >/dev/null 2>&1 || fail "invalid colors in $name"

get() { jq -r ".$1" "$src"; }
bg=$(get background) fg=$(get foreground) accent=$(get accent)
hover=$(get hover) inactive=$(get inactive)
mkdir -p "$out"

# Quickshell (Theme.qml watches this file)
cp "$src" "$out/colors.tmp" && mv "$out/colors.tmp" "$out/colors.json"

# kitty
{
  echo "background $bg"
  echo "foreground $fg"
  echo "cursor $fg"
  echo "selection_background $accent"
  echo "selection_foreground $bg"
  echo "active_border_color $accent"
  echo "active_tab_background $accent"
  echo "active_tab_foreground $bg"
  echo "inactive_tab_background $hover"
  echo "inactive_tab_foreground $fg"
  jq -r '.colors | to_entries[] | "color\(.key) \(.value)"' "$src"
} > "$out/kitty.conf"
pkill -USR1 -x kitty || true

# Hyprland borders: one file for .conf users, one for Lua users
cat > "$out/hyprland.conf" <<CONF
general {
    col.active_border = rgb(${accent#\#})
    col.inactive_border = rgb(${inactive#\#})
}
CONF
cat > "$out/hyprland.lua" <<LUA
hl.config({ general = { col = {
    active_border = "rgb(${accent#\#})",
    inactive_border = "rgb(${inactive#\#})",
} } })
LUA
hyprctl reload >/dev/null 2>&1 || true

# GTK 3 + libadwaita (GTK 4). Written atomically: Nautilus watches this file
panel=$(get 'colors[0]') red=$(get red)
{
  for pair in window_bg:$bg window_fg:$fg view_bg:$bg view_fg:$fg \
      headerbar_bg:$bg headerbar_fg:$fg headerbar_backdrop:$bg \
      sidebar_bg:$panel sidebar_fg:$fg sidebar_backdrop:$panel \
      secondary_sidebar_bg:$panel secondary_sidebar_fg:$fg \
      card_bg:$hover card_fg:$fg popover_bg:$hover popover_fg:$fg \
      dialog_bg:$hover dialog_fg:$fg accent:$accent accent_bg:$accent accent_fg:$bg \
      destructive_bg:$red destructive_fg:$bg; do
    key=${pair%%:*} value=${pair#*:}
    echo "@define-color ${key}_color $value;"
    echo ":root { --${key//_/-}-color: $value; }"
  done
} > "$out/gtk.tmp"
# GTK 3 does not understand :root variables
grep -v '^:root' "$out/gtk.tmp" > "$out/gtk3.css"
mv "$out/gtk.tmp" "$out/gtk.css"

# Obsidian (a failure here must not stop the rest)
bash "$(dirname "$0")/obsidian.sh" "$src" || true

# pywal -> Firefox (Pywalfox)
jq '{ special: { background, foreground, cursor: .foreground },
      colors: (.colors | to_entries | map({ key: "color\(.key)", value }) | from_entries) }' \
   "$src" > "$out/wal.json"
if command -v wal >/dev/null; then
  wal -n -s -t -e -q -f "$out/wal.json"
  if command -v pywalfox >/dev/null; then pywalfox update || true; fi
fi

# Neovim reads this on its next start
jq -r '.nvim // empty' "$src" > "$out/nvim"

echo "$name" > "$out/name"
