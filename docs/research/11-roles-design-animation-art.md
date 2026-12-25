# 11. Who does what, part 1: direction, design, characters, animation, stages, light

Checked 2026-12-25. Part 2 (effects, sound, UI, programming, testing) is a separate file. How Sakurai runs a production day by day, with ready templates for specs, reviews and feedback, is in file 08. Numbers for combat, colour and animation are in files 03, 05 and 07 and are not repeated here.

## 0. How far to trust this

| Mark | Meaning |
|---|---|
| **[READ: SAK nnn, mm:ss]** | I opened the English subtitle transcript of Sakurai's episode nnn. Files: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/ (exact file names in section 8). The text was read off the video by software, so a word can be wrong. |
| **[READ: url]** | I opened that page |
| **[EXTRACT: url]** | Search result text only. Direct access to studio sites was blocked in this session. The extracts are short quotes plus a summary made by the search tool, so read them as "the page says roughly this". |
| [KNOWLEDGE] | My background knowledge, not checked |
| [INFERENCE] | My conclusion for our project |

The strongest evidence is Sakurai (first-hand, read in full). Job adverts are good evidence for *who owns what*, weak evidence for how it goes in practice. Many adverts are old or closed.

---

## 1. The short version

1. **A fighter is built by a small mixed group, not passed down a line of departments.** Smash has a "fighter team" with planners, programmers, modellers, artists, animators, effect and sound designers in it [READ: SAK 050, 06:04]. 2XKO calls it a pod [EXTRACT: https://2xko.riotgames.com/en-us/news/dev/2xko-live-balance-philosophy/].
2. **Moves come before looks.** Rivals of Aether designs mechanics first, then a character to fit them [EXTRACT: https://gameverse.com/2015/12/01/dan-fornace-talks-rivals-of-aether/].
3. **Rough animation goes into the game before anyone cleans it up.** Skullgirls, Platinum and 2XKO all do this (section 2). It is the most repeated practice I found.
4. **Four numbers and poses start every attack:** standby pose, attack pose, first hit frame, total frames until cancel [READ: SAK 036, 02:26]. The animator gets this as a contract, not as a suggestion.
5. **There is a moment when the moves stop changing.** 2XKO calls it "kit lock". Animation and effects can then work without expecting big changes [EXTRACT: https://2xko.riotgames.com/en-us/news/announcements/2xkos-final-round-sett-from-the-top-rope/].
6. **The director shows, he does not describe.** A 5 to 10 minute paint-over beats a paragraph [READ: SAK 090, 01:32].
7. **Everyone who works on a fighter hears the same feedback at the same time.** Passing it on through one person once gave "the polar opposite" of what was wanted [READ: SAK 114, 00:13].
8. **Stage and light serve the fighter.** A Strive stage artist: "one of the biggest things is not to interfere with them" [EXTRACT: https://www.dexerto.com/gaming/guilty-gear-strive-artists-explain-biggest-challenges-bringing-fighting-games-to-life-2839342/].
9. **For us:** one agent owns one fighter from model to moves, the roles below are *hats and checklists* it puts on in order, and **a different agent checks each gate**. [INFERENCE] Reason in section 6.

---

## 2. How five teams order the work

| Team | Order | Source |
|---|---|---|
| **Smash** | Director's idea, then spec sheets by a planner, then code, then back to the planner who tunes the numbers to the very end. Animation runs beside it from an animation list plus photos of posed figures, about 70 to 80 pages per fighter | [READ: SAK 068, 00:56] [READ: SAK 014, 00:43 and 02:59] |
| **Skullgirls** | Artists collect 150 to 250 attack ideas. The designer picks. Key poses are drawn. The designer puts them **in the game** to find timing and feel. **Only then** is the frame count set. Clean-up last | [EXTRACT: https://www.psu.com/news/skullgirls-net-code-is-pretty-awesome/] |
| Same team, lead animator's talk | Rough on general frame counts, the designer makes it playable with hitboxes, back with notes, finish, clean-up adds colour and line, implement again. "Our designer says, we need this. Our animator says, I'd like it to look like this." Too much motion on the way back to idle forced the designer to split it into its own state that can be interrupted | [READ: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/Mw0h9WmBlsw.txt] [CORRECTED: was extract] |
| **2XKO** | "DNA": design, story and art agree what the character should be. "Paper kit": each move in text or video, the game plan, references for animation, effects and sound. Concept art built around the moves. Prototype. Kit lock. Production. Final tuning pass with the balance designer, using only levers that need no animator or engineer | [EXTRACT: https://2xko.riotgames.com/en-us/news/announcements/lux-sparks-joy-in-patch-131/] [EXTRACT: https://esportsinsider.com/2025/09/riot-games-reveals-champion-design-process-for-2xko] [EXTRACT: live balance link above] |
| **NieR: Automata** (Platinum) | Animator makes the attack, designer tests it in the game and asks for exact timing changes, animator makes a new version. A tool sets when each move can be cancelled | [EXTRACT: https://www.gamedeveloper.com/design/how-platinum-designed-and-tuned-i-nier-automata-i-to-feel-good] |
| **Rivals 2** | Four fighters a year, all four in work at once but at different stages, because people have different skills. Sprites of the first game served as pose references for the 3D fighters. For faces they moved from blend shapes to masks per material, so artists could adjust features more easily | [EXTRACT: https://fornace.medium.com/aether-studios-2025-recap-and-2026-preview-64bb2d17f3bb] [EXTRACT: https://80.lv/articles/creating-a-sequel-to-indie-fighting-rivals-of-aether-in-unreal-engine] |

**How long one fighter takes, for scale**

| Game | Time and cost | Source |
|---|---|---|
| Skullgirls (2011) | "two to three months generously", several at once | [EXTRACT: http://animediet.net/conventions/anime-expo-2011-skull-girls-interview] |
| Skullgirls, Squigly (2013) | $150,000: 8 staff for 10 weeks $48,000, animation and clean-up contractors $30,000, testing $20,000, rewards $20,500, fees $10,500, certification $10,000, sound set-up $5,000, voices $4,000, hitboxes $2,000. She was about 30% done already | [EXTRACT: https://www.engadget.com/2013-02-25-skullgirls-character-crowdfunding-breakdown-what-that-150k-is.html] [EXTRACT: https://www.siliconera.com/skullgirls-characters-cost-250k-each-to-create-heres-why-squigly-is-cheaper/] [EXTRACT: https://www.mtv.com/news/vdih07/meet-squigly-the-surprisingly-expensive-and-crowdfunded-new-skullgirls-character] |
| 2XKO, Sett (2026) | Playable rough model and moves **within two weeks**, about eight months in all | [EXTRACT: Sett link above] [EXTRACT: https://gameluster.com/2xko-sett-pod-final-champion/] |
| Street Fighter 6 | One and a half to two years | [EXTRACT: https://www.eventhubs.com/news/2024/jun/15/sf6-plans-m-bison-base/] |

What to take from it: **after staff, drawing the animation is the biggest cost. Hitboxes are cheap.** So protect animation from rework and change hitboxes freely. Playable came after 2 weeks of about 35, so the rough stage is short. [INFERENCE] (2XKO's active development ends this month [EXTRACT: GameLuster link]. Copy its method, not its size.)

---

## 3. The baton pass

```
Director: one-line promise ("DNA")
   |
Combat designer: paper kit + animation list + move numbers
   |                         \
Concept: 3 silhouettes -> 1   \  grey-box rig, placeholder poses
   |                           \ |
Modeller: rough model --------> Rigger: bones, stretch test
                                 |
                       Animator: key poses only
                                 |
                  IN THE GAME: designer plays, corrects numbers
                                 |
                    ===== MOVE LOCK (per move) =====
                                 |
        final model + paint | final poses | effects and sound (part 2)
                                 |
           on every stage, under every light, beside every fighter
                                 |
              numbers-only tuning until the end
```

Producer runs beside all of it. Stage and lighting run as their own line and meet the fighters at the "every stage" step.

---

## 4. The roles

Each table says what a studio does. The last row is what we do.

### 4.1 Director (also art director in our team)

| | |
|---|---|
| **Owns** | The idea, the direction and nearly every final decision. One person, because split opinions give unclear goals [READ: SAK 234, 00:53 and 01:20]. Also cutting: "a director not only creates, but is also responsible for trimming" [READ: SAK 258, 01:11] |
| **Receives** | Work for approval, honest status, questions |
| **Hands over** | The concept in one line. Image boards: few, made by one strong artist, copied by all [READ: SAK 130, 00:47 and 01:08]. Paint-overs. Fast answers: "it's best to think that 'later' is too late!" [READ: SAK 191, 02:06] |
| **Checks before handing over** | Is it clear what is fun about this before production starts? A project should not move forward until that is in clear sight [READ: SAK 187, 01:35] |
| **Goes wrong at the seam** | (a) Tells one person, who tells the next: result reversed [READ: SAK 114]. (b) Decides on wrong information because someone hid a problem until the deadline [READ: SAK 258, 01:33]. (c) Endless rounds: a broken wall in one Smash stage took several. If it still is not right, he accepts it and moves on, "surprisingly often" [READ: SAK 224, 02:59] |
| **If skipped** | Eight good fighters from eight different games |
| **We do** | The lead agent is director and art director. Feedback is a **picture or a changed number**, never only words. All feedback goes into one review log per fighter that every agent reads first. **Three rounds per asset, then ship, cut or restart**, and write down which (same rule as file 08, 6.4). The user is asked only at the Stage 1 and Stage 2 approvals and for feel, sound and taste nobody here can judge. [INFERENCE] |

### 4.2 Producer

| | |
|---|---|
| **Owns** | Money, staffing, schedule, marketing and the view across projects [READ: SAK 234, 01:20 and 03:03]. Sakurai says a cost-against-quality battle is slower than a director who cuts by himself [READ: SAK 258, 00:50] |
| **Receives** | Scope from the director, estimates and status from everybody |
| **Hands over** | A task board. Every step for one character is a ticket (spec, model and rig, animation, code, effects, sound, balance) with one owner, a status and a date [READ: SAK 094, 00:47 to 01:52]. Rivals 2 uses Backlog, In Progress, For Review, Approved [EXTRACT: https://80.lv/articles/creating-a-sequel-to-indie-fighting-rivals-of-aether-in-unreal-engine , shown by one of three searches]. Riot's advert: keep the backlog clean, remove roadblocks [EXTRACT: https://gamejobs.co/Producer-II-Outsourcing-Project-L-at-Riot-Games] |
| **Checks** | Does each ticket have one owner and a test for "done"? Who is waiting for whom? |
| **Goes wrong** | Tasks lined up so tightly that the next person starts on unfinished work [READ: SAK 094, 01:31]. Counting ten people as ten: they do about seven people's work, the rest is keeping each other informed [READ: SAK 088, 00:04] |
| **If skipped** | Nobody notices the late thing until the end |
| **We do** | The lead wears this hat too, but in a separate file, so that "is it good" and "is it on time" are asked separately. Three budgets: render time (software rendering uses all 4 cores, so agents take turns, file 06), agent context, and **the user's attention, which is the scarcest**. Cut order is agreed in advance: alternate colours, then extra stages, then extra idle gestures. Never hit reactions, KO or sound. [INFERENCE] |

### 4.3 Combat designer (Japanese studios: battle planner)

| | |
|---|---|
| **Owns** | Capcom's advert: game systems, character planning, modes, spec writing, **making and entering the game data**, balance. Knowledge of fighting game frames is required [EXTRACT: https://doda.jp/DodaFront/View/JobSearchDetail/j_jid__3014024400/]. NetherRealm asks a combat designer to build characters and moves in the game, keep the documents and tune, with scripting skill [EXTRACT: https://careers.wbd.com/global/en/job/R000106740/Senior-Designer-Combat] |
| **Receives** | The promise from the director; key poses from the animator |
| **Hands over** | Paper kit. Animation list: every move, its length, the hit frame, "loop" where it loops [READ: SAK 014, 00:43]. Move data. Hitboxes. Values that may be tuned are written **in brackets, in plain words**, so the programmer makes them settings: "start at [special start speed: O]" [READ: SAK 068, 02:34] |
| **Checks** | Does it work as a grey box? Does each move do a job no other move does (move sheet, file 01)? Are all numbers in data, none in code [READ: SAK 046, 00:32]? |
| **Goes wrong** | Changing a move's timing after the final animation is done. Hitbox keeps hitting after the picture has stopped: he asked for a shorter hitbox on Pyra's forward air [READ: SAK 165, 03:43]. Attack looks like it hits but does not: both hitbox **and** animation get fixed [READ: SAK 165, 03:27] |
| **If skipped** | Pretty moves that all do the same thing |
| **We do** | The designer hat comes first for every fighter. It delivers the card, the list and the numbers in `moves.json` (shape in file 03, 11.12). After move lock, balance may use only damage, knockback, hitbox size and timing, freeze, landing lag and cancel frame. Changing the **first hit frame by more than 2** re-opens the animation ticket. [INFERENCE] |

### 4.4 Concept artist / character designer

| | |
|---|---|
| **Owns** | Silhouette, shapes, costume, colours, materials, personality |
| **Receives** | Promise, move list, size class. 2XKO example: a fast fighter gets loose pieces that fly out behind the dash, a heavy one gets a strong centre that grounds it [EXTRACT: https://www.eventhubs.com/news/2025/sep/11/2xko-league-legends-character-choices/] |
| **Hands over** | More than a beauty shot. For the heavy tentacle fighter Illaoi, artists drew her **in action poses** for the animators, who then tested size and proportions with an early model [EXTRACT: https://www.gamedeveloper.com/production/riot-fighting-game-project-l-details]. General art-studio advice adds: front, side, back and three-quarter at one height, flat colour swatches, material notes, which parts move or come off [EXTRACT: https://www.creatuneagency.com/en/blog/character-turnaround-model-sheet/ , a vendor blog] |
| **Checks** | Solid black: readable and not like any other fighter [READ: SAK 243, 01:38]. Same style as the others: Smash lowers the loudest colours, adds detail to cartoon characters and removes it from realistic ones, and adjusts proportions [READ: SAK 138, 01:04 to 01:51]. Works **mirrored**: when a fighter turns, the picture may be flipped so the face stays visible, but then a right-hand punch becomes a left-hand punch, which does not suit sword fighters [READ: SAK 181, 00:52 and 01:09] |
| **Goes wrong** | A pose that cannot be reached: a long coat over kicking legs, armour that blocks the shoulder, a prop across the body [KNOWLEDGE, supported by EXTRACT: https://nerdbot.com/2026/11/16/from-anime-concept-art-to-a-rigged-3d-character-a-practical-guide/]. Back never designed. Colours judged from a lit painting. Expressions drawn too small: he asked for bigger ones "most of the time" [READ: SAK 166, 00:30] |
| **If skipped** | The modeller invents the design and nobody has chosen it |
| **We do** | The concept is made in the same tool and the same file as the game model (`art/fighters/<id>/model.js`), so the drawing cannot lie about the shape. Hand over **six pictures**: neutral, back, wind-up, contact, hurt, ultimate. If the contact pose does not work, the design changes, not the animation. Words and letters on clothing must survive mirroring. [INFERENCE] |

### 4.5 3D modeller (or sprite artist)

| | |
|---|---|
| **Owns** | The body as it appears in the game: form, surface, colour areas, polygon budget. Arc System Works' advert: model from the design drawing, **set up the shader and the rig, finish the character** [EXTRACT: https://ss-agent.jp/job/75960 , non-fighting projects]. Riot asks for low-poly models "optimized for deformation and animation" [EXTRACT: https://www.riotgames.com/en/work-with-us/job/5130627/senior-3d-character-artist-external-development-unpublished-fighting-game-sf-bay-area-usa] |
| **Receives** | Approved concept and a rough model that already passed the pose test |
| **Hands over** | Mesh, material ids, palettes, rest pose. In sprite teams: clean line, shading, colour, applied to every frame, then to design for building in [EXTRACT: https://skullgirls.com/?p=114] |
| **Checks** | At game size, not close up. Fighters are small on screen, yet also used in close-ups, so decide which parts earn detail [READ: SAK 044, 01:01]. Bent, not only standing |
| **Goes wrong** | Detail that vanishes at play size. Surfaces that split at the elbow. Final modelling started before the moves are known. Weapon gripped at a right angle, which looks like a toy; a swung weapon sits diagonally in the hand [READ: SAK 210, 00:12] |
| **If skipped** | Concept art promises what the game does not show |
| **We do** | One file makes both key art and game mesh, exported by `sculpt.mjs mesh <id>` to `model.bin` and `model.json`. Judge every version at 180 px and as black at 64 px. Rough shapes only until move lock. [INFERENCE] |

### 4.6 Rigger / technical artist

| | |
|---|---|
| **Owns** | Skeleton, controls, skinning, moving extras, export, tools. Capcom: rigs, control rigs, Maya scripts, face set-up [EXTRACT: https://game-matching.jp/g-job-agent/find_jobs/7725]. Riot's fighting game: the bridge between character artists, engineers and animators [EXTRACT: https://www.riotgames.com/en/work-with-us/job/2200647/technical-artist-unpublished-fighting-game-singapore-studio]. The Project L rig reel showed joint-based faces, deformations and dynamic parts [EXTRACT: https://80.lv/articles/a-closer-look-at-character-rigs-in-riot-s-fighting-game-project-l] |
| **Receives** | Rough model, list of extremes from the animation list |
| **Hands over** | A rig that already survived the extremes, the bone list, and what each control does |
| **Checks** | Can it go too far? Sakurai wanted arms that bend past straight for more force, and Smash never solved it [READ: SAK 236, 01:35 to 02:01]. Every bone can also move and scale |
| **Goes wrong** | Renaming or re-parenting bones after animation has begun: the clips lose their targets [EXTRACT: https://assethub.io/blog/humanoid-bone-naming-ai-3d-rigs]. A realistic rig for an exaggerated game |
| **If skipped** | The animator discovers in week eight that the shoulder collapses |
| **We do** | Bone names are fixed for all fighters today (`pelvis, chest, head, uarm_, farm_, hand_, thigh_, shin_, foot_` with `_n` near and `_f` far). Extras get new names, old ones never change. Before the first animation, render a **stretch sheet**: arm straight up, across the body, behind; deep crouch; high kick; curled ball; fully stretched; scale 1.4 on fists and feet. A bone rename after that needs the lead. [INFERENCE] |

### 4.7 Animator

| | |
|---|---|
| **Owns** | Posing, timing *inside* the frame contract, weight, personality, faces. Capcom: animation in line with the game design, **together with planners and programmers** [EXTRACT: https://hrmos.co/pages/capcom/jobs/01_03_030]. Arc System Works: the animator also **thinks up the moves** and builds them into the engine with a programmer [EXTRACT: https://www.green-japan.com/company/9709/job/218247 and https://en-gage.net/user/search/desc/15662850/]. Riot: from first prototype to release [EXTRACT: https://www.riotgames.com/en/work-with-us/job/4570900/animation-artist-ii-unpublished-fighting-game-los-angeles-usa] |
| **Receives** | The four values, the paper kit, reference poses, a tested rig |
| **Hands over** | Rough: standby, wind-up, contact, follow-through, already with the right frame numbers. Later: the finished version of the same timing |
| **Checks** | Side view first. The attack stays on the centre line in depth, not toward or away from the screen, or it will not land [READ: SAK 225, 00:41]. Contact pose is strong, because the freeze shows it [READ: SAK 225, 01:31]. Animators should always know when and where the hit happens, even if they think it is not their job [READ: SAK 225, 01:52 and 02:14] |
| **Goes wrong** | See section 5: too long a wind-up, soft in-betweens, sliding feet, ground and air versions that differ |
| **If skipped** | Poses that blend into each other. The game feels late even with the right numbers |
| **We do** | Never animate a move without a frame contract. Rough poses for **all** moves before one is polished. The poses are text (`anim.json`), so an automatic check compares them with `moves.json` on every change (section 5). Eyes are posed from the start: animators turn the whole head too far when eyes come later [READ: SAK 251, 02:54]. [INFERENCE for the rest] |

Platinum's designer put the skill in one line: a good game animator can make something great within the number of frames given (paraphrase) [EXTRACT: https://operationrainfall.com/2016/07/16/nier-automata-blog/].

### 4.8 Environment / stage artist

| | |
|---|---|
| **Owns** | Everything behind and under the fighters. Arc System Works: receive the 2D design, build the pieces, place them by the layout, and like non-realistic work [EXTRACT: https://ss-agent.jp/job/84468]. Riot: visual clarity is "of the utmost importance" in fighting games [EXTRACT: https://gamejobs.co/Senior-3D-Environment-Artist-Unpublished-Fighting-Game-at-Riot-Games] |
| **Receives** | Collision layout, blast zones and camera range from the designer. Image board from the director |
| **Hands over** | Ground and platforms, background layers, moving parts, and where the camera may look |
| **Checks** | Can you see what you can stand on? This comes up for almost every Smash stage; his phrase is "your backdrop's outshining your terrain" [READ: SAK 030, 00:04 and 01:02]. Work goes where the camera looks, the centre [READ: SAK 044, 00:30]. Strive's stage artists settle readability **with the battle planners** [EXTRACT: https://www.4gamer.net/games/526/G052699/20230922042/] |
| **Goes wrong** | Decoration in the way: splinters hung into the fighters' path [READ: SAK 224, 02:15]. Big things that look like toys, because the texture is too coarse, too shiny or too colourful [READ: SAK 063, 01:13 to 02:03]. Same material with strong contrast far away and weak contrast near, "backwards", often [READ: SAK 253, 06:50]. Platform changes colour with its place on screen [READ: SAK 253, 08:07]. Too much rocking [READ: SAK 165, 05:38]. Even spacing and copy-paste patterns [READ: SAK 224, 01:11 to 01:53] |
| **If skipped** | Players fall off edges they could not see |
| **We do** | Order: grey boxes with real collision and camera, play it, then paint. The stage artist gets a **frozen collision file** and may not change it. Picture and collision come from the same numbers. Hide the fighters: if you still see where to stand within a second, it passes. Work on the background after the platform edge is right. [INFERENCE] |

### 4.9 Lighting

| | |
|---|---|
| **Owns** | Mood, focus, separation of fighter and stage, final colour. Adverts list exposure, colour grading, fog, bloom [EXTRACT: https://careers.nintendo.com/jobs/4427256009/ , Retro Studios], readability, navigation and combat visibility [EXTRACT: https://apply.workable.com/keywords-intl1/j/CC595D4F4B/], and finding lighting needs together with design [EXTRACT: https://jobs.polymer.co/bladework-games/41946]. In smaller teams it belongs to the stage artist, as in Riot's 3D environment advert [EXTRACT: https://www.riotgames.com/en/work-with-us/job/4563974/3d-environment-artist-ii-project-l-los-angeles-usa] |
| **Receives** | Finished stage, finished fighters, the shader's limits |
| **Hands over** | A light set per stage, a light per fighter, the final colour pass |
| **Checks** | The **finished picture**, not single pieces [READ: SAK 215, 01:38]. In grey: he desaturated a stage to show that fighters in shadow were lost [READ: SAK 165, 08:29 to 08:52]. On more than one screen, because screens differ [READ: SAK 184, 00:04] |
| **Goes wrong** | Fighters too dark on a stage: "comes up quite a lot" [READ: SAK 253, 06:12]. Fighters blending into a coloured background [READ: SAK 253, 07:45]. Painting the object's own colour and forgetting the light on it [READ: SAK 010, 00:47] |
| **Two schools** | Guilty Gear Xrd gives each fighter its own light (file 05). In Strive the stage visibly lights the fighters [EXTRACT: https://www.invenglobal.com/articles/14229/exclusive-a-glance-into-guilty-gear-strives-art-with-director-akira-katano], and its producer credits stage lighting for letting them shine [EXTRACT: Dexerto link, section 1] |
| **We do** | Fighter keeps its own light. The stage may only tint it and set the rim colour, inside fixed limits. Test sheet: **every fighter on every stage, in grey, one image**. Bloom and colour grade are switched on last and off for every check. Set lights in the engine, not in the model file; Godot's manual advises the same [READ: https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.rst]. [INFERENCE for the rest] |

---

## 5. Where hand-overs break, and our check

"Auto" means a script can do it, because poses, moves and stages are text files. The limits are [INFERENCE]; the cases are real.

| # | Break | Real case | Our check |
|---|---|---|---|
| 1 | **Wind-up too long for the frame data** | Sora's side special felt slow in the wind-up; fix: go straight into the pose [READ: SAK 253, 04:03]. A Skullgirls move got better after losing six frames [EXTRACT: GDC China slides] | Auto: contact pose starts exactly on the first hit frame. Wind-up budget table below |
| 2 | **Right frame count, still feels slow** | An 8-frame kick with computer-made in-betweens felt slow, the redone 8-frame kick did not [READ: SAK 150, 00:32 to 01:30] | Auto: at most 1 in-between from wind-up to contact |
| 3 | **Hitbox and picture disagree** | Pyra, above. Mythra's sword pointed so that it would pass through people; blade raised [READ: SAK 165, 05:15 to 05:38] | Auto: hitbox may reach up to 20% past the drawn limb, never short of it. It ends no later than 1 frame after the contact pose. (Smash also makes hitboxes wider than the limb on purpose [READ: SAK 225, 00:17]) |
| 4 | **Good in 3D, bad from the side** | Follow-through moved so it suits a side view [READ: SAK 253, 01:21] | Silhouette sheet from the game camera only |
| 5 | **Feet slide or the body jumps when a move ends** | Sora's landing; turning point too far back [READ: SAK 253, 00:54 and 04:03] | Auto: planted foot moves less than 0.5 u; first and last root position match |
| 6 | **Ground and air version differ** | Same move, very different poses [READ: SAK 253, 03:39] | Both versions side by side on the sheet |
| 7 | **Too little shown of a big change** | Wings folded in two frames on landing; more frames asked for [READ: SAK 165, 07:33] | Reviewer names each part that vanishes or folds in under 3 frames |
| 8 | **Far arm or weapon hidden** | Seen from behind, a fighter loses its face [READ: SAK 181, 01:09] | Four limbs visible in the contact silhouette, both directions |
| 9 | **Costume variants never checked** | One costume too dark, another lost a brightness difference, a third had a stray mark [READ: SAK 165, 05:15; SAK 253, 02:33 and 03:13] | Line-up sheet: every palette, each fighter |
| 10 | **Background beats the floor** | Nearly every stage [READ: SAK 030] | Value limits of file 05, section 4, measured on the screenshot |
| 11 | **Fighter lost on one stage** | Section 4.9 | Every fighter on every stage, in grey |
| 12 | **Moves change after polish** | Reason for kit lock. Sett's team locked move by move because time was short [EXTRACT: https://2xko.riotgames.com/en-us/news/announcements/2xkos-final-round-sett-from-the-top-rope/] | Status `locked` per move; a change re-opens tickets |
| 13 | **Two people edit one file, work vanishes** | "a constant source of headaches" [READ: SAK 172, 01:49 to 02:10] | One owner per file. Shared files change only through the lead |
| 14 | **Nobody knows what a file is** | Smash names by class first, then strength, then direction, so lists sort well and anyone can read them [READ: SAK 022, 01:02 to 02:42] | One naming scheme, see below, checked by script |

**Wind-up budget** from our own baseline moves (file 03, 11.10). Hit frame minus 1 is all there is, including the smear.

| Move | First hit | Frames before it | Split [INFERENCE] | Left for follow-through |
|---|---|---|---|---|
| Jab 1 | 3 | 2 | 1 wind-up, 1 smear | 14 |
| Neutral air | 5 | 4 | 3 wind-up, 1 smear | 22 |
| Side tilt | 7 | 6 | 5 wind-up, 1 smear | 19 |
| Up smash | 11 | 10 | 9 wind-up, 1 smear | 29 |
| Side smash | 16 | 15 | 13 wind-up, 2 smear | 30 |

If the animator needs more, he asks for a slower move. He does not take the frames.

**Names.** Three styles are in our notes: `f_smash` (03), `nair` and `jab1` (06), and Smash's own `AttackS4`, `AttackAirF`, `SpecialHi` (08). **Use Smash's scheme, as file 08 recommends**: it sorts by class, then strength, then direction, and people who read Smash data already know it [KNOWLEDGE]. The rename in the examples of 03 and 06 must happen before the first fighter's `moves.json` exists. [INFERENCE for the choice]

---

## 6. What changes when the team is AI agents

All [INFERENCE], built on the evidence above.

| Studio reality | Our reality | So |
|---|---|---|
| A specialist takes years to learn one craft | One agent can do all of them passably | Do not split making by craft. Split it **by fighter and by stage**. Every hand-over between agents loses knowledge |
| People see their own mistakes the next day | An agent tends to approve its own work | **Making and checking are never the same agent.** The checker gets the pictures and the checklist, not the maker's explanation |
| Meetings of 30 to 50 people keep everyone aligned [READ: SAK 114, 01:06] | Agents remember nothing between jobs | The review log and the image board *are* the meeting. First step of every job: read both |
| Artists show unfinished work and talk | Agents report "done" | "Done" needs evidence: contact sheet, black sheet, check output. No picture, no approval |
| People hide problems | Agents hide them by working around them | Stuck after two tries: stop and report what was tried. Sakurai's request is the same: tell me while it can still be fixed [READ: SAK 258, 01:53] |
| The director feels the game in his hands | Nobody here can | Playable builds go to the user early, with one question each ("does the side smash feel heavy?"), not "any feedback?" |
| Ten people do the work of seven | Eight agents produce eight styles | First finish **one** fighter completely. Its files become the pattern. Then at most three or four fighter agents at a time |

**Suggested set-up**

| Agent | Makes | Owns these files |
|---|---|---|
| Lead (director, art director, producer) | Cards, image board, decisions, review log | `docs/`, shared data, move names |
| Fighter agent, one per fighter | Paper kit, model, rig, poses, move numbers | `art/fighters/<id>/`, `game/data/fighters/<id>/` |
| Stage agent (with lighting) | Layout, layers, light | stage folder |
| Common-motion agent | Shared hurt, launch, dodge, shield poses | `game/data/fighters/_common/` |
| Checker, a new agent each time | Nothing. Finds faults | its own report |

There is a public template of agent roles for games built with Claude Code (49 roles, 7 phases). Its author now makes the light path the default, saying the heavier tier costs more to reach working code without a better result [READ: https://raw.githubusercontent.com/Donchitos/Claude-Code-Game-Studios/main/README.md]. That is one person's report, but it points the same way: few agents, strong gates.

---

## 7. The hand-over contract

Paths marked * exist in the project's tools today. The others are proposals.

| From, to | File | Must contain | Done when |
|---|---|---|---|
| Director to designer and concept | `docs/fighters/<id>.md` (spec template in file 08, section 11) | One-line promise, archetype, size, what nobody else can do, what it is bad at | Swapping in another fighter's name makes the line false |
| Designer to animator | same file plus `game/data/fighters/<id>/moves.json` | Every move: job, reach, first hit, last hit, total, cancel frame, reference pose in words, `rough` or `locked` | Script finds no missing move and no number outside its class range (file 03) |
| Concept to modeller and animator | `art/fighters/<id>/model.js`* plus 6 pictures | Neutral, back, wind-up, contact, hurt, ultimate; palettes; materials; loose parts | Black at 64 px, named correctly by a fresh agent who saw only the 8 cards; contact pose works |
| Modeller to rigger | `model.js`* | Bones, rest pose, parts tied to bones, material ids | `sculpt.mjs mesh`* runs without error and the mesh looks like the drawing from the game camera |
| Rigger to animator | `model.bin`, `model.json`* plus stretch sheet | Fixed bone names, loose chains | No gaps, no collapsed joints on the stretch sheet |
| Animator to designer | `anim.json`* (`poses`, `anims`) | All moves as key poses, frame numbers equal to `moves.json` | Section 5 script passes; black contact sheet approved by the checker |
| Designer to everyone | `moves.json`, status `locked` | Final timing | Played by a CPU against a CPU and by the user for the first fighter |
| Designer to stage artist | `game/data/stages/<id>/stage.json` | Collision, ledges, blast zones, camera limits | Grey box is playable |
| Stage to lighting | stage folder | Layers, depth order, moving parts, no light painted into fighters | Standing places found within 1 second in grey |
| Lighting to director | light block in `stage.json` and `model.js` | Key direction, tint limits, rim colour, fog, grade | Sheet "all fighters on all stages, grey" approved |
| Everyone to checker | `docs/review/<id>/` | Pictures, script output, list of known faults | Checker's faults are fixed or accepted in writing |

If a normal model file is ever imported into Godot: the manual recommends glTF, skeleton in rest pose, triangles made before export, front facing +Z [READ: model_export_considerations.rst, link above; https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst]. Set the animation import rate to 60; the manual says there is usually little benefit above 30 because it blends between samples, and blending is exactly what we do not want [READ: https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst] [INFERENCE for 60].

**To settle before the first fighter**

1. Move names: Smash's scheme everywhere, see the end of section 5.
2. Silhouette size: `docs/ART_DIRECTION_DRAFT.md` says 80 px, file 00 says 64 px. Use 64.
3. File 06 recommends `.glb`; the new tool writes `model.bin` and `model.json`. Fine, but file 06 should say so.
4. Near and far limbs (`_n`, `_f`) mean the fighter is mirrored when it turns. So a sword or a robot arm changes sides. Decide per fighter whether that is acceptable, during concept. It is a live question: the first model in the project (`skip`) has unequal lower legs and a loose lace on the near one only.

---

## 8. Gaps and sources

**Not found or not confirmed**
- No studio text about an artist's costume that could not be animated in a fighting game. That seam rests on general knowledge and vendor blogs.
- No statement by a studio on a stretch test before animation. Widely done [KNOWLEDGE], not sourced.
- No fighting game lighting artist's advert with full duties, and no talk on it.
- Nothing usable on role division inside Bandai Namco's Smash team beyond Sakurai's videos.
- I could not open the pages of Riot, Capcom, Arc System Works, Platinum, 80.lv, Game Developer, Dexerto, 4Gamer or the GDC slides. To strengthen this file, allow `2xko.riotgames.com`, `media.gdcvault.com`, `www.gamedeveloper.com`, `80.lv`, `gamemakers.jp`. The best single unopened items: the Sett and Lux development posts, the Cartwright slides, and the Arc System Works background lesson at https://gamemakers.jp/article/2025_09_04_116362/ .

**Sakurai episodes read** (base address in section 0)

010-draw-the-light-not-the-asset.md, 014-assigning-animations.md, 022-name-files-logically.md, 029-spec-changes.md, 030-emphasize-objects-with-collision.md, 036-breaking-down-attack-animations.md, 043-sharing-info-within-a-team.md, 044-distinguishing-between-major-and-minor-elements.md, 046-making-your-game-easy-to-tune.md, 050-jobs-in-game-development.md, 060-dont-wait-to-speak-your-mind.md, 062-attack-poses.md, 063-get-the-sense-of-scale-right.md, 068-put-parameters-in-brackets.md, 088-ten-people-can-produce-seven-peoples-work.md, 090-supervising-art-through-retouches.md, 091-exaggerate-to-make-up-for-information-loss.md, 094-using-tickets-to-manage-tasks.md, 106-posing-suggestions.md, 114-explain-ideas-to-everyone-at-once.md, 123-daily-report-suggestions.md, 130-unifying-visual-style.md, 132-the-team-behind-super-smash-bros-brawl.md, 138-a-fight-between-live-action-and-animation.md, 150-the-perils-of-interpolation.md, 165-odds-and-ends-of-supervising.md, 166-facial-animations.md, 172-how-multiple-people-work-on-one-file.md, 181-flipped-animation.md, 184-dealing-with-color-disparity.md, 187-staying-true-to-your-concept.md, 191-dont-put-decisions-off.md, 194-animation-blending.md, 205-making-the-imaginary-feel-real.md, 210-portraying-fingers.md, 215-final-output.md, 224-all-to-destroy-one-wall.md, 225-always-keep-attack-collision-in-mind.md, 232-manga-like-visuals.md, 234-directors-and-producers.md, 236-the-limitations-of-skeletons.md, 243-establishing-characters-through-their-design.md, 251-rotation-on-two-axes.md, 253-odds-and-ends-of-supervising-sora-edition.md, 258-a-directors-job-is-to-trim.md
