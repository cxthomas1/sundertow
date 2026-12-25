# 08. How Sakurai actually runs a production

Checked 2026-12-25. Files 01 and 02 cover his design and presentation advice. This file covers the part they skipped: planning, specs, supervision, team, tuning, testing, finishing and marketing.

## 0. How to read this

**Source.** The 261 episodes of "Masahiro Sakurai on Creating Games", read as official English subtitles. The subtitles were captured by OCR (text recognition from the video picture) in https://github.com/flossbud/sakurai-game-design, so a few words are garbled. I read text, not video: anything only shown on screen is missing.

**Marks.**

| Mark | Meaning |
|---|---|
| [READ nnn mm:ss] | I opened the transcript of episode nnn. The time is where that passage starts. Each mark is a link to that second of the video (list at the end of the file) |
| [EXTRACT: url] | Seen only as search result text. Weaker |
| [INFERENCE] | Our own conclusion |

Everything in a **"We do"** column or list is [INFERENCE]: our translation to one AI lead, parallel AI agents and one client. Text in "quotation marks" next to a mark was checked by script against the transcripts.

**Words.** *Planner* = the Japanese industry's word for a game designer who writes specs and tunes values. *Parameter* = a number that sits outside the code so it can be changed quickly. *Supervision* = the director checking work and asking for changes.

**Limit.** This is one director describing his own habits, mostly on Smash-sized teams with a publisher behind him. He says himself that directors all work differently [READ 070 00:18]. Section 13 lists what not to copy, section 14 what he never covers.

---

## 1. The short version: 12 working rules

1. **Do not start production until one sentence says what is fun.** He calls it a lighthouse: details may change, that may not. [READ 187 00:46] [READ 187 01:35]
2. **Prove the rules with something small and ugly.** The Smash prototype had no special moves, dodges or items, but the rules already worked. [READ 027 01:33]
3. **The director hands over pictures and frame numbers, not adjectives.** 70 to 80 pages of posed-figure images per fighter. [READ 014 02:59]
4. **Four facts start every attack:** standby pose, attack pose, first attack frame, total frames until cancel. [READ 036 02:26]
5. **Anything tunable is named in the spec in [brackets]** and lives outside the code. [READ 068 02:34] [READ 068 03:22]
6. **Feedback is given to everyone involved at once,** never passed along by one person. [READ 114 00:49]
7. **Every review request is answered the same day, in the order received.** [READ 177 00:45] [READ 177 01:05]
8. **One person decides, now.** No votes, no "later". Then correct in small steps. [READ 158 00:04] [READ 191 01:37]
9. **Report trouble early.** The worst case is learning on the deadline that someone was stuck. [READ 258 01:33]
10. **Play the build every day.** Half an hour at lunch, multiplayer. [READ 220 02:39]
11. **Tune by protecting what makes a fighter different,** not by levelling. [READ 218 00:15]
12. **Tune on the real build.** Two of his games shipped too hard or too demanding because the final speed differed from the machine he tuned on. A third had the same symptom, cause unknown. [READ 141 00:32] [READ 141 01:53] [READ 141 02:12]

**The biggest warning for us** is Kirby Air Ride. Courses and machines were mostly ready while the game itself did not work: "After a year of delegating the development, not even a single Warp Star worked right." [READ 059 03:59] He came back as director, rewrote the specs, and the team rebuilt it in three and a half months. [READ 059 04:22] Parallel agents can produce exactly this: a pile of finished parts and no game. See section 4.

---

## 2. The process from idea to release

He never presents this as one chart. I assembled it from the episodes, so the content is his, the phase names and the tidy order are mine. [INFERENCE for the grouping]

| Phase | What happens | Why | When it is skipped | We do |
|---|---|---|---|---|
| **1. Concept** | One plain sentence that gives the game its appeal and direction. Usually a problem to solve [READ 040 00:04]. He takes something fun apart, asks why it is fun, and rebuilds it [READ 057 00:04] | On long projects people forget what was supposed to be fun [READ 187 00:04] | You drift, and months of art and code get thrown away [READ 187 01:16] | Put the sentence at the top of CLAUDE.md. Every agent brief repeats it. A change that weakens it is refused |
| **2. Proposal** | Written alone and fast, then shown (section 3) | A strong pitch gets money and people [READ 161 00:52] | Rejected or cancelled | The pitch document in Stage 1 |
| **3. Prototype** | Smallest playable proof (section 4) | Nobody can see the fun on paper [READ 187 02:01] | The Air Ride case | Grey blocks before final art |
| **4. Staffing and documents** | While the Brawl team was being hired, he wrote the design documents and pitched each character to its original creator [READ 132 05:00] | The team starts with something concrete [READ 100 16:51] | People wait or guess | The lead writes specs before starting any agent |
| **5. Breakdown** | A full list first: every animation with length and hit timing [READ 014 00:43]; for Ultimate, 70 to 100 planned changes per fighter covering graphics, audio, moves and animation [READ 160 03:41] | The list becomes the tickets | Forgotten work appears late | One checklist file per fighter, made by the lead |
| **6. Production** | A ticket for each step: spec, model and rig, animation, code, effects, sound, balance [READ 094 01:02] | Always clear who holds what [READ 094 00:47] | Things fall through the cracks | `TASKS.md`, one owner per row |
| **7. Daily loop** | Report, reviews, lunch match (section 6) | Direction stays shared | People feel like cogs [READ 043 02:35] | Section 11 |
| **8. Tuning** | Play testers find, planners adjust, director guards identity (section 9) | Values change until the very end [READ 068 01:12] | Bland or broken fighters | Section 9 |
| **9. Bug phase** | Dedicated testers, latest build, severity classes (section 10) | Fixing one bug creates others [READ 136 03:18] | Crashes ship | Section 10 |
| **10. Master and patch** | Finish, release, patch only what must be fixed | A patch does not win back players who already quit [READ 231 03:31] | - | Treat Stage 3 as a real release |
| **Alongside: marketing** | "Development and marketing are multiplicative." [READ 080 01:56] | "An unknown game may as well not exist." [READ 080 00:25] | Good game, no players | Section 12 |

Costs are highest near the end, because testing and marketing need the most people. If a project should stop, stop early. [READ 110 02:04] For us: cut a weak fighter at the spec or grey stage, not after its art is done.

**One fighter takes at least a year with several people,** and tuning may continue to release. [READ 107 00:04] We work differently, but the ratio matters: a fighter is the most expensive unit in this game. Four excellent fighters beat eight average ones. [INFERENCE]

---

## 3. Proposal and spec: the two documents

### 3.1 The proposal (to get a yes)

| What he does | Source |
|---|---|
| Slides. One picture and two lines of text on each | [READ 038 00:33] |
| Over 200 slides for Ultimate, shown fast. Page count is not the problem, slowness is | [READ 038 00:53] [READ 038 01:23] |
| Numbered categories, so people know how far along they are | [READ 038 01:40] |
| Never reads the slide aloud | [READ 038 01:55] |
| No grand vision, no graphs, no market research, no plan B | [READ 052 00:49] |
| Start with the ideal version, fix problems later with the team | [READ 109 01:07] |
| Finish it alone before talking about it, because talking releases the pressure | [READ 144 00:39] [READ 144 01:43] |
| Do not explain it by naming other games: people will want the original, and each generation pictures something else | [READ 161 01:29] [READ 161 01:51] |
| Meteos used moving slides to show how the blocks launch | [READ 074 02:58] |

**When skipped:** a document that says "or we could do this" pushes the decision onto the people least able to make it. [READ 109 00:13]

**We do:** pitch pages with one image and two lines, one recommendation per question. The client may ask for alternatives, the pitch does not offer them unasked, except where the brief demands a choice (8 fighters to pick from).

### 3.2 The spec sheet (to get it built)

The chain in his words is short: idea, planner writes the spec, programmer builds it, then the planner gets it back and tunes the numbers to the end. [READ 068 00:56] [READ 068 01:12]

**Three rules for writing parameters** [READ 068 02:34]:

1. Describe the value in plain language.
2. Put it in [brackets]. Everything in brackets must become a parameter.
3. Write the number as an O (a blank to fill in later).

His example: "Initiate movement at [Special startup X-velocity is O]." [READ 068 02:53] A separate list then holds every bracketed name with its value. [READ 068 03:22] This suits unique moves. Values that every move has, such as damage, live in the shared table. [READ 068 04:22]

**Also:**

- State units. Speed must mean the same to everyone. [READ 084 02:17] (Ours: `u` and frames, see 00-summary.)
- Keep specs in a collapsible outline: fighter, then move, then details. [READ 137 00:47]
- A designer's spec often protects the developers instead of the player. His answer: "Players aren't concerned about why developers do what they do." [READ 021 00:53]
- Check ground and air versions of every special separately. They drift apart. [READ 253 03:39]

### 3.3 File and move names

He uses the same scheme since the first Smash: type, then strength number, then direction. `Attack11`, `AttackS4`, `AttackAirF`, `SpecialHi`. [READ 022 01:49] [READ 022 02:07] [READ 022 02:22] Direction goes last so the list sorts into groups. [READ 022 02:42] A newcomer must understand a name at first sight. [READ 022 03:54]

**When skipped:** the sorted list is "a huge mess" [READ 022 02:56], and people who join later cannot read it.

**We do:** adopt it as is. It is a plain naming pattern, and new agents join with no memory every time.

---

## 4. Prototypes: what he proves first

| Prototype | What it contained | What it left out | What it decided |
|---|---|---|---|
| **Kirby (1990)** | Character art moving in the development tool while the concept was still being written [READ 100 03:04] | - | Kirby's look stayed almost the same to release |
| **Kirby Super Star** | Poses and full move lists drawn in the old tool while waiting for the new console's tools [READ 100 15:49] [READ 100 16:19] | The real hardware | The Fighter ability's move set was mapped there [READ 100 16:33] |
| **Dragon King (became Smash)** | Smash attacks, mid-air jumps, shields, dashes, aerials in five directions, Battlefield layout [READ 027 01:45] [READ 027 01:54] | Special moves, dodges, items, known characters [READ 027 01:33] | The damage and ring-out rules |
| **A second game at the same time** | A remote-controlled robot adventure [READ 027 00:56] | - | Both were praised. The fighter was chosen because it could be finished sooner [READ 027 02:48] |
| **This video series** | Three complete episodes, including game footage | The other 250 | Whether he could do it at all, and the talk with Nintendo [READ 261 13:06] [READ 261 13:32] |

Dragon King was made by three people: Sakurai did design, graphics, modelling and animation, Iwata the code, one other person the audio. [READ 027 00:56] [READ 027 01:13] Iwata wrote it on days off. [READ 259 03:25] Independent support: Iwata said he programmed on weekends. [EXTRACT: https://www.nintendo.com/en-gb/Iwata-Asks/Iwata-Asks-Super-Smash-Bros-Brawl/Volume-7-Once-in-a-Lifetime-Experience/1-Dragon-King-The-Fighting-Game/1-Dragon-King-The-Fighting-Game-226141.html]

**Kid Icarus: Uprising.** Neither the series nor my searches describe a prototype. What he does tell: the concept came first and the Kid Icarus characters were added at the end of the proposal [READ 125 02:21], the 3DS hardware was unfinished and unstable [READ 125 11:33], and the team came from many companies: "Even the obvious tasks couldn't get done, and people argued over the strangest things." [READ 125 12:08] That failure produced his group feedback system (section 6).

**The pattern [INFERENCE].** He tests two different things with two different prototypes: *does the rule work* (Dragon King, ugly) and *can we make one unit to final quality* (the three pilot episodes, polished). The project needs both, in that order.

**We do:**

1. **Rule prototype:** two grey fighters with 5 attacks each, one flat stage, damage, launch, ring-out, freeze. No art. Gate: a CPU match runs start to finish and the client can play it.
2. **Quality pilot:** one fighter and one stage at final quality. This is Stage 2 of the brief.
3. **Never let art run ahead of play.** No second fighter gets final art until the first one is fun with final art.
4. Every day ends with a build that plays a whole match. If it does not, nobody makes new art.

---

## 5. Team: who does what, and who hands to whom

### 5.1 Roles, from "Jobs in Game Development"

| Role | What he says it does | Source | Who plays it here |
|---|---|---|---|
| Director | One per team. Ideas, almost all final decisions, supervises everything | [READ 050 00:32] | Lead agent |
| Producer | Money, staffing, marketing, the company's view across projects | [READ 234 01:20] [READ 234 01:45] | The client (scope, approval, release), with the lead preparing the facts |
| Planner / designer | Turns ideas into specs, balances, writes scripts, runs testing | [READ 050 01:08] | Lead for specs, a tuning agent for values |
| Programmer | Builds from specs, pulls all assets together | [READ 050 01:30] | Engine agent, gameplay agent |
| Modeller, artist, animator, rigger | Four different skills. Animation teams are often large | [READ 050 01:48] [READ 050 02:41] [READ 050 02:58] | Fighter agent, stage agent |
| Effect designer | Dust, hits, trails, fire. Needs its own sense of motion | [READ 050 02:58] | Effects agent |
| Sound: music, effects, voices | Three separate jobs | [READ 050 03:13] | Audio agent |
| UI | A mix of planner, artist and programmer | [READ 050 04:09] | UI agent |
| Technical operations | Servers, tools, support | [READ 050 04:09] | Lead, build scripts |
| Manager | Schedule, blockers, people | [READ 050 04:29] | Lead, `TASKS.md` |
| Play tester | Finds what feels wrong or needs tuning | [READ 050 04:49] | CPU matches for numbers, the client for feel |
| Bug tester | Finds and reproduces faults | [READ 050 05:07] | Fresh QA agent that wrote none of the code |
| Footage specialist | Records trailers | [READ 050 05:25] | Capture script plus lead |

**Teams are cut by product, not by job.** The "fighter team" has planners, programmers, modellers, animators, effects and sound people together. [READ 050 06:04]

**We do:** one agent team per fighter or stage that owns it from model to sound, plus thin shared owners for engine, effects library, audio and UI. Splitting purely by department would create the most handoffs for the least gain.

### 5.2 Ten people do the work of seven

"10 people can generally produce seven people's worth of work" [READ 088 00:04] because running a team is itself work, and the best workers turn into supervisors who no longer produce. [READ 088 01:01] The larger the team, the longer it takes to agree. [READ 088 01:31]

**We do:** agents are cheap to start, but the lead's attention is not. Limit parallel work to what the lead can review the same day. If the review queue grows, start no new agents. Remote work cost his team roughly 30% by his own estimate, mainly in shared understanding, equipment and joint play testing. [READ 066 03:58] [READ 160 10:24] Agents are the extreme case: fully remote and without memory, so the written material in section 6 is not optional.

### 5.3 Handoffs

| From | To | What | Done when |
|---|---|---|---|
| Director | Planner or whole fighter team | Idea and spec, explained to everyone at once [READ 114 01:06] | No "or" left, all four timing facts present, parameters in brackets |
| Planner | Programmer | Spec sheet [READ 068 00:56] | Programmer can list every bracketed value back |
| Programmer | Planner | Working move plus external values [READ 068 01:12] | Values change without touching code, no known bugs |
| Director | Animator | Animation list, posed images, frame numbers [READ 014 00:43] [READ 014 01:42] | Contact pose image exists for each attack |
| Modeller and rigger | Animator | Model and rig. The animator cannot begin without it [READ 094 01:31] | Test poses work without tearing |
| Animator | Designer (hitboxes) | Move whose attack crosses the centre line, strong pose on the contact frame [READ 225 00:41] [READ 225 01:31] | Hitbox and picture agree in a frame-by-frame check |
| Style lead | Modellers, lighting | A few image boards [READ 130 00:47] [READ 130 01:08] | New asset next to the board looks like the same game |
| Any department | Director | Review request when the work is finished [READ 177 00:25] | Contains images and what to look at |
| Director | Sound director, then composers | Feedback goes through one person who speaks music [READ 127 02:44] | The brief names situation, strength and a reference |
| Tester | Manager, then the right owner, then the tester again | Bug ticket with steps to reproduce [READ 208 01:15] [READ 208 01:55] | The tester confirms it in several setups |

Do not chain everything. If work is late, the next person starts with what exists, but it is better to plan fewer direct dependencies. [READ 094 01:31]

**We do:** each fighter agent starts from the shared test rig and a grey model, so animation, effects and sound do not wait for the final mesh.

---

## 6. Supervision and feedback

This is the most detailed and most useful part of the series for us.

### 6.1 Explain it to everyone at once

**What he does.** Since Smash for 3DS/Wii U, everyone involved in a character attends his feedback: planner, programmers, modellers, animators, effects, sound, team leaders. [READ 114 01:06] A big screen shows the build. About 30 people on average, up to 50, and anyone else may sit in. [READ 114 01:32] He uses a microphone and takes questions at the end. [READ 114 01:45]

**Why.** On Kid Icarus he told one planner, who told the programmers, and the result came back as the opposite of what he wanted. [READ 114 00:13] In a group, people also learn from feedback on others' work. [READ 114 02:06]

**Cost.** More meetings, so they must be fast. [READ 114 02:54]

**We do:** agents cannot sit in a room and do not remember yesterday. So the room is a file. Every feedback note goes into one shared `FEEDBACK.md`, not only to the agent it concerns, and every agent reads it before starting. A lesson that applies twice becomes a rule in the style guide.

### 6.2 Show, do not describe

**What he does.** He retouches the picture himself and sends it back. It takes five to ten minutes, faster than words, and he does it with a mouse. [READ 090 01:32] [READ 090 02:21] The artist then makes the real version. [READ 090 02:36] For animation he photographs a posed figure. [READ 253 01:33] For sound he uses agreed words such as "strong attack", comparisons ("like a jet engine") or a link, and avoids "more clang". [READ 185 00:30] [READ 185 00:48] [READ 185 01:03]

**What his notes look like.** Typical ones from episodes 165 and 253, all small and checkable:

| Department | Example note |
|---|---|
| Animation | Move the weight forward and improve the silhouette [READ 165 03:27]. Wings folded in two frames, add frames for impact [READ 165 07:33] |
| Collision | Still hits after the attack looks over: shorten it [READ 165 03:59] |
| Effects | Bright effects vanish on bright stages, mix in dark parts [READ 253 03:25]. Effects hide the fighters, reduce them [READ 253 02:04] |
| Stage | Fighters in shadow disappear, compare in grey [READ 165 08:29]. Contrast should be strong near and weak far [READ 253 06:50] |
| UI, adverts, banners | He checks those too [READ 165 10:14] [READ 165 10:54] |

**We do:** every visual note is a picture: the screenshot with the problem marked, or a quick paint-over, plus one sentence naming the change. "Make it more dynamic" is not a valid note.

### 6.3 Same day, in order received

**What he does.** Finished work arrives as an email titled "Review Request". First come, first served. [READ 177 00:45] Everything is answered within the day. [READ 177 01:05] Fast replies also make a second and third round possible. [READ 177 01:43] He keeps mornings or a fixed time for his own work. [READ 177 02:35] On this video series he set a rule: arrive by 8 PM for an answer that day, because late requests were wearing him down. [READ 261 28:38] [READ 261 28:55]

**When skipped:** one late decision puts a whole team behind. [READ 177 01:43]

### 6.4 When to stop

He expects several rounds. Each video of the series took about six to eight. [READ 261 29:32] But he also stops: a broken wooden wall in Kazuya's stage needed round after round [READ 224 01:36], and his rule for such cases is to accept it and move on. [READ 224 02:59] "My goal isn't to make everything in the game conform to my ideals" [READ 224 03:17]. If the result is different from his idea but good, he approves it. [READ 224 02:40]

Two more habits:

- Ask for a change that is too big, then pull back. Small requests produce half steps. [READ 224 03:36]
- Spend effort where players look. He stopped the stage team when they made car tyres turn in the far background. [READ 044 02:07]

**We do:** after the third round on the same item, the lead must choose: accept, rewrite the request, or cut the item. No fourth identical round.

### 6.5 Keeping everyone informed

| Tool | What it is | Why | Source |
|---|---|---|---|
| Daily Report | One page a day by the director: progress, news, 3 to 5 topics, checklists, things to fix. Comments open | Team emails go unread. A daily page gets read | [READ 123 00:22] [READ 123 01:42] |
| Screenshot of the Day | One picture from the build, including unfinished work | Shows the whole team where the game stands | [READ 043 01:34] [READ 123 03:23] |
| Project presentations | Every few months each team shows its work | People see the product, not only their screw | [READ 043 01:52] [READ 043 02:35] |
| Opinions board | Anyone can write what is wrong. He answers there | The time to object is during development | [READ 060 02:14] |
| Problem plus proposal | Bring the possible solution with the complaint | Keeps the talk useful | [READ 060 01:57] |

His own day on a project: up around 8, write the daily report, clear overnight checks, supervise all day, finish everything before stopping at about 6:30 PM. [READ 261 26:30] [READ 261 27:09]

---

## 7. Decisions, changes and cuts

| What he does | Why | When skipped | We do |
|---|---|---|---|
| Decides on the spot, and does the research himself if something is missing [READ 191 02:06] | Every minute of waiting leaves the issue open [READ 191 01:21] | Teams argue about how to raise a problem instead of raising it [READ 029 03:50] | The lead decides within the same work cycle and writes one line in `DECISIONS.md`: what, why, what would change it |
| Does not vote on design [READ 158 00:04] | Majority ideas are the safest, so the most ordinary [READ 158 01:01]. In Metal Gear Solid 3 only about four people backed the wound-treatment idea, and it worked [READ 158 00:44] | Mediocre game | Critic agents give reasons, not votes. Three agents agreeing is not evidence, they think alike |
| Needs complete, true information [READ 258 01:33] | A wrong premise makes every following step wrong | See Air Ride | A report must say what was *not* tested. "Done" without a picture, log or test result counts as not done |
| Avoids spec changes, but never defends a bad idea [READ 029 00:14] [READ 029 02:15] | Changes waste work and discourage people | Pushing on with something that is not fun | Spec changes are allowed until final art starts. After that they need a written reason |
| Trims [READ 258 01:11] | Every finished game is the result of trimming | Late, unfinished, bloated | A cut list exists from day one, weakest item first |

**Things he cut:** trophies in Ultimate (labour cost) [READ 160 06:44]; a hands-on tutorial in Ultimate (schedule), which he still regrets [READ 173 01:49]; a whole scenario of Kirby Super Star (schedule and memory) [READ 020 06:03]; Ice Climbers on 3DS (hardware) [READ 135 01:51]. On 3DS, 60 frames per second was the fixed point and everything else was reduced until it held. [READ 135 08:33]

**We do:** 60 simulation ticks per second and the feel constants in 00-summary are fixed. Content is what gives way.

**Say it early.** He gives this advice in at least three episodes [READ 029 02:15] [READ 060 01:04] [READ 258 01:53]. If a team member had said "I am stuck" sooner, a solution probably existed. For agents: stop and report after two failed attempts at the same thing, instead of quietly delivering something that only looks right.

---

## 8. Build the tuning bench before the content

**What he does.** Code is the bones, parameters are the muscles. [READ 046 01:14] Everything tunable sits in a spreadsheet outside the code. [READ 046 01:31]

| Feature of his bench | Why | We do |
|---|---|---|
| One button sends new values to every running development kit [READ 046 02:28] | On the first two Smash games each small change took ten minutes plus a restart [READ 046 02:48] [READ 046 03:06] | JSON reload while the game runs, under a second |
| Rarely used values are hidden [READ 046 01:31] | Fewer mistakes | Defaults file. A move lists only what differs |
| Values may refer to each other, such as "half of that move" [READ 046 01:51] | Relative balance holds when one value moves | A `rel` entry checked by the Python linter |
| More than one person can adjust [READ 046 03:22] | One person was the bottleneck through Brawl | Value files are owned per fighter, so agents do not collide |
| Same code, different values: all Air Ride star machines share one behaviour [READ 059 04:56] [READ 059 05:14] | Large variety for little code | New fighter = new data first, new code only for its one special idea |

A unique fighter still needs its own programming [READ 206 01:41], so plan one custom mechanic for each and no more. [INFERENCE]

**Debug mode, his list:** set damage percent, pause, turn the fighter, free camera [READ 195 00:33] [READ 195 01:24]; the launch path preview, which began as a debug request [READ 195 00:57]; show or hide any display element and make model parts transparent, such as a cape that covers a pose [READ 217 00:12] [READ 217 01:29]. Put it on the same controller. [READ 195 01:36] Keep it tidy. [READ 195 02:09]

**We do:** build this before the second attack exists: percent setter, frame step, hitbox view, launch path, camera, element toggles, grey-scale view, black-silhouette view. The same tools feed our screenshots and the review pictures.

**Files.** One person edits a file at a time: lock, edit, return. Merging sometimes fails, and changes vanish. [READ 172 00:55] [READ 172 01:49] **We do:** one owner per file, separate git worktrees for parallel agents, the lead merges.

**Counting frames.** Learn how long 15 and 30 frames feel. [READ 076 01:44] Agents cannot feel it, so timing is judged from frame strips next to a known reference move.

---

## 9. Play testing and balance

**How it changed over 20 years:**

| Game | Who set the values | Testers |
|---|---|---|
| Smash 64, Melee, Air Ride | Sakurai alone, playing against the team [READ 220 00:47] [READ 220 01:22] | None hired |
| Brawl | Sakurai alone [READ 108 06:20] | Four, just enough for one match, not experts [READ 220 01:22] |
| 3DS / Wii U | A small team of planners, plus some by him [READ 135 07:27] [READ 135 07:40] | More |
| Ultimate | The tuning team. He only supervised [READ 135 07:40] | Many more and stronger, plus online results [READ 220 01:57] |

He now says he should never have been the one entering all values. [READ 135 06:51] **This updates file 01 section 5 ("one person decides"):** later, testers and planners propose and adjust, and he steps in when "a fighter's individuality is being threatened" [READ 220 03:14]. Outside support: in a 2018 interview he said he no longer worked on the values directly and that a group collected battle results and proposed changes. [EXTRACT: https://www.siliconera.com/sakurai-talks-about-how-he-wasnt-involved-character-balancing-at-all-in-super-smash-bros-ultimate/]

**What goes wrong.** A tuning team that looks only at strength removes both peaks and gaps, and every fighter becomes average. [READ 218 00:15] His fix is to deepen the weakness and keep the strength. [READ 218 00:30] For a single move: keep its power, lengthen its follow-through or shrink its hitbox. [READ 247 01:53] He expects players to disagree about who is best. [READ 220 02:16]

**Developers are the wrong yardstick.** They are too good at their own game. He plays with one hand, or with less health, and makes it easier than feels right. [READ 256 00:57] [READ 256 01:15] [READ 256 01:43] A newcomer is only new once. [READ 256 01:15]

**Watch, do not ask.** With children as testers he stood back and watched their reactions. [READ 248 00:44] He stopped because teams want more secrecy and because of concern for children's well-being. [READ 248 01:08] [CORRECTED: the subtitles say well-being, not privacy]

**CPU players** must not be perfect. In Ultimate they have a reaction delay and prefer attacking, because perfect defence is no fun. [READ 221 03:31] [READ 221 04:14]

**We do:**

1. **Numbers from machines.** CPU round robin overnight. It finds broken values, never fun.
2. **Eyes from fresh agents.** They watch a recorded match as frame strips and must say what happened. If they cannot tell, the game is unreadable.
3. **Feel from the client.** The only human here. One short session per gate: "play three matches, do not read anything first". Ask what they were trying to do, not whether they liked it. Do not spend this on unfinished builds: the first impression comes once. If no answer comes, continue on the numbers and mark the item "not yet felt by a person".
4. **A slogan check after each change.** If the fighter's one or two words became less true, undo it.
5. Daily: one full four-player match on the newest build, watched by the lead from start to end.

---

## 10. Bugs, the last build and release

**His system:**

1. Everyone uses the newest daily build. Bugs from old builds are useless. [READ 208 00:36]
2. Testers work through the design documents and checklists, not at random. [READ 208 00:54] [READ 208 01:15]
3. A bug becomes a ticket only with steps to reproduce it. [READ 208 01:15]
4. The manager gives it a class: S = hangs or damages save data, A = blocks progress. Lower ones are sometimes left on purpose. [READ 208 01:35]
5. It goes to the right craft: a broken animation goes to an animator, not to a programmer. [READ 208 01:55]
6. The tester confirms the fix in several setups. The ticket is marked resolved, never deleted. [READ 208 02:17]
7. CPU battles run all night. [READ 208 03:12]
8. People who can fix bugs should not be the ones hunting them. [READ 208 00:14]

**Where platform fighters break:** grabs and throws, one fighter controlling another during a special; ultimates that change scene; extreme or V-shaped terrain; systems that multiply combinations. [READ 136 01:58] [READ 136 02:20] [READ 136 02:35] With 89 fighters, pairs alone are about 8,000. [READ 136 00:44] Full testing is impossible, so they start where trouble is likely. [READ 136 01:42]

**We do:** four fighters make 16 ordered pairs, which *can* be tested completely. A script runs every move against every state of every opponent, checks for hangs, and saves the inputs so any failure can be replayed. Every new move that holds or moves another fighter gets its own test before it is approved.

**The late speed trap.** Meteos ran faster after final optimisation and became too hard. Mushiking was tuned on a large development board, and the real device ran at a different speed. Ultimate's CPU fighters came out harder than intended for unknown reasons. [READ 141 00:32] [READ 141 01:53] [READ 141 02:12] In the Ultimate case it was too late to touch the core, because everything would need testing again. [READ 141 02:33]

**We do:** the simulation counts whole ticks and never depends on drawing speed. The exported game, not the editor, is what gets tuned and recorded. Freeze values before the last bug pass, and re-run all CPU matches after any optimisation.

**You never play the finished game.** Each fix restarts checking, so developers hardly play the final version. [READ 231 01:12] So keep the build finished all the time, rather than finishing it at the end. [INFERENCE]

**Finishing** seldom feels like a triumph. It includes cuts and known faults. [READ 087 00:21] Write the known faults down and tell the client.

---

## 11. Our operating routine

All [INFERENCE], built from the sections above.

**One work cycle**

| Step | Who | Output |
|---|---|---|
| 1. Read | Every agent | Concept sentence, style guide, `FEEDBACK.md`, its own spec |
| 2. Build | Fighter, stage, engine, effects, audio, UI agents | Work in their own files |
| 3. Self-check | Same agent | Checklist, pictures, test log |
| 4. Review request | Same agent | Template below |
| 5. Review | Lead, in order received, all of it before the next cycle | Marked pictures, decisions |
| 6. Merge and play | Lead | New build, one full match watched |
| 7. Daily report | Lead | One picture, 3 to 5 lines, open problems. The client can read only this |
| 8. Night run | Script | CPU matches, crash log, win table |

**Templates**

```
SPEC   Fighter / AttackS4 (forward smash)            v3, decided
Job:            the big risk. A miss gets punished.
Standby pose:   ref/<fighter>/stand.png
Contact pose:   ref/<fighter>/AttackS4_hit.png        (drawn first)
First hit frame: 00    Cancel frame: 00    Last frame: 00
Movement:       from frame 4, slide at [AttackS4 slide speed is O u/f],
                slowing by [AttackS4 slide brake is O u/f per frame]
Effect / sound: hit_heavy / swing_large
Air version:    none
Open questions: none      <- must be empty before anyone builds
```

```
REVIEW REQUEST  <item>  build <id>
Pictures: standby, contact, follow-through, in a match at normal zoom, black shape at 64 px
Look at: <the one thing I am unsure about>
Checked: <tests run and their result>
Not checked / not working: <never empty, write "none known" if so>
```

```
FEEDBACK  <item>  round 2 of 3
Marked picture: <file>
Change: <one checkable sentence>
Keep: <what is good and must not be lost>
Applies to others? yes -> style guide rule 14
```

```
BUG  class S/A/B/C   build <id>   replay file <id>
Do this: ...   Expected: ...   Happens: ...
Owner: <craft>   Confirmed fixed by: <someone else>, in <n> setups
```

**Limits that stop the line**

- No build that plays a full match: all new art stops.
- Review queue not empty at the end of a cycle: no new agents.
- Third round on one item: accept, rewrite or cut.
- Two failed attempts at the same thing: report it.

---

## 12. Marketing is part of making it

| What he says | Source | We do |
|---|---|---|
| Show real gameplay at once. For a new, unknown title above all | [READ 186 00:50] | The trailer begins with a hit, not a logo |
| What you show must match what you play | [READ 101 01:12] | All pictures come from the real build |
| Pick a title people can shorten | [READ 101 01:32] | Check the nickname with the name |
| Fighting games have a special problem: 8 to 12 unknown main characters arrive at once and nobody cares yet. He solved it by borrowing Nintendo's | [READ 027 05:31] [READ 027 06:21] | **We cannot.** One clear lead hero in the pitch, logo, tutorial and first trailer, the others join around them. One short reveal clip for each fighter |
| Reveal videos: written plot, meeting, storyboard, rough moving storyboard, rough 3D, final picture, sound | [READ 163 01:48] [READ 163 02:23] [READ 163 02:43] [READ 163 03:32] [READ 163 04:01] | Same order. Never render before the rough moving version is approved |
| In gameplay footage: zoom in, go bolder, let fighters interact, cut to the music | [READ 163 04:38] [READ 163 04:59] | Rules for the capture script |
| When demonstrating, use every special and the ultimate, and keep the match close | [READ 207 00:58] [READ 207 01:24] | Same for our preview match |
| A demo is like a second small game with its own testing. A weak demo turns people away | [READ 122 00:35] [READ 122 01:52] | No early public demo |
| Market research shows the main road, not a new one | [READ 226 02:46] | Use it for the name and price, not for the design |
| Assets made for the game get used elsewhere | [READ 080 00:56] | Render fighter art large from the start |

---

## 13. What not to copy

| His habit | Why not |
|---|---|
| Director as the person every single thing passes through | He could do it with decades of practice, and still calls the load too high. Our lead has limited attention. Put repeatable checks in scripts and style rules, and save the lead for taste |
| Working at night and through holidays [READ 040 02:26] [READ 261 31:16] | It does not apply to agents, and it is no model for people. He says himself that workers should not go through needless hardship [READ 067 02:28] |
| Staying silent until the proposal is finished [READ 144 00:04] | Right for the first draft. Wrong once production starts, when problems must be reported at once |
| Accepting that some items ship below the ideal [READ 224 02:59] | Fine for a wall. Not for contact poses, hit freeze or readability |
| Learning by "listening in" | Agents forget. Only written rules survive |
| Pictures or sounds from other works as reference [READ 222 00:20] | Useful for people, but he warns that the result becomes a cheap copy [READ 222 00:41]. For an original game, describe the quality wanted, not the title |

**Where his advice seems to contradict itself, and how it fits** [INFERENCE]

| One side | Other side | Resolution |
|---|---|---|
| Never leave the concept [READ 187 00:04] | Stay flexible on specs [READ 029 02:15] | Concept fixed, means free |
| No plan B [READ 109 00:34] | Put all options on the table [READ 029 03:05] | One plan in the proposal, all options when solving a problem |
| Avoid comparison with other games [READ 161 01:11] | Use the standards players know [READ 175 01:06] | Original idea, familiar controls |
| Reviews by email, not tickets [READ 177 00:25] | "nothing would get done without" tickets [READ 094 02:57] | Tickets for who does what, a separate queue for "please look at this" |

---

## 14. What the series does not cover

I searched all 261 transcripts for these terms. None appears: *vertical slice, milestone, alpha, beta, pre-production, postmortem, greybox, rollback, code review, version control, unit test, style guide*. "Image boards" appears in one episode [READ 130 00:47], "prototype" in three episodes (027, 100, 259).

So for these we need other sources, and must not credit Sakurai:

- Named project phases with pass or fail gates, and how long each should take
- Team sizes and budgets of his games. He gives only fragments: Brawl was the first to pass 100 people [READ 108 03:11]
- Automated testing beyond overnight CPU matches, code quality, build systems
- Network code
- How a balance change is measured and signed off
- Certification and submission steps. "Mastering Up" (087) is about how finishing feels, not how it is done
- Accessibility beyond colour vision [READ 214 00:24] and motion sickness [READ 129 02:03]
- Hiring

**Number to treat with care:** search text says Ultimate's main team was capped at about 100 people, from a Famitsu interview. I could not open the page or see the original. [EXTRACT: https://gonintendo.com/stories/316302-sakurai-discusses-development-challenges-with-smash-bros-ultimat]

---

## 15. Coverage

Counted from `episodes/index.csv` (261 entries: 256 planned episodes, 3 crossovers, the finale and an introduction clip).

| Category | In the series | Read in full for this file | Not read in full |
|---|---|---|---|
| Team Management | 15 | **15** | - |
| Work Ethic | 23 | **23** | - |
| Planning & Game Design | 30 | **30** | - |
| Programming & Tech | 9 | **9** | - |
| Marketing | 9 | **9** | - |
| Game Concepts | 12 | **12** | - |
| Special | 7 | **5** (001, 002, 140, 155, 261) | 156, 157: retro game sessions, only start and end read |
| Grab Bag | 31 | **20** (008, 013, 031, 045, 053, 058, 066, 072, 087, 100, 110, 116, 132, 139, 176, 183, 190, 227, 241, 259) | 11, not about process |
| Graphics | 20 | **12** (010, 044, 090, 130, 138, 152, 165, 184, 215, 224, 243, 253) | 8 |
| Animation | 18 | **11** (014, 036, 049, 062, 077, 106, 142, 150, 181, 225, 236) | 7 |
| Audio | 14 | **8** (032, 054, 107, 127, 146, 185, 222, 257) | 6 |
| Game Essence | 29 | **9** (082, 148, 188, 213, 219, 230, 238, 247, 256) | 20 |
| Design Specifics | 18 | **5** (141, 202, 218, 231, 246) | 13 |
| UI | 15 | **1** (078) | 14 |
| Effects | 11 | **0** | 11 |
| **Total** | **261** | **169** | **92** |

The 92 others were searched by keyword for process words (team, schedule, spec, prototype, supervise, debug, tester and similar), and the matching passages were read. That is how 084 and 173 entered this file. Their design content is in files 01, 02 and 07.

Not possible: opening pages outside GitHub. The Iwata Asks interviews about Brawl and Dragon King, and the 2018 balance interviews, could be seen only as search text. They would be the best independent check on section 4 and section 9. To read them, `iwataasks.nintendo.com` and `nintendoeverything.com` must be allowed in the session's network settings.

---

## 16. Sources

Transcripts: `https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/<file>`

| Ep | Title | Transcript file |
|---|---|---|
| 014 | Assigning Animations | 014-assigning-animations.md |
| 020 | Kirby Super Star | 020-kirby-super-star.md |
| 021 | Try Telling That to the Player | 021-try-telling-that-to-the-player.md |
| 022 | Name Files Logically | 022-name-files-logically.md |
| 027 | Super Smash Bros. | 027-super-smash-bros.md |
| 029 | Spec Changes | 029-spec-changes.md |
| 036 | Breaking Down Attack Animations | 036-breaking-down-attack-animations.md |
| 038 | Writing Game Proposals | 038-writing-game-proposals.md |
| 040 | Super Smash Bros. Melee | 040-super-smash-bros-melee.md |
| 043 | Sharing Info Within a Team | 043-sharing-info-within-a-team.md |
| 044 | Distinguishing Between Major and Minor Elements | 044-distinguishing-between-major-and-minor-elements.md |
| 046 | Making Your Game Easy to Tune | 046-making-your-game-easy-to-tune.md |
| 050 | Jobs in Game Development | 050-jobs-in-game-development.md |
| 052 | Prep Your Proposals Hot and Fast | 052-prep-your-proposals-hot-and-fast.md |
| 057 | Deconstruct, Analyze, and Rebuild | 057-deconstruct-analyze-and-rebuild.md |
| 059 | Kirby Air Ride | 059-kirby-air-ride.md |
| 060 | Don't Wait to Speak Your Mind | 060-dont-wait-to-speak-your-mind.md |
| 066 | Sora's Work-From-Home Strategies | 066-soras-work-from-home-strategies.md |
| 067 | You'll Forget the Hardship, But the Game Will Endure! | 067-youll-forget-the-hardship-but-the-game-will-endure.md |
| 068 | Put Parameters in Brackets | 068-put-parameters-in-brackets.md |
| 070 | Directors Need to Be Unique | 070-directors-need-to-be-unique.md |
| 074 | Meteos | 074-meteos.md |
| 076 | Learn to Count Frames! | 076-learn-to-count-frames.md |
| 080 | Marketing is Multiplicative | 080-marketing-is-multiplicative.md |
| 084 | Units of Speed | 084-units-of-speed.md |
| 087 | Mastering Up | 087-mastering-up.md |
| 088 | Ten People Can Produce Seven People's Work | 088-ten-people-can-produce-seven-peoples-work.md |
| 090 | Supervising Art Through Retouches | 090-supervising-art-through-retouches.md |
| 094 | Using Tickets to Manage Tasks | 094-using-tickets-to-manage-tasks.md |
| 100 | Development Secrets of the Original Kirby | 100-development-secrets-of-the-original-kirby.md |
| 101 | Paint an Accurate Picture of Your Game | 101-paint-an-accurate-picture-of-your-game.md |
| 107 | Voice Recording | 107-voice-recording.md |
| 108 | Super Smash Bros. Brawl | 108-super-smash-bros-brawl.md |
| 109 | Don't Rely on a "Plan B" | 109-dont-rely-on-a-plan-b.md |
| 110 | Canceled Games | 110-canceled-games.md |
| 114 | Explain Ideas to Everyone at Once | 114-explain-ideas-to-everyone-at-once.md |
| 122 | Game Demos | 122-game-demos.md |
| 123 | Daily Report Suggestions | 123-daily-report-suggestions.md |
| 125 | Kid Icarus: Uprising | 125-kid-icarus-uprising.md |
| 127 | Arranging Music | 127-arranging-music.md |
| 129 | Motion Sickness in 3D Games | 129-motion-sickness-in-3d-games.md |
| 130 | Unifying Visual Style | 130-unifying-visual-style.md |
| 132 | The Team Behind Super Smash Bros. Brawl | 132-the-team-behind-super-smash-bros-brawl.md |
| 135 | Super Smash Bros. for 3DS / Wii U | 135-super-smash-bros-for-3ds-wii-u.md |
| 136 | Bug Testing Never Ends | 136-bug-testing-never-ends.md |
| 137 | Staying Organized with Hierarchical Outlines | 137-staying-organized-with-hierarchical-outlines.md |
| 141 | Unexpected Results | 141-unexpected-results.md |
| 144 | Keep Your Internal Pressure High | 144-keep-your-internal-pressure-high.md |
| 158 | The Majority Shouldn't Always Rule | 158-the-majority-shouldnt-always-rule.md |
| 160 | Super Smash Bros. Ultimate | 160-super-smash-bros-ultimate.md |
| 161 | Avoiding Comparison | 161-avoiding-comparison.md |
| 163 | Fighter Reveal Videos | 163-fighter-reveal-videos.md |
| 165 | Odds and Ends of Supervising | 165-odds-and-ends-of-supervising.md |
| 172 | How Multiple People Work on One File | 172-how-multiple-people-work-on-one-file.md |
| 173 | Teaching Players How to Play | 173-teaching-players-how-to-play.md |
| 175 | It’s Easier If They Already Know | 175-its-easier-if-they-already-know.md |
| 177 | Finish Everything Within the Day | 177-finish-everything-within-the-day.md |
| 185 | Giving Feedback for Sound Effects | 185-giving-feedback-for-sound-effects.md |
| 186 | Show the Actual Game! | 186-show-the-actual-game.md |
| 187 | Staying True to Your Concept | 187-staying-true-to-your-concept.md |
| 191 | Don’t Put Decisions Off | 191-dont-put-decisions-off.md |
| 195 | Debug Mode | 195-debug-mode.md |
| 206 | Using Parameters to Establish Characters | 206-using-parameters-to-establish-characters.md |
| 207 | Playing Games in Front of Other People | 207-playing-games-in-front-of-other-people.md |
| 208 | Bug Testing Systems | 208-bug-testing-systems.md |
| 214 | A World with Less Color | 214-a-world-with-less-color.md |
| 217 | Transparency Features | 217-transparency-features.md |
| 218 | Average and Mediocre Are the Same Thing | 218-average-and-mediocre-are-the-same-thing.md |
| 220 | Play Testing Keeps Going | 220-play-testing-keeps-going.md |
| 221 | Computer-Controlled Players | 221-computer-controlled-players.md |
| 222 | Using Other Songs for Audio Reference | 222-using-other-songs-for-audio-reference.md |
| 224 | All to Destroy One Wall | 224-all-to-destroy-one-wall.md |
| 225 | Always Keep Attack Collision in Mind | 225-always-keep-attack-collision-in-mind.md |
| 226 | Targeting and Market Research | 226-targeting-and-market-research.md |
| 231 | Online Updates | 231-online-updates.md |
| 234 | Directors and Producers | 234-directors-and-producers.md |
| 247 | Amplify Both Strengths and Weaknesses | 247-amplify-both-strengths-and-weaknesses.md |
| 248 | Elementary School Play Testers | 248-elementary-school-play-testers.md |
| 253 | Odds and Ends of Supervising: Sora Edition | 253-odds-and-ends-of-supervising-sora-edition.md |
| 256 | Give Yourself a Handicap When Balancing Your Game | 256-give-yourself-a-handicap-when-balancing-your-game.md |
| 258 | A Director’s Job is to Trim | 258-a-directors-job-is-to-trim.md |
| 259 | Mr. Iwata | 259-mr-iwata.md |
| 261 | Masahiro Sakurai on Creating Games: Finale Special | 261-masahiro-sakurai-on-creating-games-finale-special.md |

Link targets for the [READ] marks (YouTube, exact second):

[READ 014 00:43]: https://youtu.be/fV8xIP480qk?t=43
[READ 014 01:42]: https://youtu.be/fV8xIP480qk?t=102
[READ 014 02:59]: https://youtu.be/fV8xIP480qk?t=179
[READ 020 06:03]: https://youtu.be/PkeETXCSn5M?t=363
[READ 021 00:53]: https://youtu.be/Ik3deWOVCHI?t=53
[READ 022 01:49]: https://youtu.be/XMzR5mJHPDg?t=109
[READ 022 02:07]: https://youtu.be/XMzR5mJHPDg?t=127
[READ 022 02:22]: https://youtu.be/XMzR5mJHPDg?t=142
[READ 022 02:42]: https://youtu.be/XMzR5mJHPDg?t=162
[READ 022 02:56]: https://youtu.be/XMzR5mJHPDg?t=176
[READ 022 03:54]: https://youtu.be/XMzR5mJHPDg?t=234
[READ 027 00:56]: https://youtu.be/i3IOWaVDbx0?t=56
[READ 027 01:13]: https://youtu.be/i3IOWaVDbx0?t=73
[READ 027 01:33]: https://youtu.be/i3IOWaVDbx0?t=93
[READ 027 01:45]: https://youtu.be/i3IOWaVDbx0?t=105
[READ 027 01:54]: https://youtu.be/i3IOWaVDbx0?t=114
[READ 027 02:48]: https://youtu.be/i3IOWaVDbx0?t=168
[READ 027 05:31]: https://youtu.be/i3IOWaVDbx0?t=331
[READ 027 06:21]: https://youtu.be/i3IOWaVDbx0?t=381
[READ 029 00:14]: https://youtu.be/bzWibA7izF8?t=14
[READ 029 02:15]: https://youtu.be/bzWibA7izF8?t=135
[READ 029 03:05]: https://youtu.be/bzWibA7izF8?t=185
[READ 029 03:50]: https://youtu.be/bzWibA7izF8?t=230
[READ 036 02:26]: https://youtu.be/LewXWM7HDd8?t=146
[READ 038 00:33]: https://youtu.be/2Iiu1k16Ukc?t=33
[READ 038 00:53]: https://youtu.be/2Iiu1k16Ukc?t=53
[READ 038 01:23]: https://youtu.be/2Iiu1k16Ukc?t=83
[READ 038 01:40]: https://youtu.be/2Iiu1k16Ukc?t=100
[READ 038 01:55]: https://youtu.be/2Iiu1k16Ukc?t=115
[READ 040 00:04]: https://youtu.be/vLRRNsAVl-8?t=4
[READ 040 02:26]: https://youtu.be/vLRRNsAVl-8?t=146
[READ 043 01:34]: https://youtu.be/40ryMOr36fw?t=94
[READ 043 01:52]: https://youtu.be/40ryMOr36fw?t=112
[READ 043 02:35]: https://youtu.be/40ryMOr36fw?t=155
[READ 044 02:07]: https://youtu.be/NBXt-Uq7dHg?t=127
[READ 046 01:14]: https://youtu.be/nGaajB8m5Q0?t=74
[READ 046 01:31]: https://youtu.be/nGaajB8m5Q0?t=91
[READ 046 01:51]: https://youtu.be/nGaajB8m5Q0?t=111
[READ 046 02:28]: https://youtu.be/nGaajB8m5Q0?t=148
[READ 046 02:48]: https://youtu.be/nGaajB8m5Q0?t=168
[READ 046 03:06]: https://youtu.be/nGaajB8m5Q0?t=186
[READ 046 03:22]: https://youtu.be/nGaajB8m5Q0?t=202
[READ 050 00:32]: https://youtu.be/Hk2npGxEQRo?t=32
[READ 050 01:08]: https://youtu.be/Hk2npGxEQRo?t=68
[READ 050 01:30]: https://youtu.be/Hk2npGxEQRo?t=90
[READ 050 01:48]: https://youtu.be/Hk2npGxEQRo?t=108
[READ 050 02:41]: https://youtu.be/Hk2npGxEQRo?t=161
[READ 050 02:58]: https://youtu.be/Hk2npGxEQRo?t=178
[READ 050 03:13]: https://youtu.be/Hk2npGxEQRo?t=193
[READ 050 04:09]: https://youtu.be/Hk2npGxEQRo?t=249
[READ 050 04:29]: https://youtu.be/Hk2npGxEQRo?t=269
[READ 050 04:49]: https://youtu.be/Hk2npGxEQRo?t=289
[READ 050 05:07]: https://youtu.be/Hk2npGxEQRo?t=307
[READ 050 05:25]: https://youtu.be/Hk2npGxEQRo?t=325
[READ 050 06:04]: https://youtu.be/Hk2npGxEQRo?t=364
[READ 052 00:49]: https://youtu.be/1cFrEoiziDA?t=49
[READ 057 00:04]: https://youtu.be/7VD0K1Sr5u0?t=4
[READ 059 03:59]: https://youtu.be/bRDAYgRns4E?t=239
[READ 059 04:22]: https://youtu.be/bRDAYgRns4E?t=262
[READ 059 04:56]: https://youtu.be/bRDAYgRns4E?t=296
[READ 059 05:14]: https://youtu.be/bRDAYgRns4E?t=314
[READ 060 01:04]: https://youtu.be/f3UjN6cCBYY?t=64
[READ 060 01:57]: https://youtu.be/f3UjN6cCBYY?t=117
[READ 060 02:14]: https://youtu.be/f3UjN6cCBYY?t=134
[READ 066 03:58]: https://youtu.be/YXudgEHF78M?t=238
[READ 067 02:28]: https://youtu.be/MPSFfqxpVJk?t=148
[READ 068 00:56]: https://youtu.be/v6ozfbqNa54?t=56
[READ 068 01:12]: https://youtu.be/v6ozfbqNa54?t=72
[READ 068 02:34]: https://youtu.be/v6ozfbqNa54?t=154
[READ 068 02:53]: https://youtu.be/v6ozfbqNa54?t=173
[READ 068 03:22]: https://youtu.be/v6ozfbqNa54?t=202
[READ 068 04:22]: https://youtu.be/v6ozfbqNa54?t=262
[READ 070 00:18]: https://youtu.be/WXBS7hk0B7k?t=18
[READ 074 02:58]: https://youtu.be/snHecpmPeJs?t=178
[READ 076 01:44]: https://youtu.be/JZ1Jd0u3b6U?t=104
[READ 080 00:25]: https://youtu.be/iwOgFiJNCoU?t=25
[READ 080 00:56]: https://youtu.be/iwOgFiJNCoU?t=56
[READ 080 01:56]: https://youtu.be/iwOgFiJNCoU?t=116
[READ 084 02:17]: https://youtu.be/_B0cpF8fQ4s?t=137
[READ 087 00:21]: https://youtu.be/y2Webks5iTs?t=21
[READ 088 00:04]: https://youtu.be/1-iZFmenARA?t=4
[READ 088 01:01]: https://youtu.be/1-iZFmenARA?t=61
[READ 088 01:31]: https://youtu.be/1-iZFmenARA?t=91
[READ 090 01:32]: https://youtu.be/s08NT-TVCvU?t=92
[READ 090 02:21]: https://youtu.be/s08NT-TVCvU?t=141
[READ 090 02:36]: https://youtu.be/s08NT-TVCvU?t=156
[READ 094 00:47]: https://youtu.be/7NpLxkkeh6Y?t=47
[READ 094 01:02]: https://youtu.be/7NpLxkkeh6Y?t=62
[READ 094 01:31]: https://youtu.be/7NpLxkkeh6Y?t=91
[READ 094 02:57]: https://youtu.be/7NpLxkkeh6Y?t=177
[READ 100 03:04]: https://youtu.be/ZUY2AtBD6Sk?t=184
[READ 100 15:49]: https://youtu.be/ZUY2AtBD6Sk?t=949
[READ 100 16:19]: https://youtu.be/ZUY2AtBD6Sk?t=979
[READ 100 16:33]: https://youtu.be/ZUY2AtBD6Sk?t=993
[READ 100 16:51]: https://youtu.be/ZUY2AtBD6Sk?t=1011
[READ 101 01:12]: https://youtu.be/tb6GJUvJGpM?t=72
[READ 101 01:32]: https://youtu.be/tb6GJUvJGpM?t=92
[READ 107 00:04]: https://youtu.be/C3ANiCI1Em4?t=4
[READ 108 03:11]: https://youtu.be/dXpFTHtlmCo?t=191
[READ 108 06:20]: https://youtu.be/dXpFTHtlmCo?t=380
[READ 109 00:13]: https://youtu.be/QgkLrqGrwy4?t=13
[READ 109 00:34]: https://youtu.be/QgkLrqGrwy4?t=34
[READ 109 01:07]: https://youtu.be/QgkLrqGrwy4?t=67
[READ 110 02:04]: https://youtu.be/5Ob9OA0peQY?t=124
[READ 114 00:13]: https://youtu.be/CafmzxRBo4Y?t=13
[READ 114 00:49]: https://youtu.be/CafmzxRBo4Y?t=49
[READ 114 01:06]: https://youtu.be/CafmzxRBo4Y?t=66
[READ 114 01:32]: https://youtu.be/CafmzxRBo4Y?t=92
[READ 114 01:45]: https://youtu.be/CafmzxRBo4Y?t=105
[READ 114 02:06]: https://youtu.be/CafmzxRBo4Y?t=126
[READ 114 02:54]: https://youtu.be/CafmzxRBo4Y?t=174
[READ 122 00:35]: https://youtu.be/PfNtg0tSGDY?t=35
[READ 122 01:52]: https://youtu.be/PfNtg0tSGDY?t=112
[READ 123 00:22]: https://youtu.be/T6XgiBzYbzs?t=22
[READ 123 01:42]: https://youtu.be/T6XgiBzYbzs?t=102
[READ 123 03:23]: https://youtu.be/T6XgiBzYbzs?t=203
[READ 125 02:21]: https://youtu.be/p-uwRfckTs4?t=141
[READ 125 11:33]: https://youtu.be/p-uwRfckTs4?t=693
[READ 125 12:08]: https://youtu.be/p-uwRfckTs4?t=728
[READ 127 02:44]: https://youtu.be/qahwb7_67f0?t=164
[READ 129 02:03]: https://youtu.be/OS4CZkBBbW4?t=123
[READ 130 00:47]: https://youtu.be/BLzEMMcwUKk?t=47
[READ 130 01:08]: https://youtu.be/BLzEMMcwUKk?t=68
[READ 132 05:00]: https://youtu.be/MammcQ3XkpY?t=300
[READ 135 01:51]: https://youtu.be/DeLrIXCOUw0?t=111
[READ 135 06:51]: https://youtu.be/DeLrIXCOUw0?t=411
[READ 135 07:27]: https://youtu.be/DeLrIXCOUw0?t=447
[READ 135 07:40]: https://youtu.be/DeLrIXCOUw0?t=460
[READ 135 08:33]: https://youtu.be/DeLrIXCOUw0?t=513
[READ 136 00:44]: https://youtu.be/yIXB0vGJBuw?t=44
[READ 136 01:42]: https://youtu.be/yIXB0vGJBuw?t=102
[READ 136 01:58]: https://youtu.be/yIXB0vGJBuw?t=118
[READ 136 02:20]: https://youtu.be/yIXB0vGJBuw?t=140
[READ 136 02:35]: https://youtu.be/yIXB0vGJBuw?t=155
[READ 136 03:18]: https://youtu.be/yIXB0vGJBuw?t=198
[READ 137 00:47]: https://youtu.be/ZzCfzwe23kw?t=47
[READ 141 00:32]: https://youtu.be/6P8zwwQ9OhU?t=32
[READ 141 01:53]: https://youtu.be/6P8zwwQ9OhU?t=113
[READ 141 02:12]: https://youtu.be/6P8zwwQ9OhU?t=132
[READ 141 02:33]: https://youtu.be/6P8zwwQ9OhU?t=153
[READ 144 00:04]: https://youtu.be/UVnLW47cpFk?t=4
[READ 144 00:39]: https://youtu.be/UVnLW47cpFk?t=39
[READ 144 01:43]: https://youtu.be/UVnLW47cpFk?t=103
[READ 158 00:04]: https://youtu.be/dP94K69NSVc?t=4
[READ 158 00:44]: https://youtu.be/dP94K69NSVc?t=44
[READ 158 01:01]: https://youtu.be/dP94K69NSVc?t=61
[READ 160 03:41]: https://youtu.be/RDrNWAHaKfI?t=221
[READ 160 06:44]: https://youtu.be/RDrNWAHaKfI?t=404
[READ 160 10:24]: https://youtu.be/RDrNWAHaKfI?t=624
[READ 161 00:52]: https://youtu.be/gYuvggptkDM?t=52
[READ 161 01:11]: https://youtu.be/gYuvggptkDM?t=71
[READ 161 01:29]: https://youtu.be/gYuvggptkDM?t=89
[READ 161 01:51]: https://youtu.be/gYuvggptkDM?t=111
[READ 163 01:48]: https://youtu.be/K_z28RqWDU4?t=108
[READ 163 02:23]: https://youtu.be/K_z28RqWDU4?t=143
[READ 163 02:43]: https://youtu.be/K_z28RqWDU4?t=163
[READ 163 03:32]: https://youtu.be/K_z28RqWDU4?t=212
[READ 163 04:01]: https://youtu.be/K_z28RqWDU4?t=241
[READ 163 04:38]: https://youtu.be/K_z28RqWDU4?t=278
[READ 163 04:59]: https://youtu.be/K_z28RqWDU4?t=299
[READ 165 03:27]: https://youtu.be/wKQ2v9kno9I?t=207
[READ 165 03:59]: https://youtu.be/wKQ2v9kno9I?t=239
[READ 165 07:33]: https://youtu.be/wKQ2v9kno9I?t=453
[READ 165 08:29]: https://youtu.be/wKQ2v9kno9I?t=509
[READ 165 10:14]: https://youtu.be/wKQ2v9kno9I?t=614
[READ 165 10:54]: https://youtu.be/wKQ2v9kno9I?t=654
[READ 172 00:55]: https://youtu.be/s5u7VqDl-1I?t=55
[READ 172 01:49]: https://youtu.be/s5u7VqDl-1I?t=109
[READ 173 01:49]: https://youtu.be/Icl-jMlz1iY?t=109
[READ 175 01:06]: https://youtu.be/ANerCiyfJjo?t=66
[READ 177 00:25]: https://youtu.be/j1qLM0yfOuY?t=25
[READ 177 00:45]: https://youtu.be/j1qLM0yfOuY?t=45
[READ 177 01:05]: https://youtu.be/j1qLM0yfOuY?t=65
[READ 177 01:43]: https://youtu.be/j1qLM0yfOuY?t=103
[READ 177 02:35]: https://youtu.be/j1qLM0yfOuY?t=155
[READ 185 00:30]: https://youtu.be/B9CokyQ2Tes?t=30
[READ 185 00:48]: https://youtu.be/B9CokyQ2Tes?t=48
[READ 185 01:03]: https://youtu.be/B9CokyQ2Tes?t=63
[READ 186 00:50]: https://youtu.be/-4oPgNbnJCI?t=50
[READ 187 00:04]: https://youtu.be/2LvPC7bIywM?t=4
[READ 187 00:46]: https://youtu.be/2LvPC7bIywM?t=46
[READ 187 01:16]: https://youtu.be/2LvPC7bIywM?t=76
[READ 187 01:35]: https://youtu.be/2LvPC7bIywM?t=95
[READ 187 02:01]: https://youtu.be/2LvPC7bIywM?t=121
[READ 191 01:21]: https://youtu.be/NaWuNgpYDi4?t=81
[READ 191 01:37]: https://youtu.be/NaWuNgpYDi4?t=97
[READ 191 02:06]: https://youtu.be/NaWuNgpYDi4?t=126
[READ 195 00:33]: https://youtu.be/AdBcCQtuATc?t=33
[READ 195 00:57]: https://youtu.be/AdBcCQtuATc?t=57
[READ 195 01:24]: https://youtu.be/AdBcCQtuATc?t=84
[READ 195 01:36]: https://youtu.be/AdBcCQtuATc?t=96
[READ 195 02:09]: https://youtu.be/AdBcCQtuATc?t=129
[READ 206 01:41]: https://youtu.be/zwiS1L6QVY0?t=101
[READ 207 00:58]: https://youtu.be/j6pnwcuP78g?t=58
[READ 207 01:24]: https://youtu.be/j6pnwcuP78g?t=84
[READ 208 00:14]: https://youtu.be/mQJEWMmZutA?t=14
[READ 208 00:36]: https://youtu.be/mQJEWMmZutA?t=36
[READ 208 00:54]: https://youtu.be/mQJEWMmZutA?t=54
[READ 208 01:15]: https://youtu.be/mQJEWMmZutA?t=75
[READ 208 01:35]: https://youtu.be/mQJEWMmZutA?t=95
[READ 208 01:55]: https://youtu.be/mQJEWMmZutA?t=115
[READ 208 02:17]: https://youtu.be/mQJEWMmZutA?t=137
[READ 208 03:12]: https://youtu.be/mQJEWMmZutA?t=192
[READ 214 00:24]: https://youtu.be/obnjR8KJ9nk?t=24
[READ 217 00:12]: https://youtu.be/Ie5wG3LlBNs?t=12
[READ 217 01:29]: https://youtu.be/Ie5wG3LlBNs?t=89
[READ 218 00:15]: https://youtu.be/KW4x-_Y8BmM?t=15
[READ 218 00:30]: https://youtu.be/KW4x-_Y8BmM?t=30
[READ 220 00:47]: https://youtu.be/TayNJ4603Hc?t=47
[READ 220 01:22]: https://youtu.be/TayNJ4603Hc?t=82
[READ 220 01:57]: https://youtu.be/TayNJ4603Hc?t=117
[READ 220 02:16]: https://youtu.be/TayNJ4603Hc?t=136
[READ 220 02:39]: https://youtu.be/TayNJ4603Hc?t=159
[READ 220 03:14]: https://youtu.be/TayNJ4603Hc?t=194
[READ 221 03:31]: https://youtu.be/uleauI0IwZM?t=211
[READ 221 04:14]: https://youtu.be/uleauI0IwZM?t=254
[READ 222 00:20]: https://youtu.be/heFZ6qQXfDw?t=20
[READ 222 00:41]: https://youtu.be/heFZ6qQXfDw?t=41
[READ 224 01:36]: https://youtu.be/rV1Vnt1dVlQ?t=96
[READ 224 02:40]: https://youtu.be/rV1Vnt1dVlQ?t=160
[READ 224 02:59]: https://youtu.be/rV1Vnt1dVlQ?t=179
[READ 224 03:17]: https://youtu.be/rV1Vnt1dVlQ?t=197
[READ 224 03:36]: https://youtu.be/rV1Vnt1dVlQ?t=216
[READ 225 00:41]: https://youtu.be/rwwF_4blK-o?t=41
[READ 225 01:31]: https://youtu.be/rwwF_4blK-o?t=91
[READ 226 02:46]: https://youtu.be/Y0sf-emY5oE?t=166
[READ 231 01:12]: https://youtu.be/e89D_CG9P0g?t=72
[READ 231 03:31]: https://youtu.be/e89D_CG9P0g?t=211
[READ 234 01:20]: https://youtu.be/isEMP5_Eems?t=80
[READ 234 01:45]: https://youtu.be/isEMP5_Eems?t=105
[READ 247 01:53]: https://youtu.be/fc-hOvTBTCc?t=113
[READ 248 00:44]: https://youtu.be/aACUZ769djE?t=44
[READ 248 01:08]: https://youtu.be/aACUZ769djE?t=68
[READ 253 01:33]: https://youtu.be/qqjXBzWX3_A?t=93
[READ 253 02:04]: https://youtu.be/qqjXBzWX3_A?t=124
[READ 253 03:25]: https://youtu.be/qqjXBzWX3_A?t=205
[READ 253 03:39]: https://youtu.be/qqjXBzWX3_A?t=219
[READ 253 06:50]: https://youtu.be/qqjXBzWX3_A?t=410
[READ 256 00:57]: https://youtu.be/2T86JqRAKjc?t=57
[READ 256 01:15]: https://youtu.be/2T86JqRAKjc?t=75
[READ 256 01:43]: https://youtu.be/2T86JqRAKjc?t=103
[READ 258 01:11]: https://youtu.be/MS2Tf3nXhZE?t=71
[READ 258 01:33]: https://youtu.be/MS2Tf3nXhZE?t=93
[READ 258 01:53]: https://youtu.be/MS2Tf3nXhZE?t=113
[READ 259 03:25]: https://youtu.be/o2wYKkqhkG0?t=205
[READ 261 13:06]: https://youtu.be/_qPqBilhEtI?t=786
[READ 261 13:32]: https://youtu.be/_qPqBilhEtI?t=812
[READ 261 26:30]: https://youtu.be/_qPqBilhEtI?t=1590
[READ 261 27:09]: https://youtu.be/_qPqBilhEtI?t=1629
[READ 261 28:38]: https://youtu.be/_qPqBilhEtI?t=1718
[READ 261 28:55]: https://youtu.be/_qPqBilhEtI?t=1735
[READ 261 29:32]: https://youtu.be/_qPqBilhEtI?t=1772
[READ 261 31:16]: https://youtu.be/_qPqBilhEtI?t=1876
