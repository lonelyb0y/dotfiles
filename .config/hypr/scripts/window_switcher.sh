#!/bin/bash

ws_length=2
app_id_length=14
name_length=50

formatted_output=$(hyprctl clients -j | jq -r --arg ws_length "$ws_length" --arg app_id_length "$app_id_length" --arg name_length "$name_length" '
  def lpad($len; $char):
    if (.|length) > $len then $char * ($len - (.|length)) +.[:$len-1] + "\u2026" else $char * ($len - (.|length)) +. end;
  def rpad($len; $char):
    if (.|length) > $len then.[:$len-1] + "\u2026" else. + $char * ($len - (.|length)) end;
  .[]
    | select(.mapped == true)
    | (.workspace.id | tostring) as $ws
    | (if .focusHistoryID == 0 then "*" else " " end) as $asterisk
    | "\($asterisk)[\($ws | lpad($ws_length | tonumber; " "))]\((.initialClass // .class // "unk") | lpad($app_id_length | tonumber; " ")): \(.title | rpad($name_length | tonumber; " ")) (\(.address))"
')

row=$(echo "$formatted_output" | fuzzel --dmenu --width=80 --lines=12)

if [ -n "$row" ]; then
    address="${row##*(}"
    address="${address%%)*}"
    hyprctl dispatch focuswindow "address:$address"
fi
