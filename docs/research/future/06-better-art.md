# 06. Better art

26 December 2026. Marks: **[opened]** = read on the page. **[search text]** = only seen in a search result. **[estimate]** = own calculation. **[judgement]** = my eye, no measurement. "Pictures" means our own files.

**Limit of this report.** Only GitHub, PyPI and Google's Android developer site open on this machine. Law, store and price pages are blocked, so those parts are search text. Changes by the checker are marked [CORRECTED] and listed at the end. The talks were read as machine-made transcripts. Nobody watched a video.

## 1. The answer in ten lines

1. **Our drawings are far ahead of our game.** The concept sheets could stand on a good indie store page. The fighter on the stage still looks like a mobile game. Closing that gap is the whole job.
2. **The best games do not win with more detail.** A Guilty Gear Xrd fighter has about 40,000 triangles and 500 bones. Ours has 106,500 triangles and 20 bones. We spend on surface, they spend on posing. (Their speaker calls 40,000 "fairly high". They needed it for close-ups, with two fighters on a PlayStation 4.) [CORRECTED]
3. **Step 1: one target picture.** One finished fighter on one finished stage corner, at phone size, next to its drawing. No further fighter is finished before it passes.
4. **Step 2: shade like a drawing.** Simplified light on face and body, drawn inner lines, fingers and folds. Probably nearly free on a phone, not measured.
5. **Step 3: pose like a drawing.** About 50 bones instead of 20, exchangeable hands, twelve hand-corrected hit poses per fighter.
6. **Step 4: design for a small screen.** A fighter fills about a quarter of the height of a phone picture. Far fewer triangles in the fight, bigger colour areas, a calmer background. [CORRECTED: was "105 pixels"]
7. **Step 5: use the drawings themselves** as portraits, victory pictures and key art. Cheapest step, seen first by every player.
8. **No engine change is needed for any of this.** Everything above runs in WebGL 2. Only heavy screen effects need a computer.
9. **If money is spent on people, buy an eye first:** a human illustrator who paints over our pictures, then key art, then pose corrections, then a main theme. About $3,700 to $11,700 together [estimate, CORRECTED].
10. **Say openly that AI made the art, and keep proof of human work.** Pictures made only by AI have weak or no copyright in the USA and the EU, and most players dislike them.

## 2. Findings

### 2.1 How far we are, frankly

I looked at `cast.png`, the two v2 sheets, Skip C, the newest High Five figure and nine pictures in `out/picture/after`. They show the old Skip and the old stage, so I judge the craft, not the theme. 10 = the games in your list.

| Part | Mark [judgement] | What I see |
|---|---|---|
| Concept drawings | 6 to 7 | Strong outlines, clear materials, good black shapes. Qualm is the best shape. High Five stands stiffly and is the closest to things people know. All four have the same black line and the same light |
| Fighter in the game | 3 to 4 | Hands are mittens. Arms are tubes, trousers have no folds, hair is a helmet. Almost no drawn lines inside the body |
| Close-up in the ultimate | 3 | The moment everybody looks at is our weakest: closed eye, mitten, empty jacket |
| Poses | 5 | The heavy kick reads at once. Standing and walking look like a doll |
| Hit effects | 6 to 7 | Our best work in the game: solid shapes with a dark part, clear steps from weak to strong |
| Stage | 5 to 6 | Pretty, but everything is equally detailed. White trousers sink into the pale floor, only the ink line saves them |
| Lettering, damage display | 6 | Clear, own character |

### 2.2 The numbers behind it

| | Guilty Gear Xrd | Ours (Skip, old model) | Source |
|---|---|---|---|
| Triangles per fighter | about 40,000 on average | 106,500 | X1 [opened]; our `model.bin` |
| Bones per fighter | about 500 | 20, five of them the shoelace | X1 [opened]; our `model.json` |
| In-between frames | none, every pose set by hand | mixed: snaps and eases, 211 own poses | X1 [opened]; our `anim.json` |
| Physics on hair and cloth | none, "it just doesn't look 2D" | yes, one trailing chain (the lace) | X1 [opened]; our `model.json` |
| Light direction on the face | corrected by hand | straight from the shape | X1 [opened]; our sculpt tool |
| Work per fighter | about 2 months model and rig, 2 months animation | not measured | X1 [opened], 2015, "it's getting shorter" |

**Triangles on screen** [estimate]: the ink line draws the body twice. 106,500 x 2 x 4 fighters = 852,000. With 40,000 it would still be 320,000. Google's guide shows a demo with about 210,000 per frame at about 30 pictures a second [opened, A1]. We want 60. The demo is old, so it is a warning, not a limit. The same page says: keep triangles above 10 pixels in area, and use simpler models at a distance.

**So 40,000 is not the goal for the fight.** [CORRECTED] It was copied from Xrd. On our phone picture, 40,000 triangles give about 1.5 pixels each, 12,000 give about 5 [estimate: figure 292 pixels tall, 60 percent of its box filled, half the triangles visible]. Better: **two versions per fighter, about 12,000 for the fight and up to 40,000 for close-ups.** Four fighters are then 96,000 with ink lines.

**Size on the phone** [CORRECTED]: 105 of 390 rows in `phone.png`, 27 percent of the height. But 390 is the size of that test picture, not of a phone. Our page draws up to 1,080 rows on a phone and 810 on a weak one (`web/shell.js`). There the fighter is about 290 or 220 pixels tall and the face about 100 or 75. It is still small to the eye, under two centimetres [estimate]. When the game runs slowly, the 3D picture shrinks to half: about 146 pixels. **Judge new pictures at 1,080 and 540 rows, not at 390.**

### 2.3 What separates the best, and what runs on our phone version

Godot on the web can only use WebGL 2 with its "Compatibility" renderer. The two stronger renderers do not work there, because Godot does not support WebGPU [opened, G1]. The column "Phone?" is my judgement from Godot's documents, not a speed test.

| Technique | Who, and what they say | Ours now | Phone? |
|---|---|---|---|
| **Corrected light on the shape** | Xrd changed the surface directions "on every major feature", faces by hand [opened, X1] | missing | Yes, free: it is stored in the model |
| **Face shadow as one picture** | Hi-Fi Rush: light turned in steps of 5 degrees, 36 pictures, retouched by artists, merged into one [opened, H1]. The method comes from miHoYo, shown in 2018 [opened, H1]; a rebuild with code: N1 [opened] | missing | Yes, one picture per face. Limits [CORRECTED]: it follows only light from left to right, and Hi-Fi Rush needed a large picture (2K) to stay sharp in close-ups |
| **Hard steps, no soft gradients** | Hi-Fi Rush, about its lamps: soft fading "led to the scene looking 3D" [opened, H1] | done | Yes |
| **Own light per fighter** | Xrd [opened, X1]. Strive can also force the shading of a single hand or leg [search text, S1] | own light done, single parts missing | Yes |
| **Forms simplified by angle** | Street Fighter V: from the front the upper arm is thinner than the forearm, from the side the reverse. Realistic proportions "made the game a lot harder to play" [opened, F1] | missing | Yes |
| **Posing for the battle camera only** | Street Fighter V: it is over 90 percent of what players see [opened, F1] | partly | Yes |
| **Deforming the body in every pose** | Xrd: "The secret is to deform the mesh every keyframe to add imperfection" [opened, X1] | stretch and scale only | Yes with bones. Shape blending: test first |
| **Drawn 2D effects** | Battleborn: over 30,000 hand-drawn frames, two or three colours each, hardly any gradient [opened, B1] | done by code, good | Yes, but large see-through areas cost speed |
| **Backgrounds with a smaller colour range** | Street Fighter V: never pure black or white in stages, fighters use the full range [opened, F1] | rule exists, not kept everywhere | Yes, free |
| **Paint in the surface, light not computed** | Arcane: highlights and shadows painted into the textures [search text, R1]. Rivals 2: unlit materials with shading curves [search text, V1; a second search did not find it again, treat as unconfirmed] | close to our method | Yes |
| **Model painted like the drawing** | Hades: 3D models carry the painted lines and highlights of the 2D character [search text, D1] | missing | Yes |
| **Different look per film or stage** | Spider-Verse: mostly on twos, ink lines first guessed by machine learning, then corrected by artists [search text, P1, P2] | held poses done | The held poses yes. The line tool is film work |
| **Every ultimate frame is a new picture** | Zenless Zone Zero producer: the team tried to make each frame different [search text, Z1] | missing | Yes, it is labour |
| **Paint splashes as a signature** | Street Fighter 6: paint and graffiti make it distinct [search text, F2] | our star light could be this | Yes |

For 2XKO I found no developer text about its shading, only effect breakdowns [search text, K1]. For Dragon Ball FighterZ only second-hand articles: same studio and same method as Xrd, light tuned by artists, only the shown pictures are posed [search text]. For Hades 2 nothing about the 3D models. Neither changes the five steps.

**Needs a computer version:** lines computed from surface directions, and custom full-screen steps through the "Compositor". Godot lists both as not supported in Compatibility [opened, G2]. Reflections like Hi-Fi Rush: "about one millisecond" at the lowest setting, machine not named [opened, H1, CORRECTED]. **What does work in our version** [opened, G2, added]: full-screen effects through a simple cover plane, glow, colour adjustment, and lines from depth. Of the methods against stair-steps only MSAA and plain oversampling work, not FXAA, SMAA or TAA. We already use MSAA. Film grain and colour-split over the whole screen are possible but probably costly on phones [judgement].

**One warning.** Figures with a skeleton vanish on some Android phones, typically from the second start on (Godot 4.7.1 and 4.7.2, Samsung A35 and others, browsers built on Chrome). The report was closed on 14 September 2026 without a fix, apparently because nobody sent the small test project that was asked for [opened, G3, CORRECTED]. An older report is still open and names Pixel 7a and 8a, see note 05. Our fighters use a skeleton and Godot 4.8. **Test on a cheap Android phone before adding bones.**

### 2.4 How quality is raised in production

- **A short guide, not a book.** The art director of Quantum Break put his big style guide "almost" aside and gave the team one-page sheets: one picture, one line [opened, M1].
- **A target everyone can look at.** XCOM made a short film first, 10 to 12 people for four months. When unsure: "go look at the movie" [opened, C1]. The term "beauty corner" appeared in no source I opened. Microsoft's art director calls the same thing a visual target [search text, T1].
- **Paint over instead of explaining.** Sakurai corrects a copy of the picture in five to ten minutes. He finds that faster than words [opened, Q1]. He also corrected single poses of Sora, such as more energy in the outline and a full follow-through [opened, Q2].
- **Give the direction, not the solution** [opened, L1]. "It's harder to teach taste than technique" [opened, E1].

### 2.5 Prices for people

All search text, mostly from sellers, so they lean one way.

| Work | Price | Source |
|---|---|---|
| 2D artist, middle level | $40 to 80 an hour | W1 |
| Stylised 3D character, small studio | $2,000 to 5,000. An indie studio offered $800 to 1,200 "per asset" in December 2025, for 5 to 8 characters [CORRECTED: was "per character"] | W1, W2 |
| Skeleton for a 3D character | $500 to 2,500. Others from $100 | W3 |
| 3D animator | $33 (Upwork, middle) to $80 an hour (Fiverr, 2026) | W4, W5 |
| Fight animation, one clip | $100 to 500, another guide $500 to 1,500. Both guides are for 2D | W6, W7 |
| Key art for a store page | Fiverr from $50, often $200 to 600. A marketing expert for indie games: $500 to 1,000 for good quality. A price guide for professionals: $1,500 to 3,500 [CORRECTED: the last two were missing] | W8, W11, W12 |
| Composer, small games | $200 to 1,000 per finished minute. Survey 2025: small games $618 on average, middle value $407. Big studios $1,871 on average [CORRECTED: the small-game figures were missing] | W9, W10, W13 |

**One fighter made completely by people** [estimate]: $2,000 to 5,000 + $500 to 2,500 + 52 animations x $100 to 500 = **$7,700 to 33,500**. With the dearer guide the animations alone reach $78,000. Four fighters: $30,800 upwards. I advise against it.

### 2.6 Law and stores, 2026

This is not legal advice. All search text unless marked.

| Question | State of things |
|---|---|
| Copyright, USA | Orders to an AI ("prompts") alone do not give copyright. Human work that stays visible, and human selection, arrangement or changes, can be protected (Copyright Office, January 2025, J1) |
| Courts, USA | The Supreme Court refused the Thaler case on 2 March 2026: an AI cannot be the author (J2). How much human work is enough is open. The Allen case (624 prompts) had no ruling on 4 December 2026 (J3) |
| Registering, USA | AI parts beyond a trivial amount must be named and excluded (J4) |
| EU | No ruling of the highest EU court by 4 November 2026, says legal commentary. Parliament said on 10 March 2026 that content made fully by AI should stay unprotected, not binding (J5) |
| Germany | Munich refused three AI logos on 13 February 2026. Düsseldorf said on 2 April 2026 that protection is possible if the person's creative choices show in the result (J6) |
| EU AI Act | Labelling duties since 2 August 2026, machine marking for older AI systems since 2 December 2026 (J7). The marking duty lies with the maker of the AI system. The label for "deep fakes" covers pictures that look like real persons, places or events and could be taken for real. Drawn fantasy fighters do not seem to fit that [search text, J12, added]. Ask a lawyer before release |
| Steam | AI content that players see must be declared. Tools used only for efficiency need not (January 2026, J8) |
| itch.io | Duty to declare for asset packs, not clearly for games (J9) |
| Epic | No AI label (J9) |
| Apple, Google | Google's rule aims at apps that generate content while running; no duty found for pictures made beforehand [J13]. Apple: nothing current found. Check the originals before release (J10) |
| Nintendo, PlayStation | not found |
| Our own website | No store, so no store rule |

**What it means for us.** Our pictures are drawn by programs that AI agents wrote. I found no ruling on exactly this. Plan as if the look of the fighters is hard to defend, and as if Steam requires the label. The strongest cure is a real person's drawing that stays visible in the finished fighter.

**How players see it**

| Fact | Source |
|---|---|
| 85 percent of 1,799 players are negative about generative AI in games, 62 to 63 percent very negative. Pictures, music and story are disliked most (October to December 2025). Not a random sample: visitors of one survey site. An earlier survey of 6,300 people (2024) found most neutral [added] | U1, U5 [search text] |
| Second quarter 2026: 33 percent of new Steam games declared AI, they made 10 percent of estimated sales. The 10 percent could not be found a second time. A summary of the study: AI games reach 100 reviews about 55 percent as often as others | U2, U6 [search text] |
| November 2026: 52.8 percent of new Steam games declared AI. Of 2026 games with 1,000 or more reviews: 14 percent | U3 [search text] |
| The Indie Game Awards took two prizes back from Clair Obscur in December 2025 because of AI pictures | U4 [search text] |

## 3. What the evidence does not show

- **No study measures how much better art changes sales.** The key art numbers come from a publisher who promotes key art. They compare one week with another, without a control group. In his second example wishlists rose from 2 a day to ten times as many, but clicks per view **fell** [opened, Y1, added].
- **AI label and weak sales** go together, but many of those games are cheap mass products. The label may not be the cause.
- **No single style wins.** Early forum posts called the first Rivals 2 models ugly, later reviews praised them [search text, V2]. The art direction prize of 2026 went to a Zelda remake [search text, one source, V3]. That speaks for finish, not for one recipe.
- **Bones and triangles of Strive, FighterZ, Street Fighter 6, 2XKO and Zenless Zone Zero:** not found. The comparison rests on one game from 2015.
- **What colour plans and portraits bring:** no source opened. Steps 4 and 5 rest there on craft custom and my eye.
- **Speed on a real phone:** unknown. We cannot measure it here.
- My marks in 2.1 are one opinion. A human artist should repeat them.

## 4. Options

### The five steps that lift us most

| # | Step | Passes when | Work | Risk | What the player gets |
|---|---|---|---|---|---|
| 1 | **Target picture.** High Five or Skip, new model, on a corner of the new stage | At phone size, five of five fresh viewers find the game picture and the drawing equally finished | Medium | We polish for ever. Limit: three rounds | A game that looks like its poster |
| 2 | **Shade like a drawing.** Take the light from simpler forms (our sculpt tool can compute them from a second, smoother shape). Keep the true directions for the ink line, as Xrd does. Add face shadow picture, drawn folds, seams, fingers | No stray shadow on the face in 12 head positions. 20 or more inner lines, none thinner than a pixel at close-up | Medium | Lines flicker when small. Fade them out with distance | Faces and clothes instead of plastic |
| 3 | **Pose like a drawing.** Bones: 20 + 10 fingers + 2 shoulders + 5 face + 6 hair + 6 coat = 49 [estimate]. Six exchangeable hands. Twelve corrected hit poses per fighter, 48 in all | A critic names the move from the black shape alone, 11 of 12 | Large | Old poses need rework, phone bug in 2.3. Do it before the other three are animated | Force and personality |
| 4 | **Design for a small screen.** Two versions per fighter: about 12,000 triangles for the fight, up to 40,000 for close-ups [CORRECTED, see 2.2]. Three big colour areas per fighter. Camera closer. One colour plan per stage: one main thing, one calm area behind the fight | Every fighter found within a second on a 6 inch screen, also in grey | Small to medium | Fine details get lost. They return in close-ups and portraits. The light stored in the model (step 2) needs enough points, so test both steps on the same small model. The change of version must not be seen | Always knows where they are |
| 5 | **Use the drawings.** 12 portraits (4 fighters x 3 faces), 4 victory pictures, 1 key art | The select screen looks like the concept sheet | Small | Picture and model must match, so after step 1 | A strong first impression |

**Order:** first the test on a cheap Android phone (2.3), then 1, then 2 and 4 together, then 3, with 5 beside them. Steps 2 and 3 change the body, so they must come **before** the other three fighters are finished.

**Why step 5 pays:** after new key art the game Blue Fire had 120 percent more clicks per view, and 25 wishlists a day instead of 9 (2021) [opened, Y1]. **Careful** [added]: that is a Steam page. Our first release is a web page without a store, so this gain comes only with a later store page. Now the drawings help on the title screen, the select screen and in shared links.

### Who does the work

| Option | Cost | Risk | Gives the player |
|---|---|---|---|
| **A. Agents only,** with paint-over rounds by a fresh agent | $0 for people | Agents share the same blind spots. Weakest copyright | Steps 1 to 5, slower |
| **B. Agents plus a human eye (recommended)** | $3,700 to 11,700 [estimate] | One person too busy or not fitting. Start with one paid test | Same steps, with taste and human authorship |
| **C. One human-made fighter as a yardstick** | $7,700 to 33,500 | Two styles in one game | One excellent fighter |
| **D. Computer version with richer picture** | Own engine work, no price found | Splits the team before the phone version is good | Nicer edges, reflections. Later |

**Option B, in this order** [estimate]

| # | Order | Sum |
|---|---|---|
| 1 | Illustrator: paints over the target picture and four fighters, draws clean front, side and back views. 30 hours x $40 to 80 | $1,200 to 2,400 |
| 2 | Key art. Can wait until there is a store page | $500 to 3,500 |
| 3 | Animator: corrects 48 hit poses, 1 hour each x $33 to 80 | $1,584 to 3,840 |
| 4 | Composer: main theme, 2 minutes x $200 to 1,000 | $400 to 2,000 |
| | **Together** | **$3,684 to 11,740** |

**In every contract:** a signed transfer of all rights, because work by a freelancer does not belong to the buyer automatically [search text, J11]. In Germany copyright itself cannot be transferred: write "exclusive right of use, unlimited in time, place and kind" instead [search text, J14, added]. Source files [opened, Y1]. A written promise that no AI was used, or where it was used.

### Tools

| Tool | Verdict |
|---|---|
| **Our own sculpt tool** | Keep. Steps 2 and 4 are changes inside it |
| **Blender without a window** | Version 5.3.1 of 8 December 2026 exists as a Python package, free, 428 MB [opened, O1]. Useful for reducing triangles, smooth skinning and exchange with a freelancer. It is a download, so the owner decides |
| **Sculpting by hand (ZBrush and similar)** | Only with a human artist |
| **Hand-painted textures** | Worth it for face, hair and coat. One picture per fighter |

### Needs the owner

1. Does "no bought assets" also exclude work made for us by a person? Option B depends on it.
2. May the credits and store page say plainly: "Made by a small team with AI agents"? I recommend yes.
3. Start a log now: who decided what, with date and sketch.
4. To check law and price pages in full, open these sites: `copyright.gov`, `partner.steamgames.com`, `europarl.europa.eu`, `80.lv`, `unrealengine.com`, `ggxrd.com`.

## 5. Sources

### Opened (20)

T = https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/ (transcripts of GDC talks). S = https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/

| Key | Link | What | Date |
|---|---|---|---|
| X1 | T + yhGjCzxJV3E.txt | Guilty Gear Xrd art, Arc System Works | 2015 |
| H1 | T + gdBACyIOCtc.txt | Hi-Fi Rush rendering, Tango | 2024 |
| F1 | T + EDlbJdmo7KE.txt | Street Fighter V art direction, Capcom | 2017 |
| B1 | T + DdV1_TOvi0s.txt | Battleborn effects, Gearbox | 2019 |
| M1 | T + eLnvEwo4M8Q.txt | Visual threshold, S. Macdonald | 2016 |
| C1 | T + s2u4jhpZkTQ.txt | Pre-production, Firaxis | 2017 |
| L1 | T + L4-KoapvUcs.txt | Becoming an art director | date not seen |
| E1 | T + vy1mz8xWI-k.txt | Art direction of Edith Finch | date not seen |
| Y1 | T + V5jpY0ArRFY.txt | Key art, Graffiti Games | 2021 |
| - | T + x30j-PUN1G4.txt | Stylised effects, four studios. Read, supports the effects rows | 2017 |
| Q1 | S + 090-supervising-art-through-retouches.md | Sakurai: retouching | date not seen |
| Q2 | S + 253-odds-and-ends-of-supervising-sora-edition.md | Sakurai: corrections | date not seen |
| - | S + 130-unifying-visual-style.md | Sakurai: one top artist makes the target boards | date not seen |
| G1 | https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/export/exporting_for_web.rst | Godot: web version | read 26 Dec 2026 |
| G2 | https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/rendering/renderers.rst | Godot: renderers compared | read 26 Dec 2026 |
| G3 | https://github.com/godotengine/godot/issues/122256 | Vanishing figures on Android | Aug to Sep 2026 |
| - | https://github.com/godotengine/godot/pull/80710 | Stencil, used for our outlines, works in Compatibility | merged June 2025 |
| A1 | https://developer.android.com/games/optimize/geometry | Google: triangles on phones | read 26 Dec 2026 |
| N1 | https://github.com/NoiRC256/URPSimpleGenshinShaders | Face shadow method, rebuild with code | read 26 Dec 2026 |
| O1 | https://pypi.org/project/bpy/ | Blender as a package | Dec 2026 |

### Only search text

| Key | Link | Date |
|---|---|---|
| S1 | https://www.unrealengine.com/developer-interviews/how-guilty-gear--strive--hits-an-ultra-combo-with-groundbreaking-visuals-and-gameplay | June 2021 |
| R1 | https://redsharknews.com/why-netflixs-arcane-looks-so-good-how-fortiche-ramped-up-the-animation-pipeline | no date |
| V1 | https://80.lv/articles/creating-a-sequel-to-indie-fighting-rivals-of-aether-in-unreal-engine | before release |
| V2 | https://steamcommunity.com/app/2217000/discussions/0/603021405018192827 and https://gamepressure.com/games/game_score.asp?ID=26733 | 2023, later |
| V3 | https://www.pushsquare.com/guides/all-the-game-awards-2026-winners | Dec 2026 |
| D1 | https://dtf.ru/id64954/238431-sozdanie-materi-nochi-process-modelirovaniya-nikty-iz-hades | no date |
| P1, P2 | https://www.cartoonbrew.com/?p=167321 , https://www.fxguide.com/?p=246246 | no date |
| Z1 | https://videogames.si.com/features/zenless-zone-zero-zhenyu-li-interview | 2024 |
| F2 | https://blog.playstation.com/?p=365453 | 2022 |
| K1 | https://80.lv/articles/take-closer-look-at-character-vfx-made-for-2xko/ | no date |
| T1 | https://gamedeveloper.com/game-platforms/microsoft-s-cammarano-games-need-visual-targets-not-just-concept-art | no date |
| W1 | https://rocketbrush.com/blog/3d-character-art-prices-guide | 2025 to 2026 |
| W2 | https://workwithindies.com/careers/the-rhythm-company-3d-character-artist | Dec 2025 |
| W3 | https://pixune.com/blog/how-much-does-a-3d-animation-cost/ , https://www.cadcrowd.com/blog/?p=31182 | 2026 |
| W4, W5 | https://www.upwork.com/hire/3d-animators/cost/ , https://www.fiverr.com/resources/guides/costs/3d-animator | 2026 |
| W6, W7 | https://www.twine.net/blog/cost-of-2d-game-animation-and-how-to-budget-smartly , https://www.juegostudio.com/blog/2d-animation-budget-for-video-games | 2026 |
| W8 | Fiverr offers, for example https://www.fiverr.com/gongor32/create-steam-capsule-art | no date |
| W9, W10 | https://ninichimusic.com/blog/understanding-how-much-an-indie-game-music-composer-costs , https://www.gamesoundcon.com/post/gamesoundcon-game-audio-industry-survey-2025 | 2025 |
| W11 | https://howtomarketagame.com/?p=839 | no date |
| W12 | https://joinotto.com/blog/illustration-concept-art-pricing-2026 | 2026 |
| W13 | https://voxbooster.com/blog/game-audio-industry-statistics-2026 (second-hand summary of W10) | 2026 |
| J1 | https://www.copyright.gov/newsnet/2025/1060.html | 29 Jan 2025 |
| J2 | https://www.mayerbrown.com/en/insights/publications/2026/03/supreme-court-denies-review-in-ai-authorship-case | Mar 2026 |
| J3 | https://www.mcbrayerfirm.com/blogs-intellectual-property-case-tracker,Allen-v-Perlmutter | Dec 2026 |
| J4 | https://www.federalregister.gov/documents/2023/03/16/2023-05321/copyright-registration-guidance-works-containing-material-generated-by-artificial-intelligence | Mar 2023 |
| J5 | https://www.europarl.europa.eu/doceo/document/TA-10-2026-0066_EN.html | 10 Mar 2026 |
| J6 | https://www.morganlewis.com/pubs/2026/06/ai-and-copyright-judicial-landscape-in-germany | June 2026 |
| J7 | https://usercentrics.com/knowledge-hub/eu-ai-act-high-risk-delay-article-50-transparency-consent/ | 2026 |
| J8 | https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/ | Jan 2026 |
| J9 | https://gamedeveloper.com/production/itch-wants-asset-creators-to-disclose-when-they-ve-used-generative-ai , https://www.techspot.com/news/110410-epic-tim-sweeney-ai-labels-steam-meaningless-generative.html | Nov 2024, Nov 2025 |
| J10 | https://assetforgeindex.com/guides/platform-ai-policies , https://macmyths.com/ai-in-video-games-how-to-disclose-it-and-protect-your-copyright-position/ | 2026 |
| J11 | https://nolo.com/legal-encyclopedia/how-protect-intellectual-property-rights-29913.html | no date |
| J12 | https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-50 , https://www.stibbe.com/publications-and-insights/deep-fakes-real-transparency-labelling-deep-fakes-and-ai-generated-public | 2026 |
| J13 | https://support.google.com/googleplay/android-developer/answer/14094294 | no date |
| J14 | https://globallawexperts.com/copyright-licence-vs-assignment-germany/ | no date |
| U1 | https://quanticfoundry.com/2025/12/18/gen-ai/ | 18 Dec 2025 |
| U2 | https://www.gamesradar.com/games/steam-study-of-over-53-000-games-finds-60-90-percent-of-the-growth-in-monthly-releases-on-valves-store-is-from-games-using-ai-and-almost-none-of-them-make-money/ | July 2026 |
| U3 | https://gameschart.com/data/steam-ai-disclosure-count/ and https://www.pcgame.com/steam-ai-statistics | Dec 2026 |
| U4 | https://www.engadget.com/gaming/the-indie-game-awards-snatches-back-two-trophies-from-clair-obscur-over-its-use-of-generative-ai-164730842.html | Dec 2025 |
| U5 | https://www.midiaresearch.com/blog/new-research-what-do-gamers-really-think-about-generative-ai-in-games | 2024 |
| U6 | https://fragwyz.substack.com/p/three-years-of-ai-on-steam , https://www.digitalcitizen.life/steam-games-that-disclose-ai-use-may-sell-far-less-new-study-finds/ | 2026 |

## Checked

**26 December 2026, by an AI agent that did not write this report.** I opened 19 of the 20 opened sources again and checked the passages used here (not the talk of the four studios). I read our own model files and page code and looked at 10 of our pictures. The eight law, store and price pages I tried are blocked here. For the most important of those claims I ran second searches.

**Held up**
- The quotes and numbers I checked in the talks, apart from the corrections below (Xrd, Hi-Fi Rush, Street Fighter V, Battleborn, XCOM, Edith Finch, key art) and from Sakurai.
- Our own numbers: 106,500 triangles, 20 bones, 211 poses, 52 animations.
- Second sources agree on: Thaler (2 March 2026), Copyright Office (January 2025), EU Parliament (10 March 2026), Munich and Düsseldorf, AI Act dates, Steam's January 2026 form, the player survey, the Indie Game Awards, The Game Awards 2026.
- The marks in 2.1. I would give the same, give or take one point.

**Corrected, important**
1. "105 pixels" was the size in a small test picture. On a phone we draw about 290.
2. The goal of 40,000 triangles failed the report's own warning (320,000 against 210,000). New: about 12,000 in the fight, 40,000 in close-ups. My estimate, to be tested.
3. Key art was priced too low. Option B is now $3,700 to 11,700.
4. The gain from key art was shown for Steam. Our first release has no store page.

**Corrected, small:** limits of the face shadow picture, machine behind the "one millisecond", cause and browsers of the Android fault, "per asset" instead of "per character", composer prices for small games, German contract wording, scope of the EU label, what full-screen effects do work.

**Still weak**
- Prices and law rest on search text. Nobody has opened those pages.
- Not confirmed a second time: the Rivals 2 shading, the 10 percent sales share, the state of the Allen case in December.
- Dragon Ball FighterZ, 2XKO and Hades 2 were asked for and are hardly covered.
- What players and artists praise in these games is supported by one forum post, one review score and one prize.
- No speed was measured on a phone.
