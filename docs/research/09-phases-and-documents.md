# 09. Production phases and working documents

Checked 2026-12-25. How a game goes from idea to finished disc, which gates stop a bad game early, and which documents people really use. Every section says what WE do.

**Marks.** [READ: x] = I opened that page or file. [EXTRACT: x] = I only saw search-result text about it, so the wording may be a summary. [KNOWLEDGE] = my background, unchecked. [INFERENCE] = our own choice, tune it. [COMPUTED] = simple arithmetic on sourced numbers. **[SUB nnn, mm:ss]** = [READ], official English subtitles of Sakurai episode nnn, in https://github.com/flossbud/sakurai-game-design/tree/main/episodes/transcripts .

**What was really read.** 29 Sakurai episodes in full, plus passages of the finale (261), and about 15 GitHub pages. Almost every other website was blocked from this container, so GDC talks, postmortems and books are [EXTRACT] only. Section 13 lists them.

---

## 1. The short version

1. **Phases exist to spend little while you know little.** Costs are highest at the end [SUB 110, 01:40], so doubts must be settled at the start.
2. **Prove the fun in grey boxes first, then prove you can make it look finished, then make the rest.** These are three different questions. A prototype asks "should we make this?". A vertical slice asks "can we make this?" [EXTRACT: https://ltpf.ramiismail.com/prototypes-and-vertical-slice/]
3. **Our Stage 2 has a hole.** One fighter and one stage cannot prove a fighting game: nobody gets hit. Add a grey-box opponent that fights back, and one full match loop. [INFERENCE, section 4.4]
4. **Do a rough pass of all four fighters before finishing the second one.** This finds sameness and broken match-ups while they are cheap. [INFERENCE, section 4.4]
5. **Every gate has a pass test, a kill or cut test, and a written verdict.** "Looks good" is not a verdict.
6. **Lock the list of content at the start.** Ultimate's 74 fighters were decided at the start of the project, so none could be added halfway. [EXTRACT: https://nintendosoup.com/sakurai-all-74-smash-bros-ultimate-fighters-were-decided-from-the-beginning/]
7. **Nobody reads long documents.** One page per idea, numbers only in data files, one owner per page.
8. **AI teams fail in two known ways:** doing everything at once, and calling it finished too early. A list where every item starts as "failing", and a fresh reviewer who cannot edit, are the cure. [READ: https://github.com/anthropics/cwc-long-running-agents]
9. **Our scarce resource is not hands. It is judgment:** the client's attention, one consistent eye, and turns on the renderer. Do not fan out to many agents before the slice has passed. [INFERENCE, section 2.3]

---

## 2. The phases

### 2.1 The map

The names differ between studios. "Alpha" and "beta" mean nothing in a contract unless the contract defines them. [EXTRACT: https://ltpf.ramiismail.com/milestones/] So we define ours in section 3.

| Phase | Question it answers | What a studio does and why | What goes wrong when it is skipped |
|---|---|---|---|
| **Concept and pitch** | What is this game, in one or two sentences? | The director fixes the core appeal and writes a proposal that shows fun, not business charts [SUB 052, 00:49]. The concept is a lighthouse: details may move, the light may not [SUB 187, 00:46] | The team builds without a target. Months of art are thrown away and the team loses heart [SUB 187, 01:35] |
| **Prototype** | Is it fun with no art? | Small, fast, ugly builds, one per question mark | You learn it is not fun after the art is paid for |
| **Pre-production** | Can we make it, and what does one unit cost? | A small, strong team builds the first finished-looking piece and writes the overall plan | Doubts surface in production and send everyone back. The further back you go, the dearer each change [EXTRACT: https://ltpf.ramiismail.com/one-way-doors/] |
| **Vertical slice** (last gate of pre-production) | Does everything work together at final quality? | One representative piece, all departments, final look | Production estimates are guesses, art quality cannot be kept up, systems break when joined [READ: https://raw.githubusercontent.com/gamedev-superpowers/gamedev-superpowers/main/skills/gamedev/lessons/vertical-slice.md] |
| **Production** | How fast and how evenly can we repeat it? | Full team, known pipeline, a fixed list | Without a fixed list the game grows until money or time ends |
| **Alpha** = all features in | Is anything missing? | Every feature works, content may be rough [EXTRACT: https://ltpf.ramiismail.com/milestones/] | Features arrive during bug fixing and break balance |
| **Beta** = all content in | Is anything broken? | No more additions: bugs, balance, speed only [EXTRACT: https://gameworldobserver.com/2023/11/22/game-production-stages-prototype-alpha-beta-ship-tim-cain] | Every late asset restarts testing |
| **Content lock and polish** | Does it feel great? | Only changes that a player would notice. Each fix can create new bugs, so testing starts again after every fix [SUB 136, 03:18] | The game ships "complete" but flat |
| **Certification** | Will the platform accept it? | The platform owner checks the build against a private rule list (Sony TRC, Xbox XR, Nintendo Lotcheck) | One failed rule means another round and weeks lost [EXTRACT, vendor blogs, weak: https://nipsapp.com/console-certification-process/ , https://www.juegostudio.com/blog/console-certification-failures-outsourced-games] |
| **Gold / launch** | Is this the exact build people get? | Freeze, archive, release, keep a small crew for fixes. The end feels less like joy and more like the list of what you had to reject [SUB 087, 00:21] | "Final" builds that nobody ever started from a clean machine |

A useful finer list by Tim Cain (Fallout, The Outer Worlds): test rooms, prototype, "beautiful corner" (one spot where the art is final), vertical slice, horizontal slice, alpha, beta, ship. [EXTRACT: https://gameworldobserver.com/2023/11/22/game-production-stages-prototype-alpha-beta-ship-tim-cain] Our gate G2 in 06 section 11 (one key pose at 1080p) is a beautiful corner.

### 2.2 Cerny's "Method"

Mark Cerny (Marble Madness, Crash Bandicoot, Jak and Daxter) gave this talk in 2002 and wrote it up with Michael John as "Game Development Myth vs. Method", Game Developer magazine, June 2002, pages 32-36. [EXTRACT: https://media.gdcvault.com/GD_Mag_Archives/GDM_June_2002.pdf] Sources disagree on the venue (DICE in February, or GDC Europe in August).

All points below are [EXTRACT: https://www.slideshare.net/holtt/cerny-method , https://www.slideshare.net/slideshow/the-cerny-method/71184108 , https://tale-of-tales.com/tales/gdce2002/index.html , https://www.gamedev.net/forums/topic/129196-game-design-myth-vs-method/]:

| Method says | The myth it replaces | For us |
|---|---|---|
| Pre-production is a separate, messy phase. No formal milestones inside it, but an agreed end | "Plan and schedule everything from day one" | Do not make a ticket list for eight fighters before one works |
| It ends with two things: a **publishable first playable** and a **macro design** | "Alpha is the first playable" | Slice plus one-page game map (section 6.1) |
| The first playable is **two levels at shippable quality**, with core moves, enemies, basic technology, art direction and a bit of variety | "One polished level is enough" | Two unlike things must work. For a fighting game: two fighters, not one |
| The macro design is about **five pages**: character and moves, special mechanics, structure, size and count. The detail (micro design) is written during production | "Write the 400-page bible first" | Fighter briefs before production, exact frames during it |
| Throwing work away is normal. One report gives 2 to 5 prototypes, about a year, about one million dollars, by the company's best people | "Productive teams never discard work" | Grey-box code may be deleted without regret |
| No good first playable = cancel. That is not a sign of bad management | "A cancelled project means a bad team" | Kill rules in section 5 |
| The production schedule comes from **how long the first playable really took** | "Estimate from experience" | Count the rounds the first fighter needed. Multiply |

Close relative: Insomniac spent about six months on "Girl with a Stick", dropped it because it "just wasn't fun", and a few weeks later started the space adventure that became Ratchet & Clank. [EXTRACT: https://www.pushsquare.com/news/2010/05/insomniac_details_their_canceled_ps2_project_girl_with_a_stick , https://ratchetandclank.fandom.com/wiki/Ratchet_%26_Clank_series] I did not find a source that ties that decision to Cerny.

Opposite case: Anthem. Reported as nearly seven years in development with real production only in the last 18 months, while trade shows saw impressive demos and the team had no steady vision. [EXTRACT: https://kotaku.com/how-biowares-anthem-went-wrong-1833731964] **A good-looking demo is not proof that pre-production is over.**

### 2.3 What changes when the team is AI agents

| Studio reality | Our reality | So we |
|---|---|---|
| Hands are the cost. A full team waits if pre-production drags | Hands are cheap, a wrong style guide copied by eight agents is expensive | Keep it to the lead and one or two agents until the slice passes |
| 10 people make about 7 people's work, because the rest is coordination [SUB 088, 00:04] | Same, and agents forget everything between sessions | Put all state in files, not in chat |
| People see each other's screens | Agents do not | One shared build and one daily picture (section 9) |
| Playtesters are down the hall | Nobody here can play in real time or hear sound (00-summary) | Bots for measurable things, the client for feel |
| Artists work in parallel | Rendering uses all 4 cores (06 section 11) | Queue renders, run code and data in parallel |

---

## 3. Our gates

These replace vague "done" with a test. The order of work in 06 section 11 (G0 to G4) sits inside gates 2 and 3. Thresholds are [INFERENCE] and nobody has tried them yet.

| Gate | Pass when | If not | Who judges |
|---|---|---|---|
| **1. Concept** (Stage 1) | Name, one-sentence hook, signature mechanic, eight fighters with one or two words each, look-alike check done | Rewrite the page, not the world | Client picks, or the lead decides and says so |
| **2a. Fun in grey** | Two block figures, one stage, percent, launch, freeze, shake, KO, rematch. Client plays 10 minutes and wants another round | At most 3 tuning rounds, then change the mechanic, not the art | Client plays. Bots check the numbers |
| **2b. Look in one pose** (G2) | One fighter, one key pose, one stage corner at 1080p, looks premium next to the style guide | Fix model and shader. Do not animate | Lead plus fresh critic, client sees it |
| **3. Slice** (Stage 2 approval) | Section 4.4 list is complete, the cost sheet is filled in, all fakes are listed | One full second pass, then decide: cut quality target, cut content, or change the pipeline | Client |
| **4. Whole game, rough** | All 4 fighters with rough poses, every menu as plain boxes, 2 players or CPU, start to result to rematch, no dead ends | Fix the loop before any new art | Bots plus lead |
| **5. Alpha: feature lock** | Every line in `features.json` works. No new features from here | Cut what does not work | Fresh reviewer |
| **6. Beta: content lock** | No placeholder left (automatic search), all sounds in, balance inside the targets | Cut the item, never ship a placeholder | Fresh critic: "picky fighting game player and art director" (the brief asks for this) |
| **7. Release candidate** | No class S or A bug, 200 bot matches without a hang, exported build starts on a clean machine | New candidate, repeat all checks | Reviewer who did not build it |
| **8. Gold** | Client has the build, the list of known issues and the short retrospective | - | Client |

**The verdict has four values:** PASS, PASS WITH RISKS (each one named), FAIL, NOT TESTED. "Not tested" never counts as a pass. An open project for AI game teams uses the same idea: if nobody has played the slice, the result is "not assessed", and a slice that was built but is not fun fails, whatever else is ready. [READ: https://raw.githubusercontent.com/Donchitos/Claude-Code-Game-Studios/main/.claude/skills/gate-check/references/gate-production.md] It also forbids creating missing papers just to get a pass.

**If the client wants no stops:** send the gate card (picture, two lines, one question), write down the lead's own decision, and go on. Stop only for things we cannot do ourselves: real-time feel, sound, permissions. [INFERENCE]

---

## 4. Find the fun, then slice

### 4.1 Find the fun with ugly things

- **Smash Bros.** The 1996 prototype "Dragon King" had no special moves, dodges or items, but it had percent, smash attacks, air jumps, shields, dashes and the Battlefield layout. Sakurai did design, art and animation, Iwata the code, one more person the sound. [SUB 027, 00:56-01:54] He made **two** prototypes, and the one that could be finished sooner was built [SUB 027, 02:48].
- **Splatoon.** Grey blocks of "tofu" shooting ink, about ten developers, chosen out of about 70 ideas largely because it could be played. Characters came later. [EXTRACT: https://gamedeveloper.com/game-platforms/how-nintendo-prototypes-games-starring-its-first-new-ip-in-years-i-splatoon-i- , https://iwataasks.nintendo.com/interviews/wiiu/splatoon/0/1/]
- **Gears of War.** Epic's Lee Perry replaced long papers with small playable tests. Papers with much detail were not read, papers with little left room for wrong guesses, a playable creature ended the debate. He adds that shake, impact sounds and stand-in effects are essential even in a prototype. [EXTRACT: https://gdcvault.com/play/1012473/Prototyping-Based-Design-A-Better , https://media.gdcvault.com/gdc10/slides/Perry_PrototypingBasedDesign.pdf]
- **Half-Life.** Valve's own article says the first version was not good enough. The team studied what was fun in one prototype level and rebuilt from there. [EXTRACT: https://www.gamedeveloper.com/design/the-cabal-valve-s-design-process-for-creating-i-half-life-i-]
- **Paper cannot show it.** "[W]ith many new projects, the dev team won't know the game's appeal until they start making it." [SUB 187, 02:01] Written down, Monster Hunter does not sound new [SUB 052, 01:37].

**What goes wrong without it:** art hides bad feel until it is too late to change. **We:** build gate 2a with block figures, but give it real freeze, shake and hit sounds from the first hour. In our genre those are not polish, they are the thing being tested.

### 4.2 The case for a vertical slice

- **It is a test of the factory, not of the idea.** Rami Ismail calls it a production prototype: one full cycle from idea to finished piece, which shows real speed and cost. It usually takes months. [EXTRACT: https://ltpf.ramiismail.com/prototypes-and-vertical-slice/]
- **It answers "are we ready?"** Greg Donovan (Volition, GDC 2015) says it "should be used to determine whether or not the team is ready to move from pre-production into production". Not everything is finished in it, some parts are hacks, and the hard part is **counting how much work the hacks still hide**. [EXTRACT: https://archive.org/stream/GDC2015Donovan/GDC2015-Donovan_djvu.txt , https://www.gdcvault.com/play/1022329/The-Vertical-Slice] The spoken talk agrees: "use it as a gate going into production". [READ: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/1h4M7zDPg1Y.txt]
- **What six Volition games taught** [CORRECTED: added, talk read in full]. [READ: same transcript]
  - Aim at the **player experience**, not at a feature list. Saints Row 2 had a list and lost its tone.
  - **A pretty picture is not a slice.** Saints Row 3 split art and play. The art half became a "visual bar" that the game could not run.
  - **Set speed budgets in the slice.** Saints Row 1 ran at 10 to 15 frames a second three weeks before launch.
  - A tech demo is not a slice. Red Faction: Guerrilla rebuilt one map at least four times in production, because the play was still open.
  - Work in three passes: get it working, get it working right, polish. It takes longer than you think.
  - They never got one fully right and still make one every time.
  - **Gap in our plan:** gate G4 in `PIPELINE.md` asks for a cost sheet and a list of fakes, but not for a speed budget per frame. This machine has no graphics card, so only the client's computer can answer it. [INFERENCE]
- **It can become the game.** The Outer Worlds kept its slice as a real map. It was the ninth six-week milestone. [EXTRACT: https://80.lv/articles/tim-cain-showcased-the-outer-worlds-vertical-slice , https://www.inverse.com/gaming/fallout-outer-worlds-vertical-slice-tim-cain]

### 4.3 The case against

- **Ron Gilbert** (Monkey Island) called them "one of the dumbest things the game industry has ever come up with": to polish one level early you must build most of the game early, and then the design changes. [EXTRACT: https://grumpygamer.com/vertical_slice quoted by https://blog.agilegamedevelopment.com/2011/11/why-we-should-stop-saying-vertical.html]
- **Clinton Keith** does not reject the idea, he rejects the word. A slice should be a way to learn the value of a feature and change the plan, not a show for investors. [EXTRACT: same link]
- **It can lie.** The République team called its own early demo a "fake vertical slice": it impressed people at GDC, and the team then wrongly believed they knew everything. [EXTRACT: https://www.gamedeveloper.com/production/r-publique-episode-1-postmortem]
- **It shows depth, not breadth.** Tim Cain adds a **horizontal slice**: every area roughly playable, much of it grey boxes, to see the true size. [EXTRACT: https://gameworldobserver.com/2023/11/22/game-production-stages-prototype-alpha-beta-ship-tim-cain] He says it worked on The Outer Worlds and failed at Carbine, partly because artists wanted to finish levels instead of leaving them grey. [EXTRACT: https://turbo-wiki.pages.dev/tim-cain/production/the-horizontal-slice]

### 4.4 Our answer

Keep the slice (the client asked for it and it is the right test for our biggest risk, the look), but fix three weaknesses. [INFERENCE]

**Change 1. Grey boxes first.** Gates 2a and 2b run side by side and both must pass before finished art starts.

**Change 2. The slice must contain a fight.** It holds:

- [ ] one finished fighter: about 45 actions, 4 specials, ultimate, all hurt and launch poses
- [ ] one finished stage with parallax and ambient sound
- [ ] **one grey-box opponent** using the same skeleton, controlled by CPU or a second player, who can hit, be launched and be KO'd
- [ ] match loop: start call, fight, KO, result, rematch
- [ ] battle HUD and one finished menu screen in the final style
- [ ] music, voice or announcer, and the full hit-sound set
- [ ] exported build, not only an editor run
- [ ] **cost sheet:** rounds and reworks per action, model, effect, sound
- [ ] **list of fakes:** everything hacked, with the size of the real job

**Change 3. Then go wide before going deep.** At the start of Stage 3, make all four fighters playable with rough poses (gate 4) before finishing the second one. Reasons: sameness shows only side by side, match-ups exist only in pairs, and a finished fighter is expensive to change. Fighting game teams do the same inside one character. Skullgirls works "Rough > Implement > Finish > Implement": roughs are tested in the game, and only then finished and cleaned up. [EXTRACT: https://gdcvault.com/play/mediaProxy.php?sid=1021657 , http://shoryuken.com/2013/10/09/interview-with-mariel-cartwright-skullgirls-lead-animator/] Fraymakers also programs clean sketches first and draws final pixels after they pass. [EXTRACT: https://www.geeksvsgeeks.com/2023/09/indie-all-stars-collide-in-platform.html]

**A pilot also tests the equipment.** For his video series Sakurai first made three complete test episodes, and wrote every script before recording. Even so, about thirty recordings from his first full day were useless because of radio noise. [SUB 261, 12:49-16:18] So before any batch job (110 poses, 60 sounds), run **one** item through the whole chain to the final build and look at it.

---

## 5. Kill and cut rules

**What studios do.** Supercell let the Smash Land team end its own nine or ten month project after a beta, because they did not believe people would play it for years. [EXTRACT: https://wnhub.io/news/other/item-11070 , https://gamesbeat.com/how-supercell-kills-its-darlings-to-focus-on-potential-hits/ , length: https://www.pocketgamer.com/features/supercell-cancelled-games] Sakurai describes cancelling as cutting losses, and warns that finishing every assigned task does not guarantee a finished game. [SUB 110, 02:04-02:17]

**Why write the rule before you look.** After the work is done, everybody finds reasons to keep it. **When skipped:** weak parts stay because they are finished.

We cannot kill the client's project, but we can kill parts. [INFERENCE, all thresholds]

| Size | Kill or change when | Then |
|---|---|---|
| **A move** | Unused in 200 bot matches **and** the client never picks it, or a second move does the same job better | New job for the slot, not new numbers |
| **A fighter's idea** | In grey, a tester cannot say after 5 minutes what is special about them, or they share the best answer with another fighter in 3 of 5 test situations | Redesign on paper, or swap with one of the four reserve fighters |
| **The signature mechanic** | Matches with it switched off are just as good, or players ask how to avoid it | Cut it. A clean fighter without it beats a messy one with it |
| **The look** | Two full passes at gate 2b and the critic still says "mobile game" | Fallback in 06 section 5, more masks and visors, fewer faces |
| **A feature** | Not working at gate 5 | Out. Goes to the "Later" list |
| **An approach** | An agent failed twice in the same way | Stop, report, change the plan. No third identical try |

The last row matters most. Sakurai's worst cases are people who struggle quietly until the deadline. [SUB 258, 01:33] Bad news early is part of the job [SUB 029, 02:29].

---

## 6. Documents people really use

### 6.1 What the pros say about documents

- **One picture and two lines per page.** Sakurai's Ultimate proposal has over 200 pages, nearly all with one screenshot or diagram and two lines of text, grouped so people know how far along they are. Never read slides aloud. [SUB 038, 00:33-01:55]
- **No plan B in a proposal.** Choose. "Or we could do this" passes your work to someone else. [SUB 109, 00:13-00:54]
- **Write fast, cut the charts.** [SUB 052, 00:18-00:49]
- **You cannot document your way to a finished game.** Trying to can take as long as making it. [SUB 029, 00:29]
- **One-page designs.** Stone Librande (Diablo III, Spore, SimCity) says design bibles go stale, wikis need constant care, and both chop the design into pieces so that **the links between parts disappear**. People look at headlines and pictures, then at the scroll bar, and leave. His page has: a title that says why it exists, a **date**, one main picture in the middle, short notes around it, much white space, and three levels of importance. If it does not fit, the design is probably too complicated. Start rough, test it on people, then polish. [READ, a paraphrase of the talk with time marks: https://raw.githubusercontent.com/sometimeswedie/one-page-design-skill/main/one-page-visual-design/references/one-page-principles.md] The GDC 2010 talk: [EXTRACT: https://www.gamedeveloper.com/design/video-one-page-designs]. For SimCity he made over 100 such pages [EXTRACT: https://www.gamedeveloper.com/design/pushing-the-limits-in-simulating-a-city-one-page-at-a-time].
- **Outlines for thinking, clean pages for others.** [SUB 137, 01:33]
- **Tell everyone at once.** After instructions arrived upside down through a middle person on Kid Icarus: Uprising, Sakurai had everyone involved with a fighter listen together, usually about 30 people. [SUB 114, 00:13-01:32] For us: one brief file that all agents of a fighter read, never a retold version.

- **The game replaces the big document.** The makers of What Remains of Edith Finch wrote a design document early and then stopped: "the game itself becomes the document eventually". What they kept were small picture pages for one idea, from design to art. [READ: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/0xVYVP0hxME.txt , answer near the end] [CORRECTED: added by the audit]
- **Order beats amount.** The Division's UI team had wiki pages and video tutorials. Their biggest problem was not missing documents but finding them. [READ: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/H1MLtML0np0.txt] [CORRECTED: added by the audit]

**For agents a stale document is worse than for people.** A person notices that it looks wrong. An agent builds it. [INFERENCE]

### 6.2 The set we need, and nothing more

| Document | File | Owner | Who uses it | Kept fresh by |
|---|---|---|---|---|
| **Game on a page** | `docs/GAME.md` | Lead (director) | Everyone, first thing | Changes only at gates |
| **House rules** | `CLAUDE.md` | Lead | Every agent, every session | Under 150 lines, links only |
| **Style guide / art bible** | `docs/STYLE.md` + `docs/style/*.png` | Art lead | Model, animation, effects, UI | Rules checked against real screenshots |
| **Fighter brief** | `docs/fighters/<id>.md` | Game design | Everyone on that fighter | One page. **No numbers** |
| **Move and stat data** | `data/fighters/<id>.json` | Game design | Code, CPU, tests, move list | The only place where numbers live |
| **Move list and frame sheet** | `build/frames_<id>.csv` + in-game list | Generated | Design, QA, players | Script. Never edited by hand |
| **Technical design** | `docs/TECH.md` | Programming | Code agents | Under 4 pages, plus decision notes |
| **Decision notes** | `docs/decisions/0001-title.md` | Whoever decided | Anyone who asks "why?" | Never edited, only replaced by a newer one |
| **Asset list** | `data/assets.csv` | Producer (lead) | Art, audio, QA | A script compares it with the folders |
| **Feature list** | `data/features.json` | Lead writes, QA flips | Everyone | Only the `passes` field may change |
| **Risk list** | `docs/RISKS.md` | Producer (lead) | Lead, client at gates | Re-ranked at every gate |
| **Progress log** | `docs/PROGRESS.md` | Every agent | Next session | One entry per task, newest first |

Rule: **if a fact is in two places, one is generated from the other.**

### 6.3 Templates, ready to copy

**Game on a page**
```
TITLE  |  date  |  gate we are at
Hook, one sentence:
The feeling, three words:
The loop (picture): read opponent -> hit -> launch -> edge fight -> KO -> back in
What only this game does:
What it is NOT (3 lines):
Content, locked: 4 fighters now, 4 later, 1 stage in Stage 2, N stages in Stage 3, modes
How a match is won, in numbers:
```

**Fighter brief** (one page, picture in the middle)
```
NAME | class | hero/villain | date
In one or two words:            What nobody else can do:
Wants to be:  (range, height)   Hates:
Silhouette picture + 3 colours with percentages
Move table: slot | what it is for | risk | one-line picture of the contact pose
Personality in motion: idle, run, win, lose
Sound: material, pitch, voice
Must not look like: (nearest known character, and how we differ)
Open questions: (none left at gate 4)
```

**Move spec with brackets.** Sakurai writes specs in plain words and puts everything that will be tuned in brackets, so programmers know what must be a value and tuners know what it means. [SUB 068, 02:17-03:48]
```
AIR DASH BLAST (special_s)
Hold still for [startup frames]. Move forward at [dash speed] for [dash frames].
First active frame: hit in front, [damage], [angle].
On hit: bounce back [bounce speed], may act after [recovery on hit].
On miss: fall helpless for [helpless frames].
Every [ ] becomes one named key in data/fighters/<id>.json.
```
The code never contains such a number. Changing a value must be visible in the running game in one step: on early Smash games each change cost ten minutes, later one button updated every development machine. [SUB 046, 02:28-03:06]

**Frame data sheet** (generated): `id, name for players, startup, active, end, landing lag, damage, angle, KB base, KB growth, on shield, KO % at centre and edge, range, notes`. Red cells for values outside the budgets in 03 section 11.

**Decision note**
```
0007 Own simulation instead of Godot physics        date, who
Situation: / Choice: / What we rejected and why: / What it costs us: / Undo by:
```
Write one only when a choice touches more than one department or is hard to undo. [INFERENCE] Games use this format from software work [EXTRACT: https://www.gamedeveloper.com/programming/diary-of-a-game-1-capturing-architectural-decisions].

**Technical design:** goals in numbers (60 ticks, frame budget, load time), the map of systems and who may write to what, file formats, how to build and test, technical risks. That is also the usual content in studios. [EXTRACT: https://gamedesignskills.com/game-design/technical-design-document/]

**Handover note** (end of every agent task)
```
Task / Done when / What I made (paths) / How I checked it (evidence files)
What is fake / What I changed outside my folder / What the next person needs / Doubts
```

### 6.4 Art bible: rules you can answer with yes or no

- **What studios put in:** palette, light, camera, proportions, material treatment, animation style, UI, plus technical rules such as sizes, formats and names. [EXTRACT: https://www.diva-portal.org/smash/get/diva2:1120383/FULLTEXT02.pdf , https://blog.makko.ai/art-bible-game-development/]
- **Test for every line:** can someone look at an asset and answer yes or no? If not, the rule is not finished. Fill it from art that exists, not art you dream of. [EXTRACT: https://blog.makko.ai/art-bible-game-development/]
- **A good public example:** Valve's Dota 2 guide. Silhouette readable at a glance and showing the facing direction, darker legs and lighter chest and head, strong contrast at the top, quiet areas between busy ones. [EXTRACT: https://help.steampowered.com/faqs/view/0688-7692-4D5A-1935]
- **When skipped:** each agent invents its own style. Eight good pictures, no game.
- **We:** `ART_DIRECTION_DRAFT.md` is a good start, but lines such as "Everyone keeps a little humour" cannot be checked. At gate 2b turn it into `STYLE.md`: each rule has a number or a yes/no question, one "do" and one "don't" picture from our own renders, and the exact colour table in `data/palette.json`. After gate 3 it is locked. Changes then need a decision note and a list of assets to redo.

### 6.5 Names

- Smash has used one scheme since the first game: **kind first, then strength, then direction**. Attack1, AttackS4, AttackAirF, SpecialHi. Files sort into families and anyone can read them. Player-facing names may differ. No words that part of the team cannot read. [SUB 022, 01:02-04:29]
- Godot's documentation asks for `snake_case` files and folders, `PascalCase` nodes, and assets close to the scene that uses them. Reason: Windows ignores upper and lower case, exported games do not. [READ: https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/best_practices/project_organization.rst]
- "Look like a single person created it, no matter how many people contributed." Unfinished files stay in a separate folder, so nobody builds on them by accident. [READ: https://raw.githubusercontent.com/Allar/ue5-style-guide/main/README.md]

**Our rule** [INFERENCE]: `<owner>_<kind>_<detail>_<nn>.<ext>`, all lower case, English.

| Thing | Pattern | Example |
|---|---|---|
| Action id (data, animation, sound use the same word) | kind_direction | `jab_1, tilt_u, smash_f, air_n, air_b, special_s, throw_d, ultimate` |
| Model | `<fighter>_model.glb` | `skip_model.glb` |
| Sound | `<fighter or shared>_sfx_<action or event>_<nn>.wav` | `shared_sfx_hit_heavy_02.wav` |
| Effect | `fx_<kind>_<size>` | `fx_hit_plasma_l` |
| Work in progress | `wip/<agent>/...` | the build script refuses `wip/` paths |

**Change needed:** 03 section 11.12 uses `f_smash` and 06 uses `nair`. Direction first scatters the families when sorted. Move to kind first **before** any data file exists. Shape names, files, sounds and data keys all use the same word.

---

## 7. Definition of done

Studios keep several levels of "done", because "it works", "we can show it" and "we can ship it" are different things. Standards such as running on the target machine and holding the frame rate belong to every item, not to a separate task. [EXTRACT: Clinton Keith, https://blog.agilegamedevelopment.com/2013/10/defining-done.html] **Without it,** one person's "finished" is the next person's "half ready", and the gap appears in beta.

| Level | Meaning | Needed at |
|---|---|---|
| **Rough** | In the game, right timing, block shapes, named correctly, listed as rough | Gates 2a, 4 |
| **Working** | Real function, tests pass, stand-in art allowed | Gate 5 |
| **Final** | Meets the style guide, seen in the real camera at match distance, has sound and effect, frame rate kept | Gate 3 for the slice, gate 6 for all |
| **Locked** | Reviewed by someone who did not make it. Changes need the lead's OK | Gates 6, 7 |

**A move is final when** all of these are true:
- [ ] data file passes the schema check, no number in code
- [ ] first active frame and contact pose match on screen
- [ ] whiff, hit, shield, and both facing directions looked at in rendered strips
- [ ] cannot be repeated forever in the bot test
- [ ] freeze, shake, mark, sound and rumble are set and in the right order of importance
- [ ] readable as a black shape at 64 px
- [ ] CPU uses it, move list shows it
- [ ] evidence files saved: strip image, test output

**A fighter is final when** all moves are final, plus: idle, run, turn, hurt (light, medium, heavy, launched), shield, dodge, ledge, taunt, win and lose, select picture, HUD face, 2 colour sets, name call, no clipping in 10 random freeze frames, and win rate against each other fighter is inside the target band in bot matches.

**Two rules for agents** [READ: https://raw.githubusercontent.com/chyornyy/anthropic_engineering_md/main/anthropic_engineering_blog/Effective%20Harnesses%20for%20Long-Running%20Agents.md (copy of an Anthropic article), https://github.com/anthropics/cwc-long-running-agents]:
1. Every line in `features.json` starts as `"passes": false`. An agent may only flip that field, and only after opening evidence such as a screenshot or a test log. Never delete or reword a line. One feature at a time.
2. The builder never grades its own work. A new agent without write access judges it, seeing only the brief, the evidence and the style guide.

**A verdict belongs to one version.** If the data changes after an approval, the approval is out of date. One AI game project stores a fingerprint of the data with every verdict, and the check fails when it no longer matches. [READ: https://github.com/silbaram/ai-agent-studio/pull/91] We do the same: `verdict + hash of data/fighters/*.json`.

---

## 8. Scope

### 8.1 What scope costs in this genre

**One Skullgirls fighter, 2013 crowdfunding budget** [EXTRACT: https://www.neogaf.com/threads/the-exact-cost-and-breakdown-of-adding-a-character-to-skullgirls-150k.515688/ quoting https://kotaku.com/it-will-blow-your-mind-to-see-how-much-it-costs-to-add-5986592]:

| Item | Dollars | |
|---|---|---|
| Staff, 8 people, 10 weeks | 48,000 | making |
| Animation and clean-up contractors | 30,000 | making |
| Audio implementation / voice / hitbox contractors | 5,000 / 4,000 / 2,000 | making |
| Testing | 20,000 | checking |
| Console certification | 10,000 | checking |
| Platform fees, physical rewards | 31,000 | selling |
| **Total** | **150,000** | adds up [COMPUTED] |

Making costs 89,000, which fits the studio's own statement of about 90,000 [EXTRACT: https://www.siliconera.com/skullgirls-characters-cost-250k-each-to-create-heres-why-squigly-is-cheaper/]. **Testing and certification together add a third on top of making.** [COMPUTED: 30/89] And 8 people for 10 weeks is 80 person-weeks for one fighter. Guilty Gear Xrd is reported at about two months of modelling plus two months of animation per character. [EXTRACT, forum recap: https://www.neogaf.com/threads/guilty-gear-xrds-artstyle-gdc-talk.1026430/]

**Testing grows faster than the roster.** Ultimate has 89 fighters, so about 8,000 pairings before moves, items and stages are counted. [SUB 136, 00:44] For us, with mirror matches: 4 fighters = 10 pairings, 8 fighters = 36. [COMPUTED]

**Our list** (06 and 07 give about 45 actions and 110 poses per fighter) [COMPUTED]:

| | 1 fighter | 4 fighters | 8 fighters |
|---|---|---|---|
| Actions | 45 | 180 | 360 |
| Unique poses | 110 | 440 | 880 |
| Specials + ultimates | 5 | 20 | 40 |
| Pairings to balance | 1 | 10 | 36 |

### 8.2 What goes wrong

- A study of 155 postmortems lists the most common troubles as unexpected obstacles (37%), schedule (25%), development process (24%) and game design (22%). [EXTRACT: https://www.microsoft.com/en-us/research/wp-content/uploads/2016/06/washburn-icse-2016-2.pdf , numbers via https://arxiv.org/pdf/2001.00491] A smaller study of 20 found scope, feature creep and cutting features on top, and more management problems than technical ones. [EXTRACT: https://arxiv.org/pdf/2001.00491]
- **Street Fighter V** launched without an arcade mode and with 16 characters. Capcom's producer later admitted the game was incomplete. The next game was shaped by that lesson. [EXTRACT: https://en.wikipedia.org/wiki/Street_Fighter_V , https://automaton-media.com/en/news/20240219-27387/] For us: menus, CPU opponent, rematch and options are part of the game, not extras.
- **Even Smash cuts.** Ultimate dropped trophies because of labour cost and did not repeat Brawl's story mode. The new Spirits mode reused existing parts. [SUB 160, 06:12-07:24]

### 8.3 Our scope rules

1. **The list is locked at gate 1:** 4 fighters, 1 finished stage in Stage 2, the modes in the brief. Four more fighters exist as designs only.
2. **One slot may stay open, if it is named.** Ultimate kept one place free for a new Pokemon. [EXTRACT: https://nintendosoup.com/sakurai-all-74-smash-bros-ultimate-fighters-were-decided-from-the-beginning/]
3. **New ideas go to `docs/LATER.md`.** An idea enters only if something of equal size leaves.
4. **Cut order, decided now:** extra stages, second colour sets, intro scenes, extra taunts, stage hazards, extra options pages, win-pose variants. **Never cut:** hit freeze, hit sounds, readable shapes, controls, CPU opponent, rematch.
5. **Cut the item, not the quality.** Three finished fighters beat four uneven ones. If this happens, tell the client before, not after.
6. **Trimming is the director's job.** Almost every finished game is the result of it, and it depends on early, honest information. [SUB 258, 01:11]

### 8.4 Keep the machine running

- **Decide on the spot.** Every minute of waiting is unsolved time. Small corrections often are better than one late big one. [SUB 191, 00:23-01:55]
- **Tickets with one holder,** a state and a "done when". Avoid long chains where each waits for the one before. [SUB 094, 00:47-01:52]
- **Change of spec** costs finished work and mood, so avoid it, but do not defend an idea that fails. [SUB 029, 00:14-02:15]

---

## 9. Communication that replaces meetings

| Studio habit | Why | Our version |
|---|---|---|
| Daily report by the director, three to five topics, with one screenshot. Most people read it, unlike group mail [SUB 123, 00:22-01:42] | One picture of the whole, shared mood | Top entry of `docs/PROGRESS.md`: one picture, what changed, what is broken, what is next |
| Each department shows its work every few months [SUB 043, 01:52] | Nobody feels like a maker of one screw | After each batch: one contact sheet with all departments' work side by side |
| Feedback in front of everyone [SUB 114, 01:06] | All learn from one correction | Every correction from the critic goes to `docs/STYLE.md` or a decision note, not only to the agent concerned |
| Board for suggestions [SUB 123, 04:01] | People see problems the director misses | "Doubts" line in every handover note, read by the lead |

---

## 10. Risk list

Steve McConnell's format: a short ranked list, reviewed about every two weeks, showing this week's rank, last week's rank, weeks on the list and progress. [EXTRACT: https://users.csc.calpoly.edu/~jdalbey/206/Templates/risksList.html] The value is in ranking it again, not in having it. For us: at every gate. First version [INFERENCE, building on 06 section 12]:

| # | Risk | Early sign | What we do | Retired at |
|---|---|---|---|---|
| 1 | Fight does not feel good, and nobody here can play it live | Client plays once and stops | Grey-box build to the client as early as possible, bots for numbers | 2a |
| 2 | Look reads as "mobile game" or "cheap 3D" | Critic cannot tell it from stock art | One pose first, no animation before it passes | 2b |
| 3 | Human faces, hair, cloth by code | Face looks dead in the first render | Choose first fighter with mask, visor or non-human head | 2b |
| 4 | Godot missing on this machine | Download refused | Ask now. Without it no gate after 1 | 2a |
| 5 | Agents drift apart in style | Two assets need two different fixes | One style guide, small team until gate 3, contact sheets | 3 |
| 6 | "Finished" work that never ran | Report without evidence files | `features.json`, fresh reviewer | every gate |
| 7 | First fighter eats everything | Third rework of the same action | Cost sheet, cut order, rough pass of all four | 4 |
| 8 | Fighters too similar | Same best answer in most situations | Compare all four in grey | 4 |
| 9 | Looks too close to a known character or name | Someone says "that is X" | Look-alike check in the brief, search the name | 1 |
| 10 | Sound cannot be judged here | Client says it hurts | Measure loudness, client listens at gates 2a, 3, 6 | 6 |
| 11 | Late change breaks balance | Win rate jumps after an "art only" change | Verdict fingerprints, 200 bot matches per build | 7 |
| 12 | Client gets surprised | Long silence, big reveal | Gate cards | every gate |

---

## 11. From alpha to launch

**Bugs.** Sakurai's classes: **S** = freeze or damaged save, **A** = the player cannot go on, lower classes may be left alone on purpose. Everyone tests the newest daily build only. The person best able to fix it gets it, which is often an artist or animator. Resolved tickets are kept. Smash sometimes ran CPU battles all night to find bugs. [SUB 208, 00:36-03:12] Trouble spots: grabs and throws, ultimates that change the scene, V-shaped ground. [SUB 136, 01:42-02:20]

**When is it ready?** Software teams watch for the moment when bugs are fixed as fast as they are found and the list touches zero for some days in a row. [EXTRACT: http://technicalgamedesign.blogspot.com/2011/06/zbr.html] Ours: two builds in a row with no new S or A bug from 200 bot matches plus a fresh reviewer.

**Do not count on patches.** Improvements do not help if players have already left. [SUB 231, 03:31]

**Certification rules are useful even for a free PC build.** Typical failures: a pad is unplugged, the system sleeps and wakes, saving is interrupted, wrong button pictures are shown. [EXTRACT, vendor blogs: https://www.juegostudio.com/blog/console-certification-failures-outsourced-games , https://playproof.studio/blog/console-certification-trc-xr-lotcheck] The official lists are under non-disclosure.

Our own check at gate 7 [INFERENCE]:
- [ ] unplug a pad in a fight: the game pauses and says which player, plug in: it goes on
- [ ] window loses focus, or minimised: pause and silence
- [ ] two pads, one pad and keyboard, two people on one keyboard
- [ ] button pictures match the device used last
- [ ] save file missing, damaged, read-only: the game still starts
- [ ] 1280x720, 1920x1080, 2560x1440, ultrawide, windowed and full screen
- [ ] flash and shake settings work, sound sliders reach zero
- [ ] quit is possible from everywhere, no screen without a way back
- [ ] starts from a fresh folder on a machine without Godot
- [ ] licences of fonts and tools are listed

**If the client ever wants Steam** (not in the brief): a "coming soon" page must be up at least two weeks before release, the page review takes about 3-5 business days, the page is reviewed before the build, builds normally take 3-5 days but have recently taken up to 12, and someone must press the release button. [EXTRACT: https://partner.steamgames.com/doc/store/releasing , https://partner.steamgames.com/doc/store/review_process , https://partner.steamgames.com/doc/store/coming_soon] **Content made with generative AI that ships in the game or its marketing must be declared**, and players see it on the store page. [EXTRACT: https://store.steampowered.com/news/group/4145017/view/3862463747997849618 , https://www.gamedeveloper.com/business/valve-tweaks-and-clarifies-ai-disclosure-rules-for-steam] Tell the client now, since our whole production is AI-made.

**After gold:** half a page. What went well, what went wrong, what the next four fighters should cost according to our own cost sheet.

---

## 12. What WE should do, in order

1. **Rename the action ids** to kind first and fix 03 section 11.12. Before any data exists.
2. **Create the empty document set** of section 6.2 with the templates of 6.3. Turn `ART_DIRECTION_DRAFT.md` into checkable rules at gate 2b.
3. **Write `features.json`** from the brief: every line failing. Include the dull ones: rematch, pad unplugged, options, exit.
4. **Run gates 2a and 2b side by side** with a small team.
5. **Send the grey-box fight to the client** and ask one question: "Do you want another round?"
6. **Tell the client the two changes to their stage plan** and why: a grey-box opponent in Stage 2, and a rough pass of all four at the start of Stage 3.
7. **Keep the cost sheet during the first fighter,** then set the real size of Stage 3 from it.
8. **Fan out only after gate 3,** one brief per fighter, one owner per file.
9. **Every gate:** fresh reviewer, evidence files, four-value verdict with data fingerprint, risks ranked again, one gate card.
10. **Lock features at gate 5 and content at gate 6.** The big critique pass that the brief demands comes after gate 6, so it judges the real game.

---

## 13. How sure is this?

**Opened and read** (strong): Sakurai subtitles 022, 027, 029, 038, 043, 046, 052, 068, 083, 087, 088, 094, 109, 110, 114, 123, 125, 136, 137, 139, 160, 187, 191, 208, 220, 231, 234, 235, 258, and parts of 261. Godot project organisation page. Allar style guide (parts). One-page principles (paraphrase of Librande). Copy of Anthropic's article on long-running agents, and Anthropic's example repository. Claude-Code-Game-Studios gate files, GameDirector readme, ai-agent-studio pull request 91, the vertical-slice lesson of gamedev-superpowers. The AI-game projects are young. GameDirector itself says its method has not been run end to end on a real game. Use them as ideas, not proof.

**Read since, as a transcript:** Donovan's vertical slice talk [CORRECTED].

**Search text only** (weaker): Cerny, Gilbert, Keith, Ismail, Cain, Perry, Librande's own slides, McConnell, Valve, Splatoon, Skullgirls, Xrd, Street Fighter V, Supercell, Anthem, République, Steam rules, the postmortem study.

**Not found or not settled:**
- The full text of Cerny's talk and the year split of his numbers. Venue of the talk differs between sources.
- Richard Lemarchand's "A Playful Production Process" covers exactly our phases (vertical slice, macro chart, alpha, beta), but I saw only its table of contents and a few lines. [EXTRACT: https://mitpress.ublish.com/book/a-playful-production-process-for-game-designers-and-everyone]
- No public, step-by-step production plan from Capcom, Bandai Namco, NetherRealm or Arc System Works was found. The Skullgirls budget is the best hard evidence for this genre, and it is from 2013.
- How long a gate takes with AI agents. Nobody knows until the cost sheet of the first fighter exists.
- All gate and kill thresholds are ours and untested.

**To open these pages later,** the network settings must allow: www.slideshare.net, archive.org, media.gdcvault.com, www.gamedeveloper.com, ltpf.ramiismail.com, grumpygamer.com.
