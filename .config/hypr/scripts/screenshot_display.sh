#!/bin/bash

output_id=$(hyprctl monitors -j | jq -r '.[] | select(.focused == true).name')
grim -o "$output_id" - | swappy -f -
