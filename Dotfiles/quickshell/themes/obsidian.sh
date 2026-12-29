#!/usr/bin/env bash
# writes the theme as a CSS snippet into every Obsidian vault
set -euo pipefail
src=$1
get() { jq -r ".$1" "$src"; }

css="body.theme-dark, body.theme-light {
  --background-primary: $(get background);
  --background-primary-alt: $(get 'colors[0]');
  --background-secondary: $(get 'colors[0]');
  --background-secondary-alt: $(get 'colors[0]');
  --background-modifier-border: $(get hover);
  --background-modifier-hover: $(get hover);
  --titlebar-background: $(get 'colors[0]');
  --titlebar-background-focused: $(get background);
  --text-normal: $(get foreground);
  --text-muted: color-mix(in srgb, $(get foreground) 70%, $(get background));
  --text-accent: $(get accent);
  --text-accent-hover: $(get accent);
  --interactive-accent: $(get accent);
  --interactive-accent-hover: $(get accent);
  --text-on-accent: $(get background);
}"

# Obsidian keeps its vault list here (native package, then Flatpak)
for list in "$HOME/.config/obsidian/obsidian.json" \
            "$HOME/.var/app/md.obsidian.Obsidian/config/obsidian/obsidian.json"; do
  [ -f "$list" ] || continue
  jq -r '.vaults[].path' "$list" | while IFS= read -r vault; do
    [ -d "$vault/.obsidian" ] || continue
    mkdir -p "$vault/.obsidian/snippets"
    printf '%s\n' "$css" > "$vault/.obsidian/snippets/system-theme.css"
    echo "obsidian: themed $vault"
  done
done
