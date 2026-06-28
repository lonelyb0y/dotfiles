#!/bin/sh
# Apply pywal colors to all themed apps. Triggered by wal-paths.path.

CACHE="$HOME/.cache/wal"

# Wait for pywal to finish exporting user templates (race: colors written before templates)
wait_for_file() {
    i=0; while [ $i -lt 10 ] && [ ! -f "$CACHE/$1" ]; do sleep 0.2; i=$((i+1)); done
}

# rmpc: copy generated theme and trigger hot reload
wait_for_file "rmpc-theme.ron"
cp "$CACHE/rmpc-theme.ron" "$HOME/.config/rmpc/theme.ron" 2>/dev/null
touch "$HOME/.config/rmpc/config.ron" 2>/dev/null

# Ly: update /etc/ly/config.ini with current palette
LY_SCRIPT="$HOME/.config/hypr/scripts/update-ly-config"
[ -f /etc/ly/config.ini ] && [ -x "$LY_SCRIPT" ] && sudo -n "$LY_SCRIPT" 2>/dev/null

# Mako: copy generated config and reload
wait_for_file "mako-config"
cp "$CACHE/mako-config" "$HOME/.config/mako/config" 2>/dev/null
makoctl reload 2>/dev/null

# Kvantum: copy generated Qt theme
wait_for_file "kvantum.kvconfig"
cp "$CACHE/kvantum.kvconfig" "$HOME/.config/Kvantum/wal/wal.kvconfig" 2>/dev/null

# Waybar: trigger CSS reload
killall -SIGUSR2 waybar 2>/dev/null

# GTK3 override: pywal bg/fg/selection colors (loads on top of Colloid)
wait_for_file "gtk3-override.css"
cp "$CACHE/gtk3-override.css" "$HOME/.config/gtk-3.0/gtk.css" 2>/dev/null

# GTK/Thunar: regenerate Colloid theme with pywal accent
COLLOID_SRC="$HOME/.cache/theme-switch/Colloid-gtk-theme-src"
[ -d "$COLLOID_SRC" ] && "$HOME/.config/hypr/scripts/generate-colloid-theme" 2>/dev/null
