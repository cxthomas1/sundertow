# Requests between departments

| From | To | Need | State |
|---|---|---|---|
| Producer | Tools / lead | Before the slice gate: `game/export_presets.cfg` whose filter lists `*.bin` (tested on a toy project: a pack leaves `.bin` out, so `model.bin` would be missing), plus Godot 4.8 export templates (folder is empty; a download, so the client decides) | open |
| Producer | Skip design, gameplay code | `u_tilt` (first hit 5, total 25) repeats 20 to 28 times on weight 100 on paper (loopcheck.py, note 13 appendix). With 30% of staling in knockback, 3 frames less hitstun per repeat from the third on, and total 32 it stops at 3. Confirm in the real simulation | open |
| Producer | UI, lead | Smallest text: `STYLE_GUIDE.md` says 22 px, notes 12 and 14 say 28 px letter height at 1080p. Pick one; `PIPELINE.md` uses 28 | open |
| Lead (from the user) | Stage, Sim, AI | All stages use the three-platform layout in docs/ROSTER.md, section Stages. This replaces the two-platform layout in the first task text | open |
