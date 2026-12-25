# 14. Polish: what separates a premium console game from a cheap one

Checked 2026-12-25. This file covers the finishing phase. Animation, effects, HUD look, KO staging, camera values and mix levels are already in files 02, 05 and 07; this file only adds to them and says where they need a change.

**Marks.** [READ: x] = opened and read. [EXTRACT: x] = only seen as a search result, weaker. [TESTED] / [COMPUTED] = run here. [KNOWLEDGE] = background, not checked. [INFERENCE] = our own choice, tune it. Codes such as SUB 246 or VLAMBEER are listed with their links in section 14. "SUB nnn" = official English subtitles of Sakurai's episode nnn. f = frames at 60 per second.

**Honest limit.** The web pages I tried to open were blocked on this machine, so every web article and talk below is EXTRACT. What was really read: 44 Sakurai transcripts, the W3C flash rule, EA's flash-tester documentation, four Godot guides (one in part), the source code of "Juice it or lose it" and of Celeste's player character. No talk video was watched. Words in quotation marks with an EXTRACT mark come from search summaries, so the original wording may differ a little.

---

## 1. The short version

1. **A good fight does not save a game that feels unfinished around it.** The clearest case comes from our own genre: section 2.
2. **Slowness is the one flaw nobody likes.** Measure the share of time in which the player has control. [READ: SUB 073]
3. **Every press gets an answer in the same frame,** in menus as well as in the fight. [READ: SUB 104] [INFERENCE for "same frame"]
4. **Layer the feedback, then stop.** Medium and high amounts of juice beat both none and extreme. [EXTRACT: KAO]
5. **Quiet moves stay quiet.** The budget of shake, flash and freeze belongs to big hits.
6. **From the last KO to fighting again: under 4 s if the player keeps pressing.** Default answer on the results screen is "Rematch".
7. **No hitch the first time an effect appears.** Load every effect before the countdown.
8. **Colour alone never identifies a player.** Number and shape always go with it. Our tested colour set is in section 8.2.
9. **Not more than 3 flashes a second, and we aim for 1 per KO.** Check it with a script, not by eye (section 8.1).
10. **Anything the player did not choose can be skipped, and anything can be paused.** [READ: SUB 180]
11. **Teach by playing.** Sakurai's strongest regret about Ultimate is that the hands-on teaching mode was cut. [READ: SUB 173]
12. **"Done" means proven on a list, with a clip or a log as evidence,** not "looks finished".

---

## 2. What players and critics really call cheap

| Case | What was said | Lesson for us |
|---|---|---|
| **Nickelodeon All-Star Brawl**, October 2021 | The fighting was praised ("awful lot of hidden depth"), but critics named "an unfortunate lack of polish outside the fighting", no voices, flat stages, and one said the lack of voices and music makes "the whole thing feel rather cheap" [EXTRACT: NASB-NL, NASB-OC, NASB-SHACK] | Sound identity and presentation are not extras. Voices came as a free update in June 2022 [EXTRACT: NASB-VO], after the reviews were written |
| **MultiVersus** relaunch, May 2024 | "Clinical free-to-play game menus after each match", confusing navigation, many mission pop-ups, one reviewer saw lag in the menus themselves [EXTRACT: MVS-DT, MVS-PS, MVS-KOTAKU] | The minute after a match is where a premium game feels different from a free-to-play one. Nothing may stand between results and rematch |
| **Street Fighter V** | "Excessive loading times before and after every new matchup"; a fan mod was made to skip them [EXTRACT: SFV-GB, SFV-MOD] | Load time between matches is judged as quality |
| **Guilty Gear Strive** | Very long start-up into the main menu; a fan fixed it, not the studio [EXTRACT: GGST-KOTAKU] | Measure the time from icon to menu |
| **Fatal Fury: City of the Wolves** vs **Street Fighter 6** | Player comment: black screens on rematch and even between rounds, while the SF6 rematch is "INSTANT" [EXTRACT: FF-REDDIT] | Keep stage and fighters in memory for a rematch |
| **Smash Ultimate** on the first Switch | Moving through the character list showed a blank slot until the costume had loaded. One outlet called it the most annoying loading in the game; the faster Switch 2 removed it [EXTRACT: SSBU-S2] | Hover art must already be in memory. 8 fighters is small enough |
| **Guilty Gear Strive** menus | Fans felt the series identity was lost "just by menu and UI designs" [EXTRACT: GGST-UX] | Menus carry the world, not only the options |
| **Tekken 8** demo, late 2023 | A striped colour-blind filter was reported to cause migraines and vertigo. Specialists warned of worse. It was changed before release [EXTRACT: T8-PCG, T8-VGC] | An untested accessibility option can hurt people. Section 8.2 |

What goes wrong when polish is skipped: the first reviews describe the surface, and a later patch does not rewrite them. [INFERENCE from the Nickelodeon case]

**When to polish.** Blizzard's Rob Pardo said that polish starts at the very beginning, even on a whiteboard layout, and does not come at the end. [EXTRACT: PARDO] For us: the Stage 2 fighter and stage must pass this checklist too. If one fighter and one stage cannot reach the bar, four fighters will not.

---

## 3. The game feel talks, and what we take from each

| Source | What it teaches | What we do |
|---|---|---|
| **Steve Swink, "Game Feel"** | Feel = real-time control of virtual objects in a simulated space, with interactions emphasised by polish. Take the polish away and the game still works the same, but convinces less. [EXTRACT: SWINK] | Two separate jobs. First control and physics with grey boxes; if that is dull, effects will not save it. Then polish |
| **"Juice it or lose it"**, Jonasson and Purho | A plain brick-breaking game, with effects switched on one by one. Their code has these groups: colours, tweening (delay, length, curve), stretch and squeeze, sounds, particles, screen shake, freeze (length, speed, fade in and out), personality (the paddle gets a face that looks at the ball), and a finisher. Nearly every switch starts as "off". [READ: JUICY] | **Copy the method: a feel panel with one switch per layer** (section 3.1). "Personality" is a layer too: fighters look at their opponent |
| **"The art of screenshake"**, Jan Willem Nijman, Vlambeer | A dull side-view shooter improved by about 30 small changes. [EXTRACT: VLAMBEER] Summaries list: impact effects, hit animation, enemy knockback, **permanence** (traces stay), camera easing, a tiny pause on hit, recoil on the player, slow motion, and shake pushed **opposite to the shot**. [EXTRACT: VLAMBEER, SHAKE-NOTES] The full list was not found | Shake has a direction: along the launch line. **Permanence:** scorch marks, dust, broken stage trim and a KO dent stay for the rest of the match |
| **Celeste** | Feel is mostly forgiveness: late jump after a ledge, early jump press remembered, corners that push you round, softer gravity at the top of the jump. [EXTRACT: CELESTE-F] In the code, one dash fires a 3 f freeze, a 0.2 s shake **along the dash direction**, strong rumble, a ripple in the picture, and a trail. A jump stretches the body to 0.6 x 1.4 and a side bounce squashes it to 1.5 x 0.5. The freeze is **skipped if the game is already in slow motion**. [READ: CELESTE-CODE] | One event, five small answers at the same moment. Never stack slow-downs. Our numbers stay as in file 03 |
| **Hollow Knight** | Reviewers name the same few things: enemy and knight are both pushed back from the contact point, there is an impact frame, and a hit taken by the player stops action and music for a moment. [EXTRACT: HK-KOTAKU, HK-PCG, HK-ATOMIC] No Team Cherry talk on feel was found | Push the attacker back a little too (2-4 px in the picture only). Treat "I was hit" and "I hit" as different events with different sound |
| **Dead Cells**, Sebastien Benard, GDC 2019 | Hidden help such as extra reach at ledges; one summary speaks of 30 to 40 such tricks. Harder game, less quitting. [EXTRACT: DEADCELLS] | Ledge catch is a little larger than the picture suggests, and the flick direction is read at release. Nobody may notice |
| **Kao 2020**, 3,018 players | Same action role-playing game at none, medium, high and extreme juice. None **and** extreme both gave less play time, less motivation and worse results. A 2024 follow-up found that simply making feedback louder reduced motivation. [EXTRACT: KAO] | Aim between medium and high. Any new layer must replace or shorten something |

### 3.1 The feel panel (build it in Stage 2)
Sakurai says a debug mode transforms a team's daily work and should run on the same controller as the game. [READ: SUB 195] Ours adds one switch per layer: freeze, victim shake, attacker creep, damage pose, hit mark, sound body, sound tail, camera shake, zoom push, music dip, trail, HUD number shake, rumble, permanence.

**Test per move:** record the hit with everything on, then once with each layer off. If nobody can tell which clip has a layer missing, delete that layer. [INFERENCE] Agents can do this with frame sheets for the visual layers. Sound and rumble need the client.

### 3.2 Order in which to finish a hit [INFERENCE]
Pose, freeze, victim shake, hit mark, sound, launch and trail, camera, HUD, permanence. Stop when it reads. A later step never repairs an earlier one: a weak pose with a strong shake still looks weak.

---

## 4. The camera in a versus match

Values are in file 02 section 7. Sources add these points.

| Finding | Why, and what fails without it | We do |
|---|---|---|
| The Smash camera zooms by itself to keep everyone in view. On very big stages it zooms out too far. [EXTRACT: SW-CAM] | Zoomed out too far, fighters become ants and hits lose weight | Stage size is a camera decision. No stage may need a zoom under 9% fighter height |
| MultiVersus was criticised for a camera that was too close and raised the minimum distance later (file 04) | Too close: no time to read the opponent | Test both extremes, not only the pretty middle |
| Shake must be adjusted to camera distance and field of view, or it feels wrong on some stages. In 3D the far background barely moves, so also think about the point the camera looks at. [READ: SUB 103] | The same shake looks huge in a tight view | Store shake as a share of screen height and convert. Move the look-at point with the camera |
| Player cursors over the heads hide themselves depending on distance and situation. [READ: SUB 254] | Always visible, they are "a real eyesore" | Tags show for 90 f at the start, after a respawn, when fighters overlap, and when a fighter is under 11% of the frame. Otherwise hidden. Option "always" |
| If nobody in the team gets motion sick, the team cannot test for it. [READ: SUB 129] | Problems ship unnoticed | Measure instead: camera speed and acceleration limits in a log, and "camera motion: full / calm / still" as an option |
| Known talks exist: Nesky's "50 Camera Mistakes" (GDC 2014), Keren's "Scroll Back" (GDC 2015), Eiserloh's "Juicing Your Cameras With Math" (GDC 2016). Nesky's could not be read. [EXTRACT: CAM-NESKY] The other two were read in part, see the next two rows [CORRECTED] | - | - |
| **Shake grows faster than the hit.** Keep one "trauma" value from 0 to 1. Hits add to it, it falls at a steady rate, and shake = trauma squared or cubed. Then small, middle and big hits feel clearly different, and several in a row add up. Use smooth noise, not a random jump per frame: it also works in slow motion. Never move the real camera, add the shake on top. In 2D, sliding feels better than turning, and both together best. In 3D only turning, since sliding makes near things jump. [READ: CAM-EISERLOH-T, first half] | Linear shake lasts long and then stops suddenly | Our stage is seen side-on, so treat it as 2D: mostly sliding, a little turning. Test it, because our fighters are 3D [INFERENCE] |
| **Several players.** Keren calls the Smash solution the best one: average the positions, smooth it, zoom out until everything important is in the frame. The average jumps when somebody dies or respawns. Zoom out as little as possible: being far away is uncomfortable and pulls players back together. [READ: CAM-KEREN-T, passages] | The picture jerks after every KO | Ease a fighter's weight in the average to zero after a KO and back in after the respawn [INFERENCE] |

**Camera acceptance test [INFERENCE].** Run 20 CPU matches and log every tick. Pass if: no living fighter leaves the frame except in the off-screen zone; no direction change of the zoom more than twice a second; the fighter is never under 9% of frame height; no visible edge of the painted stage, with shake at maximum.

---

## 5. The path through the game, with a time budget

A loser's interest cools quickly. Make the loss flashy but short, about a second, and then hand back control. [READ: SUB 117] Sakurai's test for menus: pressing only the confirm button from the title must lead to the fighter select screen. [READ: SUB 240] He also warns that waiting that feels like a mistake is the worst kind. [READ: SUB 073]

| Step | Budget | Rule |
|---|---|---|
| Start to first picture | 2 s | Our logo, any button skips, never two logos in a row. [READ: SUB 180 for skipping] |
| Title to fighter select | 3 presses at most | Confirm-mashing works, cursor starts on "Fight" |
| Fighter select to fight | 6 s after both are ready | 3 s load target, versus splash up to 90 f, never waiting for its own animation |
| Countdown | 90 f | Fighters may already turn and taunt. Input is live on "GO", buffered 9 f before it |
| Last KO to results | 90 f | "GAME" call, then the winner |
| Winner pose | up to 150 f, skippable after 20 f | The skip needs a fresh press, so match-end mashing does not eat it |
| Rematch press to control | 126 f = 2.1 s | 12 f confirm, 24 f wipe, 90 f countdown. Stage and fighters stay loaded |
| **Last KO to control again** | **236 f = 3.9 s if skipped, 366 f = 6.1 s if watched** | [COMPUTED from the rows above] |

All budgets are [INFERENCE] and agree with file 01 (rematch in two presses and under 3 s).

### 5.1 First launch
- **What studios do.** Several recent games ask a few questions before anything moves: Far Cry 6 starts with menu narration, then colour-blind options, brightness, audio and subtitles. Immortals Fenyx Rising and Psychonauts 2 do something similar. [EXTRACT: FC6, IMMORTALS, PSY2] Microsoft asks for readable defaults at first launch and distractions switched off. [EXTRACT: XAG-112]
- **Why.** A player who needs an option may not reach the menu without it. **When skipped:** the first thing they see can be the flashing intro.
- **We do.** One screen, three questions, 15 seconds, confirm keeps the defaults: (1) flashes: full or reduced, (2) screen shake: full, half, off, (3) volume with a sample hit. The screen reacts live. Then **straight into a fight**: Sakurai wants the fun understood within three minutes. [READ: SUB 017]
- Godot 4.8 has functions that report whether the system asks for less animation, more contrast or a screen reader (`DisplayServer.accessibility_should_reduce_animation()` and others). They exist in our build [TESTED]; how each system answers is not tested. Use them to preselect the answers.

### 5.2 Teaching
- **What went wrong at the best studio.** Smash only has a video you watch. A hands-on mode was planned and cut for the schedule, and Sakurai regrets that "probably more than anything else". [READ: SUB 173]
- Rivals of Aether 2 players complained about missing in-game teaching; help was in articles and videos. [EXTRACT: ROA2]
- **We do.** "First Flight": 90 seconds, one fighter, one real opponent who gets braver. Five goals shown in the world with the player's **own** button pictures: hit, special, recover to the ledge, shield, launch. Leave at any time. No text longer than 8 words.
- Every button picture must follow remapping and device. [READ: SUB 085] Cheapest moment to build this: before any tutorial text exists.

### 5.3 Title and attract mode
- Attract mode is a loop that plays when nobody touches the game. It comes from arcades, and console games used it in shops. Players still ask for it as a sign of care, and 2XKO made a music-driven one in 2026. [EXTRACT: ATTRACT, 2XKO-ATTRACT]
- **It is unusually cheap for us:** our matches replay from recorded inputs (file 06), so a CPU match is a tiny file.
- **We do.** After 30 s of idle title: 40 s of a recorded, good CPU match with the HUD on, then one fighter card (pose, name, one line), then the title. Any button returns to the title within 12 f, and that press does nothing else. Music at -6 dB.
- Pick the replay as Sakurai plays his presentations: all specials and the ultimate shown, close score. [READ: SUB 207]
- Use the same replays as overnight tests and as the source of screenshots.

### 5.4 Main menu
- Bigger picture = more important, pictures help people who cannot read the language, colour separates modes, never a mix of colours on one screen. [READ: SUB 147, 240, 133] Help text must not repeat the label. [READ: SUB 229]
- **When skipped:** a list of equal words, which is what a cheap game shows.
- **We add:** the background of every menu is one continuous place (camera moves through the same 3D scene), so changing a screen feels like moving and not like loading. [INFERENCE] Moves take 12 f, input is accepted during the move, and the last press wins.
- Zero-length transitions are jarring, slow fades rob time; a fast wipe with the game's theme is the good trick. [READ: SUB 246]

### 5.5 Fighter select, the most-seen screen after the fight
What sources say: show every fighter at once, give each a clear identity, react on hover. [EXTRACT: CSS-DECK] Killer Instinct turned its portraits so that they face each other, which gives the whole screen a versus mood. [EXTRACT: KI] A Smash player profile stores the buttons, so guests can switch in and out. [READ: SUB 197]

**We do, on top of file 02 section 8.2 [INFERENCE]:**
- Heroes left, villains right, facing each other. Reads as a story without a word.
- Each player has an own cursor with shape and number. Player 2 never waits for player 1.
- All eight full-body arts are in memory before the screen opens. No blank slot, ever.
- Hover plays that fighter's layer of the music (file 07). Confirm: pose, 4 f freeze, sound logo, name call.
- **Hurry is allowed:** hammering confirm picks a fighter, then readies up.
- On the player's own panel: change buttons, CPU level, costume, without leaving the screen.
- Same fighter twice: the second takes the alternate costume by itself.
- Undo is one press at every stage, including "ready".
- Random shows the result only at the versus splash.

### 5.6 Loading
- If the wait cannot be hidden in the fiction, say plainly that the game is loading. Never tie the wait to an animation, because loading gets faster later. [READ: SUB 078]
- User research limits: 0.1 s feels instant, 1 s keeps the flow, after 10 s attention is gone. [EXTRACT: NIELSEN]
- **We do.** Under 0.3 s: nothing. 0.3 to 2 s: the versus splash. Over 2 s: splash plus a small moving station light. Loading runs on a thread and the picture never freezes.

### 5.7 Results
- Smash shows a victory pose, then placing, then details, and Ultimate changes to it with a random wipe. [EXTRACT: SW-RESULTS] [READ: SUB 246]
- Praise must be stronger than the bare facts. [READ: SUB 095] Numbers that count up feel better than numbers that appear. [READ: SUB 200]
- **We do.** Winner in full height, pose tied to how they won (last-second save, clean win, ultimate finish). The loser gets one flattering line too, such as "longest combo" or "closest escape". Three facts, not twenty; "More" opens the rest. Buttons: **Rematch** (selected), Change fighter, Menu. Two players must both confirm, and each sees the other's tick.

### 5.8 Pause
- In tournaments an accidental pause can cost a life, so rules require it to be switched off. [EXTRACT: SW-PAUSE]
- **We do.** Pause needs a 20 f hold with a small ring, option "press / hold / off". Whoever paused controls the menu, and the menu says who. Leaving pause shows a 45 f "ready" so nobody is hit by surprise. The paused picture may be zoomed and moved, because people will take screenshots.

---

## 6. Controllers

| Situation | What a cheap game does | What we do | Basis |
|---|---|---|---|
| Joining | Pad 1 is player 1, whatever the person holds | "Press any button to join". The pad shakes briefly and its slot flashes, so everyone knows which pad is theirs. Sakurai puts numbered stickers on his own controllers | [READ: SUB 104] [INFERENCE] |
| Pad lost in a match | Fighter stands still, or the game hangs | Pause in the same tick: "Player 2: reconnect, or press a button on another pad". Then a 45 f ready. Nobody else can take the slot by accident | Pausing is Microsoft's advice, and Smash does it too [EXTRACT: XR-115, SmashWiki] |
| Pad comes back | Works in the menu, not in the match | A test repeats unplug and replug 10 times at different moments | Complaint seen in EA forums [EXTRACT: XR-115 search] |
| Window not in front | Pads still control the game | Set `ignore_joypad_on_unfocused_application`. **Our hand-made projects start with it off** [TESTED]; only projects made by the 4.8 editor have it on [READ: GD-PADS]. Automated tests need it off | |
| Remapping | A list of words, "press a button now" | A picture of the pad, choose the button, then the action. Asking for a press means the exit button gets caught. Several buttons may share one action. Saved under a player name | [READ: SUB 197] |
| Broken mapping | Player is locked out | Confirm and back always keep one button. Default is shown next to the changed one. A change needs a long press | Last two from The Last of Us Part I [READ: SUB 055] |
| Wrong button pictures | Always Xbox letters | Pictures change with the last used device, per player | [READ: SUB 085] |
| Holding the D-pad in menus | Moves one step only | Godot sends no repeat for pads. Build our own: first repeat after 18 f, then every 5 f | [READ: GD-PADS] |
| Nothing selected on opening | Buttons do nothing | Set the focus in code on every screen | [READ: GD-NAV] |
| Two cursors at once | Both players move one focus | Godot has one focus per window, so fighter select gets its own cursor code | [KNOWLEDGE] |
| Worn stick | Fighter walks alone | Dead zone and flick strength as options, with a live picture. Ultimate also offers flick sensitivity | [READ: SUB 154, GD-PADS] |
| Rumble | On or off | Slider. Strong only for hits taken, KOs and the ultimate. Off while the pad lies on the table (no input for 10 s) | [READ: GD-PADS for the slider] |
| More than 4 pads on Windows | Silent failure | Say "4 pads at most" on the join screen | Godot guide [READ: GD-PADS] |

**Input delay.** Reported values: Smash Ultimate about 6 frames, SF6 on PS5 about 3 frames with its reduction setting, from different testers and methods. [EXTRACT: LAG-SW, LAG-SF6] At a trade fair, staff had set up Smash with heavy delay and nobody but Sakurai noticed: **many people do not recognise lag**, they only feel that something is off. [READ: SUB 008] So measure it:
- Ours: press to first changed picture, in ticks, for jump, jab and shield. Target: 3 f start-up from the design plus at most 1 tick of our own.
- In Godot: `Input.use_accumulated_input = false`; try `swapchain_image_count = 2` (default 3) [TESTED: names and defaults]. The guide says this only suits machines that always reach full frame rate [EXTRACT: GD-LAG], so make it an option called "Lower delay".
- The Godot guide warns that its physics smoothing adds delay and names fighting games as a case to think about. [READ: GD-LAG] Keep it off, as file 06 says. Our own position blending for screens above 60 Hz also shows the past by up to one tick, so "Lower delay" switches it off too.

---

## 7. The options menu players expect

Ground rules from Sakurai's tour of The Last of Us Part I: show a **live preview**, offer **presets**, name a control layout, use a separate unlock step for options that change difficulty. [READ: SUB 055] All settings are remembered. [EXTRACT: GAG] Every option applies at once and can be reached from pause.

| Group | Options | Default |
|---|---|---|
| **Comfort** | Preset: Standard / Calm / High visibility. Flashes full / reduced. Shake 0-100%. Rumble 0-100%. Camera motion full / calm / still. Ultimate cut-ins on / short | Full, 100, 70, full, on |
| **Reading** | HUD size 80-150%. Menu text 100-150%. Damage number: colour / colour + label. Fighter outline off / player colour. Player tags auto / always. Background brightness 40-100% | 100, 100, colour, off, auto, 100 |
| **Sound** | Master, music, effects, voices, announcer, crowd and ambience. Dynamic range: full / night. Mono | 100, 80, 100, 100, 100, 80 |
| **Controls** | Full remap per player with saved name. Flick strength. Dead zone. Tap-jump on / off. Attack stick. Hold or press for shield. Buffer length | Tap-jump on |
| **Picture** | Window mode, resolution, vertical sync, frame cap, render scale, lower delay | Borderless, native, on |
| **Match** | Lives, time, ultimate meter, handicap, pause hold, hazards. Saved as a named rule set (Smash does this [EXTRACT: SW-RULES]) | 3 lives, 7 min |

Why the "background brightness" slider: it costs one number for us, and it helps everyone who loses fighters against the stage. It is safer than any filter. [INFERENCE]

---

## 8. Accessibility with numbers

### 8.1 Flashes (safety, not taste)

**The rule.** At most three flashes in any one second, or a flashing area smaller than a quarter of any 10-degree part of the view. One flash is a pair of opposite changes in brightness of 10% or more, where the darker picture is under 0.80. Saturated red has its own, stricter test: red share of the light at 0.8 or more. [READ: W3C-FLASH] Microsoft's version speaks of more than about three a second or about 20% of the screen, and wants **every** game tested. [EXTRACT: XAG-118] An option to switch flashes off is **not** enough, because a seizure can come faster than the hand reaches the menu. [READ: W3C-FLASH] So the default must already pass.

**In our numbers [COMPUTED].**
- The safe area is 2.8% of the frame: 57,500 px at 1080p, a square of 240 px.
- One fighter at normal zoom covers about 9,900 px (0.5%). Four standing together flashing at full speed still pass.
- One fighter **taller than 434 px, or two taller than 307 px**, break the limit. This happens in ultimates and in the finishing zoom.
- EA's IRIS tool uses a looser default, 25% of the whole frame. [READ: IRIS] We follow the stricter one.

**Rules for the team.**
1. Fast light and dark flicker on a body only while the fighter is under 300 px tall. Above that: one steady rim colour. Sakurai's team also weakens flashing when the camera is close, for the same reason: more of the screen would flash. [READ: SUB 223]
2. Whole-screen brightness jumps: 1 per KO, never two within 20 f, at most 2 in one second from all causes together. One central "flash budget" hands them out; a refused flash becomes a hit mark.
3. No whole-screen flash in saturated red. Use warm white, or the attacker's colour at low saturation.
4. **Stripes count too.** IRIS flags eight or more high-contrast stripes over a quarter of the screen for half a second. [READ: IRIS] File 02 section 6 plans 40 f of star lines behind the decisive hit: that is 0.67 s. Shorten it to 24 f, or keep the lines low in contrast.
5. "Reduced" replaces whole-screen flashes with a 6 f darkening at the edges, turns body flicker into a rim, and halves glow.

**How we check.** `flash_check.py` in the appendix reads a video and prints pass or fail. It was tried here on seven made-up clips and judged all as expected (5 flashes a second: fail, 2 a second: pass, small flickering fighters: pass, zoomed fighter: fail, red: fail). [TESTED] It is a simple stand-in, not a certificate. Before any public release, run EA's free IRIS or a professional test.

### 8.2 Colour

- Colour alone may never carry information. Choosing the team colours is what colour-blind players ask for most. [EXTRACT: GAG] Sakurai called a playable version for colour-blind people a condition for calling Meteos complete, and separated colours by **brightness**. [READ: SUB 214]
- **No whole-picture filter.** Tekken 8 shows the risk, and Overwatch players complained about a filter that changed everything instead of only outlines and interface. [EXTRACT: T8-PCG, OW-CB] Change the player colours, not the world.

**Test of player colours [COMPUTED]** (three simulated types of full colour blindness, smallest difference between any two of four colours, CIEDE2000; under about 10 is easily confused, over 25 is safe [KNOWLEDGE for the limits]):

| Set | Normal | Red-blind | Green-blind | Blue-blind |
|---|---|---|---|---|
| Plain red, blue, yellow, green | 34 | 10 | **9** | 20 |
| Okabe-Ito orange-red, blue, yellow, green | 38 | 18 | 21 | **12** |
| **Ours: `#C8253D` red, `#4550C8` blue, `#FFEB2E` yellow, `#1ED5D2` mint** | 39 | 36 | 36 | 36 |

Still needed: red and blue are almost equally dark (L* 44 and 40), so in grey they look the same. Every tag therefore has a light edge, the number, and a shape: P1 triangle, P2 square, P3 circle, P4 cross. CPU tags are hollow. Player colour is used for tags, HUD plates, trails and outline option only, never for costumes.

### 8.3 Text and contrast
- Microsoft: body text at least 26 px at 1080p on a console, contrast 4.5 to 1, large text 3 to 1. [EXTRACT: XAG-101, XAG-102] Our 28 px minimum from file 02 is fine.
- On a 1280-wide handheld, 28 px becomes about 19 px [COMPUTED]. Check every screen at 1280x800.
- Leave 40% spare width in every box for longer languages, even if we ship English only. [INFERENCE, problem described in SUB 147]

### 8.4 Sound as information
- Street Fighter 6 has optional sound cues for distance, height and health, made with blind players from the group ePARA. [EXTRACT: SF6-A11Y] Mortal Kombat 1 reads menus aloud and describes its finishers. [EXTRACT: MK1-A11Y] Killer Instinct aimed for a match that can be followed by ear. [EXTRACT: KI-AUDIO]
- **We do.** Must: every important event has its own sound and its own picture, so the game works without sound and nearly without picture. Should: stereo position follows the screen, and danger over 100% changes the hit sound. Later: spoken menus through Godot's screen reader support.

---

## 9. No hitch on the first hit

- **What happens.** The graphics driver must prepare each new effect. If that happens in the fight, the first big hit stutters, and only on the player's machine, because ours has it stored already. [READ: GD-PIPE]
- Godot 4.4 and later prepares most things at load, **if** each effect was in the scene once, even invisible. 2D elements are **not** prepared ahead. [READ: GD-PIPE] Our HUD and any 2D effect are in this gap.
- **We do.** (1) A hidden "warm-up" scene shows every fighter, move effect, HUD state and wipe behind the versus splash for one frame each. (2) Log the monitors `PIPELINE_COMPILATIONS_CANVAS`, `_SURFACE` and `_DRAW` [TESTED: they exist]; they must not rise between "GO" and "GAME". (3) Switch on the "shader baker" at export; it does not work in a headless export. [READ: GD-PIPE] The person who exports needs a real screen.
- **Frame rate.** A steady 60 is part of the feel. Pass: 99.5% of frames under 16.7 ms in a four-fighter match with two ultimates, on a mid-range machine that is not ours. [INFERENCE] The container has no such graphics card, so the client has to run this test.

---

## 10. "Done", and how bugs are sorted

### 10.1 Levels of done
Several levels of "done" are used in game studios because some work should stop once it has taught enough. They must not become an excuse for leaving out testing. [EXTRACT: COHN, KEITH] Ours [INFERENCE]:

| Level | Meaning | Evidence | Signed by |
|---|---|---|---|
| **D1 Works** | Runs, placeholder art, input answered | Log of a CPU match without errors | Programming |
| **D2 Reads** | Someone who does not know it can say what happens from a still at 320x180 | Three stills, blind description by a fresh agent | Design |
| **D3 Final** | All layers in, passes the checklist in section 11 | Clip, frame sheet, flash check, loudness report | Art, animation, VFX, audio leads |
| **D4 Ships** | D3 plus: keyboard only, pad only, two players, 1280x800, 150% text, reduced flashes, unplugged pad, 100 matches without error | Test log with build number | QA, then client |

A task is only closed with its evidence attached. "Looks good" is not evidence. After any change to a D3 item, its checks run again, because every fix can bring new bugs. [READ: SUB 136, 208]

### 10.2 Bug classes
Sakurai's teams: everyone tests the latest daily build; a bug becomes a ticket once it can be repeated; **S** = hang or damaged save, **A** = the player cannot continue; lower ones may be left alone on purpose; art bugs go to artists, animation bugs to animators; a fixed ticket goes **back to the tester** and is kept. CPU matches run all night. [READ: SUB 208]

| Class | For us | Rule |
|---|---|---|
| S | Crash, hang, lost settings, unsafe flash, player locked out of controls | Stop other work |
| A | Match cannot finish, wrong winner, endless combo or stall, pad not recovered | Before any build goes to the client |
| B | Visible in a normal match: popping, clipping, wrong sound, hitch, unreadable text | Sort by pain, fix from the top |
| C | Only found when searching | Fix if it takes minutes, else list as "known" |

**Pain score** for B: how bad (1-4) x how many players meet it (1-4) x how often (1-4). Lost Garden and Unity used similar products, and Unity stresses that the number only guides. [EXTRACT: PAIN] The client sees the list of known C bugs. Honest is better than hidden.

**Where our bugs will be.** Sakurai names: grabs and throws, ultimates that change the scene, and terrain. [READ: SUB 136] So test first: grab during every special, ultimate during every state, ledge with every move, two ultimates in one tick, KO during an ultimate, both last lives lost in one tick.

**Overnight run.** 4 fighters = 10 pairings, 8 fighters = 36 [COMPUTED]. 100 matches each, without a picture, at full speed. Stop on: error, match over 8 minutes, position outside the kill zone, number that is not a number, replay that ends differently from the original.

### 10.3 The finishing phase as a loop
1. **Feature stop.** From here nothing new, only better or removed. The director's job is to trim. [READ: SUB 258]
2. Record: 10 s clip and frame sheet of every item in section 11.
3. A **fresh** agent, without our explanations, marks each line pass, weak or fail, with a picture reference.
4. Sort by "how much players notice". Fix the top five only.
5. Record again, compare side by side, keep the better one. New is not always better.
6. Three rounds, then the client plays. After that, one more.

Going wrong here usually means polishing what is fun to polish. The order in section 11 prevents that.

---

## 11. The checklist, ordered by how much players notice

The order is [INFERENCE], supported by section 2: what is touched and seen in every second of play comes first. **M** = must for Stage 3, **S** = should, **L** = later. A line passes only with evidence.

### 1. Control and hits (noticed within 10 seconds)
- [ ] M Press to first changed picture measured, at most 1 tick more than the design says
- [ ] M Jump, dash, shield and jab never lost: 1,000 scripted presses, 0 missed
- [ ] M Buffer and late-jump help work and are set in data
- [ ] M Contact pose, freeze, victim shake and hit mark on every damaging move
- [ ] M Weak, medium, strong and finishing hits told apart with the sound off, and with the picture off
- [ ] M Shake runs along the launch line, never adds up, slow-downs never stack
- [ ] M Miss, hit on shield and clean hit are three different answers
- [ ] S Traces stay on the stage until the match ends
- [ ] S Every layer passed the "one layer off" test (3.1)

### 2. Smoothness
- [ ] M 60 fps held with four fighters and two ultimates on a normal PC
- [ ] M No new shader work between "GO" and "GAME"
- [ ] M No hitch on first use of any move, checked after deleting the shader cache
- [ ] M No loading or saving on the main thread during a match

### 3. Fighters on screen
- [ ] M Readable as black shapes at the widest zoom
- [ ] M No in-between poses made by the engine, no pop when landing, turning or being hit
- [ ] M Feet do not slide in idle, walk and landing
- [ ] M Eyes look at the opponent; idle changes at over 100% damage
- [ ] S Something moves by itself after a stop: scarf, antenna, fuel hose
- [ ] S Player 2 with the same fighter is told apart at once

### 4. Camera
- [ ] M Passes the acceptance test in section 4
- [ ] M Never shows an edge or an empty area
- [ ] M Off-screen marker with the fighter's face and direction
- [ ] S Small push on strong hits, none on weak ones

### 5. Sound
- [ ] M No silent action, no silent menu move
- [ ] M KO is the loudest event, music steps back for it
- [ ] M Same sound never twice the same: 3 or more versions
- [ ] M Each fighter has a voice or a clear voice substitute (section 2, Nickelodeon)
- [ ] M Music loops without a gap and changes on the beat
- [ ] M Client has listened on headphones and on small speakers
- [ ] S Crowd answers KOs and close escapes. Smash even has a small "oh!" for a rescued ledge grab [READ: SUB 095]

### 6. KO and ultimate
- [ ] M From the last hit to the burst, a viewer knows who did it
- [ ] M At most one whole-screen flash, flash check passed
- [ ] M Control for the survivor is never taken away
- [ ] M Ultimate: start, hit and miss versions all finished; short version from the second time in a match
- [ ] S Decisive hit has our own picture, not the Smash one

### 7. Between matches
- [ ] M Last KO to control again in under 4 s with mashing
- [ ] M Rematch selected by default, stage stays loaded
- [ ] M No pop-ups, no progress bars, no "new!" badges
- [ ] M Everything skippable, by any player

### 8. Fighter select
- [ ] M All art in memory, hover answer in the next frame
- [ ] M Two cursors at once, with number and shape
- [ ] M Buttons can be changed here, per player
- [ ] M Undo at every step, nothing can get stuck
- [ ] S Music layer per fighter, name call, facing portraits
- [ ] M No countdown clock: this is a living room, not an arcade

### 9. HUD
- [ ] M Damage readable from 3 m, number never covered
- [ ] M Fades when a fighter is behind it
- [ ] M Ultimate-ready seen without looking at it: sound, plate and rim
- [ ] M Works at 80% and 150% size
- [ ] S Reacts: portrait, broken life icon, slow upward pattern behind the faces [READ: SUB 254]

### 10. Results
- [ ] M Winner clear in half a second, pose fits the fighter
- [ ] M A fresh press is needed to skip
- [ ] S Numbers count up with sound, 40 f at most
- [ ] S One kind line for the loser

### 11. Title and first launch
- [ ] M Three questions, live preview, then play
- [ ] M Logo readable at 120 px wide; picture moves; music starts on the logo hit
- [ ] M Any button on any device starts and claims player 1
- [ ] S Attract loop after 30 s
- [ ] S First Flight, 90 s, can be left

### 12. Menus and transitions
- [ ] M Confirm-mashing leads into a fight
- [ ] M D-pad, stick, keyboard and mouse all work, held direction repeats
- [ ] M One selected item, visible in grey, on every screen, also after closing a window
- [ ] M Input during a transition is accepted
- [ ] M One font family, one set of distances, one set of three move lengths (4 f, 10 f, 24 f)
- [ ] M No engine default look anywhere: button, slider, cursor, window icon, window title
- [ ] S Help text says something the label does not

### 13. Controllers and pause
- [ ] M Join, leave, unplug, replug, swap: 10 times each without a dead pad
- [ ] M Correct button pictures per device and after remapping
- [ ] M Pause by hold, shows who paused, 45 f ready afterwards

### 14. Options and accessibility
- [ ] M Flash check passed on every ultimate, KO, wipe and menu, with **default** settings
- [ ] M Shake, rumble, flashes, volumes, HUD size, remap
- [ ] M Saved at once, survives a crash, "reset" per page
- [ ] M Player tags pass in three colour-blind views and in grey
- [ ] S Presets, camera calm mode, background brightness
- [ ] L Spoken menus, sound cues for position

### 15. Things nobody praises but everybody sees when wrong
- [ ] M Alt-tab, minimise, resize, second monitor, sleep and wake
- [ ] M Missing or damaged settings file: game starts with defaults
- [ ] M Leaving the game asks once and takes under 1 s
- [ ] M No spelling error, no placeholder, no debug text, version number in options
- [ ] M Credits, with licences of the engine and fonts

**Mobile-game alarm.** Stop and rework if you see any of: badges with numbers, daily anything, currency, bouncing buttons, glow on everything, pop-up over pop-up, a results screen with more than three things to look at.

---

## 12. Who hands what to whom in this phase

| From | To | What | Done when |
|---|---|---|---|
| Director | All | Feature stop, order of section 11, list of cut things | List is in the repo with a date |
| Animation | VFX, audio, programming | Contact frame, freeze length and event names per move | Every event has a consumer, checked by script |
| VFX | Programming | Effects plus an entry in the warm-up scene | No shader work in a match log |
| VFX, UI | QA | A clip of each bright effect with default settings | `flash_check.py` passes |
| Audio | Programming, client | Files, event table, loudness report | Client has listened and signed |
| UI | Programming | Screens with focus order, states and move lengths | Usable with a pad only and with keys only |
| Programming | QA | Daily build with number, feel panel, replay files | Overnight run starts without help |
| QA | Department that owns the fault | Ticket: class, pain, steps, replay file, still | Tester has confirmed the fix in the next build |
| Lead | Client | Build, 20-minute play script, known-bug list | Ten answers below are filled in |

**Client play script (20 minutes) [INFERENCE].** Agents cannot feel delay, hear a mix or be bored. Ask the client: (1) Did any press get lost? (2) Which hit felt best and which weakest? (3) Which sound annoyed you? (4) Did you ever lose your fighter? (5) Did you wait anywhere? (6) What did you try that did nothing? (7) Did you want another match? (8) Did anything look like a phone game? (9) Too much shake or flash? (10) Name each fighter's one special thing.

---

## 13. Notes for the other files, and gaps

**Corrections and additions**
- File 00 and 06 say Godot is not on this machine. It is now: `/usr/local/bin/godot`, version 4.8 stable. [TESTED]
- File 02 section 2.5, electric hits: add the 300 px limit for body flicker (8.1).
- File 02 section 6, decisive hit: 40 f of star lines is over the half-second stripe limit (8.1).
- File 02 section 8.2: the versus splash and results stay as they are; fighter select gains own cursors, preloaded art and the button menu.
- A fan statement gives Celeste's late-jump window as 5 frames; the code says 0.1 s, so 6. [EXTRACT: GAMERANT] [READ: CELESTE-CODE] Our own 4 f stays.

**Not found or not checked**
- The full 30-item list of "The art of screenshake", and Nesky's camera talk. [CORRECTED: the other two were read in part]
- Two small rebuilds of the "screenshake" demo exist on GitHub, but this session has no access to them.
- Any Team Cherry statement on Hollow Knight's feel. We only have reviewers.
- Talks by fighting game studios on fighter select, results or menus. Riot's "Lessons from Building UI/UX in 2XKO" (GDC 2026) exists, content not available. [EXTRACT: 2XKO-GDC]
- How long the Smash results screen takes, and whether players dislike it.
- Accessibility lists of Rivals 2, Brawlhalla and SF6 beyond sound.
- All time budgets, option defaults and the order in section 11 are ours. Nobody has played them.
- The colour test uses standard simulation formulas from memory (each checked to keep white white) and assumes full colour blindness. A colour-blind person should confirm.
- `flash_check.py` was only tried on made-up clips.

---

## 14. Sources

**Read**

| Code | Link |
|---|---|
| SUB nnn | https://github.com/flossbud/sakurai-game-design/tree/main/episodes/transcripts . Used here: 008, 017, 055, 073, 078, 085, 095, 103, 104, 117, 129, 133, 136, 147, 154, 173, 180, 195, 197, 200, 207, 208, 214, 223, 229, 240, 246, 254, 258 |
| JUICY | https://raw.githubusercontent.com/grapefrukt/juicy-breakout/master/src/com/grapefrukt/games/juicy/Settings.as |
| CELESTE-CODE | https://raw.githubusercontent.com/NoelFB/Celeste/master/Source/Player/Player.cs |
| W3C-FLASH | https://raw.githubusercontent.com/w3c/wcag/main/understanding/20/three-flashes-or-below-threshold.html and https://raw.githubusercontent.com/w3c/wcag/main/guidelines/terms/20/general-flash-and-red-flash-thresholds.html |
| IRIS | https://raw.githubusercontent.com/electronicarts/IRIS/main/README.md and .../config/appsettings.json |
| GD-PIPE | https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/performance/pipeline_compilations.rst |
| GD-PADS | https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/inputs/controllers_gamepads_joysticks.rst |
| GD-NAV | https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/ui/gui_navigation.rst |
| GD-LAG | https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/rendering/jitter_stutter.rst (part; the swapchain advice only as extract) |
| CAM-EISERLOH-T | https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/tu-Qe66AvtY.txt (machine transcript, first half read) |
| CAM-KEREN-T | https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/pdvCO97jOQk.txt (machine transcript, passages read) |

**Search extract only**

| Code | Link |
|---|---|
| NASB-NL | https://nintendolife.com/reviews/nintendo-switch/nickelodeon-all-star-brawl |
| NASB-OC | https://opencritic.com/game/12045/nickelodeon-all-star-brawl/reviews |
| NASB-SHACK | https://www.shacknews.com/article/127103/nickelodeon-all-star-brawl-review-slimy-around-the-edges |
| NASB-VO | https://www.gematsu.com/2022/06/nickelodeon-all-star-brawl-voice-acting-and-items-update-now-available |
| MVS-DT, MVS-PS, MVS-KOTAKU | https://www.digitaltrends.com/?p=3602896 , https://pushsquare.com/reviews/ps5/multiversus , https://kotaku.com/multiversus-return-review-fps-laggy-locked-characters-1851506741 |
| SFV-GB, SFV-MOD | https://gamesbeat.com/street-fighter-v-is-still-terribly-broken-after-2-years-heres-how-to-fix-it/ , https://destructoid.com/?p=217965 |
| GGST-KOTAKU, GGST-UX | https://kotaku.com/someone-fixed-guilty-gear-strive-s-godawful-loading-tim-1847830679 , https://uxdesign.cc/can-an-interface-condemn-a-title-guilty-gear-a-practical-approach-to-how-ui-impacts-gameplay-845895b7c70d |
| FF-REDDIT | https://axebps-redlib.hf.space/r/Fighters/comments/1iudfkg/what_are_you_impressions_of_fatal_fury_city_of/mdxdpvh |
| SSBU-S2 | https://www.gamesradar.com/games/super-smash-bros/super-smash-bros-ultimate-on-nintendo-switch-2-has-fixed-the-most-annoying-bit-of-loading-the-fighting-game-has-to-offer-even-without-a-proper-next-gen-update , https://comicbook.com/gaming/news/nintendo-switch-2-super-smash-bros-ultimate-costumes |
| T8-PCG, T8-VGC | https://www.pcgamer.com/tekken-8-promises-to-change-accessibility-options-after-potentially-dangerous-filters-that-may-hospitalise-players-were-discovered , https://videogameschronicle.com/news/tekken-8s-potentially-harmful-accessibility-options-have-been-updated-before-release |
| OW-CB | https://mic.com/articles/169549/overwatch-colorblind-mode-ing-sucks-says-a-top-player-and-the-community-agrees |
| PARDO | https://gamespot.com/articles/blizzards-pardo-serves-up-game-design-secret-sauce/1100-6253464/ |
| SWINK | https://www.gamedeveloper.com/design/principles-of-virtual-sensation , https://www.wikiwand.com/en/articles/Game_feel |
| VLAMBEER, SHAKE-NOTES | https://www.gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games , https://www.youtube.com/watch?v=AJdEqssNZ-U , https://russmatney.com/posts/notes/juicy/ . The item list came from a reader comment and a course outline; the search did not say on which page |
| CELESTE-F | https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html |
| GAMERANT | https://gamerant.com/celeste-coyote-time-mechanic-platforming-impact-hidden-mechanics/ |
| HK-KOTAKU, HK-PCG, HK-ATOMIC | https://kotaku.com/hollow-knight-the-kotaku-review-1827367425 , https://www.pcgamer.com/hollow-knight-review/ , https://atomicbobomb.home.blog/2019/02/05/hollow-knight-knockback/ |
| DEADCELLS | https://gamedeveloper.com/design/video-how-cheating-and-making-player-life-easier-helped-i-dead-cells-i-shine , https://dtf.ru/51865-kak-dead-cells-meshaet-vam-umeret |
| KAO | https://improbable.com/tag/rpg/ (summary of "The effects of juiciness in an action RPG", Entertainment Computing 2020), https://www.x-mol.com/paper/1307980428882448384 . The 2024 follow-up: search summary, page not named |
| SW-CAM, SW-PAUSE, SW-RESULTS, SW-RULES | https://www.ssbwiki.com/Camera , https://www.ssbwiki.com/Pause , https://www.ssbwiki.com/Results , https://ssbwiki.com/Smash_(Options) (saved rule sets: the wiki's Rules page) |
| CAM-NESKY, CAM-KEREN, CAM-EISERLOH | https://gdcvault.com/play/1020460/50-Camera , https://www.gamedeveloper.com/design/scroll-back-the-theory-and-practice-of-cameras-in-side-scrollers , https://gamedeveloper.com/programming/video-sprucing-up-cameras-with-math |
| FC6, IMMORTALS, PSY2 | https://caniplaythat.com/2021/10/06/far-cry-6-accessibility-menu-deep-dive/ , https://news.ubisoft.com/en-us/article/17eqw8mHg6HAdD8xnmODL9/immortals-fenyx-rising-designing-a-mythic-adventure-for-accessibility , https://www.gamesradar.com/au/psychonauts-2-accessibility-features-revealed |
| ROA2 | https://www.avclub.com/rivals-of-aether-ii-review , https://steamcommunity.com/app/2217000/discussions/0/758394165818100604/ |
| ATTRACT, 2XKO-ATTRACT | https://giantbomb.com/wiki/Concepts/Attract_Mode , https://forums.ultra-combo.com/t/attract-mode/1488 , https://idcgames.com/en/2xko/news/2xko-reveals-its-stunning-attract-mode-featuring-music-by-polyphia-2026-03-10-12-05-12579 |
| CSS-DECK, KI | https://docs.google.com/presentation/d/1jsvllj2sBSOSasFaSqI4e9R211R_tVyEhe_RB9Kx0zU/htmlpresent , https://www.ultra-combo.com/ki-anniversary-edition-character-icon-updates |
| NIELSEN | https://www.nngroup.com/articles/website-response-times/ |
| XR-115 | https://devdocs.xbox.com/publishing/certification/xr/xr-115 , https://devdocs.xbox.com/build/core-features/common/user/users-dealing-with-controller-loss ; forum complaint: https://forums.ea.com/discussions/nhl-franchise-discussion-en/re-controller-disconnects-mid-game-and-when-trying-to-reconnect-cant-do-anything/9608259 |
| LAG-SW, LAG-SF6 | https://www.ssbwiki.com/Frame_delay , https://wccftech.com/street-fighter-6-input-delay-on-playstation-can-get-under-3-frames-training-mode-discovered-in-the-demo/ |
| XAG-101, XAG-102, XAG-112, XAG-118 | https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/101 (same path for 102 and 118), https://devdocs.xbox.com/gaming/accessibility/xbox-accessibility-guidelines/112 |
| GAG | https://gameaccessibilityguidelines.com/basic/ , https://gameaccessibilityguidelines.com/ensure-no-essential-information-is-conveyed-by-a-fixed-colour-alone/ |
| SF6-A11Y, MK1-A11Y, KI-AUDIO | https://automaton-media.com/en/?p=18743 , https://mortalkombatgamessupport.wbgames.com/hc/articles/19435787154963 , https://gamedeveloper.com/audio/postmortem-greater-accessibility-through-audio-in-i-killer-instinct-i- |
| COHN, KEITH | https://www.mountaingoatsoftware.com/blog/multiple-levels-of-done , https://bowling-bash.blogspot.com/2012/07/agile-game-dev-25-keith-2010.html |
| PAIN | https://blogs.unity3d.com/de/technology/a-look-inside-tracking-bugs-by-user-pain , https://www.trac-hacks.org/ticket/8883 |
| 2XKO-GDC | https://schedule.gdconf.com/session/lessons-from-building-uiux-in-2xko/914534 |

---

## Appendix. `flash_check.py`

Needs only Python with numpy, and ffmpeg. Copy to `tools/flash_check.py`. It checks changes that happen in the same frame, so slow fades spread over an area are only roughly covered.

```python
#!/usr/bin/env python3
"""Flash check for captured video. Usage: flash_check.py clip.mp4 [fps]
Rule (WCAG 2.2 / 2.3.1): fail if more than 3 flashes (6 opposing changes of 0.1
relative luminance, darker side under 0.8) or 3 saturated-red flashes happen in any
second over 25% of any window one third of the frame wide and high."""
import subprocess, sys, numpy as np
W, H = 320, 180
def frames(path, fps):
    p = subprocess.Popen(["ffmpeg","-v","error","-i",path,"-vf",f"scale={W}:{H}:flags=area,fps={fps}",
        "-f","rawvideo","-pix_fmt","rgb24","-"], stdout=subprocess.PIPE)
    while (b := p.stdout.read(W*H*3)) and len(b) == W*H*3:
        c = np.frombuffer(b, np.uint8).reshape(H, W, 3) / 255.0
        yield np.where(c <= 0.04045, c/12.92, ((c+0.055)/1.055)**2.4)
class Track:                       # counts opposing changes per pixel
    def __init__(s, first, step): s.lo = first.copy(); s.hi = first.copy(); s.dir = np.zeros(first.shape, int); s.step = step
    def push(s, v, dark=0.8):
        s.lo = np.minimum(s.lo, v); s.hi = np.maximum(s.hi, v)
        dn = (s.hi - v >= s.step) & (s.dir != -1) & (v < dark)
        up = (v - s.lo >= s.step) & (s.dir != 1) & (s.lo < dark) & ~dn
        hit = up | dn
        s.dir[up] = 1; s.dir[dn] = -1
        s.hi[up] = v[up]; s.lo[up] = v[up]; s.lo[dn] = v[dn]; s.hi[dn] = v[dn]
        return hit
def worst(hit):                    # largest share of any third-by-third window
    I = np.pad(hit.astype(int).cumsum(0).cumsum(1), ((1,0),(1,0))); w, h = W//3, H//3
    return (I[h:,w:] - I[:-h,w:] - I[h:,:-w] + I[:-h,:-w]).max() / (w*h)
def main(path, fps=60):
    lum = red = None; L, R = [], []
    for c in frames(path, fps):
        y = c @ [0.2126, 0.7152, 0.0722]; s = c.sum(2); q = np.where((s > 0.02), c[...,0]/np.maximum(s,1e-6), 0) * (c[...,0] > 0.05)
        q = (q >= 0.8).astype(float)
        if lum is None: lum, red = Track(y, 0.1), Track(q, 0.5); L.append(0); R.append(0); continue
        L.append(worst(lum.push(y)) >= 0.25); R.append(worst(red.push(q)) >= 0.25)
    def peak(a): a = np.array(a, int); return max(a[i:i+fps].sum() for i in range(max(1, len(a)-fps+1)))
    a, b = peak(L), peak(R); ok = a <= 6 and b <= 6
    print(f"{path}: luminance flashes/s {a/2:.1f}, red flashes/s {b/2:.1f} -> {'PASS' if ok else 'FAIL'}"); return ok
if __name__ == "__main__": sys.exit(0 if main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 60) else 1)
```
