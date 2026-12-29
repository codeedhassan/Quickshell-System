#!/usr/bin/env bash
# run once: connects GTK and Nautilus to the theme switcher
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)

for pair in gtk-3.0:gtk3.css gtk-4.0:gtk.css; do
  dir="$HOME/.config/${pair%:*}"
  line="@import url(\"file://$HOME/.cache/theme/${pair#*:}\");"
  mkdir -p "$dir"
  touch "$dir/gtk.css"
  grep -qF "$line" "$dir/gtk.css" && continue
  cp "$dir/gtk.css" "$dir/gtk.css.bak"
  # @import has to be the first line
  { echo "$line"; cat "$dir/gtk.css.bak"; } > "$dir/gtk.css"
done

ext="$HOME/.local/share/nautilus-python/extensions"
mkdir -p "$ext"
cp "$here/theme_reload.py" "$ext/"

gsettings set org.gnome.desktop.interface color-scheme prefer-dark
gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
nautilus -q 2>/dev/null || true
echo "Done. Apply a theme, then open Nautilus."
