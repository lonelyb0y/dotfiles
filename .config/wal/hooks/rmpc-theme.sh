#!/bin/sh
# pywal hook: apply current palette to rmpc and trigger hot reload

CACHE="$HOME/.cache/wal"
RMPC="$HOME/.config/rmpc"

GENERATED="$CACHE/rmpc-theme.ron"

cp "$GENERATED" "$RMPC/theme.ron" 2>/dev/null && touch "$RMPC/config.ron" 2>/dev/null
