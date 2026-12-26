# Pipeline: how HYPERGIANT gets made

From research notes 00 to 14, 25 December 2026. File formats live in `docs/contracts/`, fighters in `docs/ROSTER.md`. Contracts win on formats, this page on order. (new) = first named here, does not exist yet.

**Working mode.** The client asked us to finish without waiting. We judge the gates by numbers and by a fresh critic who did not build the thing. That is not the client's approval, and reports must say so. At each gate the client gets one picture, two lines and one question. We never wait for the answer. We stop only for a download, publishing, money, or anything that would run on a timer.

**Verdicts.** PASS, PASS WITH RISKS (each named), FAIL, NOT TESTED. "Not tested" is never a pass. A verdict covers one version of the data. New data, new test.

**This machine cannot** play in real time, hear, or measure a real graphics card. Those stay "not felt by a person" until the client plays.

Limits without a source are our own first guesses.

**Status, 25 December.** G1 nearly met (`ROSTER.md`). Open: no record of the 64 px shape test. The name had one quick web search, no trademark check.

**First release: a web app for phones** (the client's decision, 25 December). The game must be playable on a phone in the browser, with touch controls, and go on Cloudflare as a folder of files. Windows and Linux builds come after that. The client has a private playable page that is renewed at every gate, so this is also how a person finally feels and hears the game.

**Open with the client, to be workshopped later**
- The title. HYPERGIANT is a working title (its weak spot in the client's words: it makes you think of something large, which the game does not show). A trademark lawyer should look at the final choice before it is used in public.
- The tag line. Now: "They all used to be somebody".

## 1. Phases and gates

| Gate | Starts when | Passes when | If not |
|---|---|---|---|
| **G1 Concept** | Brief read | Name, one-sentence hook, signature mechanic, eight fighters in one or two words each. Two matches with a known character on shape, colour, weapon, power or role = redesign. A fresh agent names each black shape at 64 px | Rewrite the card, not the world |
| **G2 Pre-production** | G1 | `game/tests/run_tests.gd` (new) passes: same seed and inputs give the same `state_hash()` on every tick, twice. A press 9 frames early counts, 10 does not. Move files pass the format check. One sheet shows pose and hitbox. **Look test:** one Skip key pose on a stage corner at 1080p looks premium to a fresh critic | Fix tool or shader. No animation yet |
| **G3 Prototype** | Simulation runs. Look test may run beside it | Grey Skip against a grey heavy, with percent, launch, freeze, shake, KO, sound, Go Big and rematch. Mirror match 48 to 52% over 5,000 matches. No endless combo. Match shape in range (section 6). Go Big on and off compared | Three tuning rounds, then change the mechanic, not the art |
| **G4 Vertical slice** | G2 and G3 | Skip and The Open Palm final, grey opponent that fights back, HUD, one finished menu, music, hit sounds, start to rematch. The exported pack gives the same hashes. Cost sheet and list of fakes written | One full second pass, then cut quality target, content or method |
| **G5 Production** | G4 | First all four fighters rough and playing each other, all menus as boxes, no dead ends. Then each one finished through section 3 | Fix the loop before new art |
| **G6 Alpha** | All four playable | Feature lock. Every line of `docs/features.json` (new) passes with evidence: CPU levels, move lists, practice, remapping, pause, unplugged pad | Cut it, write it in `docs/LATER.md` |
| **G7 Beta** | G6 | Content lock. Search finds no placeholder. Balance, flash and sound checks pass. A fresh critic judges recordings as "picky fighting game player and art director" | Cut the item. Never ship a placeholder |
| **G8 Polish** | G7 | Every "must" in section 8 has evidence. At most three loops: record, critic marks, fix the worst five, compare | Accept or cut |
| **G9 Release candidate** | G8, values frozen | No class S or A bug. 3,000 matches and 30 minutes of random menu presses without a hang or error. Exported build gives the same hashes and starts from an empty folder | New candidate, all checks again |

**What the phone adds to every gate from G4 on**
- `python3 web/build.py <folder>` works and the page starts in a phone-sized browser. Renew the client's page after each gate.
- Every screen can be used with a thumb alone: targets of 44 points or more on a 390 point high phone, no words that need a keyboard ("PRESS F").
- Fighters and numbers can be read on a 6 inch screen: the camera stands closer, the HUD is bigger.
- Loading: `web/build.py` prints the 20 largest files and the sums by kind every time. Data (with music) at most 24 MB, packed 16; above 30 MB the build stops (`--max-data` overrides it). Only the title music is in the first load, the rest comes while the game gets ready. What no player needs is left out by `web/slim.py`. On 26 December: data 15.3 MB; before the title 18.7 MB are loaded, 9.5 of them the program. No file over 25 MB (the build cuts bigger ones).
- 60 pictures a second on a three year old phone. We cannot measure that here: hold the pause button for a second and the page shows it. The size of the 3D picture goes down by itself if needed.
- The rules stay the same on every device. Touch changes how a move is pressed, never what it does.
- ATTACK does three things on touch: tap, swipe = heavy in that direction, hold = heavy that charges. HEAVY as a button of its own is an option. After every change in `web/pad.js`, in the first frames of light attacks or in `sim_actions.gd`: `node web/test/pad.test.js`, `web/test/fingers.js` and `web/test/fingers.gd` (how to start them: first lines of each file). Goal: 98 percent of swipes right, under 1 percent of taps become a heavy, none stuck.
- Ways around known faults of iPhone and Android browsers: `web/shell.js`, "ways", with switches in the address (`#sound=`, `#skin=`, `#figures=`). Test: `web/test/ways.js`. Putting it online: `docs/DEPLOY.md`.

After G9: hand over the build, known issues and a half-page look back.

Bug classes: S crash, hang or lost settings. A cannot continue. B everybody sees it. C small.

**Export trap, tested today on a toy project.** The export template folder is empty, so no Windows or Linux program can be built here yet. With an `export_presets.cfg`, a data pack works: `godot --headless --path game --export-pack Linux out.pck`. It leaves out `.bin` files, such as `model.bin`, unless the preset lists `*.bin`: fighters would vanish. Settle both before G4.

## 2. Departments

Each department is an agent role. All share `docs/STYLE_GUIDE.md`.

| Department | Owns | Receives | Hands over | Done when | Checked by |
|---|---|---|---|---|---|
| **Director** (lead) | Hook, order, cuts | Client wishes, gate results | `docs/ROSTER.md`, `docs/contracts/`, `docs/decisions/` (new) | No "or" left in a spec. The card says what the fighter is bad at | Fresh critic |
| **Game design** | Moves, numbers, balance | Card, test tables | `game/data/fighters/<id>/fighter.json`, `moves.json` | Format check passes, every strong move has an answer, each move marked `rough` or `locked` | QA by CPU matches |
| **Character art** | Shape, colour, mesh | Card, style guide | `art/fighters/<id>/model.js`, exported `model.bin` and `model.json` | Named at 64 px in black. No tears on the stretch sheet | Animator, critic |
| **Animation** | Poses, timing inside a move | Frozen body, `moves.json` | `anim.json`, list of moves that do not fit their frames | Contact pose on the first hit frame, planted foot slides under 0.5 u, hitbox at most 20% past the limb | Design, critic |
| **Stage art** | Ground and background | Style guide, camera limits | `game/data/stages/<id>.json`, `game/src/view/stages/<id>.gd` | Standing places found within a second, in grey | Design, critic |
| **VFX** | Marks, trails, KO blast | Events, contact poses, hitboxes | `game/src/view/fx/`, `game/shaders/fx/` | Solid part covers 85% of the danger area, at most 20% outside. Flash check passes. On the warm-up list | Animator, QA |
| **Audio** (sound and music together) | All sound, the mix | Events with `level`, freeze lengths | `art/audio/` generators, `game/assets/audio/` files | Near peak within 5 ms, main body over before the freeze ends, true peak under -1 dB, clean loop | Script, then the client's ears |
| **UI** | HUD, menus, words, options | Simulation state, names, colours | `game/src/ui/`, `art/ui/`, `game/assets/fonts/` | Works with pad only and keys only. Letters 28 px or taller at 1080p. A blind tester starts a match first try | Fresh agent |
| **Gameplay code** | Rules, fighter kits | Specs, contracts | `game/src/sim/`, `kits/<id>.gd`, event list | Tests pass, same hash twice, no picture or sound code | QA |
| **AI** | CPU players, test bots | Read-only state, move data | `game/src/ai/`: state in, `InputFrame` out | Sees the past (14 frames or more), no special rules, higher level beats lower | Design, QA |
| **Tools** | Sheets, recorder, tests | `docs/contracts/REQUESTS.md` | `game/src/tools/`, `game/tests/`, `art/shot.sh`, `art/sculpt/` | Another agent can use it from one line | Whoever asked |
| **QA** | Tests, tickets, evidence | Build, spec, "not checked" list | `docs/review/<id>/` (new), tickets with version, seed, steps, class | A tester confirms the fix in three set-ups | Lead. Never the maker |

**Rules for all**
- One owner per file. Needs go into `REQUESTS.md`.
- A spec goes to every department at once. Feedback goes into `docs/FEEDBACK.md` (new), read before starting work.
- Feedback is a marked picture or a changed number, answered at once.
- Three review rounds, then accept, cut or restart. Two failures of the same kind: stop and report.
- Run one item through the whole chain before making fifty.
- Lead plus one or two agents until G4, then at most four. No new agent while work waits for review.
- Renders take turns: four cores, no graphics card.
- Every report ends with "not checked".

## 3. Building one fighter

| # | Step | Who | Handoff and test |
|---|---|---|---|
| 1 | Card | Director | `ROSTER.md` entry to design. With another name on it, it would be false |
| 2 | Paper kit | Design | `fighter.json`, `moves.json` (rough) to **all departments at once**. Each move has a job, reach, first hit, cancel frame and danger. Compare two or three versions, pick one |
| 3 | Grey fight | Code | `kits/<id>.gd` on the template body, three poses per move, own special first, back to design. Design writes "keep" or "change" for every move |
| 4 | Look lock, beside 3 | Character art | `model.js` and six pictures (neutral, back, wind-up, contact, hurt, ultimate) to animation. **Size and skeleton are now frozen** |
| 5 | Rough animation | Animation | All moves in `anim.json`, in the game, to design. Still fun? Wind-ups differ by shape? |
| 6 | **Move lock** | Design | Status `locked`, to animation, VFX, audio, UI, AI |
| 7 | Final animation | Animation | Smears, holds, follow-through, faces. Contact pose, trail path and freeze go to VFX and audio |
| 8 | Effects and sound | VFX, audio | Every `swing`, `hit`, `launch` and `fx` event gets one effect and one sound on its tick. To code |
| 9 | Interface | UI | Portrait, icon, move list, built from the data. Nothing typed twice |
| 10 | CPU | AI | Uses every move and the kit. To QA |
| 11 | Tune and test | QA, design | Tables and tickets. After the lock, change only damage, knockback, freeze, landing lag, box size, cancel frame. A first hit moved by more than 2 frames re-opens steps 5 to 8 |
| 12 | Review | Fresh critic | Evidence in `docs/review/<id>/`, verdict to the lead |

Wind-up budget, frames before the hit: jab 2, neutral air 4, side tilt 6, up smash 10, side smash 15. If a pose needs more, ask for a slower move.

**Order.** Skip goes through all 12 first. Humph, High Five and Qualm then do steps 1 to 3 **together** and fight each other in grey. Then they overlap by one step. Test the risky part of each kit first: the boot as an object, the tank, the lamps, the second thoughts.

## 4. Building one stage

1. **Design:** grey boxes, ledges, blast zones, camera limits in `<id>.json`.
2. **QA:** 20 CPU matches. Then freeze the file. Stage art may not move collision.
3. **Stage art:** the walkable edge first. It is the stage's clearest line.
4. **Stage art:** painted layers, back to front. Farther means less contrast. Backgrounds stay clearly darker or lighter than the fighters.
5. **Stage art with character art:** the stage tints fighters and rim light. Each fighter keeps its own main light.
6. **Critic:** every fighter on the stage, in grey, 320 x 180. Each found within a second.
7. **VFX, audio:** slow life, ambience, music.
8. **QA:** camera test in 20 matches: no fighter lost, never under 9% of screen height, no picture edge, at most two zoom turns a second. Win rates move less than 6 points between stages.

## 5. Documents

**Keep**
- `CLAUDE.md`: under 150 lines, one-sentence hook on top
- `docs/ROSTER.md`, `docs/contracts/`, this file
- `docs/STYLE_GUIDE.md`: only rules you can answer with yes, no or a number
- `docs/FEEDBACK.md`, `docs/LATER.md`, `docs/RISKS.md`, `docs/features.json` (new)
- `docs/decisions/` (new): half a page each, what and why
- `docs/PROGRESS.md` (new): per working day one picture and three to five lines
- Change cards and `docs/review/`
- Tables generated from the data

**Refuse:** a long design bible, a wiki, market charts, meeting notes, second-choice proposals, hand-kept frame tables, schedules before the cost sheet exists. A fact stands in one place.

## 6. Playtest and balance

### What runs here
The lead starts batches at a gate, never a timer. Read results in this order:

1. Mirror match (5,000): player 1 wins 48 to 52%.
2. Every recording played twice: same hash.
3. Loop check and combo search: 7 escape habits, 3 weights. Same move at most 3 times in a row, a combo at most 8 hits or 45%, no KO from 0. On paper Skip's current up-tilt repeats about 20 times on a middleweight. Three changes together stop it at 3: 30% of staling reaches knockback, 3 frames less hitstun per repeat from the third, 32 frames in total.
4. Eight one-trick bots: one move only, runner, turtle, thrower, ledge camper, edge diver, masher, meter hoarder. A trick that beats the normal CPU is too good.
5. Match grid, 400 per pair and CPU level, suspects again with 2,000 new seeds. Pairs 40 to 60%, fighters 45 to 55%.
6. Match shape: a stock lasts 50 to 80 s and 12 to 16 clean hits, KO at 80 to 150%, no move above 30% of damage.
7. Blind watcher: a fresh agent sees 12 stills and says who hit whom with what. 4 of 5 right.

**Changing a number.** Write a card: what we see, change, expected result, undo rule. At most three values per fighter per round. Too strong: deepen the weakness first. Too weak: raise the signature strength. If the card in `ROSTER.md` becomes less true, undo. Confirm every alarm in the game first.

### What only people can answer
At most 20 minutes and six questions. No answer: we decide, note it, go on.

**Before the first session.** (1) Which gamepads or keyboard? (2) Which screen, how big, how far away? (3) Does anyone get seizures or migraines from flashing light? If yes, wait until we say the flash check has passed. (4) How much Smash have you played? (5) Could someone who has never seen the game play it near the end?

**G3, grey fight.** (1) Tell me about the last KO like a story. (2) Did you press something and the game did something else? (3) Falling: too slow, right, too fast? Hits: too soft, right, too hard? (4) What annoyed you most? (5) Did you start another round when you could have stopped? (6) Versions A and B: what was different, which one stays?

**G4, slice.** (1) First three words? (2) What looks cheap? (3) Eyes closed: which hit was the strong one? (4) Did you ever lose your fighter? (5) Shorter or longer freeze, less or more shake, quieter or louder music? (6) Next to which game would this stand in a shop?

**G5, four fighters.** (1) Three words for each. (2) Which one again, which one never? (3) Does one move win by itself? (4) Which two feel alike? (5) Which one did you not understand?

**G9, newcomers, while you only watch.** (1) What does the number mean? (2) What would you tell a friend? (3) Best and worst moment? (4) What did you want to do and could not? (5) Did you wait anywhere? (6) Too much shake or flash?

## 7. Risks, ranked again at every gate

| Risk | Early sign | Answer |
|---|---|---|
| Not fun, and nobody here can feel it | Go Big off plays just as well | Grey build to the client early |
| Phone too slow, too hot or out of memory | The client's numbers from the pause button | Smaller models, music as a stream, fewer effects at once |
| Touch controls feel worse than a pad | Client misses jumps or hits the wrong button | Move and size the buttons with the client, buttons can be changed in the options |
| Looks like a mobile game | Critic says "stock" or "plastic" | One pose first, no animation before it passes |
| "Finished" work never ran | Report without picture or log | `features.json` starts all false |
| Art runs ahead of play | New art while the match loop is broken | Art stops until a match runs |
| Skip eats all the time | Third rework of one move | Cost sheet, rough pass of all four |
| Fighters feel the same | Same best answer in three of five situations | Change the kit, not the numbers |
| Too close to a known character | Someone says "that is X" (Humph: Crypto; High Five: Gundam) | Limits in `ROSTER.md` |
| Style drifts | Two assets need opposite fixes | Fewer agents, contact sheets |
| Sound is wrong, we cannot hear it | Client says it hurts or is flat | Measure, let the client listen at G3, G4, G7 |
| Export fails late | First try at G9 | Pack at G4, templates early |
| Recordings differ between computers | Client's replay ends differently here | Store events with inputs |
| Flashes hurt someone | More than three a second | Measure every KO and ultimate |

**Cut in this order:** extra stages, extra colours, victory variations, stage hazards, extra voices. **Never cut:** hit feedback, KO, CPU opponent, move list, readable HUD, rematch, 60 fps.

## 8. Polish checklist, by how much players notice

1. **Control:** 1,000 scripted presses, none lost. Hit, shield and miss feel different.
2. **Hits:** weak, medium, strong and finishing told apart without sound, and without picture.
3. **Smoothness:** 60 fps on the client's computer. No stutter on first use. Our renderer cannot prepare effects ahead, so the loading screen draws each once.
4. **Fighters:** no floating in-betweens, no sliding feet, something trails after a stop.
5. **Camera:** test of section 4, face marker for fighters off screen.
6. **Sound:** nothing silent, KO loudest, no sound repeats exactly, everyone has a voice.
7. **KO and ultimate:** you know who did it. One whole-screen flash at most. The survivor keeps control.
8. **Between matches:** last KO to control in under 4 seconds. Rematch preselected.
9. **Fighter select:** instant answer, two cursors, buttons changed here.
10. **HUD:** damage readable from 3 metres, fades over a fighter.
11. **Results and title:** winner clear at once, everything skippable. Write "Next", never "Skip".
12. **Menus:** mashing confirm leads to a fight. No engine-default look.
13. **Pads and options:** unplug and replug ten times. Shake, flash, volume and HUD size saved.
14. **Outside the game:** alt-tab, damaged settings file, credits and licences.

Alarm: badges, currency, bouncing buttons, glow on everything.

## 9. Where this came from

A number is an episode of Sakurai's "Creating Games": https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/index.csv lists the subtitles. **READ** = opened. **READ+** = opened again today for this page. **EXTRACT** = search text only, weaker.

| Rule | Source | Mark |
|---|---|---|
| One hook, never lost sight of | 187 | READ+ |
| Ugly prototype without specials first | 027 | READ+ |
| Art must not run ahead: a year of delegated work, nothing playable | 059 | READ+ |
| Four facts per attack: standby, attack pose, start frame, total | 036 | READ+ |
| Written animation list with posed pictures | 014 | READ+ |
| Numbers outside the code, tuned without waiting | 046, 068 | READ+ |
| Tell everyone at once | 114 | READ+ |
| Same-day review, show by picture | 177, 090 | READ+ |
| After repeated rounds, accept and move on (three is ours) | 224 | READ+ |
| Decide now | 191 | READ+ |
| Say early that you are stuck, cut the excess | 258 | READ+ |
| Small team: ten people, seven people's work | 088 | READ+ |
| One ticket, one holder. Testers confirm fixes. All-night CPU matches | 094, 208 | READ+ |
| Test grabs and ultimates first | 136 | READ+ |
| Daily picture and report | 043, 123 | READ+ |
| Contact pose and hitbox agree | 225 | READ+ |
| No soft in-betweens | 150 | READ+ |
| Ground stands out from backdrop | 030 | READ+ |
| Strong start, little echo | 167 | READ+ |
| CPU has slow reflexes | 221 | READ+ |
| Keep peaks and valleys | 220, 247 | READ+ |
| Best shape before release | 231 | READ+ |
| Features start failing, fresh reviewer | https://github.com/anthropics/cwc-long-running-agents | READ+ |
| Same input, same state | https://raw.githubusercontent.com/pond3r/ggpo/master/doc/DeveloperGuide.md | READ+ |
| Flash limit | https://raw.githubusercontent.com/w3c/wcag/main/understanding/20/three-flashes-or-below-threshold.html | READ |
| Draw effects while loading | https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/performance/pipeline_compilations.rst | READ+ |
| Effect shows the true area | https://raw.githubusercontent.com/ricocc/lol-vfx-style-guide/HEAD/en.html | READ |
| Verdict tied to one data version | https://github.com/silbaram/ai-agent-studio/pull/91 | READ |
| Rough, into the game, finish, into the game again | https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/Mw0h9WmBlsw.txt (Skullgirls' lead animator, transcript) | READ [CORRECTED: was EXTRACT] |
| Move lock per move | https://2xko.riotgames.com/en-us/news/announcements/2xkos-final-round-sett-from-the-top-rope/ | EXTRACT |
| Slice tests the factory | https://ltpf.ramiismail.com/prototypes-and-vertical-slice/ | EXTRACT |
| Whole game rough before depth | https://gameworldobserver.com/2023/11/22/game-production-stages-prototype-alpha-beta-ship-tim-cain | EXTRACT |
| Keep each fighter's weakness | https://fornace.medium.com/dan-fornaces-10-tips-for-making-a-fighting-game-e2c982da2396 | EXTRACT |
| Silent fighters read as cheap | https://www.shacknews.com/article/127103/nickelodeon-all-star-brawl-review-slimy-around-the-edges | EXTRACT |
| Watch testers silently | https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/TW7T9s1nYiU.txt (Naughty Dog: "ruthless about not giving them any help"). Also Valve, EXTRACT: https://cdn.cloudflare.steamstatic.com/apps/valve/2009/GDC2009_ValvesApproachToPlaytesting.pdf | READ [CORRECTED: was EXTRACT] |
| All number limits, gate thresholds, team size | Notes 03, 09, 11 to 14 | Ours, untested |

We found no record of AI agents building a full fighting game. The cost sheet at G4 corrects this plan.

## Order of the owner, 26 December
First a good, complete foundation: four fighters, one arena, full match, phone. Only then engine upgrades, better art, more fighters, online play and the rest of `docs/VISION.md`. Research may run ahead, building may not. Achievements and cosmetic pieces (`docs/UNLOCKS.md`) belong to the foundation only as far as the first release needs them. No microtransactions, ever.

## Future scope (owner, 26 December: "what engines we could move to and systems we could [use] to upgrade everything across the board")
Researched now, built after the foundation. Everything about engines, art tools, animation, sound, voice, online play, services and tools for making the game is collected in `docs/UPGRADES.md` (reports: `docs/research/future/05`, `06`, `07`, `14a` to `14h`). Until then: rules stay apart from the picture, numbers stay in JSON, no feature that only one engine can carry.

**Decided by the owner on 26 December: two phases.**

| | Phase 1: the foundation (now) | Phase 2: the computer game |
|---|---|---|
| Engine | Godot 4.8 | Unreal Engine 5 |
| Where it runs | phone and computer, in the browser | computer first, consoles possible later |
| Where it is made | cloud | the owner's computer with a strong graphics card |
| Done when | four fighters, final look, complete matches, menus, story in pictures, tested on a real phone | begins with one fighter and one arena beside the phase 1 version, then the rest |

What phase 1 must hand over, so that nothing is made twice:
1. **Models:** Blender files (.blend) with their scripts, plus .glb. High models are kept, not only the light ones for phones. One skeleton plan with fixed bone names for all fighters.
2. **Textures:** full-size masters are kept, the phone gets smaller copies. Standard maps: colour, normal, roughness, metal, occlusion.
3. **Rules:** every move, weight and timing stays in data files. Recorded matches (inputs and results, frame by frame) are kept as a test, so the new code can prove that it plays the same.
4. **Animation:** poses and timing as data with the hit frames marked.
5. **Sound, music, words, story, designs:** plain files outside the engine.
6. **Tied to Godot, will be rebuilt:** shaders, light setup, effects, menus, camera and input code. Keep them well described and no larger than needed.
