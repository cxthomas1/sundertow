# 13. Prototyping, playtesting and balance

How studios find out whether a fighting game is fun, fair and unbroken, and how we do it with AI agents and one human client. Checked 2026-12-25.

Not repeated here: how Sakurai organised his testers and bug classes (08 sections 8 to 10), the gates (09 section 3), what studios built first (10 section 4), the combat numbers (03 section 11).

## 0. How far to trust this

- `[READ: url]` = I opened the page. `[READ SUB nnn, mm:ss]` = I read the official English subtitles of Sakurai episode nnn at https://github.com/flossbud/sakurai-game-design/tree/main/episodes/transcripts
- `[EXTRACT: url]` = I saw only the text a search returned. Most web pages are blocked in this session, so **nearly everything outside the Sakurai series, W3C, Godot and GitHub is EXTRACT.** That includes every Sirlin, Riot, Valve and NetherRealm point.
- `[TESTED]` = we ran it in Godot here. `[COMPUTED]` = our own calculation, not seen in a running game. `[KNOWLEDGE]` = my background, not checked. `[INFERENCE]` = our own choice.
- Names used below: **DI** = the victim steers the launch a little. **SDI** = the victim nudges their body during the hit freeze. **Bot** = CPU player.

---

## 1. The short version

1. **Three questions, three testers.** Is it broken? Bots and scripts answer. Is it readable? A fresh agent looking at pictures answers. Is it fun? Only a person holding a pad answers.
2. **Our starting move data has a loop in it, on paper.** One simple move can hit 16 to 25 times in a row. We found it by calculation, before writing the game. See section 2.
3. **Test one question per grey-box build**, and write down beforehand what result would kill the idea.
4. **Watch first, ask second, never help.** What people do is better evidence than what they say.
5. **A person is new only once.** Spend new eyes on purpose, and write down each time one is used.
6. **Win rates need far more matches than people think.** 200 matches still leave an error of about 7 points each way. Ten matches tell you almost nothing.
7. **An average hides bad matchups.** In fan statistics of Street Fighter 6, Zangief wins 48.8% overall and 37.4% against Dhalsim.
8. **Bot results rank problems, they do not grade fighters.** A fighter that is weak in bot hands may only be hard for the bot.
9. **Fix the cause, keep the identity.** Slow the follow-through, move the launch angle or shorten the reach before you touch the famous strength.
10. **Look for the move that wins alone.** Bots that use only one trick, run away, or only shield are the cheapest balance tool there is.
11. **Zero crashes in 200 matches still allows a crash in 1 of 67.** The bug run needs 3,000.
12. **No large flash more than 3 times per second.** This is a safety rule, not a taste question.

---

## 2. First result: on paper, the baseline up-tilt loops [COMPUTED]

I took the standard fighter's moves from 03 section 11.10, the knockback and hitstun formulas from 03 sections 1.1 and 1.7, and asked: after this move hits, can the same move hit again before the victim can act?

| Same move repeated, best case for the attacker | Weight 76 | Weight 100 | Weight 130 |
|---|---|---|---|
| **Up-tilt, as written in 03** | 16 hits from 15% | **19 hits from 20%, about 72% damage** | 25 hits from 25% |
| Down-tilt, as written in 03 | 1 | 2 | 20 hits from 20% |
| Up-tilt, only 30% of the staling reaches knockback | 8 | 9 | 13 |
| Up-tilt, staling never touches knockback | 6 | 7 | 10 |
| Up-tilt, 3 frames less hitstun per repeat from the 3rd hit on | 4 | 4 | 5 |
| **Up-tilt, 30% staling + 4 frames longer + the 3-frame rule** | **3** | **3** | **3** |

**The surprise.** 03 section 11.11 says staling (a repeated move gets weaker) stops infinites. Here it makes one far worse: 7 hits without staling in the knockback, 19 with it. The weaker hits launch less, so the victim stays in reach. From hit 1 to hit 19 the percent climbs from 27% to 92%, but knockback only from 75 to 93, and the attacker stays 6 to 12 frames ahead the whole time. Full DI and three SDI nudges did not free the victim.

**Limits.** Simple geometry: reach 28 u up and 14 u sideways, attacker always in the right place, no walls. With a reach of only 20 u it is still 14 hits. So treat it as "must be checked in the engine", not as proven in play.

**What we do.** [INFERENCE]
1. Let 30% of the staling reach knockback, the share 03 gives for Ultimate.
2. Add a visible, simple rule: from the third use of the same move inside one combo, 3 frames less hitstun per extra use.
3. Make the standard up-tilt 32 frames long.
4. Run this check on every change to a move file. The program is in the appendix, 33 lines, and takes under a second.

MultiVersus had to add such a rule after release, once players had found the loops (section 8). We can have it on day one.

---

## 3. Prototyping

**What studios do.** They test the rule with ugly shapes, and drop what does not work. The Experimental Gameplay Project: one person, under seven days per game, one theme. One developer calls the ideal prototype a toy, another always starts with "blue squares" and no graphics. [EXTRACT: https://www.gamedeveloper.com/game-platforms/how-to-prototype-a-game-in-under-7-days , https://www.raphkoster.com/?p=130] Riot's first two-player-team test of 2XKO ran at high delay, with overlapping voices and instant infinites, and still showed that the idea had potential. [EXTRACT: https://2xko.riotgames.com/en-us/news/announcements/the-playtests-that-changed-2xko/]

**Why.** A prototype may be broken everywhere except in the one thing it asks about.

**Smallest interaction, not smallest product.** Mark Barrett (ex PopCap) warns that "minimum viable product" makes people build a small version of the thing. Aim every step at the **behaviour** you want from the player. Also ask which action happens most: in Pac-Man it is moving, not eating. His own test: a clickable mock-up from found pictures in about nine days, a few weeks of code by a friend, an anonymous form, then five half-hour sessions with the right audience. About a month in all. [READ: BARRETT] [CORRECTED: added by the audit] For us the most frequent action is moving, so P1 comes first.

**What goes wrong without it.** Sakurai: what you most want to avoid is changing course because the game is not fun. [READ SUB 029, 01:10] And a design document tends to defend the maker's work instead of the player's experience. [READ SUB 021, 00:20]

**What we do: five grey builds, one question each.** [INFERENCE]

| Build | Question | Content | Passes when | Killed when |
|---|---|---|---|---|
| **P1 Move** | Is moving fun with nobody to hit? | One block figure, one stage, run, jump, fast fall, dash dance, ledge | The client keeps moving about after being told "that is all" | Three tuning rounds and the word "floaty" still comes |
| **P2 Hit** | Does one hit feel great? | One jab, one smash, freeze, victim shake, launch, two sounds, screen shake | Client repeats the smash without being asked | Freeze and sound tuned three times, still "soft" |
| **P3 Fight** | Is a full stock interesting? | Two block figures, 5 attacks each, shield, grab, percent, KO, rematch | Client starts a third match unasked | Both players do the same thing all match |
| **P4 Hook** | Does the signature mechanic earn its place? | P3 with the mechanic on and off | Players use it on purpose by match 3. No more than about 60% of KOs come from it | It decides matches by luck, or nobody notices it |
| **P5 Cast** | Do four fighters feel different? | Four block figures with rough poses | A blindfolded description fits: the client names who is who from feel | Two fighters get the same three words |

Rules for grey builds:
- **Freeze, shake and a rough hit sound are in from the first hour.** In this genre they are the thing being tested.
- Boxes have the final height, reach and colour family. A grey fighter with wrong proportions gives wrong answers.
- Three tuning rounds, then change the mechanic, not the numbers (same limit as gate 2a in 09).
- Big steps first: double a value or halve it, see which way is better, then narrow down. [KNOWLEDGE, usually credited to Sid Meier, not checked]
- Screen text on every grey build: "ROUGH: judge the feel, not the look" plus the build number.

---

## 4. The tuning bench

**What studios do.** Sakurai's team changes values in a spreadsheet and one button sends them to every running development kit. Before that, each small change took ten minutes and a restart. [READ SUB 046, 02:28 and 02:48] He calls tuning the part that needs the most repetition. [READ SUB 046, 03:41] NetherRealm built **Mission Kontrol** for Mortal Kombat 1: pick a move from a list and the tool sets up the situation and presses the buttons, so any artist, engineer, tester or designer can repeat a hard sequence without playing skill or a colleague. The speaker says it became essential for hundreds of people, and cut bug fixing and iteration time because everyone tested locally before handing work in. [EXTRACT: https://media.gdcvault.com/gdc2025/Slides/Palmer-Campbell_Etienne_MissionKontrolRevolutionizing.pdf , https://gdcvault.com/play/1035569/Tools-Summit-Mission-Kontrol-Revolutionizing]

**Why it matters more for us.** Our agents have no hands and no reaction time. A tool like Mission Kontrol is the only way they can "play" at all.

**What goes wrong without it.** Each change costs minutes, so people stop trying things, and bugs cannot be repeated.

**What we build, before the second attack exists** [INFERENCE]

| Tool | Must do | Proof it works |
|---|---|---|
| **Live reload** | The debug build checks the change time of every move file twice a second, reloads at the next hit-free frame, keeps the old values if the new file is faulty, and shows "reloaded: f_smash" on screen | Change damage in the file, next hit uses it, under one second, no restart |
| **Situation script** | A text file sets positions, percents, states, then presses buttons on exact frames | `f_smash hits at 80% from the ledge` runs with one command and gives the same result every time |
| **Frame view** | Pause, one step forward, one step back, boxes on, frame numbers, launch path | Client and agents see the same picture for the same frame |
| **Match recorder** | Saves build number, data fingerprint, seed and both players' inputs. A result file with every hit, KO, percent, position, move | Replay gives the same end state |
| **Player sliders** (grey builds only) | Four sliders on screen: gravity, fall speed, freeze length, launch strength. "Save my setting" button | The client can show us their taste instead of describing it |

The last one is worth the hour it costs. "It feels floaty" is hard to translate. A saved slider position is not.

**Facts about Godot that matter here**
- `--fixed-fps 60` switches off real-time timing, `--headless` runs without a window, `--script` runs a test file, `--quit-after` ends a run, `--write-movie` saves every frame as pictures or video. [READ: https://github.com/godotengine/godot-docs/blob/master/tutorials/editor/command_line_tutorial.rst]
- **Tested here with Godot 4.8:** an empty project ran 36,000 physics ticks (10 game minutes) in 0.07 seconds. A stand-in fight loop in plain GDScript (two fighters, 36 box checks each per tick, delayed sight, 20 options per decision) ran 1,560 times faster than real time, about 31,000 three-minute matches per hour on one core. [TESTED] The real fight will be heavier. If it is 20 times heavier, four cores still give about 6,000 matches per hour. [INFERENCE] **So match count is not our limit, bot quality is.** This only holds if the fight has no dependence on scenes, drawing or sound.
- The editor can push changed scripts and scenes into a running game ("Synchronize Script Changes"). [READ: https://github.com/godotengine/godot-docs/blob/master/tutorials/scripting/debug/overview_of_debugging_tools.rst] Good for code, but we still need our own reload for data, because it must also work in the exported build.

---

## 5. Playtests with people

### 5.1 Which kind, how many, what for

| Kind | People | Answers | Does not answer |
|---|---|---|---|
| **Usability test** | 5 to 6, or 3 then fix then 2 more | Where do they get stuck? | Do most people like it? |
| **Survey** | 25 to 35 for rough percentages, 100 as a comfortable figure | How many feel this way? | Why? |
| **Expert test** | A few strong players, for days | What breaks when pushed hard? | Is it fun for a beginner? |
| **Balance data** | Hundreds to thousands of matches | Who wins? | Does it feel fair? |

[EXTRACT for the numbers: https://gamesuserresearch.com/how-many-players-do-i-need-for-a-playtest/ , https://www.gamedeveloper.com/design/how-many-players-should-you-playtest-with- , https://handbook.gitlab.com/handbook/upstream-studios/experience-research/rite/] Almost half of the teams in a 2023 survey test with 10 people or fewer. [EXTRACT: https://gamesuserresearch.com/the-2023-playtest-survey/] So small tests are normal. "Five users find 85%" assumes that each problem hits about one player in three. A problem that hits one in ten is seen by five testers only 41% of the time. [COMPUTED, simple probability]

Examples of scale: Halo 3 used about 600 everyday players and over 3,000 hours, and marked on the map where people died. [EXTRACT, copy of the Wired article: https://wirednews.pages.dev/2007/08/ff-halo-2] Brawl had four testers. [READ SUB 220, 01:22] Riot invited experienced tag-fighter players for **four days**, because short tests with weaker players would miss easy infinites. Many of them became its permanent analysis team. [EXTRACT: https://2xko.riotgames.com/en-us/news/announcements/the-playtests-that-changed-2xko/]

**RITE: fix as you go.** Microsoft's method from Age of Empires II's tutorial: fix a problem as soon as it is found, keep the people who decide inside the test, and size the group by how many more players you need to confirm the fix. [EXTRACT: https://jpattonassociates.com/wp-content/uploads/2015/04/rite_method.pdf] **This fits us best,** because our fixes take minutes, and our testers are rare.

### 5.2 Fresh eyes run out

A "tissue" or "Kleenex" tester is used once: a person who has never seen the game plays it with no explanation. [EXTRACT: https://eastshade.com/2015/10 , https://www.gamedeveloper.com/design/design-success-means-knowing-what-to-do-with-feedback] Sakurai says the same: you cannot call the same person back a second or third time. [READ SUB 256, 01:15] He valued children as testers because their reactions are honest, and he stood back instead of asking. [READ SUB 248, 00:31 and 00:44]

*Without it:* the team polishes for itself. It knows the menus, forgives the odd button, and thinks the game is easier than it is.

**We have a budget problem.** The client is one person and has already read pitches and seen art. Files 08 and 09 pull in two directions: 08 says do not spend the client's first impression on unfinished builds, 09 wants the grey fight tested by the client. **Both are right, because there are two first impressions.** [INFERENCE]

| Fresh eye | Spent on | Never on |
|---|---|---|
| Client's *hands* | P1 to P4, grey | A build we know is broken |
| Client's *first look* at the finished style | The Stage 2 slice, moving, in one go | Half-shaded pictures in between, except the one-pose look test |
| Guest 1 and 2 (anyone who never saw it) | The Stage 3 candidate, cold | Grey boxes |
| New agent without our notes | Every gate. Free, unlimited, but it cannot feel | Judging fun |

`docs/playtest/fresh-eyes.md` lists every person and what they have already seen.

### 5.3 How to run one

Valve's rule: a design is a guess, a playtest is the experiment that checks it. Watching comes first, because what people do matters more than what they say. Weak points of watching: the watcher influences the player and must interpret. Weak points of questions in a group: people copy each other and do not know why they did things. Valve also separates playtesting from bug hunting and from balancing. [EXTRACT: https://cdn.cloudflare.steamstatic.com/apps/valve/2009/GDC2009_ValvesApproachToPlaytesting.pdf] For Half-Life 2 the loop was: build about 15 rough minutes, playtest, let the test set next week's work. [EXTRACT: https://cdn.cloudflare.steamstatic.com/apps/valve/2006/GDC2006_HL2DesignProcess.pdf]

**What three teams did** [CORRECTED: added by the audit, talks read as transcripts, the last two in passages]

| Team | Method | For us |
|---|---|---|
| **De Jongh** (GDC 2017) | Test where the game will really be played. Say only "it is not finished", explain nothing. Use a mix of people. Fix one-minute faults between two testers. Always test the whole experience, with every new feature. [READ: DEJONGH] | Two people, one couch, own pads. This argues against "one question per build". So grey builds ask one question, and every later test is a full match |
| **Naughty Dog**, Uncharted 3 | 21 tests in the last six months, ten new people each, headphones, screens between seats, no help at all. A table of deaths per section marks hard spots in red. Pressing jump without reaching a ledge was logged and drawn as red balls in the level, so artists saw which ledges lied. Built in a few hours. [READ: LEMARCHAND] | Log every **whiffed ledge grab and whiffed attack** with its position, draw the dots over the stage [INFERENCE] |
| **Santa Monica**, God of War | Two kinds: long unguided play finds the pain, one-to-one sessions find the cause. Their example: somebody says "the combat isn't fun", and the real fault is the camera sensitivity. 20 people per big test, and 4 of 20 naming one enemy was enough to look at it. The calendar moved, but a confirmed test always took place, even with a broken build. [READ: GOW] | A complaint is a place to look, never a diagnosis |

**Thinking aloud.** Good for menus and first steps. During a fight it disturbs play and pulls people out of the game. [EXTRACT: https://gur.ucsc.edu/testing-methods , https://igi-global.com/article/playing-aloud/296705] The usual way round it is to play first and comment on the recording afterwards. **We:** talk aloud in menus, silence in the fight, comments on the replay.

**Two friends on a couch talk by themselves.** In paired tests people speak to each other instead of to the tester, which gives natural comments. The method has also been suggested for testing with children. [EXTRACT: https://arxiv.org/pdf/1009.5918 , https://homes.cs.aau.dk/~dubois/papers/p443-als.pdf] One comparison found that single testers reveal more problems and pairs explain them better. [EXTRACT: https://arxiv.org/pdf/1009.5918] For groups, recruit real friends if the game is for friends, but have them answer questions separately, since friends copy answers. [EXTRACT: https://gamesuserresearch.com/run-a-multi-seat-playtest/]

**Watch sheet for a fight** [INFERENCE]

| Look for | Means |
|---|---|
| Leans in, laughs, shouts, blames themselves | Good. They own the result |
| Blames the pad or the game | Input or fairness problem. Note the time |
| Looks for themselves on screen | Readability problem |
| Same move over and over, and it works | Section 8 |
| Same move over and over, and it fails | Teaching problem, or the move promises too much |
| Falls off alone, more than once a match | Recovery, ledge size or jump buffer |
| Reaches for rematch without a word | The best signal we can get |
| Puts the pad down during a KO scene | Scene too long |

About rematches: Respawn noticed its team shouting, laughing and staying late for one more game. [EXTRACT: https://www.pushtotalk.gg/p/how-do-you-know-when-your-game-is-good] But people who feel obliged to play often play longer on purpose. [EXTRACT: https://poki.com/blog/higher-success-rates-with-playtests] So the match loop must make stopping easy: result screen with **Rematch** and **Quit** equally large, and we count which one is pressed.

### 5.4 Asking

- **Do not lead.** "Was the tutorial confusing?" gives a yes. "What does this meter do?" shows whether they know. [EXTRACT: https://gamesuserresearch.com/run-a-multi-seat-playtest/ and neighbouring pages] If they ask you something, answer "What do you think?" [EXTRACT, not found again in a second search: https://schellgames.com/blog/the-definitive-guide-to-playtest-questions-for-video-game-playtesters] [CORRECTED: treat as unconfirmed]
- Ask only what the person can know. [EXTRACT: https://wireframe.raspberrypi.com/articles/how-to-write-a-playtest-survey]
- Ask for a moment, not an opinion. "Tell me about the last KO" beats "Did you like the KOs?" [INFERENCE]
- Trust the complaint, test the cure yourself. "The jump is too high" may mean the fall is too slow. [INFERENCE]
- One recorded match is worth more than ten answers. Our builds save every match by themselves.
- **The studios disagree about question sheets.** Adriaan de Jongh (Hidden Folks): "No surveys, no questionnaires ever", because people name the wrong cause. Numbers say what happened, not why. Best from a distance: a recording of play with the player's voice. [READ: DEJONGH] Naughty Dog and the God of War team do use them, but next to video and numbers. For Naughty Dog the sheets mainly show whether opinion rises from test to test. [READ: LEMARCHAND, GOW] **We:** watch first, ask our few questions after, and never change the game on an answer alone.

### 5.5 The first ten minutes

A player should understand why the game is fun in the first three minutes. [READ SUB 017, 00:03] Long text and an empty training room are the worst teachers: people think "give me the real game". [READ SUB 173, 00:26 and 00:44] Sakurai's biggest regret about Ultimate is the hands-on teaching mode he had to drop. [READ SUB 173, 01:49] Yet too much guiding also kills interest. [READ SUB 242, 02:16] Riot watches beginners through data, because beginners do not write in forums. [EXTRACT: https://2xko.riotgames.com/en-us/news/dev/2xko-live-balance-philosophy/] A small study with 10 newcomers to Guilty Gear Strive reports that the authors' own tutorial supported learning better than the original one. [EXTRACT: https://www.academia.edu/101697473/Tutorial_Level_Design_Guidelines_for_2D_Fighting_Games]

**First-time test, no help given** [INFERENCE, targets are guesses]

| Step | Target |
|---|---|
| Start the game to first hit | under 60 seconds |
| Finds own fighter on screen | at once, never lost for more than 1 second |
| Uses a special without being told | by minute 2 |
| Says what the percent does | after match 1 |
| Gets back to the ledge once | by match 2 |
| Finds shield or dodge | by match 3, or we teach it better |
| Uses the signature mechanic on purpose | by match 3 |
| Fires an ultimate and understands why it was ready | by match 3 |

If two of two newcomers miss the same step, it is our fault, not theirs. Fix it before the next person arrives.

---

## 6. Balance

### 6.1 What "balanced" means

Sirlin splits it in two. **Viable options:** many choices stay good even in expert hands. **Fairness:** equally skilled players have about equal chances although they start with different fighters. The worst thing in a competitive game is one dominant move, weapon or character. [EXTRACT: https://www.sirlin.net/articles/balancing-multiplayer-games-part-1-definitions , https://sirlin.net/articles/balancing-multiplayer-games-part-2-viable-options] He calls a game **degenerate** when it does not survive expert play because only one thing is worth doing. [EXTRACT: https://sirlin.net/articles/tag/ptw]

**Yomi** is Japanese for reading the opponent's mind. Each option needs an answer, and that answer needs an answer. Three layers are enough, because the fourth can lead back to the first. [EXTRACT, fan repost of Sirlin's text: https://testyourmight.com/threads/yomi-layer-3-knowing-the-mind-of-the-opponent.37/] A guessing game is only interesting if the options pay differently: rock-paper-scissors with equal prizes is a coin toss, with unequal prizes there is something to guess. [KNOWLEDGE]

*Without it:* one safe option beats everything, matches look the same, people stop.

**We do: a yomi table for every fighter before animation.** One line per strong move: what beats it, what beats that, and what each result pays in percent. An empty cell means the move has no answer and must change. Example: [INFERENCE]

| My option | Beaten by | Which is beaten by | What I win / what I risk |
|---|---|---|---|
| Rush in with a dash attack | Shield, then up smash | Dash in and grab | 9% / 14% and position |
| Grab | Jump, spot dodge | Wait, then smash | 8% and edge / 16% |
| Stand and shield | Grab | Early jab | tempo / 8% |

### 6.2 How the experts work

| Who | Method |
|---|---|
| **Sakurai** | Test players find it, planners change it, he protects uniqueness (details in 08 section 9). Keep the attack power, lengthen the follow-through or shrink the hitbox. [READ SUB 247, 01:53] Start from "any fighter can win": best 51.43%, worst 47.18% online. [READ SUB 218, 02:40] But "the true metric is how each fighter feels". [READ SUB 218, 03:17] |
| **Sirlin** | Testers write tier lists and argue. First empty the "far too strong" group, because one such fighter makes the rest pointless. Then lift the "useless" group. Then squeeze the middle, using the top healthy group as the yardstick. Also look at every single matchup. [EXTRACT: https://www.sirlin.net/articles/balancing-multiplayer-games-part-3-fairness] He balanced Fantasy Strike without any data. Afterwards the data showed fighters between 45% and 59%. [EXTRACT: https://www.sirlin.net/posts/game-balance-and-fantasy-strike] He holds that balance cannot be solved by calculation and that trained judgement is the better guide. [EXTRACT: https://www.sirlin.net/articles/balancing-multiplayer-games-part-4-intuition] |
| **Riot, 2XKO** | Looks closer at anyone below 47% or above 53%. Checks win and pick rates by skill level, matchup charts, how often each move is used. Worst matchup in their data: 54 to 46. Players name matchups that *feel* far worse, so feeling is tracked as well. Frustration and move variety now drive decisions more than win rates. Patch about every five weeks. [EXTRACT: https://2xko.riotgames.com/en-us/news/dev/2xko-live-balance-philosophy/ , https://2xko.riotgames.com/en-us/news/announcements/so-what-happens-now-patch-131-pre-preview/ , https://www.eventhubs.com/news/2025/nov/20/2xko-balance-update-quick/] |
| **Riot, League of Legends** (2019) | Different limits per skill group. For average play: too strong above 54.5% wins, lower if the character is often banned, too weak below 49%. At the very top, wins are not used at all, because there are too few games. [EXTRACT: https://www.leagueoflegends.com/en-us/news/dev/dev-champion-balance-framework/] |
| **Fornace, Rivals** | Moves first, look second. He holds on to a fighter's weakness, because softening it makes all fighters alike. [EXTRACT: https://www.gamedeveloper.com/design/a-i-super-smash-bros-i--inspired-design-designed-backwards] |

**Where they disagree:** Sirlin trusts experts over numbers, Riot uses both. For us neither works alone. We have no experts, and our numbers come from bots. So: numbers find suspects, the yomi table and the replay explain them, the client confirms.

### 6.2b The play-share check: who will everybody pick? [CORRECTED: added by the audit]

Alex Jaffe worked on data for PlayStation All-Stars, a platform fighter. His point: win rates, tier lists and play rates tell different stories, and an average matchup misleads, because you never meet an average opponent. [READ: JAFFE]

1. Take the matchup grid (who beats whom, how often).
2. Treat picking a fighter as rock-paper-scissors and solve it. Allow nearly perfect play, because perfect play gives nonsense.
3. For each fighter you get the **lowest and highest share** of picks in a strong, stable community.

| Result | Means | Real case |
|---|---|---|
| Highest share is 0% | Nobody can win with them | Link, Young Link and Yoshi in Melee, on a chart made by players |
| Highest share is huge | Everybody *could* play only this one, nothing stops it | Fox, Falco, Marth, Samus in Melee |
| Lowest share is high | Everybody *must* play this one | Meta Knight in Brawl, at least 55%. Sackboy, about half |

Sackboy had only the third best average (5.7 of 10). In high-skill play he went from 18% of picks to 25% to over 40% in three weeks, while his win rate did not move. [READ: JAFFE]

**We do:** run this on the bot grid in 12.1 after every balance change. With four fighters, flag anyone whose lowest share is above 40% or whose highest is under 10%. Those limits are our guess, and bot matchups are not human matchups. The script is not written yet. [INFERENCE]

### 6.3 Six traps in win rates

| Trap | Why it fools you | Our guard |
|---|---|---|
| **Too few matches** | See the table below. Between equal players a 7 to 3 result or worse happens 34% of the time [COMPUTED] | Never act on fewer than 400 bot matches. Never quote a win rate from human sessions |
| **Average hides matchups** | A fighter with 70%, 30% and 50% matchups averages 50%. Real case: Zangief 48.8% overall in Master rank, 37.4% against Dhalsim [EXTRACT, fan site: https://dood.gg/en/street-fighter-6/zangief/matchup/] | Judge the matchup grid, not the average |
| **Many pairs, one is always odd** | 28 fair pairs, 200 matches each, limit 45 to 55%: practically certain that at least one looks unfair [COMPUTED] | Wider limit for the first pass, then re-run the suspects with new seeds |
| **Skill mix** | Easy fighters win at low level, hard ones at high level. Fan statistics for Rivals 2 show one fighter at 66% over 1,303 games, which also reflects who plays them [EXTRACT: https://upsets.gg/rivals-2/characters/olympia , cause is INFERENCE] | Same bot on both sides, three bot levels, both start positions |
| **Three stocks enlarge everything** | A 53% edge per stock becomes a 55.6% match, 55% becomes 59.3% [COMPUTED, stocks treated as independent] | Log wins per stock as well as per match |
| **Numbers are fine, people are angry** | 2XKO: 54 to 46 at worst, but players feel worse | Ask "which fighter do you not want to meet?" |

**How sure is a measured 50%?** [COMPUTED, 95% range]

| Matches | 10 | 50 | 100 | 200 | 400 | 1,000 | 2,000 | 5,000 |
|---|---|---|---|---|---|---|---|---|
| True value lies between | 24-76 | 37-63 | 40-60 | 43-57 | 45-55 | 47-53 | 48-52 | 49-51 |

To notice a true 55% reliably you need about 780 matches. For 60%, about 190. For 53%, about 2,200. [COMPUTED, 80% chance to notice]

### 6.4 Patch practice: what the big ones teach

| Case | What happened | Lesson for us |
|---|---|---|
| **Smash Ultimate** | Later patches mostly strengthen: 10.1.0 lifted 10 fighters and lowered none, 5.0.0 lifted 8 and lowered none, 11.0.0 seven up and six down. The final one, 13.0.1, changed 22 fighters, mostly upward, with nerfs for a few leaders. [EXTRACT: Game8's patch pages, for example https://game8.co/games/SSBU/archives/316892 , https://dotesports.com/?p=497973 , https://www.nme.com/news/super-smash-bros-ultimate-gets-final-balance-adjustments-for-fighters-3109866] | Lift the weak, trim only the leader |
| **Rivals 2** | Shortly after launch the team refused to patch from tier lists. It went for specific annoying, too central or too safe strategies, and let players adapt, with a couple of months between big updates. [EXTRACT: https://aetherstudios.com/news/patch-1-0-3-notes/] In its beta it added a delay to crouch cancelling in June and took it out in July because it made the option unreliable. [EXTRACT: https://www.kickstarter.com/projects/danfornace/rivals-2/posts/4158602] | Change strategies, not ranks. Make each change easy to undo |
| **Tekken 8, Season 2** | More than 1,500 changes at once, meant to help defence, made attack even stronger. Reviews collapsed. An emergency patch raised health for everybody. The producer called the anger justified. [EXTRACT: https://www.gamesradar.com/games/tekken/as-tekken-8-emergency-patch-runs-back-controversial-season-2-changes-series-producer-katsuhiro-harada-says-i-personally-do-not-think-this-backlash-is-at-all-unjustified , https://pushsquare.com/news/2025/04/tekken-8-reveals-emergency-patches-as-player-backlash-spirals-out-of-control] | Few changes per round. State the aim first, then check that the aim was met |
| **Halo 3 sniper rifle** | It dominated at close range. Damage stayed, the time between shots went from 0.5 to 0.7 seconds. [EXTRACT: https://egmnow.com/balancing-act-how-developers-make-games-fair/] | Same as Sakurai: keep the strength, pay for it in time |

**You cannot rely on patches.** A bug that one player in a thousand sees will hardly be found before release, and the same is true for balance. Later improvements mean nothing to players who have already left. [READ SUB 231, 01:35, 02:26 and 03:31]

### 6.5 Our change routine

One card per change, one round per day, at most three values per fighter per round. [INFERENCE]

```
CHANGE  #024   build 0.3.1   data a91f
Problem:   up-tilt repeats 19 times at 20% (loopcheck, replay r_0412)
Cause:     victim stays in reach, attacker 6 to 12 frames ahead
Change:    u_tilt.total 28 -> 32
Expect:    3 repeats or fewer at every weight, KO percent unchanged
Undo if:   up-tilt share of all hits falls below 4%, or slogan less true
Result:    [filled in after the run]
```

Order of tools, cheapest identity cost first: (1) follow-through, (2) launch angle, (3) reach or box size, (4) start-up, (5) damage and knockback, (6) new rule for everybody. For a fighter who is too weak, start with the signature strength, not the weakness.

---

## 7. Bots: what they prove and what they do not

**What studios do.** Smash ran CPU battles all night to find bugs. [READ SUB 208, 03:12] Electronic Arts rebuilt The Sims Mobile's rules as a separate program, about a thousand times faster than the game, and let search agents answer designers' questions. The agents found one event that took about 13 appointments where similar ones took 3 or 4. In another case the designers looked at the imbalance and kept it, because it was intended. [EXTRACT: https://arxiv.org/pdf/1811.06962] Researchers proposed **restricted play:** measure balance by letting a bot with a handicap or missing option play against a full one. [EXTRACT: https://ojs.aaai.org/index.php/AIIDE/article/view/12513] A newer paper lets two language models play from the rulebook while an optimiser tunes the values; the text I saw shows no comparison with human players. [EXTRACT: https://arxiv.org/abs/2602.06232]

**Where bots mislead**

| Limit | Evidence | Consequence |
|---|---|---|
| They do not move like people | A platformer study found that its trained agents did not follow human-like paths [EXTRACT: https://repository.library.northeastern.edu/files/neu:m0455c95d/fulltext.pdf] | Bot heat maps are not player heat maps |
| Search bots repeat the same answer | The EA agents gave no variation [EXTRACT: https://arxiv.org/pdf/1811.06962] | Add timing errors and three levels |
| They exploit superhuman reaction | The strongest Melee bot learns from human replays first and plays with 18 or more frames of delay [READ: https://github.com/vladfi1/slippi-ai] | Our bots see the past (14 frames or more, 03 section 13) |
| Our bot is not equally good with every fighter | A trap fighter looks weak if the bot cannot set traps | "Weak" verdicts need a replay check first |
| Same bot on both sides shares blind spots | Neither side punishes what neither side knows | Scripted specialists, below |
| They never get bored, angry or confused | No source needed | They cannot judge fun, clarity or fairness |

**The specialists.** Eight tiny scripted players, 20 to 40 lines each. If a dumb trick beats a decent bot, the trick is too good. Limits are first guesses. [INFERENCE]

| Bot | Does only this | Alarm when it beats the level 5 bot in more than |
|---|---|---|
| **One-Note** (one run per move) | The same move, all match | 35% |
| **Runner** | Takes the lead, then runs and jumps away | 40%, or matches time out |
| **Turtle** | Shield, grab, up smash from shield | 40% |
| **Thrower** | Projectiles from maximum distance | 45% |
| **Ledge Camper** | Hangs, drops, returns | 35% |
| **Edge Diver** | Follows every victim off the stage | 55%, or below 10% (then edge play is not worth it) |
| **Masher** | Random buttons, roughly like a first-time player | 20% against level 3, but it should land a hit within 5 seconds |
| **Meter Hoarder** | Plays only for the ultimate | 50% |

**Restricted play for our fighters:** run each fighter once without its signature special. If it wins as often as before, the signature is decoration. If it wins hardly ever, the fighter is a one-move fighter. Aim for a drop of 8 to 20 points. [INFERENCE]

---

## 8. Endless combos and dominant strategies

**What happens in real games**
- **MultiVersus** took Iron Giant offline because attacks could be chained endlessly. Patch 1.03 then made every further use of an attack weaker once it had been used four or more times in one true combo. [EXTRACT: https://www.gamepressure.com/newsroom/why-was-iron-giant-removed-from-multiversus-explained/z56e8b , https://shacknews.com/article/132449/multiversus-season-1-03-update?amphtml=1]
- **Brawl's Ice Climbers** had chain grabs that worked at any percent, on any fighter, on nearly any stage. [EXTRACT: https://www.ssbwiki.com/Ice_Climbers_(SSBB)]
- **Skullgirls** built the guard into the engine: it recognises a loop while it happens and lets the victim break out. The point was freedom: with a general guard, the characters need no other limits. [EXTRACT: https://skullgirls.com/?p=234 , https://blog.playstation.com/2011/10/27/skullgirls-dev-diary-skullgirls-perfected-pugilism/] After about three free sections it becomes stricter the longer the combo lasts (preview report). [EXTRACT: https://www.cheatcc.com/?p=58904]
- **Walls** make loops. Smash tournaments dropped walled stages partly because of wall chain grabs. [EXTRACT: https://www.ssbwiki.com/Banned_stage]

**Do not kill every trick.** Sakurai says small ways to cheat the system are fun and stay in the memory, as long as they remain small. [READ SUB 048, 01:33] Our line: a trick may win a moment, never a stock by itself. [INFERENCE]

**Our four layers** [INFERENCE]

1. **Calculation** (seconds, on every change). For each move: frames ahead on hit, on shield and on a miss, at 0, 30, 60, 100 and 150%, for weights 76, 100 and 130. Which moves connect next. Report any loop.
2. **Search in the real simulation** (minutes, daily). A scripted attacker tries the best chains from layer 1 against victims with seven escape habits: no input, DI in, DI out, DI up, SDI away, jump at once, attack at once. Also in the corner, at the ledge, against walls and platforms.
3. **Specialist bots** (section 7) for strategies rather than combos.
4. **A guard in the rules,** always on: from the third use of the same move in one combo, 3 frames less hitstun per extra use. Grabs already have 60 frames of regrab immunity (03 section 11.6). Safety net: after 12 hits in one combo the victim's next launch becomes strong enough to end it.

| Alarm | Limit |
|---|---|
| Same move connects again | 3 times at most |
| Any combo without the victim acting | 45% damage or 8 hits at most, ultimates not counted |
| Combo from 0% to KO | never |
| One move as share of all damage by a fighter | above 30% |
| A move's share of all uses | below 2%: useless, or the bot cannot use it |
| Average gap between two hits | above 8 seconds: running away pays |
| Match ends by time | above 5% |

First-pass advantage on hit, standard fighter from 03, weight 100, frames the attacker is ahead: [COMPUTED]

| Move | 0% | 30% | 60% | 100% |
|---|---|---|---|---|
| Jab 1 | -7 | -6 | -5 | -3 |
| Up-tilt | +1 | +9 | +14 | +18 |
| Down-tilt | +4 | +8 | +12 | +16 |
| F-smash | -5 | +5 | +10 | +17 |
| N-air, just before landing | +10 | +18 | +26 | +30 |
| B-air, just before landing | +11 | +24 | +29 | +35 |

Two things to notice. Jab 1 never gives an advantage, so the jab string needs a direct cancel into jab 2 (03 leaves the cancel list empty). And falling aerials are the strongest combo starters at every percent, so they are where play will concentrate.

A warning from doing this: my first version let the attacker land instantly after an aerial and reported 30-hit n-air loops that cannot happen. With a realistic short hop they vanished. **A checker needs checking too.** Every alarm must be confirmed in the engine before anyone changes a move.

---

## 9. Stage bias

**What is known.** Tournament Smash decides by how predictable a hazard is and how much it influences the match. Stages were dropped for walls, for early kills off the top, for hazards, and for size that slowed play. [EXTRACT: https://www.ssbwiki.com/Banned_stage , https://kotaku.com/top-smash-players-want-duck-hunts-stage-banned-1791712887] I found **no public table of win rate by stage** for Smash or Rivals. The one figure I saw, Joker against Kirby 59% on Final Destination, rests on 17 games. [EXTRACT: https://smashmatchup.com/m/joker/kirby] So treat common wisdom ("flat stages help projectiles") as a guess to test.

*Without a check:* the only stage we have quietly decides who is good. With one stage, stage bias and fighter balance cannot be told apart.

**What we do** [INFERENCE]
- Run the full grid on three layouts, two of them grey only: **flat, three platforms, our real stage**. A fighter whose win rate moves more than 6 points between layouts depends on the stage. That can be fine, but we should know.
- Mirror check: left start against right start with the same fighter. Outside 48 to 52% over 5,000 matches means a bug in our code, for example player 1 being processed first. **Run this before any other balance test.**
- Moving parts and the signature mechanic: same grid with them on and off.
- Map of deaths and time spent. A corner that holds 40% of the match is a camping spot.
- Two switches from day one: moving parts off, signature mechanic off.

---

## 10. Two people, one screen

**What studios say.** TowerFall was tuned for four people in one room and got many hours of tests in the house where its makers lived. Its designer said everything was tuned so specifically that there was no room for different abilities. He also showed it at the Evo fighting game tournament. [EXTRACT: https://www.gamedeveloper.com/design/road-to-the-igf-matt-thorson-s-i-towerfall-ascension-i- , https://towerfall.wikidot.com/development] Sakurai designs Smash for the living room, where people can simply agree to ban a cheap move, and where easing off for a weaker friend is the best handicap. [READ SUB 202, 02:14 to 02:58] Smash tuned for one format gets skewed, so test both two and four players (01 section 5).

| Problem | Why | Test |
|---|---|---|
| **Two people on one keyboard** | Many keyboards lose the third key when three are held. Microsoft's page says most have many such combinations, and "anti-ghosting" often covers only some keys. No layout is safe on all keyboards. [EXTRACT: https://www.microsoft.com/applied-sciences/projects/anti-ghosting-faq] The old game Star Control shipped a small test program for this. [EXTRACT: https://www.wikipedia.org/wiki/NKRO] | A **key test screen** in the options: hold your keys together, each one lights up. Say "one keyboard for two works, a pad is better" |
| **Who am I?** | Two similar colours, one busy picture | Agent gets a still from a fight for one second's worth of looking: name P1 and P2 |
| **Mirror match** | Same fighter twice | Two palettes that differ in lightness, plus P1/P2 tag |
| **Skill gap** | The better friend wins ten times in a row | Handicap option visible on the fighter screen. Test: masher with 40% head start against level 5 wins 25 to 50% |
| **Pad pulled out, same player twice** | Everyday life | Script, 09 section 11 |
| **Distance** | Couch, not desk | Text 26 px or more at 1080p, the Xbox minimum for consoles. [EXTRACT: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/101] |
| **Quitting friend** | Someone leaves after a match | Main menu to a new match in under 15 seconds |

---

## 11. Accessibility tests

**What studios do.** Capcom had the company ePARA test Street Fighter 6's sound settings with blind players (one report says three people). [EXTRACT: https://automaton-media.com/en/news/20230502-18743/] Xbox tells studios to avoid camera shake and motion blur or let players switch them off. Halo Infinite offers sliders from 0 to 100%. [EXTRACT: https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117] About 1 man in 12 and 1 woman in 200 has a red-green weakness. [EXTRACT: https://accessibility.psu.edu/accommodations/colorblindness and others] Never use colour as the only signal. [EXTRACT: https://gameaccessibilityguidelines.com/ensure-no-essential-information-is-conveyed-by-a-fixed-colour-alone/] A clear lightness difference (contrast of 3 to 1 or more) counts as a second signal in the web standard. [READ: https://github.com/w3c/wcag/blob/main/understanding/20/use-of-color.html] Every game should let people change buttons. [READ SUB 197, 00:03] Motion sickness is hard to test if nobody on the team has it. [READ SUB 129, 03:05]

**Flashing is a safety matter.** The web standard passes content if there are at most **three flashes in any one second**, or if the flashing area is small (a quarter of the central 10 degrees of sight). A flash is a pair of opposite brightness changes of 10% or more where the darker state is below 80%. Strong red has a stricter test. [READ: https://github.com/w3c/wcag/blob/main/guidelines/terms/20/general-flash-and-red-flash-thresholds.html] It says that switching flashes off afterwards is no solution, since a seizure can come faster than the hand. [READ: https://github.com/w3c/wcag/blob/main/understanding/20/three-flashes-or-below-threshold.html]

The quarter field is about 2.8% of the screen in the standard's own reference setup. That is roughly 58,000 pixels at 1080p, a square of 240 by 240. [COMPUTED] One flashing fighter of normal size stays below it. Two fighters flashing side by side at close zoom, a KO burst or an ultimate do not. And our game is made of multi-hits, freezes and sparks.

**What we do** [INFERENCE]
- One **flash manager** for all effects: at least 20 frames between two large flashes, whatever the moves want. 60 divided by 20 is 3, so the rule holds by design. No flashing in strong red.
- Every recorded match goes through a small flash counter. This is our own check, not a certified one. Xbox points to the Harding test for that. [EXTRACT: https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/118]
- Options: shake 0 to 100%, flashes low / normal, hit freeze unchanged (it is gameplay), button change for every device, tap instead of flick for smashes, separate volumes, player outline on / off.
- Pictures checked in three simulated colour weaknesses and in pure grey.

---

## 12. The test plan

Batches are **started by the lead at a gate**, not by a timer, so somebody is always there to read the result. [INFERENCE] All tests are local: no upload, no download, no data from players leaves the machine.

### 12.1 What agents can run

"Gate" uses the numbers from 09 section 3.

| # | Check | How | Passes when | When |
|---|---|---|---|---|
| **A1** | Move files | Format check: names, frames in order, every effect and sound id exists | No error | Every save |
| **A2** | Frame table | Calculated from the files, then **measured in the running simulation**: start-up, active, end, ahead on hit / shield / miss | Both tables identical | Every change |
| **A3** | Loop check | Appendix, later all moves plus specials | Limits in section 8 | Every change |
| **A4** | Combo search | Real simulation, 7 escape habits, 3 weights, stage centre / corner / ledge | Limits in section 8 | Daily, gates 4 to 7 |
| **A5** | Same input, same result | Play each recording twice. Also save and restore the state on every frame and compare, as GGPO's sync test does [READ: https://github.com/pond3r/ggpo/blob/master/doc/DeveloperGuide.md] | Equal state fingerprint on every tick | Every code change |
| **A6** | Script tests for input | Buttons on exact frames: buffer 9 yes, 10 no. Short hop at 3, not at 4. Coyote time 4, not 5. Two buttons at once. Both players in the same frame. Keyboard, pad, both | All as in 03 section 11.7 | Every code change |
| **A7** | Every move against every state | 16 ordered fighter pairs, each move against 20 victim states | No hang, no fighter stuck longer than its state allows | Gates 4, 6, 7 |
| **A8** | Mirror check | Each fighter against itself, 5,000 matches | 48 to 52% for player 1 | **First.** Before any balance number |
| **A9** | Matchup grid | All pairs, sides swapped, bot levels 3, 5 and 9. First pass 400 per pair and level. Suspects again with 2,000 new seeds | Each pair 40 to 60%, each fighter 45 to 55%. Hard stop outside 35 to 65% | Gates 4, 6, 7 |
| **A10** | Specialists and restricted play | Section 7 | Section 7 limits | Gates 4, 6 |
| **A11** | Shape of a match | From result files | KO at 80 to 150% in most cases, stock 50 to 80 s, 12 to 16 clean hits per stock, falls without a hit under 5% of KOs, 0.5 to 1 ultimate per stock | With A9 |
| **A12** | Stages | Section 9 | Under 6 points shift | Gates 3, 6 |
| **A13** | Long run | 3,000 full matches, random fighters, 2 to 4 players. Plus 30 minutes of random buttons in the menus | No hang, no error, memory flat | Gate 7 |
| **A14** | Pictures | Fighter as black shape at 64 px, contrast against the stage, text size, three colour weaknesses, HUD covered by nothing | Limits in 05 section 9 and section 11 here | Each art delivery |
| **A15** | Flash counter | Every frame of a recorded match and of each ultimate | At most 3 large flashes in any second | Each effect, gate 6 |
| **A16** | Blind watcher | A fresh agent gets 12 stills of one exchange, no notes: who is winning, who hit whom, with what, what happens next? | 4 of 5 exchanges told correctly | Each gate |
| **A17** | Blind menu user | A fresh agent sees only the screen and says what it would press to start a match, change buttons, quit | Right in one try | Gate 4, 6 |
| **A18** | Export equals editor | Same recordings in the exported build | Same fingerprints | Gate 7 |

Why 3,000 in A13: with no failure in 200 runs the true rate can still be 1.5%, about 1 match in 67. With 3,000 it is under 0.1%. [COMPUTED, 95%] Sakurai's own example is the bug that one in a thousand sees.

**Cost of A9** [INFERENCE from the speed test]: 4 fighters are 6 pairs x 3 levels x 400 = 7,200 matches, an hour or two on four cores. 8 fighters: 28 pairs, about 34,000 matches, one night.

**Reading order for a balance report:** A8, then A5, then A3 and A4, then A10, then A9. A win rate from a game with a bug or a loop in it is worthless.

### 12.2 What only the client can answer

| Question | Why agents cannot | What we do without an answer |
|---|---|---|
| Does it feel heavy, light, floaty? | No hands, no real-time view | Keep the numbers from 03, mark "not felt by a person" |
| Is there a delay after pressing a button? | We can count our own frames, not their screen, pad and cable | We report our share: input is used on the next tick |
| Do hits *sound* strong? Is the music annoying after 10 minutes? | We can measure loudness, not hear | Use the targets in 07 |
| Can you follow the fight at full speed? | Agents see stills | A16 as a weak stand-in |
| Do you want another round? | - | Nothing replaces this |
| Is losing to this fighter annoying? | - | Riot's experience says numbers do not show it |
| Does it run smoothly on your computer? | This container has no graphics card | Benchmark button in the options, result can be copied |
| Do your friends understand it? | - | A17 as a weak stand-in |

The client asked us to keep going alone. So **no question blocks the work.** Each session is an offer with a build, at most 20 minutes and at most 6 questions. If no answer comes, we decide, note it, and go on.

### 12.3 The exact questions

**Before anything, once, in chat** (2 minutes)
1. What will you play with: how many gamepads, which kind, or keyboard?
2. Monitor or TV, how big, and how far away do you sit?
3. Does anyone who might play get seizures or migraines from flashing light? If yes, please wait until we say the flash check has passed.
4. How much Smash have you played: never, at parties, often, or in tournaments?
5. Is there someone who has not seen this game and could play it once, near the end? A number is enough, no names.

**Session 1: grey boxes, gate 2a.** 15 minutes. "This is rough. Judge only the feel. Play three matches. There is no guide, and that is on purpose."
1. Tell me about the last KO, like a story. What happened just before?
2. Was there a moment when you pressed something and the game did something else? What did you want?
3. Falling: too slow, right, too fast? Hits: too soft, right, too hard?
4. Move the four sliders until you like it best and press "Save my setting". Which one did you move the most?
5. What annoyed you most?
6. Did you start another round when you could have stopped?

**Session 1b: the signature mechanic.** Same day. Two versions, A and B, no explanation which is which.
1. What was different between A and B?
2. Which one do you want to keep? "No difference" is a good answer.
3. Did it ever decide a match in a way that felt unfair? When?

**Session 2: the finished slice, gate 3.** First 5 minutes silent.
1. What are the first three words that come to mind?
2. What looks cheap or unfinished? Point at one thing.
3. Close your eyes and let the other person play, or play the replay. Which hit was the strong one, by sound alone?
4. Did you ever lose sight of your fighter? What was going on?
5. Three pairs of builds, A or B: shorter or longer freeze, less or more shake, quieter or louder music. Which one each time?
6. If this were in a shop, which game would you put it next to?

**Session 3: four rough fighters, gate 4.** One match with each.
1. For each fighter: three words. (We compare them with our slogan and show ours afterwards.)
2. Which one do you want to play again? Which one do you not want to meet?
3. Did you find one move that wins by itself?
4. Which two fighters feel most alike?
5. Which fighter did you not understand? What did you try?

**Session 4: two newcomers, release candidate, gate 7.** The client watches and says nothing. If they ask, answer "What do you think?"
Tick while watching: first hit within a minute? found themselves on screen? used a special? got back to the ledge? used the ultimate? Rematch or Quit?
Afterwards, each person separately:
1. What does the number at the bottom mean?
2. What would you tell a friend this game is?
3. What was the best moment? The worst?
4. Was there anything you wanted to do and could not?
5. (To the client) What did they do that surprised you?

**Please send back:** your answers in any form, and the `matches` folder that the game fills by itself. One recorded match helps more than a long text.

### 12.4 From complaint to check

| They say | Check first, in this order |
|---|---|
| "Floaty" | Fall speed, time at the top of the jump, landing recovery, launch hang time |
| "Weak hits" | Freeze length, sound peak at the contact frame, victim pose on frame 1, only then damage |
| "It did not do what I pressed" | Recording: was the input late, dropped, or was the fighter still busy? Then buffer, then button layout |
| "Unfair" | Replay: could they see it coming? Start-up pose, then start-up frames |
| "Boring" | Time between hits, number of different moves used, match length |
| "I died for no reason" | Was the KO line visible? Camera, warning effect, launch path |
| "I cannot find myself" | Colour against stage, tags, effect size, camera distance |
| "It lags" | Frame time log from their machine, then display settings (TV game mode) |

---

## 13. Who hands what to whom

| From | To | What | Done when |
|---|---|---|---|
| Combat design | QA agent | Move files, yomi table, slogan, one sentence of expectation | A1 and A3 pass, every strong move has an answer in the table |
| Programming | QA agent | Build, situation scripts, recorder | One command repeats a named situation and gives the same fingerprint |
| QA agent | Combat design | Alarm with numbers, recording, suspected cause. **No cure prescribed** | Design can open the recording and see it |
| Combat design | QA agent | Change card with expectation and undo rule | Card is filled in before the change is made |
| Combat design | Animation | Changed frame numbers | Animator answers "fits" or "does not fit, because" |
| Effects | QA agent | Effect through the flash manager | A15 passes |
| Lead | Client | Build, one card, at most 6 questions | A5, A8, A13 (short run) passed on exactly this build |
| Client | Lead | Answers, `matches` folder | Lead has turned each answer into a ticket or a written "we keep it because" |
| Lead | Everyone | One findings page per session | Every craft has read all of it, not only its own part |

---

## 14. Corrections this file asks for elsewhere

I did not edit other files.

1. **03 section 11.11, "No infinite ... through staling and hitstun":** wrong as written (section 2 here). Needs the 30% knockback share, the combo rule and a longer up-tilt.
2. **03 section 11.10, jab:** jab 1 is 3 to 7 frames behind even on hit. The cancel into jab 2 must be in the data.
3. **01 section 5, "200+ matches per pair":** gives an error of 7 points each way, too rough for a 45 to 55% target. Use 400 to find suspects and 2,000 to confirm.
4. **01 section 5, single matchups 35 to 65%:** keep as the hard stop, but aim for 40 to 60. 2XKO reports 54 to 46 as its worst.
5. **09 gate 7, 200 bot matches without a hang:** raise to 3,000. The speed test suggests we can afford it.
6. **08 sections 9 and 10, overnight CPU runs:** probably not needed. If the real fight is about 20 times heavier than our stand-in, a full grid for four fighters takes an hour or two. Measure again with the real simulation, then run it at the gate and read it at once.

---

## 15. How sure is this

| Claim | Trust |
|---|---|
| Sakurai's method, W3C flash rule, Godot switches, Godot speed | High. Read or run by us |
| The up-tilt loop | Medium. Calculated twice, not yet seen in the engine |
| Statistics in 6.3 and 12.1 | High for the arithmetic. Bot matches are not fully independent, so real errors are larger |
| Riot, Sirlin, Valve, NetherRealm, Rivals | Medium. Their own pages, but only extracts |
| SF6 matchup numbers | Low to medium. Fan site, months mixed |
| All alarm limits, targets and specialist thresholds | Low. Our first guesses, to be adjusted after the first grid |

**Not found**
- A real win-rate table by stage for any platform fighter.
- How Smash's testers record and report a problem in detail. The Famitsu translation only says that test reports are the most important source. [EXTRACT: https://sourcegaming.info/2015/06/11/the-act-of-balancing-sakurai-famitsu-column-vol-480/]
- Published limits for bots against people in fighting game balance.
- Reports of the Blade & Soul or For Honor bot projects. I searched once and found nothing usable.
- How often fighting game beginners quit after their first match.
- The rest of the Mission Kontrol slides. Worth opening if gdcvault.com is ever allowed.

---

## 16. Sources

**Read:** Sakurai episodes 017, 021, 029, 041, 046, 048, 060, 082, 085, 087, 129, 136, 141, 173, 189, 195, 197, 202, 208, 218, 219, 220, 221, 223, 231, 242, 247, 248, 256 (subtitles, link in section 0), and passages of 133, 135 and 160. W3C WCAG: three-flashes page, flash definition, use-of-color page. Godot docs: command line, movie maker, debugging tools. GGPO developer guide. READMEs of slippi-ai, libmelee and FightingICE (the last two gave little).

**Read by the audit, 2026-12-25** (machine transcripts of GDC talks, not watched): DEJONGH https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/6EUeYu0aPn4.txt (nearly all), JAFFE https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/miu3ldl-nY4.txt (all, given at the eSports Summit 2015), BARRETT https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/sYWkiv1hTPM.txt (all), LEMARCHAND https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/TW7T9s1nYiU.txt (playtest passages), GOW https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/Zr4u5Kf_CT4.txt (passages).

**Extract only:** every other link in this file.

---

## Appendix: loopcheck.py

Reproduces the table in section 2. Extend it with all moves, then replace the geometry with the real hit test.

```python
# loopcheck.py - how often does a ground move truly repeat? (numbers from 03 section 11, simple geometry)
import math
STALE = [.09,.08545,.07635,.0679,.05945,.05035,.04255,.03345,.025]
MOVES = {"u_tilt": dict(start=6,total=28,dmg=6.5,angle=92,bkb=35,kbg=115,top=28,side=14),
         "d_tilt": dict(start=6,total=24,dmg=6.0,angle=75,bkb=45,kbg=60, top=8, side=14)}
def knockback(p,d,w,m): return (((p/10+p*d/20)*200/(w+100)*1.4)+18)*m["kbg"]/100+m["bkb"]
def launch(kb):                      # one speed factor per real frame of hitstun
    last=math.floor(.4*kb)-1
    if kb<80: return [1]*max(0,last)
    top=1+5*min(1,max(0,(last-30)/50)); f=last; out=[]
    while f>0:
        s=max(1,top*min(1,max(0,(f-.3*last)/(.7*last)))); f-=s; out.append(s)
    return out
def path(kb,angle,w):
    a=math.radians(angle); v=.03*kb; x=y=fall=0; g,cap=(.000336*w+.042,1.8) if 70<=angle<=110 else (.095,1.6)
    for s in launch(kb):
        x+=v*math.cos(a)*s; y+=v*math.sin(a)*s; v=max(0,v-.051*s)
        fall=max(-cap,fall-g); y=max(0,y+fall); yield abs(x),y
def repeats(name,p,w=100,kb_share=1.0,less_stun=0,extra=0,limit=30):
    m=MOVES[name]; n=0
    while n<limit:
        f=1.05 if n==0 else 1-sum(STALE[:n])
        d=m["dmg"]*f; dk=m["dmg"]*(1+(f-1)*kb_share)      # kb_share: how much staling reaches knockback
        p+=d; n+=1; pts=list(path(knockback(p,dk,w,m),m["angle"],w))
        free=m["total"]+extra-m["start"]; need=free+m["start"]; stun=len(pts)-less_stun*max(0,n-2)
        if not any(y<=m["top"] and x<=m["side"]+1.95*(t-need) for t,(x,y) in enumerate(pts,1) if need<=t<=stun): break
    return n
if __name__=="__main__":
    for label,kw in (("as written in 03",{}),("30% of staling in knockback",dict(kb_share=.3)),
                     ("staling off in knockback",dict(kb_share=0)),
                     ("3 f less hitstun per repeat, from the 3rd hit",dict(less_stun=3)),
                     ("30%, 4 f slower, 3 f rule",dict(kb_share=.3,extra=4,less_stun=3))):
        for mv in MOVES: print(f"{mv} {label:46s}",{w:max((repeats(mv,p,w,**kw),-p) for p in range(0,121,5)) for w in (76,100,130)})
```
