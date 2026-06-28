#!/bin/sh
# Try Ctrl+C (GUI apps), fallback to Ctrl+Shift+C (terminals)
wtype -M ctrl c
sleep 0.05
wtype -M ctrl -M shift c
