#!/bin/bash
# usage: r.sh script args...
s=$1; shift; cp /home/user/sundertow/docs/kits/qualm/*.json /tmp/claude-0/s/105515422491/scratchpad/qrev/g/data/fighters/qualm/
timeout ${T:-110} godot --headless --path /tmp/claude-0/s/105515422491/scratchpad/qrev/g -s res://tests/$s.gd -- "$@" 2>&1 | grep -v "^Godot\|^$" | cut -c1-${W:-1200}
