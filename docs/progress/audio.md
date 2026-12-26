# Audio progress

Owned: `art/audio/`, `game/assets/audio/{sfx,music}/`, `game/src/audio/audio_director.gd`, `game/data/audio.json`.

## Make and check
```
cd art/audio
python3 sfx.py [name ...]            # effects -> game/assets/audio/sfx
python3 measure.py sfx [name ...]    # table with gates; "0 with notes" is the pass
python3 music.py <open_palm|menu|results|victory|theme>   # 5 to 110 s each; prints the loop beats for audio.json
python3 proof.py                     # reads the scores for clashes and range errors
```
From the project root, after `godot --headless --path game --import`:
```
godot --headless --path game -s res://src/tools/audio_events.gd                                    # every event -> its sound
timeout 80 godot --headless --path game -s res://src/tools/audio_check.gd -- 50 out/audio/m.wav all # real match, records the output
godot --headless --path game -s res://src/tools/audio_loop.gd -- battle out/audio/loop.wav         # records a loop jump
```
New WAVs: leave the `.wav.import` as Godot makes it, `compress/mode=2` (QOA, a fifth of the size). Measured over all 216 files against the WAV: same length, same start (within 0.1 ms), loudness within 0.12 dB, every band that carries 1% of a sound within 0.5 dB, error 27 dB under the sound (middle value, worst 17). `web/build.py` warns about files with mode 0. Music: `QUALITY` in `music.py`; `python3 music.py encode <song>` writes the ogg again from the finished mix.

## Names
- `play_ui`: move, confirm, back, error, slide, panel, lock, pause, start, tick, ready, go, game
- `play_music`: battle, menu, results, victory, theme

## Done
- 83 effects, 216 files. Theme, battle (96 bars, loops 88), menu, results, victory.
- Director: voice pool with priorities, no immediate repeats, pan, ducking, launch sound at the end of the freeze, music downbeat on GO.

## Next
1. A person listens: `theme.ogg`, then a jab, a heavy hit, a KO, then the battle track in a match.
2. Results screen, menus and pause have to call the director (see REQUESTS.md).
3. More takes for the one-take sounds (ultimate, final hit).

## Known problems
- Nobody here can hear. Balance, taste and whether the tune is catchy are unjudged.
- block, parry, clash, shield_break, final_hit, tech, an ultimate that connects, and the charge loop never happened in the test matches. All but the charge loop were checked with made-up events only; the charge loop only as a file.
- Brass and organ are synthesised; long exposed notes (build, victory) are the likeliest to sound artificial.
- Menu is dark above 4 kHz; the bells passage sits 0.4 dB under its band.
- 11 short passing rubs (half a beat or less) in the battle score, left in on purpose.
