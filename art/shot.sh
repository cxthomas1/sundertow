#!/bin/bash
# art/shot.sh <script res path> args... : run a Godot tool script with a virtual display. Stops at once on a script error.
cd "$(dirname "$0")/../game"; L=$(mktemp); setsid xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --audio-driver Dummy -s "$@" >"$L" 2>&1 & P=$!
T=$((SECONDS+${SHOT_TIMEOUT:-90})); while kill -0 $P 2>/dev/null; do if grep -q "SCRIPT ERROR\|SHADER ERROR\|Failed to load script" "$L"; then sleep .7; kill -- -$P 2>/dev/null; break; fi; if [ $SECONDS -ge $T ]; then echo "TIMEOUT"; kill -- -$P 2>/dev/null; break; fi; sleep .15; done
grep -vE "V-Sync|gl_manager|^Godot Engine|OpenGL API|^$" "$L" | head -${SHOT_LINES:-40}; rm -f "$L"
