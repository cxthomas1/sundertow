#!/bin/bash
# Exports the look test alone for the web: game/look_test/web_try.sh <scratch folder> [full|light]. The real game and its export settings stay as they are.
# full = pictures and bodies as made. light = only the small pictures and thin bodies; the page then starts in the light version by itself. window.HUD=1 before the start shows the display.
set -e; L="$(cd "$(dirname "$0")" && pwd)"; W="$1"; K="${2:-full}"; P="$W/project"; [ -n "$W" ] || { echo "give a scratch folder"; exit 1; }
rm -rf "$P" "$W/web"; mkdir -p "$P/look_test" "$P/assets/fonts" "$W/web"; cp "$L"/../assets/fonts/{SundertowDisplay.ttf,Inter-ExtraBold.otf} "$P/assets/fonts/"; mkdir -p "$P/data/ui"; cp "$L"/../data/ui/touch.json "$P/data/ui/"; cd "$L"
X=(--exclude=build --exclude=make --exclude=preview --exclude=.gdignore --exclude='*.md' --exclude='*.sh' --exclude='*.py' --exclude='*.uid' --exclude=humph/stand --exclude='look.gd' --exclude='shot.gd' --exclude='balls.gd' --exclude='blow.gd' --exclude='pack.gd' --exclude='take.gd' --exclude='portrait.gd' --exclude='make_mesh.gd' --exclude='*.tscn' --exclude='figures.glb*' --exclude='high_five/tex/backdrop*' --exclude='high_five/tex/deck_*' --exclude='high_five/tex/studio_*')
[ "$K" = full ] && X+=(--exclude=lite)
tar cf - "${X[@]}" . | tar xf - -C "$P/look_test"
if [ "$K" = light ]; then for f in lite/tex/*.png; do n=$(basename "$f" .png); case $n in high_five_*) r="high_five/tex/${n#high_five_}";; *) r="${n%%_*}/tex/${n#*_}";; esac; rm -f "$P/look_test/$r.png" "$P/look_test/$r.png.import"; done; fi
cat > "$P/project.godot" <<'Q'
config_version=5
[application]
config/name="look test"
run/main_scene="res://main.tscn"
config/features=PackedStringArray("4.8", "GL Compatibility")
boot_splash/show_image=false
[display]
window/size/viewport_width=1920
window/size/viewport_height=1080
[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.web="gl_compatibility"
anti_aliasing/quality/msaa_3d=2
textures/vram_compression/import_etc2_astc=false
Q
cat > "$P/main.tscn" <<'Q'
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://look_test/web.gd" id="1"]
[node name="Main" type="Node3D"]
script = ExtResource("1")
Q
cat > "$P/export_presets.cfg" <<'Q'
[preset.0]
name="Web"
platform="Web"
runnable=true
export_filter="all_resources"
include_filter="*.json,*.bin"
exclude_filter=""
export_path="../web/index.html"
[preset.0.options]
variant/extensions_support=false
variant/thread_support=false
vram_texture_compression/for_desktop=true
html/canvas_resize_policy=2
Q
godot --headless --path "$P" --import > "$W/import.log" 2>&1
if [ "$K" = full ]; then sed -i 's#mipmaps/generate=false#mipmaps/generate=true#' "$P"/look_test/humph/tex/*.import; godot --headless --path "$P" --import >> "$W/import.log" 2>&1; fi      # Humph's pictures have no import settings of their own in the project
godot --headless --path "$P" --export-release Web "$W/web/index.html" > "$W/export.log" 2>&1
grep -hi "error" "$W/import.log" "$W/export.log" || true
cd "$W/web"; ls -l index.pck index.wasm index.js | awk '{print $5, $9}'; echo "$(tar cf - index.pck index.wasm index.js index.html | gzip -9 | wc -c) together, packed with gzip"
