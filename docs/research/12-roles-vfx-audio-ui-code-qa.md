# 12. Team roles, part 2: effects, sound, music, UI, code, CPU, QA, accessibility

Checked 2026-12-25. Who does these jobs in a studio, what passes between them, what breaks at the seams, and how a team of AI agents with one human client should do the same work.

## 0. How to read this

| Mark | Meaning |
|---|---|
| [READ KEY] | I opened the text. The key's full address is in section 15. "SAK 131 01:50" = official English subtitles of Sakurai episode 131 at 1 min 50 |
| [EXTRACT KEY] | I only saw the text a search engine returned. The page itself was not opened. Treat as likely, not proven |
| [KNOWLEDGE] | From general knowledge, not checked |
| [INFERENCE] | Our own choice. A starting value to test |
| [COMPUTED] | I did the arithmetic |

Three warnings about the evidence:

- **GDC talks were read as machine-made transcripts**, not watched. Names and numbers can be misheard. Four of them I read only in part (marked in section 15).
- **Most Street Fighter 6 material is extract only.** Search works here, but opening pages outside GitHub is blocked.
- **I found no source that gives hit-sound timing in frames for a named fighting game.** Our timing numbers are our own.

Already covered elsewhere, not repeated here: hit-mark layers and shake (02.4), hit freeze formula (03.11.3), move data shape (03.11.12), CPU levels table (03.13), simulation structure and Godot audio buses (06.6, 06.10), sound recipe and automatic sound gate (07.9 to 07.13), Sakurai's bug process and templates (08.10, 08.11), direction, design and art roles (11), and flash limits, options menu, player colours, stutter-free loading and bug classes (14.7 to 14.10). Where I touch those, the other file decides.

---

## 1. The short version

1. **The simulation tells, everyone else listens.** Rules produce a list of events per tick. Effects, sound, camera, rumble and HUD react to that same list. Nothing in the picture or the sound ever decides gameplay.
2. **An effect is a promise about the hitbox.** If the bright part covers more or less than the real danger area, players feel cheated. This can be checked by a script.
3. **Spark, crack and freeze start on the same tick.** The launch sound and the smoke trail start on the tick the freeze ends.
4. **Loud, bright and big belong to important things only.** Effects, sound and UI must share one importance list, or each department makes its own work the loudest.
5. **Record every match's inputs from day one.** Same inputs = same match. That one feature gives bug replays, balance runs, trailers and proof pictures.
6. **Test determinism all day, not at the end.** NetherRealm's lesson: people who work without the check on think their work is fine until QA finds the bug.
7. **Judge everything from the match camera, on a cheap TV, from the sofa.** Not from the editor, not from a close-up.
8. **The CPU presses buttons.** It reads the same move data as the balance sheet and sees the past, like a person.
9. **Accessibility is an effects, sound and UI job from the start.** A screen filter added at the end can do harm (Tekken 8's demo).
10. **A script can prove "correct", never "good".** Feel, taste and sound need the client's hands and ears.

**Things in our own notes that need a decision or a check** (details in the sections):

| Where | What | Suggestion |
|---|---|---|
| 07.10.1, layer 4 "sci-fi sweetener" | On the heaviest hit the bell is set to 620 Hz, almost exactly D sharp. Our music is in D major, so that is a semitone off the home note. The bell is quiet and rough in tone, so the clash may be small, but fixing it costs nothing (section 5) | Use notes that fit: 1480, 988, 880, 659 Hz for the four strengths |
| 02.8.2, HUD at the bottom | Capcom moved away from bottom gauges in Street Fighter 6 because they cover low attacks (section 6). Smash does put them there | Keep the bottom row, but check on every stage that the main floor and a crouching fighter never sit behind it |
| 09.6.5 against 11.5, names | One says `smash_f`, the other `AttackS4` | The lead picks one before the first data file. I would take `smash_f`: still kind first, all lower case as Godot asks, readable by the client. This file uses it |
| 03.11.12, field `bone` | Read during a match, it would make the rules depend on the picture (section 7) | Only the baking script may read it. Write that into the schema |

---

## 2. One hit, tick by tick: the contract all departments sign

This is the most useful page for the seams. Every department must agree on what happens on which tick. All [INFERENCE], built on 02, 03, 06 and 07. `T` = the tick the hit is found. `F` = freeze length.

| Tick | Rules (gameplay) | Animation | Effects | Sound | Camera and HUD |
|---|---|---|---|---|---|
| T | Finds the hit, applies damage, stores the launch, sets both freeze counters, emits `hit` | Victim jumps to the pain pose, attacker locks on the contact pose | Hit mark, frame 1, at the contact point | Crack and body start | Damage number changes, shake starts, rumble |
| T+1 to T+F | Freeze counters run down, inputs still recorded | Both hold. Victim's drawing shakes | Hit mark **keeps moving** [READ SAK 131 03:45]. If the victim steers, a small line shows the changed flight path, as in Ultimate [READ SAK 131 04:14] | Main part finishes before the freeze ends [READ SAK 167 02:13] | Shake fades |
| First tick after the freeze | Emits `launch` | Victim switches to the flying pose | Launch ring, smoke trail along the path | Launch whoosh starts, scaled by speed | Camera follows |
| Later | `land`, `bounce`, `tech`, `ko` | Matching poses | Dust, KO blast | Matching sounds | KO sequence |

**The event is the hand-off.** One shape for every department:

```
{ "tick": 1841, "type": "hit", "attacker": 0, "victim": 1, "move": "smash_f",
  "pos": [12.4, 8.0], "dir": 38, "damage": 16.0, "launch": 3.1, "p": 0.72,
  "freeze": 16, "element": "plasma", "result": "hit" }      # or shield, parry, clank, armour
```

`p` (0 to 1, how close the hit is to a KO) already drives the sound (07.10.1). **Use the same `p` for the hit mark, shake, rumble and HUD**, so the five never disagree. [INFERENCE]

**Script that checks the contract:** play a recorded match without a display, collect the event list and the list of effects and sounds the view started. Every `hit` must have exactly one effect and one sound with the same tick number. Every `launch` must have one too, exactly after the freeze. Zero or two = failure with the move's name.

---

## 3. VFX artist

| | |
|---|---|
| **Owns** | Hit marks, swing trails, projectiles, dust, launch trails, KO blasts, flashes on fighters, the ultimate's effects, and their cost per frame |
| **Receives** | From design: move spec with importance level. From gameplay code: events, hitbox shapes per frame. From animation: the path of hand or weapon per frame, contact pose. From the art lead: palette, value ranges, background |
| **Hands over** | To code: effect files with a name, length in ticks, anchor, layers and warm-up needs. To sound: a list "when it bursts, when it fades". To QA: size of the solid part |
| **Format here** | `data/fx/<name>.json` (layers, tick timings, colours by role), Godot meshes and shaders, a contact sheet picture with one cell per tick |
| **Quality checks** | Solid part matches the hitbox. Reads in one frame at 64 px fighter size. Reads on the darkest and lightest stage. Works facing left. Fighters stay visible after frame 3. Under the flash limit. No new objects made during a match |

### What studios do, and why

| Practice | Why | Skipped, this happens | We do |
|---|---|---|---|
| **The effect shows the true area.** Riot's guide shows a mushroom whose blast covered half its real radius and an ultimate that looked wider than it was [READ LOL-VFX] | Players learn range from the picture | "It touched me but missed." MultiVersus needed patch after patch: a bomb effect shrunk to match its radius, hitboxes changed to match visuals [EXTRACT MVS] | Script: draw the solid part of the effect over the hit capsules for every active frame. For swings, projectiles and blasts: fail if under 85% of the danger area is covered, or if more than 20% of the solid part lies outside [INFERENCE]. Hit marks are exempt: they show a contact, not a danger |
| **Primary and secondary parts.** Primary: strong contrast, clear edge, solid. Secondary: darker, softer, see-through [READ LOL-VFX] | The eye finds the danger | Everything glows, nothing reads | Each effect layer is tagged `danger` or `decor`. Only `danger` layers may be bright and solid |
| **An importance scale**, idle at the bottom, ultimate at the top, for size, brightness and saturation [READ LOL-VFX] | Strong things must look strong | A jab with fireworks. The smash cannot top it | One list in `STYLE.md`, shared with sound and UI (section 12.1) |
| **Loudest effect first, then the rest below it.** Capcom's team calls Drive Impact the game's loudest effect and based the others on it [EXTRACT SF6-FX] | Sets the ceiling | Each effect made later is louder than the last | Make the KO blast and the heaviest hit first, approve them, then scale down |
| **Keep a gap between effect and body.** In Drive Impact the effect fills the screen from *behind* the attacker, which also tells you who attacks, and leaves a gap to the characters [EXTRACT SF6-FX] | The pose is the information | Hidden fighters | Big shapes go behind both fighters, thin sharp ones in front. Pushing everything behind fails too: you may see only terrain [READ SAK 131 02:45] |
| **Trails need help from animation.** Plain sideways slashes read badly, so the animation is commonly corrected [READ SAK 179 01:18] | A trail follows the pose | A thin line that says nothing | Before a swing is approved, the animator and effects agent look at one shared strip with the trail on |
| **Flash with a dark part inside.** Plain white disappears on bright stages, so Ultimate added shadows inside the flash, after a mock-up picture by the director [READ SAK 223 01:55] | Contrast needs both ends | No impact on light stages | Test every flash on the lightest stage, then against the limits in 14.8.1 |
| **Hand-animated shapes.** In Guilty Gear Xrd hit effects are 2D picture sequences, and jump smoke is a different modelled mesh every frame [READ XRD] | Keeps the drawn look | Soft round particles, the "engine demo" look | Tick-driven meshes (06.9). This matches what Xrd did |
| **Fewer, larger, staggered** particles, merged into one card [READ SAK 244] | Particles cost a lot | Slowdown exactly on the best hit. In Mortal Kombat, particles were "the largest cause of performance spikes" [READ NRS] | Make all effects before the match and reuse them. No effect is created during play. Loading details: 14.9 |

**A team failure, not a person's failure.** Riot's effects team shipped a champion below their own bar because nobody had spoken up, and one artist took the blame. They then held regular "campfire" talks without an agenda, to build enough trust for honest feedback, and treated failures as shared. [READ RIOT-TEAM] **We do:** a fresh agent reviews every effect strip, and the note says what to change, never just "weak".

**The size mistake.** A fighter's flame first came back the size of a candle flame. Sakurai answered with an example picture of the wanted density. [READ SAK 201 00:27] **We do:** specs for effects carry a size in game units and a sketch over the contact pose, not adjectives.

---

## 4. Sound designer

| | |
|---|---|
| **Owns** | Hits, swings, movement, specials, KO, UI sounds, ambience, the loudness ladder, which sounds win when many play |
| **Receives** | From design: strength and element of each move. From animation: contact frame, footstep frames. From gameplay code: events with `p` and `freeze`. From the composer: key and safe notes per section. From effects: how long the burst lasts |
| **Hands over** | To code: files plus `data/audio/<name>.json` (bus, priority, maximum at once, takes, pitch spread). To the composer: the frequency range hits need. To QA: measurements |
| **Format here** | 48 kHz WAV, uncompressed (PCM) for hits and UI, no silence at the start, 4 takes, names as in 12.3 |
| **Quality checks** | The automatic gate in 07.13.1. Loudest at the front. Main part ends inside the freeze. Heard at low volume. Heard on TV speakers. Different moves recognisable with eyes closed |

### What studios do, and why

| Practice | Why | Skipped, this happens | We do |
|---|---|---|---|
| **Peak at once, short tail.** Sakurai sent back a first delivery with a late peak and a long tail. "The impact sound should never feel like it's coming too late" [READ SAK 167 01:05] | The player must feel "I did that" [READ FEEL-SOUND] | The hit feels soft and the game feels laggy, although the code is right | The gate in 07.13.1 already demands it: within 5 ms of the start the sound is near its peak |
| **A tiny click of 5 to 20 ms in front of every action sound** [READ FEEL-SOUND] | Cuts through, unifies the game | Swings get lost | One family of clicks for the whole game, mixed into each action sound |
| **Put impacts into the swings.** In Killer Instinct plain swings "wouldn't cut through the mix", so the team raised the attack of every sound and layered impacts into every whoosh [READ KI-AUDIO] | Music and hits cover soft noise | The player hears nothing on a miss | Same: a soft thud inside each whoosh, at least 10 dB under the lightest real hit so a miss never sounds like a hit [INFERENCE] |
| **Sound names the move.** Killer Instinct used tonal sounds so that players know very quickly **which** sound was triggered, not only when [READ KI-AUDIO] [CORRECTED: "within milliseconds" was said about recognising old games by their sounds]. In Street Fighter 6 a character's voice changes with the strength of the move, which helps the defender [EXTRACT SF6-VOICE] | A second channel of information | The defender must stare | Each special has its own opening sound within 100 ms of startup. Check: a listener names 4 of 4 specials |
| **Not too far apart.** Killer Instinct first made light and heavy hits very different, and then the light hits felt wrong [READ KI-AUDIO] | Light hits are most of the match | Jabs feel broken | Our ladder (07.10) steps in 4 levels. Judge the jab alone first |
| **Limits per sound and per area.** Hellgate: London and BioShock 2 set a maximum number of plays within a radius [READ AUDIO-10] | Past two equal sounds the ear hears a mass, not single steps | Four fighters = noise | Same sound on the same tick: play one, slightly louder. Caps in 02.9.2 |
| **Automatic ducking by priority.** Killer Instinct had about 15 levels, announcer first [READ KI-AUDIO] | Someone must win | Mix changes with every fight | One priority number per sound in the data file |
| **Check on bad speakers.** Headphones, PC speakers, and most of all a cheap TV [READ SAK 054] | That is where people play | Bass-heavy hits vanish | Filtered "TV" version of each hit in the review file (07.13.1) |
| **Turn it way down.** At very low volume, what sticks out is too loud, what vanishes is too quiet [READ POP] | Quick balance test | Slow arguments | The client does this once per build, one minute |

**How to give sound feedback in text.** Concrete words, comparisons and links to example sounds. Avoid "make it more *boom*". [READ SAK 185 01:03] Accept a different result if it fits the game. [READ SAK 185 01:57] For agents, add numbers: "peak 40 ms too late", "lower body from 90 to 65 Hz". [INFERENCE]

**The design-sound seam.** In Killer Instinct, designers added new kinds of hits, so new sound classes were needed later. [READ KI-AUDIO] **We do:** `effect` and `sfx` names are fixed lists. A move that uses an unknown name fails the data check, and adding a name creates a task for both agents.

**Late by how much?** At 60 per second one tick is 16.7 ms. Broadcast tests with speech found people notice sound about 45 ms early or 125 ms late [EXTRACT BT1359]. That was speech, and a punch is probably judged more strictly [KNOWLEDGE]. Godot mixes sound in blocks, the default output delay setting is 15 ms, the picture itself arrives two or three frames late, and TVs add more [READ GODOT-SYNC, READ GODOT-PS]. So a sound started on tick T is normally **not** late against the picture. The usual cause of a late hit is silence or a slow rise in the file, or a trigger on the wrong tick. **We do:** fix files and trigger ticks first, touch the engine's audio settings only if a real machine shows a problem. A film exported from the engine cannot show real delay. Only a phone filming screen and button at 240 pictures per second can. [INFERENCE]

---

## 5. Composer

| | |
|---|---|
| **Owns** | Main theme, battle tracks, stage versions, menu music, stings, results, how music reacts to the match |
| **Receives** | From the director: situation, strength, one reference with "copy this, avoid that". From the sound designer: the range that must stay free. From design: usual match length, moments that change the music. From UI: menu animation tempo |
| **Hands over** | Loopable tracks in layers of equal length, stings, a **music sheet** (tempo, bars, key per section, safe notes), a melody file for reuse |
| **Format here** | Python score plus rendered 48 kHz files, `music/<track>.json` with tempo, loop points and key per bar |
| **Quality checks** | Loop has no click. Hits stay clear over the loudest section. A listener can hum the theme after one match. Level as in 07.9 |

### What studios do, and why

| Practice | Why | Skipped, this happens | We do |
|---|---|---|---|
| **Plan keys with the sound designer.** Killer Instinct's Tesla coil rang at B flat while the stage music was in E, a tritone, one of the harshest clashes. The fix: the composer handed over notes that fit every stage [READ KI-AUDIO] | Hits are part of the music | The best move sounds like a mistake | Safe-note sheet, below |
| **Music follows the fight.** Verse and chorus: a long combo brings 8 bars of chorus, a failure goes back to the verse. Changes land on the beat. When both stand still, the music shifts too [READ KI-AUDIO] | Reward without words | The track ignores the match | Start small: a danger layer (07.12.5). Next: a big combo opens the lead layer for 8 bars |
| **Sound can fix a UI weakness.** The super bar was tiny, so a music layer played on the side of the player whose meter was full [READ KI-AUDIO] | Nobody looks at small bars in a fight | Players forget the ultimate | Ultimate ready = short sound on the player's side **plus** a glow on the fighter **plus** the HUD |
| **Talk to the sound designer early about frequencies** [READ FEEL-SOUND] | Both want the same space | A louder-and-louder race | Music leaves 2 to 6 kHz to the hits (07.12.3) |
| **References help and trap.** Say what to take and what to change, because director and composer can both get stuck on them [READ SAK 222] | A reference is faster than words | A cheap copy | Every music brief has two lines: "take" and "do not take" |
| **Name the bar, not the feeling.** Sakurai and an arranger meant different things by "main melody", and the next version did the opposite of what he asked [READ SAK 146] | Shared words are not shared meaning | One wasted round | Feedback names file, bar numbers and layer: "bars 9 to 12, lead" |

**Safe notes for our tracks.** [COMPUTED] Main theme in D major, last lift to E major (07.12.3). Notes in both keys: E, F sharp, A, B, C sharp. The C major chord in the progression clashes with C sharp, so drop that one. **Every tonal hit, sting and pick-up uses E, F sharp, A or B.** In the villain version (D Phrygian) only A is common to all, so tonal hits there drop to A. The sweetener in 07.10.1 slides from 1450 Hz (light) to 620 Hz (heavy). With four strengths, set it to F sharp 1480, B 988, A 880 and E 659 Hz instead.

**What the client decides:** the main theme, by ear, from 2 or 3 short sketches, before any track is finished.

---

## 6. UI/UX designer and UI artist

Sakurai describes UI as a mix of planner, artist and programmer. [READ SAK 050 04:09] So the seams run *inside* this job: what to show (UX), how it looks (artist), where the data comes from (programmer).

| | |
|---|---|
| **Owns** | Match HUD, character select, menus, pause, results, options, button prompts, fonts, menu movement |
| **Receives** | From design: what a player must know each second. From code: named live values (percent, stocks, meter, cooldowns). From the art lead: colours, shapes. From sound: menu sounds with lengths. From accessibility: size and contrast rules |
| **Hands over** | Screen maps, a flow chart of all screens, layouts with states (normal, focused, pressed, disabled, error), a text file with all words |
| **Format here** | Godot scenes plus one shared theme file, `data/text/en.json`, SVG icons made by us |
| **Quality checks** | Below |

### Two different jobs

The match HUD needs recognition in an instant. Menus need navigation. DICE treats them as separate design problems. The eye reads shape first, then colour, then text. [READ DICE-UI]

**HUD, what fighting games learned:**

- Capcom tested Street Fighter 6 with eye tracking. **Beginners look at their own fighter, advanced players at the middle of the screen.** The team tried grouping the gauges so the eye travels less. Bottom gauges would have covered crouching and low attacks. [EXTRACT SF6-HUD]
- What it means for us [INFERENCE]: in a platform fighter players look at the fighters, not the edge. So urgent facts appear **on the fighter** too (ultimate ready glow, shield size, percent pop-up on big hits), and the HUD is for a quick glance after the exchange. The bottom row is normal in this genre, but only because the camera keeps the floor well above it. Check that on every stage.
- Smash markers above heads hide depending on distance and situation. HUD parts turn see-through when a fighter passes. [READ SAK 254 01:52] [READ SAK 254 02:07]
- Smash shows the fighter's face in the HUD because fighters can get small on screen. [READ SAK 254 01:32]
- Before release, press criticised Guilty Gear Strive's HUD as below the level of its graphics, and the studio confirmed a redesign. [EXTRACT GGST-HUD] Players judge the HUD as part of the art. **We do:** HUD is part of the first quality approval, not "later".

**Text size, the classic TV mistake:**

| Evidence | Number |
|---|---|
| Microsoft's guideline for consoles | at least 26 px tall at 1080p, 52 px at 4K, and players can scale to 200% [EXTRACT XAG101] |
| EA Sports accessibility lead | 28 px is the lowest she would ever recommend, 32 px for subtitles, lines 3 to 4 px thick [READ NOTES-SUB] |
| God of War Ragnarok | nearly 60% of players switched to a larger text size than the default [READ NOTES-GOW] |
| DICE | judge text on a console from six feet away, heavier weight for small text, keep everything inside about 90% of the screen, leave 40% more room for other languages [READ DICE-UI] |

**We do:** 28 px stays the floor, body text is 32 px, a size setting goes to 150% (14.7), with 200% as a later goal. Measure the **drawn letter height** in a screenshot, because Godot's `font_size` is not the height of the letters [KNOWLEDGE]. Layouts must be built to grow from the first sketch. Ragnarok's designer says text scaling has to be planned from the first wireframe. [READ NOTES-GOW]

### What else studios do

| Practice | Why | Skipped, this happens | We do |
|---|---|---|---|
| **Build on live game data.** At Massive, coders expose each value, artists build with it and see it in the running game. Finished prototypes are then rebuilt in faster code, "way faster than having a coder trying to guess what an artist might need" [READ DIV-UI] | Fake data hides problems | Fits "50%", breaks on "173%" | The UI agent works in the real game with a value panel (0%, 99%, 173%, 999%, 0 stocks, 4 players) |
| **Worst-case screen.** An automatic screen fills in the longest texts and names [READ DICE-UI] | Overflow is easy to miss | Cut-off text at release | One script takes screenshots of all screens with the longest words and at 150% text size |
| **At most 7 items per screen, 3 menu levels, focus always visible** [READ DICE-UI] | Players get lost | "Where is my cursor?" from the sofa | Same limits (character select excepted). Focus shown by shape and movement, not only colour |
| **Pick the button, then the action, on a drawing of the controller.** Then nobody can lock themselves out [READ SAK 197 00:56] [READ SAK 197 01:25] | Lists are slow and traps are easy | The exit button is reassigned and the player is stuck | Same, plus named profiles |
| **Watch for menu state spread through the program.** The Division got late threading bugs from menu state in global variables [READ DIV-UI] | Screens interact | Pause during results freezes the game | One screen stack, tested by a script that presses random buttons for ten minutes |

---

## 7. Gameplay programmer

| | |
|---|---|
| **Owns** | Fighter states, movement, hits, damage, launch, ledges, match rules, input reading, the event list |
| **Receives** | From design: spec with bracketed values. From animation: baked pose and hitbox tables per frame. From tools: loaders and test bench |
| **Hands over** | To design: working move whose values change without code. To effects, sound, UI, CPU: events and read-only state. To QA: replay files, state hash |
| **Format here** | Typed GDScript without nodes in `sim/`, JSON in `data/`, one test file per rule |
| **Quality checks** | Same replay gives the same hash twice. Every bracketed value is in the data. No file in `sim/` mentions nodes, time or drawing |

### What studios do, and why

| Practice | Why | Skipped, this happens | We do |
|---|---|---|---|
| **Brackets in the spec become named values** [READ SAK 068 02:34] | Designer tunes without asking | Magic numbers in code | A script reads the spec, lists every bracket and checks it exists in the data |
| **The rules never ask the picture.** Mortal Kombat code asked the animation system "tell me where my right hand is". When those systems were switched off to save time, the answers were wrong. It became a major source of matches drifting apart. Their advice: design game systems to drive visual state, not depend on it [READ NRS] | The picture may skip, blend or shake | Hits change with frame rate | Hit capsules are baked to tables per frame (06.5). The word `bone` in move data is used **only by the baking script**, never during a match |
| **Count ticks, never wait for "sound finished"** [READ RCR] | Sound runs on its own clock | Rare bugs nobody can repeat | A search in the build fails on `await`, `Timer`, `Tween`, `randf` in `sim/` |
| **Separate random numbers** for rules, effects and ambient sound [READ RCR] | A new spark must not change the fight | All old replays break when effects change | Three generators. Only the first is part of the match state |
| **State and drawing apart**, effects and sounds held back until the state is certain [READ GGPO] | Needed for online play, useful for tests | Double sounds | Already our structure. Keeps online play possible later |

**Why this matters although we have no online mode:** the same split is what makes replays, CPU night runs and automatic pictures work. [INFERENCE]

---

## 8. Engine and tools programmer

The product is **time for everyone else**. In the first two Smash games every value change took ten minutes and a restart. Later one button sent new values to all machines. [READ SAK 046 02:28] [READ SAK 046 02:48]

| | |
|---|---|
| **Owns** | Loading and checking data, live reload, test bench, recording and playback, screenshot tools, build and export, speed |
| **Receives** | From every department: "this step is slow or easy to get wrong" |
| **Hands over** | Commands and overlays with a one-line manual, error messages that name file, field and fix |
| **Format here** | `tools/` with one script per job, all callable without a display |
| **Quality checks** | Another agent can use it from the one-line manual. A bad file stops the build with a clear message. Never slows the game when off |

### Build order for our bench

Already listed in 08.8: percent setter, frame step, hitbox view, launch path, camera, element toggles, grey and silhouette views. What this research adds, in order of value:

| # | Tool | From | Gives us |
|---|---|---|---|
| 1 | **Always-on input recording.** Written to a file at exit and on any crash. Playback, and "skip to tick N" | Retro City Rampage: every run recorded, 1 to 8 KB per file, half an hour of play replayed in 15 seconds [READ RCR] | Every bug report has a replay |
| 2 | **State hash per tick, plus a text log of the first difference** | Same talk. NetherRealm compared plain text logs [READ NRS] | "Tick 1841, fighter 1, speed y" instead of a guess |
| 3 | **Rewind test always on in development**: each tick, go back N ticks, replay, compare | NetherRealm rolled back 7 frames every frame, for everyone. "Everyone should work with debug rollback systems enabled" [READ NRS]. GGPO says to run its version "a lot" [READ GGPO]. Going back only 1 tick can miss things that 7 finds [READ NOTES-TEST] | Finds state that someone forgot to save. Use N = 7 |
| 4 | **Strip maker.** Move name in, picture with one cell per tick out, with hit capsules, effect and a sound waveform on the same time line | [INFERENCE] | The main way agents and client can review timing without playing. Shows late sound and off-target effects at a glance |
| 5 | **Data checker** at load and before each commit | Debug checks on every load [READ NOTES-TEST] | No silent zero from a typing error |
| 6 | **Training mode for players**: show hitboxes, record and play back a dummy, save and load a position | Skullgirls had all three [EXTRACT SKULL]. Smash's launch guide began as a debug tool [READ SAK 195 00:57] | The bench becomes a feature. Cheap and loved by this audience |
| 7 | **Ready-made effect and sound players**, all made before the match | NetherRealm kept about 100 MB of particles ready so nothing is created in play [READ NRS] | No stutter on the first hit |

**Mistakes at this seam:** tools nobody asked for, tools only their author can run, and debug menus so full that nobody finds anything (Sakurai prunes his [READ SAK 195 02:09]). Guy Somberg, then an audio programmer at Telltale, advises giving sound people a tool for the real problem, not the one they asked for. [READ AUDIO-10] **We do:** no tool without a department that will use it this week.

---

## 9. CPU opponent programmer

| | |
|---|---|
| **Owns** | How the CPU sees, decides and presses, difficulty levels, per-fighter character, CPU test runs |
| **Receives** | From design: what each fighter wants to do, and what each level should teach. From data: reach, startup and safety of every move. From gameplay code: read-only state, delayed |
| **Hands over** | A virtual controller per tick, a personality file per fighter, a match log for balance, a reason for each decision |
| **Format here** | `data/cpu/<fighter>.json`, the same input struct as a player |
| **Quality checks** | Never reacts faster than its level allows. Never falls off alone. Two CPUs finish a match. Not the same move three times in five. Loses to a beginner on level 1 |

Design is settled in 03.13. The talks confirm it and add detail.

| Practice | Why | Skipped, this happens | We do |
|---|---|---|---|
| **Human limits.** Killer Instinct's team: most people react in 200 to 320 ms, so humans guess on fast attacks. A perfect CPU that misses at random does not feel human [READ KI-CPU] | A machine plays "a different kind of game" | Players learn habits that fail against people | 200 to 320 ms = 12 to 19 ticks [COMPUTED]. Our level 9 at 14 ticks is inside that, near the fast end. Do not go lower |
| **Guess like a player.** For attacks faster than its reaction, the CPU must choose *before* seeing | Humans do this | Either never blocks fast moves, or blocks impossible ones | On top of reaction: a "read" weight from the opponent's last choices in the same situation [INFERENCE] |
| **Finish what you start.** Their CPU keeps playing a sequence unless the situation changes a lot, and picks at random among options within about 10% of the best [READ KI-CPU] | Changing plans every tick looks nervous | Twitching | Add: a chosen action runs to its end unless hit, or the score of another is far better |
| **No CPU data inside the moves.** Street Fighter 6 separates strategy, tactics and execution, and puts no special CPU data in the action files, to keep long-term cost down [EXTRACT SF6-CPU] | Every balance change would break it | CPU uses a move that was shortened last week | Reach tables are generated from move data at each build |
| **A designer who plays well sets the weights.** The weights in Killer Instinct came from a developer with a long history in the competitive scene, and he says the job needs that knowledge [READ KI-CPU] | "Good" is a human judgement | A strong but boring CPU | Our weak point. The client's "it felt cheap / dumb / fun" after three matches counts more than win rates |
| **People use it a lot.** In their survey almost 80% used the mode against recorded players, 46% played online (mostly dedicated players answered) [READ KI-CPU] | Single player is the main way to play | CPU done last and badly | CPU work starts with the first fighter, because it also tests the fighter |

**CPU as tester, with a warning.** CPU matches all night find crashes and broken values [READ SAK 208 03:12]. In Battlefield V, automatic players found about half of the crash types but missed crashes in menus [READ NOTES-TEST]. So menus need their own robot. And CPU win rates measure the CPU as much as the fighter: compare each fighter's results at two levels before calling it unbalanced. [INFERENCE]

---

## 10. QA

| | |
|---|---|
| **Owns** | Test plan, bug list, confirming fixes, the "is this build good" decision |
| **Receives** | Every build, the specs (as checklists), replays |
| **Hands over** | Bug tickets with replay file, class and owner. A short state-of-the-build note |
| **Quality checks** | Every bug repeats from its file. Fix confirmed by someone else. No test ignored without an owner and an end date |

Sakurai's process and the ticket template are in 08.10 and 08.11, our bug classes and where to look first in 14.10. Here is the automatic half.

### 10.1 The layers of our tests

Rare's mix for Sea of Thieves: 70% small tests of single game objects, about 5% full play tests, roughly 12 small ones for each full one, about 23,000 tests, all run about every 20 minutes. [READ SOT] We copy the shape, not the size.

| Layer | What it checks | How often | Speed |
|---|---|---|---|
| 1. Data | Every file loads, names exist, frames fit, sounds pass the gate, text fits | Each commit | Seconds |
| 2. Rules | One rule per test: knockback numbers against 03.1, freeze length, shield, ledge, trades | Each commit | Under 0.1 s each |
| 3. Moves | **Generated, not written**: every move of every fighter hits a standing, crouching, airborne, shielding target, and misses. Checks damage, freeze, one effect, one sound, return to a free state | Each commit | About a minute [INFERENCE] |
| 4. Golden path | Start game, pick fighters, play to the end, results, back to menu | Each build | 1 to 2 minutes |
| 5. Replays | Saved matches give the same hash, twice | Each build | Fast, no display |
| 6. Pictures | Fixed moments drawn and compared with the last approved picture | Each build | Slow (software drawing here) |
| 7. Night run | All 16 CPU pairs (four fighters, both sides) on all stages, plus a menu robot with random buttons | Nightly | Hours |
| 8. Human | The client plays | Each approval point | 15 minutes |

### 10.2 Lessons that cost others time

| Lesson | From | We do |
|---|---|---|
| A replay can "pass" while testing nothing. In one game a button change left old replays pressing the wrong things. In another, the whole run passed on a black screen | Media Molecule [READ NOTES-MM], Final Fantasy VII Remake [READ NOTES-TEST] | Each replay stores hits landed and winner, and saves 5 pictures. A fresh agent looks at them |
| Run a failed test once more, record it, and put repeat offenders aside with an owner and a deadline. Then fix or delete | Rare [READ SOT] | Same. Our tests have no network, so an unstable result is almost always a real bug in the rules |
| Wait for a state with a time limit, not for a fixed number of frames | Rare [READ SOT] | In menu tests. Rule tests count ticks exactly |
| The headline of a test report is what *changed* since the last run | Media Molecule [READ NOTES-MM] | First line: "new failures: 1 (jab, Fighter A)" |
| Time limit per test, or one endless loop blocks the night | Media Molecule [READ NOTES-MM] | 60 s per match simulated, then stop and save |
| Do not write tests for things that are still being invented | Rare kept prototypes on an untested branch [READ SOT] | Tests come when a move is approved. Exception: layers 1 and 5 always run |
| "Those missions that I didn't playtest, that I added at the very end, were the ones that people griped on" | Retro City Rampage [READ RCR] | No new content after the last critique round |
| Old features break silently. A 2021 Street Fighter V update turned stereo effects into mono, and blind players could no longer play. Capcom promised a fix | [EXTRACT SFV-MONO] | A test plays a hit far left and checks that the left channel is louder. Every accessibility option gets one test |

### 10.3 Who tests here

- **The agent that built it never confirms it.** People who can fix bugs should not hunt them. [READ SAK 208 00:14]
- QA agents get the build, the spec and the controls, not the code. [INFERENCE]
- Errors and warnings in the log count as failures. [READ NOTES-TEST]
- Rare reports going from 50 manual testers to 17 with automation, not to zero. [READ SOT] For us the remaining human is the client, so never spend that time on what a script could find.

---

## 11. Accessibility

Not a phase. It is a set of rules for effects, sound and UI, owned by one agent who can say no.

| | |
|---|---|
| **Owns** | The rule list, options menu content, flash test, colour test, remapping |
| **Receives** | Effects, sounds and screens before approval |
| **Hands over** | Pass or fail per item, options with default values |
| **Quality checks** | A match can be followed in grey. A match can be followed without sound. Every action can be moved to another button. Flash test passes on the worst replay |

### 11.1 What went wrong elsewhere

- **Tekken 8, demo:** a striped filter meant for colour-blind players. Experts warned it could trigger migraines or seizures, one got a migraine from it, and the stripes were removed shortly before release. [EXTRACT T8] Lesson: a filter over the whole screen is not help. Change the elements. A colour-blind developer at Creative Assembly says the same: change the UI, not the whole screen. [READ NOTES-COLOR]
- **Street Fighter V:** stereo lost in an update (10.2).
- **Street Fighter 6 as the good example:** optional sounds for distance, high, middle and low hits, health and gauge, tested with three blind players. [EXTRACT SF6-BLIND]
- **The person affected cannot report it.** Someone who cannot see a colour cue does not know it exists. [READ NOTES-COLOR] So test on purpose.
- **Early is cheap.** Borderlands 3's slider for head movement took about 30 minutes, because someone raised it before production. [READ NOTES-ACC] Late, the same change touches every camera. [INFERENCE]

### 11.2 What each department owes

The numbers live in 14.7 (options), 14.8 (flashes, colours, text). The role's job is to make sure each department meets them **before** approval, not after.

| Department | Owes | Why | Check |
|---|---|---|---|
| VFX | Default settings already pass the flash limits. An off switch is not enough, because harm can come before anyone reaches it [READ WCAG-FLASH] | Safety, not taste. EA's checker fails above 3 flashes per second, and also 2 to 3 per second held for 5 seconds [READ IRIS] | `flash_check.py` (14 appendix) on the night run's most violent replay, on every ultimate and in the KO close-up |
| VFX and art | No meaning by colour alone. Blue and orange is the safest pair when two things must never be mixed up [READ NOTES-COLOR] | See above | Match strip in grey: a fresh agent names who is who |
| Sound | Every event a player must react to has its own sound. Stereo place follows the screen | Blind players already play by ear [READ NOTES-BLIND] | A listener follows a match with eyes closed. Left and right test (10.2) |
| Sound and UI | A sound for each menu step, and a different one when the list wraps around, or no wrap [READ NOTES-BLIND] | A silent wrap loses the player's place | Menu robot log |
| UI | Text can grow, focus shown by shape, changed settings are marked [READ NOTES-GOW] | See 6 | Screens at 150%, in grey |
| Gameplay code | Bind actions, not buttons. Ragnarok's most requested feature was full remapping, and it forced designers to work this way [READ NOTES-GOW] | Impossible to add late | Every action moved to another button, by script |
| Camera and animation | Shake scales to 0. Microsoft's list includes this option [EXTRACT XAG] | Motion sickness | Picture test with shake at 0 |
| Tools | Debug switches that help people become options: slow training speed, high-contrast fighters (reported as 15 minutes of work in one case) [READ NOTES-ACC] | Nearly free | In the options menu |
| QA | Existing options never get worse. "Never regress" is also EA's rule [READ NOTES-BLIND] | Street Fighter V | One test per option |

**What skipping it costs us:** the late fixes are the expensive ones (text that cannot grow, colours baked into costumes, buttons written into code). All three are free now.

---

## 12. The seams

### 12.1 One importance list for effects, sound, shake, rumble and HUD [INFERENCE]

| Level | Event | Effect | Sound | Everything else |
|---|---|---|---|---|
| 6 | KO, ultimate hit | Full screen, once | Ducks all others | Camera, HUD reaction, strongest rumble |
| 5 | Hit with `p` above 0.75, parry | Large, dark plate, launch trail | Near the top | Shake tier 3 |
| 4 | Medium hit, explosion | Medium | One step down | Shake tier 1 or 2 |
| 3 | Light hit, special startup | Small, sharp | Short | No shake |
| 2 | Shield, dodge, swing | Thin, one colour | Quiet | Nothing |
| 1 | Jump, land, dust | Low contrast | Very quiet | Nothing |
| 0 | Background, idle | Behind, muted | Bed | Nothing |

A new effect or sound states its level first. Nothing may be stronger than the level above it.

### 12.2 Symptom, cause, owner, check

| What the player says | Real cause | Owner | Check that catches it |
|---|---|---|---|
| "That didn't touch me" | Effect or trail smaller than the hitbox | VFX, then design | Overlap script (3) |
| "It went right through him" | Effect larger or longer than the active frames | VFX | Same, per frame. Solid part gone within 2 ticks after the last active frame |
| "I can't see my fighter" | Effects in front, background too bright | VFX, art lead | Silhouette strip with effects on, after frame 3 |
| "The hit feels late" | Silence or slow rise in the file, wrong tick | Sound, then code | File gate, event contract (2) |
| "Hits feel weak" | Freeze too short, tail longer than the freeze, no launch sound | Design, sound | Strip with waveform (8, tool 4) |
| "It sounds like a mess" | No caps, no priority | Sound, tools | Count of voices per tick on the four-player replay |
| "Something sounds wrong with the music" | Tonal hit outside the key | Composer, sound | Pitch of each tonal sound against the safe notes |
| "I didn't know my ultimate was ready" | Only a small bar shows it | UI, sound, VFX | Fresh agent names the state from a picture without the HUD |
| "I can't read that" | Small text on a TV | UI | Letter height in the screenshot, client on the sofa |
| "The text is cut off" | Made with short words | UI | Longest-word screens |
| "The CPU cheats" | Reaction below human, reads inputs | CPU | Log: time between cause and response per level |
| "It hung once" | Rare state, no recording | Code, QA | Always-on recording |
| "It got worse after the update" | Two agents changed one file, or a fix broke something | Tools, lead | One owner per file, replay hashes, picture comparison |
| "It stutters on big hits" | Effects created during play | Tools, VFX | Slowest tick of each match in the night report |

### 12.3 One word per action

Smash names files by group first, then variant, so they sort together. [READ SAK 022] The pattern itself is decided in 09.6.5 or 11.5 (see section 1). What matters for this file: **the same word is used by data, poses, effect, sound, CPU table, picture test and bug ticket.**

```
data:  smash_f      effect: fx_swing_plasma_l      sound: <fighter>_sfx_smash_f_01.wav
test:  <fighter>/smash_f/hit_standing              ticket: "smash_f, tick 1841"
```

The data checker can then answer "which moves have no sound yet?" by itself.

---

## 13. Hand-offs

| From | To | What | Done when |
|---|---|---|---|
| Design | VFX, sound, gameplay, CPU together | Move spec with importance level, element, bracketed values | Each agent repeats its own part back in one line. No open question |
| Animation | Gameplay (through the bake script) | Poses, baked hit and hurt capsules per tick | Table has one row per tick, overlay strip approved, limits of 11.5 row 3 hold |
| Animation | VFX | Path of hand or weapon per tick, contact pose picture | Trail drawn on the strip reads in one frame |
| Gameplay | VFX, sound, camera, UI | Event list with `p`, position, direction, freeze | Contract script passes: one effect and one sound per event on the right tick |
| VFX | Gameplay, tools | Effect file, warm-up list | Overlap script and `flash_check.py` pass, effect is in the warm-up scene (14.9) |
| Sound | Tools | WAV files plus data entry | Gate in 07.13.1 passes, name found by the data checker |
| Composer | Sound | Tempo, key and safe notes per section | All tonal sounds checked against it |
| Sound | Composer | Range to keep free, loudest hit | Loudest hit is clear over the loudest bar |
| Composer | Tools | Layers of equal length, loop points | Loop played three times without a click, measured |
| UI design | Gameplay | List of values the UI needs | Each value readable from outside, none written by the UI |
| UI | Accessibility | All screens at 100% and 150%, longest words | Letter height at least 28 px, nothing cut, readable in grey |
| Gameplay | CPU | Read-only delayed state, controller struct | CPU match has no special case in the rules |
| Data | CPU | Generated reach and safety table | Rebuilt automatically after a move changes |
| CPU | Design | Night report: wins, moves used, average KO percent, longest match | 16 pairs, two CPU levels, no hang |
| Tools | Everyone | Bench, strip maker, recorder | Another agent uses it from the one-line manual |
| Everyone | QA | Build, spec, "not checked" list | Build plays a full match |
| QA | Owner | Ticket with replay file and class | The bug appears when the file is played |
| Owner | QA | Fix | Someone else confirms in 3 setups, a test is added |
| Lead | Client | Build, one page of questions about feel and sound | Client has played, or the item is marked "not yet felt by a person" |

---

## 14. How we staff it

[INFERENCE] One lead and one client. An agent = a role with its own files.

| Agent | Combines | Why together |
|---|---|---|
| Engine | Gameplay and tools | One mind for state, events, recording. Must exist first |
| Fighter agent (one per fighter) | Design, model, animation, own effects and own sounds from the shared library | Fewest hand-offs (08.5.1) |
| Effects library | Shared marks, dust, KO, shaders | Sets the ceiling for all fighters |
| Audio | Sound **and** music | Avoids the key clash. One owner of the mix |
| UI | UX, look, code, plus options | Sakurai's mix of three crafts |
| CPU | Behaviour plus night runs | The same tool does both |
| QA and accessibility | Fresh each round, no code written | Must not defend its own work |

**Order of work:** (1) event list, recorder, hash, rewind test. (2) strip maker and overlay. (3) loudest hit and KO blast with sound, approved. (4) first fighter. (5) HUD with live data. (6) CPU on that fighter. (7) night run. Then the next fighters.

**Do not start:** an announcer voice, an adaptive verse and chorus system, player-trained CPU, online play. Studios needed teams for them, and none is in the brief.

### Only the client can judge

| Question | When | Minutes |
|---|---|---|
| Does a hit feel strong and on time? | First fighter | 5 |
| Do you like the hit sounds and the theme? At normal and at very low volume | First fighter | 5 |
| Can you read everything from the sofa on a TV? | HUD | 2 |
| Was the CPU fun, stupid or unfair? | First CPU | 10 |
| After one match: what did you find confusing? | Each build | 2 |

---

## 15. Sources

**Opened and read.** SAK nnn = `https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/<nnn-name>.md` (episodes used: 022, 046, 050, 054, 068, 131, 146, 167, 179, 185, 195, 197, 201, 208, 222, 223, 244, 254). GDC transcripts = `https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/<video id>.txt`

| Key | Source |
|---|---|
| KI-AUDIO | Next-Gen Audio in Killer Instinct, Mick Gordon and Jean-Edouard Miclot, GDC 2014. https://www.youtube.com/watch?v=SPQjOT3gmPY |
| KI-CPU | Designing AI for Killer Instinct, Iron Galaxy, GDC 2016. https://www.youtube.com/watch?v=9yydYjQ1GLg |
| NRS | 8 Frames in 16ms: Rollback Networking in Mortal Kombat and Injustice 2, Michael Stallone, NetherRealm. https://www.youtube.com/watch?v=7jb0FOcImdg |
| SOT | Automated Testing of Gameplay Features in Sea of Thieves, Robert Masella, Rare. https://www.youtube.com/watch?v=X673tOi8pU8 (transcript searched, not read in full, plus the third-party notes below) |
| RCR | Automated Testing and Instant Replays in Retro City Rampage. https://www.youtube.com/watch?v=W20t1zCZv8M |
| FEEL-SOUND | Talk on game feel through sound, Joonas Turner. https://www.youtube.com/watch?v=1Z5WqC97uZQ |
| POP | How to Make Things Pop (audio and colour in small teams). https://www.youtube.com/watch?v=uUtQb81UMlw |
| XRD | Guilty Gear Xrd art talk, GDC. Effects appear only in the questions at the end. https://www.youtube.com/watch?v=yhGjCzxJV3E (effects part read here, the whole talk read by the audit, see 05.2.3) |
| RIOT-TEAM | Riot effects team, How to Go from Good to Great. https://www.youtube.com/watch?v=5uilbql8a0U |
| DICE-UI | Art Direction for AAA UI, Omer Younas, DICE LA. https://www.youtube.com/watch?v=kjbxxbmJCh0 (about the first half) |
| DIV-UI | The Division UI, Christian Savoie, Massive. https://www.youtube.com/watch?v=H1MLtML0np0 (about the first half) |
| LOL-VFX | Riot League of Legends VFX style guide, 2017, original text on an unofficial page. https://raw.githubusercontent.com/ricocc/lol-vfx-style-guide/HEAD/en.html |
| GGPO | https://raw.githubusercontent.com/pond3r/ggpo/master/doc/DeveloperGuide.md |
| IRIS | EA flash checker. https://raw.githubusercontent.com/electronicarts/IRIS/main/README.md |
| WCAG-FLASH | https://raw.githubusercontent.com/w3c/wcag/main/understanding/20/three-flashes-or-below-threshold.html |
| GODOT-SYNC | https://raw.githubusercontent.com/godotengine/godot-docs/stable/tutorials/audio/sync_with_audio.rst (marked outdated by the Godot team) |
| GODOT-PS | Setting `audio/driver/output_latency`. https://raw.githubusercontent.com/godotengine/godot-docs/stable/classes/class_projectsettings.rst |

**Read, but second-hand** (someone's written summaries of GDC talks, folder https://github.com/nick-vas/Godot_TestSuite/tree/HEAD/docs/gdc):

| Key | File, and the talk it describes |
|---|---|
| NOTES-TEST | `folds-testing-misc.md`: Battlefield V, Final Fantasy VII Remake and others. The "1 tick misses, 7 finds" result is the author's own test |
| NOTES-MM | `media-molecule-open-bug-count.md`: Amy Phillips. https://www.youtube.com/watch?v=ro0pNuoGONU |
| NOTES-GOW | `building-the-ui-for-a-aaa-single-player-game.md`: God of War Ragnarok. https://www.youtube.com/watch?v=C5gfkeFXDq8 |
| NOTES-COLOR | `designing-for-color-blindness.md`: Creative Assembly. https://www.youtube.com/watch?v=KbFs9ghIIEI |
| NOTES-BLIND | `aaa-gaming-while-blind.md`: Karen Stevens, EA Sports. https://www.youtube.com/watch?v=YaDR4hJkskc |
| NOTES-SUB | `subtitles-are-changing.md`: also covers Karen Stevens' talk on deaf players. https://www.youtube.com/watch?v=ijLaIZ2acSo |
| NOTES-ACC | `folds-accessibility.md`: Borderlands 3, Accessibility on a Shoestring and others |
| AUDIO-10 | `decade-of-audio-programming.md`: Guy Somberg. https://www.youtube.com/watch?v=Vjm--AqG04Y |

**Search extracts only, page not opened:**

| Key | Address |
|---|---|
| SF6-FX | https://www.streetfighter.com/6/column/detail/effects02 |
| SF6-VOICE | https://www.streetfighter.com/6/es-us/column/detail/sound07 |
| SF6-HUD | https://tcrf.net/Prerelease:Street_Fighter_6/UI_Design (a fan wiki reporting Capcom's design work) |
| SF6-CPU | https://news.denfaminicogamer.jp/kikakuthetower/240903p , https://cedec.cesa.or.jp/2024/session/detail/s65f92daf6339d/ |
| SF6-BLIND | https://automaton-media.com/en/news/20230502-18743/ |
| SFV-MONO | https://www.pcgamer.com/street-fighter-v-update-makes-it-impossible-for-blind-people-to-play , https://www.nme.com/news/capcom-promises-fix-for-street-fighter-vs-audio-bugs-affecting-blind-players-2890118 (whether the fix shipped was not confirmed) |
| MVS | https://videogameschronicle.com/news/multiversus-new-update-completely-revamps-hitboxes-hurtboxes-and-projectiles , https://shacknews.com/article/132185/multiversus-september-7-update , https://www.psu.com/news/multiversus-update-1-3-3-patch-notes-reveal-nubia-halloween-crossover-balance-changes/ |
| T8 | https://www.engadget.com/a-jarring-tekken-8-colorblind-filter-is-concerning-accessibility-experts-111534565.html , https://videogameschronicle.com/news/tekken-8s-potentially-harmful-accessibility-options-have-been-updated-before-release |
| GGST-HUD | https://www.usgamer.net/articles/guilty-gear-strive-rollback-netcode-news , https://www.shacknews.com/article/117664/guilty-gear-strive-closed-beta-preview-heaven-can-wait |
| SKULL | https://www.eventhubs.com/news/2012/jun/21/skullgirls-current-change-list-training-mode/ |
| XAG101, XAG | https://devdocs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-101-text-display.md , https://learn.microsoft.com/en-us/gaming/accessibility/guidelines |
| BT1359 | https://www.itu.int/dms_pubrec/itu-r/rec/bt/R-REC-BT.1359-1-199811-I!!PDF-E.pdf |

---

## 16. Gaps

| Not known | What would settle it |
|---|---|
| How long Street Fighter, Tekken, Guilty Gear or Smash hit sounds and sparks last, in frames | Step through captured footage frame by frame |
| How Street Fighter 6, Tekken or Arc System Works test automatically | CEDEC talks, mostly in Japanese, behind a login |
| Team sizes per role | I found no reliable figures and give none |
| The full Street Fighter 6 developer columns, Overwatch's "Play by Sound", the Microsoft pages | Allow `streetfighter.com`, `gdcvault.com`, `learn.microsoft.com` in the network settings |
| Whether the 85% and 20% overlap limits are right | Try them on the first fighter's moves, then adjust |
| Real delay of sound and picture | Client's machine and TV, phone video at 240 pictures per second |
| Whether anything here **feels** good | A person playing |
