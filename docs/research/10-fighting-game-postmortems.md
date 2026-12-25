# 10. How real fighting games were made

Checked 2026-12-25. New here: how studios built their characters and what they regret. Not repeated: numbers and feel (03), genre lessons for players (04), cel shading (05), Godot (06), animation and sound craft (07).

## 0. The short version

1. **Prove the fight with one character first.** Skullgirls' first playable was one girl against copies of herself. Smash's first prototype had no special moves and no items.
2. **The studios that describe their order in detail (Skullgirls, Rivals, Riot, Arc System Works) all test a move in the game before it is finished.** Rough, put in game, finish, put in game again.
3. **Design sets the frame numbers, animation fits inside them,** and both keep talking.
4. **One small group per fighter, one person from each craft,** with the lead in every review.
5. **A character takes from about a month (a whole team sprinting) to two years.** Studios ship often because several are in progress at once, each at a different stage.
6. **Regrets repeat:** shown too early, hitboxes that do not match the picture, online added late, nothing for solo players or beginners, too much promised after launch.
7. **What got cut was usually content around the fight.** What hurt was cutting teaching and solo play.
8. **For us:** human months do not convert to AI agents. The *order*, the *hand-offs* and the *tests* do. Our scarce resources are the lead's review attention and a human who can feel the game.

## 1. How strong is this evidence?

| Mark | Meaning |
|---|---|
| [READ: ...] | I opened the page and read it |
| [EXTRACT: ...] | I saw only what a search returned from that page: a summary with some quoted lines. Weaker |
| [KNOWLEDGE] | My background, not checked today |
| [INFERENCE] | Our conclusion |

**Be honest about this:** page access in this session is limited to a few hosts. Every direct page I tried outside GitHub failed (Siliconera, Giant Bomb, skullgirls.com, 4Gamer and one more), so I stopped trying. Fully read: 24 official Sakurai subtitle files (13 are cited here) and one open-source developer README. **All material on Skullgirls, Rivals, Capcom, Arc System Works, NetherRealm, Tekken and Riot is EXTRACT,** except four talks that the audit of 25 December read as transcripts: Skullgirls animation, Guilty Gear Xrd art, fighting game approachability (Iron Galaxy) and matchup balance (PlayStation All-Stars). I have not watched any GDC talk. The marks are links: in a rendered view click them, in the raw file the full URLs are listed at the end. A number that matters for a decision should be checked against its page first.

---

## 2. The order in which a character is built

### 2.1 What each studio says it does

| Studio | Order | Mark |
|---|---|---|
| **Skullgirls** | Concept art for moves, rough animation, **into the game**, designer finds the frames each move needs, in-betweens by contractors, clean-up and colour, check by the leads | [EXTRACT: slides][sg-slides], [EXTRACT: lead animator interview][sg-mariel], [EXTRACT: forum summary][sg-steam] (weakest of the three) |
| The slide version | **"Rough > Implement > Finish > Implement"**. In the talk: rough on general frame counts, designer makes it playable with hitboxes, back to the animator with notes, finish, clean-up, into the game again | [READ: talk transcript][sg-talk], [EXTRACT: slides][sg-slides] |
| **Rivals 2** (guide for outside creators) | Simple block-in for the big shapes, whole character with "gameplay" quality animation, temporary effects and sound, **playable as fast as possible**, then a second pass to final quality, then polish | [EXTRACT: style guide][rv-style], [EXTRACT: overview][rv-guide] |
| **Riot, 2XKO** | "DNA" talk between design, story and art; a **paper kit** (text or video of each move, game plan, references for effects, sound and animation); prototype and many tests; costume concepts; model, animation, effects; late balance pass | [EXTRACT: Riot][rt-balance], [EXTRACT: ESI][rt-esi] |
| **Arc System Works, Strive** | Director's settings and rough designs, 2D illustration and 3D model, battle concept, spec documents for certain actions, then motion checks **only by playing the game** | [EXTRACT: Tech-Gaming][as-tech] |
| **Arc System Works, DBFZ** | Draw it, workshop it, get the direction approved, then animate | [EXTRACT: translated Famitsu interview][as-dbfz] |
| **Capcom, SFV** | Decide the move type and its properties **before** motion capture | [EXTRACT: forum record of a Nakayama talk][cp-artsfv] |
| **Smash** | Written animation list with length and attack frame; photos of a posed figure for key poses; 70 to 80 pages per average fighter; then animators fill the gaps | [READ: SUB 014][s014] |
| **Brawlhalla** | Concept fixes the silhouette, design does weapons and signature attacks, then animation, effects, audio, UI and lore | [EXTRACT: IDC Games][bh-idc] |

### 2.2 What they agree on

1. **Idea:** one job in the roster, one game plan.
2. **Moves on paper, with frame numbers.**
3. **Rough version in the game:** ugly, right timing, temporary effects and sound.
4. **Play, change, play again.** Cheap to change here.
5. **Final art** for what survived.
6. **Final effects and sound** on locked timing.
7. **Tuning** against the rest of the cast, then bug hunting.

They differ on one thing: **when the model starts.** Arc and Riot start the model beside the design. The Skullgirls and Rivals material puts playing first. Both work if nobody *animates to final* before the move has been played. [INFERENCE]

---

## 3. Time and people per character

| Game | Time for one character | People | Mark |
|---|---|---|---|
| Street Fighter 6 | about 2 years, concept to implementation | Jamie alone had 2 main animators | [EXTRACT: Q&A][cp-2y], [EXTRACT][cp-hard] |
| Smash (2014) | often well over a year: model, animation, audio, balance | 30 people on average, up to 50, in one feedback session | [EXTRACT: Sakurai interview reprint][sm-year], [READ: SUB 114][s114] |
| King of Fighters XII/XIII (pixel art over 3D) | 16 to 17 months, 400-600 frames | one artist per character, says a 2013 forum thread on Mike Z's cost remarks | [EXTRACT: fan wiki][kof-wiki], [EXTRACT: forum][mz-cost] |
| Guilty Gear Xrd | about 2 months for model, texture and rig, then "another two months, I guess" for animation. The first ones took longer, later ones less | 3 or 4 modellers in all; one person does model, texture and rig of a fighter | [READ: talk transcript, questions at the end][as-talk] [CORRECTED: was second-hand] |
| Skullgirls add-on characters | about 3 months each | 2 lead animators making the roughs, plus contractors | [EXTRACT: interview][sg-mariel] |
| Skullgirls, fastest | Valentine: animated, cleaned up and implemented in about 4 weeks | "a whole team by that point" | [EXTRACT: Mike Z, forum][sg-start] |
| Rivals of Aether 1 | 3 months each; a skin 1.5 weeks | small core | [EXTRACT: Fornace][rv-f2p] |
| Injustice 1 | about 6 weeks each; choosing the roster took 3 to 4 months | not found | [EXTRACT: Wikipedia][nr-inj] |
| Killer Instinct, TJ Combo | 6 weeks for a trade-show build | started by 2 designers; 2 animators in week one | [EXTRACT: GameSpot][ki-tj] |
| 2XKO, Sett | **2 weeks** from brainstorm to playable model and kit, then more weeks | full group, whole working day | [EXTRACT: Riot][rt-sett] |

**Read this table with care.** "Two years" is calendar time with waiting and overlap, not two years of work. "Six weeks" is a sprint with tools and engine already there. [INFERENCE]

**How they still release often:** overlap.
- Smash Ultimate needed 3 years for its add-on fighters, almost as long as the main game [READ: SUB 160][s160]. That was 12 fighters [KNOWLEDGE], about one per 3 months. At over a year each, at least 4 were in progress at any time. [INFERENCE]
- Rivals 2 plans 4 characters for 2026. In January all four were already started, each at a different stage. [EXTRACT: recap][rv-2025]
- Killer Instinct: a programmer builds the next character's moves while designers polish the one about to ship. [EXTRACT: FIEA][ki-fiea]

### What one character cost: Skullgirls' Squigly

The clearest public budget we found. Goal: $150,000.

| Item | Amount |
|---|---|
| Staff, 8 people for 10 weeks | $48,000 |
| Animation and clean-up contractors | $30,000 |
| Testing (QA) | $20,000 |
| Console certification | $10,000 |
| Audio implementation | $5,000 |
| Voice | $4,000 |
| Hitbox contractors | $2,000 |
| Payment fees, printed rewards | the rest |

[EXTRACT: campaign page][sg-igg]. The studio said original characters cost $200,000 to $250,000. Squigly was about 30% done already, and pay was reduced. [EXTRACT][sg-engadget]

What it teaches [INFERENCE]:
- **Testing cost more than audio, voice and hitboxes together.** Plan it as a real job, not a leftover.
- **Hitboxes are cheap to place.** Deciding what they should be is the expensive part, and that sits in staff time.
- Drawing is the biggest outside cost. That is why roughs get tested first.

---

## 4. What they built first

| Game | First playable thing | Mark |
|---|---|---|
| **Smash 64** ("Dragon King") | 4 players, platforms, smash attacks, air jumps, shield, dash, five air attacks. **No specials, dodges or items.** Sakurai did design and art, Iwata the code, one more person the audio | [READ: SUB 027][s027] |
| **Skullgirls** | Teams of three Filias: one finished character fighting herself. About 2 years to that version. It was shown to publishers. Testers played from the first moment | [EXTRACT: forum][sg-start], [EXTRACT: FAQ][sg-faq] |
| **Rivals 2** | Almost a year with three people before anyone else joined | [EXTRACT: Palette Swap][rv-ps] |
| **Street Fighter 6** | A 92-page proposal that stayed almost intact. The Drive gauge goes back to a prototype from the planning stage | [EXTRACT][cp-92], [EXTRACT][cp-drive] |
| **Rising Thunder** | Online play designed in from day one | [EXTRACT: Killian][rt-kil] |
| **MultiVersus** | A pitch prototype, "Battle Bound" | [EXTRACT: fan wiki][mv-wiki], weak |
| **Nick All-Star Brawl** | Leftover files show a Slap City character used as the base template for the whole cast | [EXTRACT: TCRF][nk-tcrf], from data mining |
| **Scramble Heart City** (indie, 2026) | Three characters for the first prototype | [EXTRACT][in-shc] |
| **2XKO** | Shown in 2019 as a one-on-one game. Lukewarm reaction, back to the drawing board, became two-on-two | [EXTRACT][rt-early] |

**Lesson for us:** the first build answers one question: *is hitting the other player fun?* One fighter against a copy of itself answers it. A second, opposite fighter answers the next one: *does the matchup create decisions?*

---

## 5. What they regret

| Game | Regret | Who says so | For us |
|---|---|---|---|
| **Icons** | Revealed at EVO 2017 before it was ready. Later chased new funding instead of shrinking to a core team, "even if it was just three people". Weak computer players, plain stages | Co-founder [EXTRACT][ic-ds] | Show finished-looking slices. Good CPU and one great stage beat extra modes |
| **MultiVersus** | In September 2022, with the game already public, hitboxes were re-tied to the animations, a "foundational change". Then new netcode meant touching "every asset in the game" | Director [EXTRACT][mv-hit], [EXTRACT][mv-gs] | One source of truth for pose and hitbox from day one. Decide the online question now |
| **Street Fighter V** | "Underestimated" how popular single-player features are | Ono [EXTRACT][cp-sfv] | Playing alone against the CPU is a main feature |
| **Rivals 2** | Launched without tutorials and was criticised for it within a week. Fornace: they were on the wish list but needed the most new technology, and a tutorial is only one piece of helping people in | Fornace on X [EXTRACT][rv-x]. A "huge mistake" quote also circulates; the search could not show that it is his, so do not use it | Teach in the game, and plan it early |
| **Rivals 2** | Too many cosmetics in 2025 risked burning out the team; the company account hit $0 just before the first sales money arrived; another 8 people let go in January 2026 | Fornace [EXTRACT][rv-2025], [EXTRACT][rv-faq], [EXTRACT][rv-dash] | No live-service promises |
| **Skullgirls** | Shipped without move lists. Regretted not releasing the big patch sooner | Press and studio head [EXTRACT][sg-neo], [EXTRACT][sg-xbla] | A move list screen is part of the match, not an extra |
| **Kid Icarus** | Director told the planner, planner told the programmer, and the result was the opposite of what he wanted | Sakurai [READ: SUB 114][s114] | Same written brief to every agent, never passed along by retelling |
| **Smash Brawl** | Story mode was "almost like making another whole game", and needed a second set of movement values per fighter | Sakurai [READ: SUB 108][s108] | No second game mode that needs its own physics |
| **Smash 64 / Melee** | Every small number change took ten minutes to reach the game | Sakurai [READ: SUB 046][s046] | Reload move data while the game runs |
| **2XKO** | Years of work, then no agreement on strategy; "costs greatly outstrip" income; mainly tag fans stayed | Riot co-founder and Riot [EXTRACT][rt-merrill], [EXTRACT][rt-pcg] | Do not narrow the audience with the core format |
| **Strive (beta)** | The Burst gauge moved along with the health bar to save eye movement. Players had to search for it, and the team changed course | Ishiwatari [EXTRACT][as-back2] | HUD stays in one fixed place |
| **Schwarzerblitz** (one developer) | Never found the time to add online; early code decisions could not be undone later | Developer [READ: README][in-schw] | Get the simulation core right first |
| **Fantasy Strike** | Faces that move needed new rigs **and** changed models: one of the biggest technical hurdles of the project | Update notes [EXTRACT][fs-mar] | Decide the face system before building fighter two |

---

## 6. What they cut, and how

| Game | Cut | Why | Mark |
|---|---|---|---|
| Smash 64 | The robot adventure prototype, though promising | It needed two years; the fighter could be finished sooner | [READ: SUB 027][s027] |
| Smash 3DS / Wii U | Ice Climbers | Two bodies at once was too much for the 3DS; 60 frames per second was an absolute must | [READ: SUB 135][s135] |
| Smash Ultimate | Trophies | Cost of labour. Replaced by Spirits, which reuse existing art and fights | [READ: SUB 160][s160] |
| Smash Ultimate | A Brawl-style story | Too much to make for that many fighters | [READ: SUB 160][s160] |
| 2XKO, Lux | Several complex moves | Keep her friendly for beginners. She shipped months **earlier** than planned | [EXTRACT][rt-lux] |
| Rivals 1, Shovel Knight | Two earlier shop designs; the third stayed | Tried, did not fit | [EXTRACT][rv-sk] |
| Street Fighter V | Realistic art style | It made the game harder to read and play | [EXTRACT][cp-real] |
| Street Fighter 6, Jamie | First concept: an older Hong Kong cop | Not enough; became a young breakdancer | [EXTRACT][cp-jamie] |
| Them's Fightin' Herds | Remaining story chapters, already outlined | Publisher ended development in 2023 | [EXTRACT][tf-wiki] |

Good cuts happen **early, on paper or in the rough**, and remove complexity. Bad cuts happen **at the end** and remove what players were promised. [INFERENCE]

---

## 7. Fourteen findings and what we do

**F1. Prove the fight before the cast.**
*Studios:* Smash and Skullgirls started with a bare fight (section 4). *Why:* it answers the only question that can kill the project. *If skipped:* 2XKO changed its format after its public reveal. Riot's co-founder says Street Fighter 6 came out about eight years after 2XKO work began, and 2XKO was still not out [EXTRACT][rt-merrill]. *We do:* fighter 1 against a copy of itself on a grey stage with real knockback, freeze and sound. Then a grey fighter 2 of the opposite type. No final art for fighters 2 to 4 before that matchup works.

**F2. Several paper kits, one winner, best move first.**
*Studios:* Lux had several competing kits that were debated. Sett's team built his one famous move first, and that set the pattern for the rest. [EXTRACT][rt-lux] [EXTRACT][rt-sett] *Why:* paper is free, and the best move tells you who the fighter is. *If skipped:* Kan-Ra took "many months" of brainstorming [EXTRACT][ki-kanra]; Kimberly's idea existed early but the direction would not settle [EXTRACT][cp-hard]. *We do:* 2 or 3 one-page kits per fighter, written by separate agents. The lead picks one. The signature move is the first thing in the game.

**F3. Rough in the game, then finish.**
*Studios:* section 2. *Why:* finished drawings are the expensive part, and play changes them. *If skipped:* you polish moves that get thrown away. More frames can even be worse. Skullgirls' lead animator took a **super move** from 45 frames to 29 by deleting drawings, and a **weak punch** from 7 to 6. She calls both clearer or snappier, and says the super would still need some redrawing. [READ: talk transcript][sg-talk] [CORRECTED: this file said a punch went from 45 to 29] *We do:* three poses per move first (wind-up, contact, recovery), temporary spark and sound, played in the real camera. Labour is cheap for us, but **review and consistency are not**, so the rule still holds. [INFERENCE]

**F4. Frame numbers come first and come from design.**
*Studios:* in Rivals 2 the frame data in code sets the window an animation must fit [EXTRACT][rv-80]. Skullgirls has general lengths for weak, medium and hard moves, and a weak move is as short as 5 to 6 drawings [READ: talk transcript][sg-talk]. *Why:* feel lives in the timing. *If skipped:* beautiful moves that feel late. *We do:* start-up, active and recovery frames live in the move file. Animation reads them and never sets them. If a pose cannot work in 6 frames, the animator agent asks for a change, with a reason.

**F5. The hitbox follows the picture, and pictures respect the hitbox.**
*Studios:* Sakurai makes hitboxes a bit larger than the limb, but asks for the animation itself to be fixed when an attack does not pass through the centre line [READ: SUB 225][s225]. *If skipped:* MultiVersus rebuilt its system in public. *We do:* boxes attach to bones, are drawn in every review video, and a test fails if a box is active while its limb is far from it.

**F6. One small group per fighter, feedback to everyone at once.**
*Studios:* Riot uses about one person per craft in each group [EXTRACT][rt-balance]. Smash's fighter team mixes planners, programmers, modellers, artists, animators, effects and sound [READ: SUB 050][s050]. Sakurai has everyone hear the same feedback [READ: SUB 114][s114]. *Why:* fewer retellings. *If skipped:* the Kid Icarus problem. *We do:* one folder per fighter with one brief. Agents read the brief and the last review from the file, not from another agent's summary. Every review is written once and all crafts read all of it. More agents also need more managing: "ten people produce seven people's work" [READ: SUB 088][s088].

**F7. Overlap, one stage ahead.**
*Studios:* section 3. *Why:* crafts wait less. *If skipped:* idle people, or eight fighters all half done. *We do:* while fighter 1 gets final art, fighters 2 to 4 are in grey. Never more than one fighter in the same expensive stage without a finished example to copy.

**F8. One template and one skeleton for everybody.**
*Studios:* Rivals 2 keeps skeletons and rigs consistent across the cast and dropped heavy face rigs for a lighter setup [EXTRACT][rv-80]; Nick Brawl built its cast from one template [EXTRACT][nk-tcrf]. *Why:* tools, poses and tests work for all. *The danger:* sameness. Brawlhalla's shared weapon kits were criticised as repetitive (04). *We do:* same bone names, same action list, same file layout. **Never** the same idle, run, contact poses or proportions.

**F9. Readable first, beautiful second.**
*Studios:* Capcom secures how information reaches the player, then adds personality [EXTRACT][cp-eh17]. *If skipped:* SFV's realistic look had to be dropped. *We do:* the black-shape test at small size happens on the grey model, before colour. It fails the fighter, not just the picture.

**F10. Fun first, balance later, testers always.**
*Studios:* Fornace warns that early balance work makes designs timid [EXTRACT][rv-tips]. Skullgirls held weekly test sessions with strong local players [EXTRACT][sg-syk], and rebuilt Parasoul overnight when players at EVO 2011 did not warm to her [EXTRACT][sg-para]. Riot has an analysis person at every step and a balance pass near the end [EXTRACT][rt-balance]. Brawl had only four testers; Ultimate far more [READ: SUB 220][s220]. Smash sometimes ran computer matches all night to find bugs [READ: SUB 208][s208]. *We do:* do not nerf anything in the grey stage unless it stops play. Then thousands of CPU matches per matchup for bugs and extremes. **CPU matches find crashes and loops. They cannot judge fun.** [INFERENCE]

**F11. The things around the fight are part of the game.**
*Studios:* see SFV, Rivals 2, Icons and Skullgirls in section 5. *If skipped:* the first review sentence is about what is missing. *We do:* Stage 3 is not done without: a CPU at several levels, a move list per fighter, a short practice screen, clear controls for keyboard and gamepad.

**F12. Finish a complete, small game.**
*Studios:* 2XKO, MultiVersus, Icons, Them's Fightin' Herds and Skullgirls' first studio all ended or shrank when money ran out or a publisher or parent company stopped. *Why it matters here:* the brief is a finished match, not a service. *We do:* 4 fighters at final quality before fighter 5 exists. Side work slows the main work: two stage skins delayed new Rivals characters by a couple of weeks [EXTRACT][rv-2017].

**F13. Decide online on day one, even if the answer is no.**
*Studios:* Fornace says to connect rollback (online play that predicts and corrects) together with the first character [EXTRACT][rv-tips]. A solo engine maker spent a whole year learning it [EXTRACT][in-pfe]. *If skipped:* rebuild everything, as MultiVersus did. *We do:* **no online in this project**, it is not in the brief. But the simulation uses whole frames, no hidden randomness, and can save and restore its full state. That keeps the door open and pays now: exact bug replays and fast CPU test matches.

**F14. Label rough work, show finished slices.**
*Studios:* Icons' reveal; an indie developer advises marking prototype art clearly, or waiting [EXTRACT][in-matt]. *We do:* anything grey we show the client says "ROUGH: judge the feel, not the look" on screen.

---

## 8. The pipeline we should use

Letters A to H, to avoid mixing them up with gates G0 to G4 in 06 section 11.

**One conflict, resolved.** 06 says: prove the *look* with one key pose before writing move code. Studios say: prove the *play* first. These are two separate risks, so run them **side by side** for fighter 1: the art agent does the one-pose look test while the gameplay agent builds the grey fight. They meet at stage D. Neither waits, and no final animation starts before **both** pass. [INFERENCE]

| Stage | Owner | Output | Done when |
|---|---|---|---|
| **A. Paper kit** | Game design | 1 page: job in the cast, game plan, one weakness, signature move, full move list with frames. 2-3 versions, lead picks | No other fighter has the same job. The move file loads |
| **B. Grey fight** | Programming + design | Template body with this fighter's size, 3 poses per move, visible boxes, temporary spark and sound. Signature move first | Every move can hit. Full CPU match without errors. Lead writes "keep" or "change" for every move |
| **C. Look lock** | Art | Final proportions, silhouette, colours, one key pose in the real camera | Passes the black-shape test and stands beside the style guide. **Skeleton and proportions frozen** |
| **D. Rough animation** | Animation | All moves blocked on the locked body, using frame numbers from the file | Wind-ups differ by shape. Boxes sit on the limbs. The kit is still fun |
| **E. Final animation** | Animation | Holds, smears, follow-through, cloth and hair, faces | Review list in 07 section 8 passes for every move |
| **F. Effects and sound** | VFX, audio | Final sparks, trails, hits, voice, specials, ultimate | Timing taken from the move file. Fighter visible through every effect |
| **G. Interface** | UI | Portrait, icon, name, colours, move list page | Same data as the game, nothing typed twice |
| **H. Tune and test** | QA + design | CPU match tables, bug list, tuned numbers | No endless combo, no crash, no fighter outside the balance range in 03 section 11.11. Then an outside critic agent plays the part of a picky player |

**Going back is allowed and has a price tag.**
- A number change (damage, knockback): any time, no art needed.
- A frame change after E: animation must look again at that move.
- A size, skeleton or silhouette change after C: goes to the lead, because it breaks everything after it.

**Order for the whole project** [INFERENCE]
1. Shared template, move file format, hot reload, box display, slow motion and frame-by-frame view, match recorder.
2. Fighter 1: B and C side by side. Then a grey opposite (heavy against fast).
3. Fighter 1 to H on one finished stage. This is Stage 2 of the brief, and it becomes the quality example.
4. Fighters 2 to 4 through A and B **together**, all four playing each other in grey. Cut and swap moves here.
5. Fighters 2 to 4 through C to H, overlapping by one stage.
6. Menus, CPU levels, move list, practice screen. Built in grey during step 4, finished here.
7. Outside critique, then a full second pass.

**Cut list, if we must shrink. Cut from the top:**
1. Extra stages beyond two
2. Extra palettes
3. Victory variations
4. Stage hazards
5. Voices beyond grunts and names
6. A fourth *complex* mechanic (swap it for a simpler one)

**Never cut:** hit feedback, CPU opponent, move list, readable HUD, 60 frames per second.

### Who hands what to whom

| From | To | What | Done when |
|---|---|---|---|
| Director | Game design | Fighter brief: one or two words, theme, job | Design can say what the fighter is bad at |
| Game design | Programming | Move file with frames, damage, knockback, box plan | File passes the format check and loads |
| Game design | Animation | Move list: purpose, frames, one sentence per key pose, reference sketch | Animator can draw 3 poses without asking |
| Programming | Animation | Grey build, box display, frame-by-frame viewer | Animator can replay any move and see its boxes |
| Art | Animation | Locked body, skeleton, attach points, face set | Skeleton passes the template check, proportions signed off |
| Animation | Game design | Rough moves in the game, list of moves that cannot fit their frames | Design answers each with "change" or "keep" |
| Animation | VFX, audio | Locked contact frame, contact point, trail path, follow-through length | Times in the move file no longer change |
| VFX, audio | Programming | Effect and sound files with IDs, size, length, loudness class | Every ID in the move file resolves |
| Game design | UI | Names, one-line move descriptions, fighter colours | Move list screen builds from the data |
| Everyone | QA | Build, change list, what to look at | QA knows version and expected behaviour |
| QA | Owner of the craft | One ticket: steps, version, seed or replay, severity | Owner can reproduce it. Closed only after QA repeats the test |

Smash routes bugs the same way: art bugs to artists, animation bugs to animators, not all to programmers. [READ: SUB 208][s208]

---

## 9. Short notes per game

- **Skullgirls.** Total budget reported as $1.7 million by one source and just under $2 million by another [EXTRACT][sg-engadget]. Eight characters at launch. About 1,300 drawings per fighter (07 section 2.1). Mike Z changed things daily, sometimes hourly, from player feedback, but made the final decisions himself [EXTRACT][sg-syk].
- **Rivals of Aether.** Movesets first, characters around them [EXTRACT][rv-back]. Armour was the hard part of Shovel Knight, because stiff things look wrong in smooth pixel animation [EXTRACT][rv-sk]. Studio peaked at about 30 [EXTRACT][rv-ps]. Work board: Backlog, In Progress, For Review, Approved [EXTRACT][rv-80].
- **Guilty Gear, DBFZ.** Team size for Xrd: 25 according to a fan wiki, while Ishiwatari said the number is hard to define [EXTRACT][as-fan] [EXTRACT][as-sil]. DBFZ spent far more time than planned on its first character, Goku, between looks and feel [EXTRACT][as-dbfz]. **Expect the same for our fighter 1.**
- **Street Fighter 4.** Aim: Street Fighter II's feel in 3D, play kept on a flat plane [EXTRACT][cp-sf4]. No postmortem found.
- **Killer Instinct.** When the studio changed, about 10 people spent a week at the old one learning the engine [EXTRACT][ki-sil]. TJ Combo proves that a sprint works when engine, tools and roster rules exist.
- **NetherRealm.** The 1992 Mortal Kombat: 4 people, 8 months [EXTRACT][nr-boon]. No current animation pipeline found.
- **Tekken.** Harada: a new fighting game cannot be made for 1 billion yen, and one stage costs about 20 million yen [EXTRACT][tk-10m]. Tekken 8 cost two to three times Tekken 7 [EXTRACT][tk-8]. **One superb stage is a realistic goal; six are not.**
- **Smash.** Core team for Brawl came from people who loved Melee; over 100 at the end [READ: SUB 132][s132]. Ultimate's proposal: over 200 pages, plus 70 to 100 changes listed per returning fighter [READ: SUB 160][s160].
- **MultiVersus.** After the rebuild, "all of the characters are different now, because the core combat engine is different" [EXTRACT][mv-gs]. Servers closed 30 May 2025.
- **Icons.** About 30 people, 5 left after October 2018 [EXTRACT][ic-gd].
- **Fighting games and newcomers** (Noah Sasso, Iron Galaxy, Killer Instinct; GDC 2019). Good training modes need self-direction, so they mostly help people who already care, and players drop out of tutorials fast. A menu that says "you must study" may be worse than no tutorial. Killer Instinct sends players off to real matches after four lessons. Put appeal first: people work at a game they want to play. Smash's shared inputs mean nobody learns new ones per fighter. [READ: talk transcript, about half][ig-talk] **For us:** a move list and one short practice screen are enough. Spend the rest on making people want the fighter.
- **PlayStation All-Stars** (Alex Jaffe, data on the game's balance). One fighter, Sackboy, reached over 40% of picks at high skill within three weeks. His average matchup did not show it, the whole matchup grid did. Method in 13.6.2. [READ: talk transcript][ps-talk]
- **Brawlhalla.** 21 people in 2018 [EXTRACT][bh-21]. Design worry for a fast fighter: a fair move on a slow body becomes dangerous on a quick one [EXTRACT][bh-idc]. Test every move at its owner's real speed.
- **Nick All-Star Brawl.** Too big for the small studio alone, so a second studio joined [EXTRACT][nk-xbox].
- **Fantasy Strike.** Free-to-play means building the game and then a second expensive project of things to sell [EXTRACT][fs-f2p].
- **Them's Fightin' Herds.** Began as a fan game, stopped by the rights holder, restarted with new characters but the same play basics. Planned 18 months; version 1.0 came in 2020 [EXTRACT][tf-igg] [EXTRACT][tf-wiki]. **Original designs from day one. This matters for our alien with jetpack and blaster.**
- **2XKO.** Half the team, about 80 people, cut less than three weeks after the console launch; active development ends December 2026 [EXTRACT][rt-wiki] [EXTRACT][rt-pcg].

---

## 10. Doubts and contradictions

- **"Well over a year of model, animation, audio and balance"** appears online as a Street Fighter 6 quote. It is from a 2014 Sakurai interview. We credit Sakurai.
- **Street Fighter 6:** 2 years, or 1.5 to 2 years, depending on the report.
- **2XKO layoffs:** about 80 or about 82. Total team size only "roughly half" is safe.
- **Rivals 2 layoffs:** one search summary said late 2025, the news report says January 2026. We use the report.
- **Skullgirls' first playable, 2 years:** partly a forum paraphrase.
- **SFV before motion capture:** from a forum post about the talk, not the talk.
- Studio stories told after the fact are tidier than the work was. Riot and Capcom posts are also marketing.

## 11. Gaps

- Not found: people and hours per craft for one character at NetherRealm, Tekken or Capcom; a Brawlhalla or Street Fighter 4 postmortem; a public record of any studio building fighters with AI agents. **Our pipeline in section 8 is therefore untested.**
- Read since, as transcripts: Cartwright's and Motomura's GDC talks [CORRECTED].
- Not opened, worth reading first if the user allows the hosts: `fornace.medium.com` (10 tips, recaps), `rivals2.com` (creator guide), `2xko.riotgames.com` (Sett, Lux, balance), `www.dualshockers.com` (Icons), `www.gamespot.com` (TJ Combo), `softwareengineeringdaily.com` (Fornace transcript, Dec 2025), `iwataasks.nintendo.com`.
- Nobody in this container can feel the game in real time. Stage B needs a human for ten minutes. It is the cheapest and most valuable test we can ask the client for, and work does not have to wait for it.

## 12. Sources

The full list of link targets follows in the raw file. `s014` to `s225` and `in-schw` were read in full (official English subtitles captured by text recognition, so rare typing errors). All others are EXTRACT.

[s014]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/014-assigning-animations.md
[s027]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/027-super-smash-bros.md
[s046]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/046-making-your-game-easy-to-tune.md
[s050]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/050-jobs-in-game-development.md
[s088]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/088-ten-people-can-produce-seven-peoples-work.md
[s108]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/108-super-smash-bros-brawl.md
[s114]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/114-explain-ideas-to-everyone-at-once.md
[s132]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/132-the-team-behind-super-smash-bros-brawl.md
[s135]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/135-super-smash-bros-for-3ds-wii-u.md
[s160]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/160-super-smash-bros-ultimate.md
[s208]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/208-bug-testing-systems.md
[s220]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/220-play-testing-keeps-going.md
[s225]: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/225-always-keep-attack-collision-in-mind.md
[in-schw]: https://raw.githubusercontent.com/AndreaJens/SchwarzerblitzEngine/master/README.md
[sg-talk]: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/Mw0h9WmBlsw.txt
[as-talk]: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/yhGjCzxJV3E.txt
[ig-talk]: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/TivpMwuGzeM.txt
[ps-talk]: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/miu3ldl-nY4.txt
[sg-slides]: https://media.gdcvault.com/gdcchina14/presentations/833784_MarielCartwright_PowerfulAndEffective_EN.pdf
[sg-mariel]: http://shoryuken.com/2013/10/09/interview-with-mariel-cartwright-skullgirls-lead-animator/
[sg-steam]: https://steamcommunity.com/app/245170/discussions/0/792924952254858057/
[sg-start]: https://skullheart.com/threads/how-did-sg-get-its-start.8559/
[sg-faq]: https://skullheart.com/threads/skullgirls-beginner-faq-compilation.3534/
[sg-igg]: https://www.indiegogo.com/en/projects/labzerogames/keep-skullgirls-growing
[sg-engadget]: https://www.engadget.com/2013/02/25/skullgirls-character-crowdfunding-breakdown-what-that-150k-is/
[sg-neo]: https://www.neoseeker.com/news/18804-skullgirls-move-list-training-mode-inputs-not-included-in-game/
[sg-xbla]: https://xblafans.com/sticks-and-stones-couldnt-break-skullgirls-bones-61880.html
[sg-syk]: http://shoryuken.com/2012/04/09/skullgirls-mike-z-talks-history-development-and-gameplay-philosophy/
[sg-para]: https://www.eventhubs.com/news/2013/mar/09/skullgirls-parasoul-was-completely-reimplemented-based-feedback-evo-2011/
[mz-cost]: https://archive.supercombo.gg/t/mike-z-on-the-cost-of-making-fighting-games/159364
[kof-wiki]: https://snk.fandom.com/wiki/2D_Dot_Graphics
[rv-style]: https://rivals2.com/workshop/knowledge-base/character-creation/character-creation-styleguide/
[rv-guide]: https://rivals2.com/workshop/knowledge-base/character-creation/character-creation-overview/
[rv-80]: https://80.lv/articles/creating-a-sequel-to-indie-fighting-rivals-of-aether-in-unreal-engine
[rv-ps]: https://paletteswap.site/true-colors/rivals-of-aether-2-interview-offbrand-games-new-characters-ten-year-plan/
[rv-2025]: https://fornace.medium.com/aether-studios-2025-recap-and-2026-preview-64bb2d17f3bb
[rv-2017]: https://fornace.medium.com/rivals-of-aether-2017-developer-recap-2018-developer-preview-53c57417b51
[rv-f2p]: https://fornace.medium.com/why-isnt-rivals-of-aether-free-to-play-1ca2750831db
[rv-tips]: https://fornace.medium.com/dan-fornaces-10-tips-for-making-a-fighting-game-e2c982da2396
[rv-faq]: https://x.com/danfornace/status/1875282460939796549
[rv-x]: https://x.com/danfornace/status/1851530343998009753
[rv-dash]: https://dashfight.com/news/aether-studios-layoffs-affect-concept-artist-who-helped-define-rivals-8679
[rv-sk]: https://rivalsofaether.com/from-hero-to-rival-the-development-of-shovel-knight-as-a-rivals-of-aether-character/
[rv-back]: https://www.gamedeveloper.com/design/a-i-super-smash-bros-i--inspired-design-designed-backwards
[as-tech]: https://www.tech-gaming.com/qa-arc-system-works/
[as-dbfz]: https://www.dbzgames.org/news/dragon-ball-fighterz-arcsys-director-and-game-producer-talk-about-technical-aspects/
[as-gaf]: https://www.neogaf.com/threads/guilty-gear-xrds-artstyle-gdc-talk.1026430/
[as-back2]: https://www.gematsu.com/2020/07/guilty-gear-strive-developers-backyard-volume-two
[as-fan]: https://guiltygear.fandom.com/wiki/Guilty_Gear_Xrd_-Sign-
[as-sil]: https://www.siliconera.com/discussing-guilty-gear-xrd-signs-tech-daisuke-ishiwatari/
[cp-2y]: https://www.eventhubs.com/news/2023/may/14/capcom-sf6-characters-concept-implementation/
[cp-jamie]: https://www.eventhubs.com/news/2023/may/15/street-fighter-jamie-jackie-chan/
[cp-hard]: https://www.eventhubs.com/news/2023/may/19/hardest-character-design-sf6/
[cp-92]: https://www.eventhubs.com/news/2022/jun/18/capcom-development-sf6-reveals-cycle/
[cp-drive]: https://www.eventhubs.com/news/2024/jun/06/sf6-director-drive-system-expression/
[cp-artsfv]: https://www.resetera.com/threads/the-art-of-street-fighter-v.20955/
[cp-eh17]: https://www.eventhubs.com/news/2017/jun/10/overexaggerated-features-silhouettes-capcom-explains-their-creative-choices-art-street-fighter/
[cp-real]: https://www.eventhubs.com/news/2020/nov/23/streetfighter6-graphics-realistic-visuals/
[cp-sfv]: https://wegotthiscovered.com/gaming/capcom-producer-yoshinori-ono-reflects-on-street-fighter-v-launch-woes/
[cp-sf4]: https://www.engadget.com/2008-01-03-street-fighter-iv-the-reason-for-3d.html
[sm-year]: https://mynintendonews.com/2014/10/01/sakurai-says-the-process-of-creating-smash-bros-character-takes-over-a-year/
[nr-inj]: https://en.wikipedia.org/wiki/Injustice:_Gods_Among_Us
[nr-boon]: https://www.eventhubs.com/news/2025/feb/01/ed-boon-interview-mortal-kombat/
[tk-10m]: https://www.eventhubs.com/news/2021/mar/25/fighting-game-develop-problems/
[tk-8]: https://wccftech.com/tekken-8-cost-three-times-tekken-7/
[ki-tj]: https://www.gamespot.com/articles/tj-combo-the-killer-instinct-fighter-created-in-re/1100-6420960/
[ki-kanra]: https://www.shacknews.com/article/87270/killer-instinct-lead-combat-designer-discusses-kan-ra
[ki-fiea]: https://fiea.ucf.edu/news/killer-experience/
[ki-sil]: https://www.siliconera.com/iron-galaxy-take-development-killer-instinct/
[mv-hit]: https://x.com/Tony_Huynh/status/1567891949436416003
[mv-gs]: https://www.gamespot.com/articles/multiversus-looks-to-return-with-a-bang-after-risky-hiatus/1100-6523676/
[mv-wiki]: https://multiversus.wiki.gg/wiki/Scrapped_Content
[ic-ds]: https://www.dualshockers.com/icons-combat-arena-post-mortem-definitive-edition/
[ic-gd]: https://www.gamedeveloper.com/business/-i-icons-i-dev-wavedash-games-lays-off-majority-of-staff
[bh-idc]: https://idcgames.com/en/brawlhalla/news/from-cosmic-pet-to-playable-fighter-as-brawlhalla-reveals-how-a-legend-is-made-2026-10-02-08-55-14008
[bh-21]: https://worthplaying.com/article/2018/3/2/news/107520-ubisoft-acquires-brawlhalla-developer-blue-mammoth-games/
[nk-tcrf]: https://tcrf.net/Nickelodeon_All-Star_Brawl
[nk-xbox]: https://news.xbox.com/en-us/2021/10/01/nickelodeon-all-star-brawl-is-passion-project-platform-fighter/
[fs-mar]: https://www.fantasystrike.com/blog/2018/game-update-march-2018
[fs-f2p]: https://www.sirlin.net/posts/fantasy-strike-is-free-to-play
[tf-wiki]: https://en.wikipedia.org/wiki/Them's_Fightin'_Herds
[tf-igg]: https://www.indiegogo.com/en/projects/mane6/them-s-fightin-herds
[rt-balance]: https://2xko.riotgames.com/en-us/news/dev/2xko-live-balance-philosophy/
[rt-esi]: https://esportsinsider.com/2025/09/riot-games-reveals-champion-design-process-for-2xko
[rt-sett]: https://2xko.riotgames.com/en-us/news/announcements/2xkos-final-round-sett-from-the-top-rope/
[rt-lux]: https://riftdaily.com/2xko-lux-development/
[rt-early]: https://www.eventhubs.com/news/2025/aug/13/2xko-revealed-too-early-question/
[rt-merrill]: https://www.invenglobal.com/articles/26732/riot-games-co-founder-marc-merrill-explains-2xko-cancellation
[rt-pcg]: https://www.pcgamer.com/uk/games/fighting/riot-is-ending-development-of-its-2xko-fighting-game/
[rt-wiki]: https://en.wikipedia.org/wiki/2XKO
[rt-kil]: https://www.gamasutra.com/view/news/253388/Seth_Killians_3_principles_for_bringing_fighting_games_online.php
[in-shc]: https://supercombo.gg/2026/05/14/scramble-heart-city-the-making-of/
[in-pfe]: https://medium.com/@yosispring/what-i-learned-from-7-years-of-making-platform-fighter-engine-c7a7b6cd4d15
[in-matt]: https://blog.mattrifiedgames.com/2023/09/the-many-uphill-battles-of-indie.html
