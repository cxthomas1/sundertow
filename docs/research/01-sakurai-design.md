# 01 - Sakurai's design approach, for people building this game

Scope: "Masahiro Sakurai on Creating Games" (YouTube, Aug 2022 to Oct 2024), plus his Famitsu columns, GDC 2008 talk and interviews. Only the parts that change what we build.

## 0. How far to trust this

- No video or web page could be opened from this session. Everything marked SOURCED was read through search-engine extracts of the page linked, not the full page.
- **[CORRECTED] Fact-check pass, 2026-12-25.** The official English subtitles of all 261 episodes are readable (captured by OCR) at https://github.com/flossbud/sakurai-game-design . The checker read 45 of them through a page reader that summarises, so wording is reported, not quoted, unless in quotation marks. Mark: **[SUB nnn]** = subtitles of episode nnn in that repo, folder `episodes/transcripts`. Where this file and a [SUB] mark disagree, the [SUB] mark wins.
- **[SOURCED: url]** = the linked page says this. **[KNOWLEDGE]** = general background, not checked. **[INFERENCE]** = our conclusion or a number we made up as a starting point.
- Quality of sources, best first: (a) fan translations of his own columns on sourcegaming.info, (b) Nintendo/Famitsu/Denfami interviews, (c) press write-ups of single videos, (d) fan and AI-assisted summaries (senkohome.com, note.com, GitHub "sakurai-skill" repos). Items resting only on (d) are marked **(weak)**.
- All quotes are short and come from the linked page. Do not reuse them as in-game text or marketing.

Three common claims that did NOT hold up:

1. **"Smash was inspired by Sakurai crushing a couple at King of Fighters '95."** The event was real. He said in 2024 it had "no influence" on the concept. [SOURCED: https://www.gamesradar.com/games/super-smash-bros/smash-bros-creator-masahiro-sakurai-says-the-bitter-memory-of-destroying-someone-at-the-king-of-fighters-95-actually-had-no-influence-on-the-concept-of-his-own-fighting-game/]
2. **"Charming imbalance" is a Sakurai phrase.** No source found. His documented wording is "average and mediocre are the same thing" and advice to amplify shortcomings to offset strengths. Do not attribute the phrase to him.
3. **"Percent exists only to stop memorised combos."** Partly right. The stronger reason given: a combo is not a mind game, it only lengthens the time you spend being hit (section 2).

---

## 1. The rules to build by

Ordered by how much they change the game.

1. **Every strong option carries its own danger, close by.** Reward must sit next to risk in space and time.
2. **Each fighter must be describable in one or two words,** and must do one thing nobody else on the roster can do. If not, cut or redesign.
3. **Balance by raising peaks and deepening valleys,** never by shaving both.
4. **Damage accumulates; the KO is a launch off the stage.** The same hit gives a different situation every time.
5. **One attack button + direction, one special button + direction.** No motion commands. Depth goes into spacing, timing and position.
6. **First visible frame of any input is a big pose change.** Weight comes from follow-through, not from slow response.
7. **Hitstop on every hit,** scaled by damage and a per-move multiplier, with shake on the visual only.
8. **Jumps start violently and then settle.** Front-load the rise so a late reaction still works.
9. **Slow is the one thing nobody likes.** Cut every wait that can be cut: respawn, menus, results, rematch.
10. **Squeeze, then release.** The thing that causes stress should be the thing whose removal feels good.
11. **Balance for the messy match as well as the 1v1.** Different damage scaling, not different movesets. [CORRECTED: our moves are tuned for 1v1 with no hidden multiplier (file 03 section 11.2). If matches with 3 or 4 fighters end too fast, scale damage down there, as a visible match rule]
12. **Help beginners with systems and options, not by flattening fighters.**
13. **Tune while handicapping yourself** (one hand, less health), because developers are far better than players.

---

## 2. How Smash was conceived

| Decision | Reason given | Source |
|---|---|---|
| 4-player free-for-all, no health bars | Proposed in 1996 after Kirby Super Star as one of two pitches. Prototype name: "Dragon King: The Fighting Game". | [SOURCED: https://esports.gg/news/super-smash-bros/sakurai-reveals-the-origins-of-super-smash-bros/], [SOURCED: https://www.eventhubs.com/news/2018/mar/19/super-smash-bros-64-prototype-was-called-dragon-king-fighting-game-nintendo-characters-were-implemented/] |
| Accumulated damage | Allows improvised play and relies less on difficult inputs. | [SOURCED: https://smashboards.com/threads/sakurai-talks-about-the-origins-of-super-smash-bros-in-latest-creating-games-video.518188/] |
| ...and because combos are not a mind game | They only lengthen the time spent being beaten. | (weak) [SOURCED: https://en.senkohome.com/sakurai-game-dev-concept/] |
| Set combos made unreliable | Percent changes the reaction to every hit, so fixed chains lose value. | [SOURCED: https://sourcegaming.info/2016/03/31/dengeki2015/] |
| Direction + button inputs | An answer to ever more complex command inputs. The stick "flick" gave the smash attack. | (weak) [SOURCED: https://en.senkohome.com/sakurai-game-dev-concept/] |
| Lose by leaving the arena | He compared it to a sport where you score by knocking people out. Launching also avoids the feel of a character being beaten to the ground. | [SOURCED: https://shmuplations.com/smashbros/], [SOURCED: https://sourcegaming.info/2016/03/31/dengeki2015/] |
| Position matters more than sequence | He likened ordinary fighters to baseball and Smash to soccer: you never know when the goal comes. | [SOURCED: https://news.denfaminicogamer.jp/projectbook/181221] |
| Jump button added late | Stick-only jumping at first; a button was added for players used to older games. | [SOURCED: https://kentworld-blog.com/archives/sakuraimasahiro-history.html] (the search extract did not make clear which page said this; check before relying on it) |

He said in October 2026 that a normal health-bar Smash probably would not have shipped or lasted. The original was criticised for not being Street Fighter 2 or Virtua Fighter. He also ranks originality very low as a sales factor, yet says a game with none makes people go back to the original. [SOURCED: https://www.gamesradar.com/games/super-smash-bros/explaining-super-smash-bros-was-a-nightmare-says-masahiro-sakurai-because-it-was-deliberately-different-from-arcade-champion-street-fighter/], [SOURCED: https://nintendoeverything.com/sakurai-on-originality-smash-bros-street-fighter-2-virtua-fighter/]

**Limit of the idea:** experts learned the percent windows for each combo anyway, so percent delays memorisation rather than removing it. [SOURCED: https://www.koopatv.org/2022/11/sakurais-melee-game-concepts-video-disappointment.html] (opinion piece). [INFERENCE] Do not fight this. Let short 2-3 hit strings exist at low percent and break up by themselves as launch distance grows.

**For us [INFERENCE]:** percent + ring-out is a genre rule, so we may use it. Our own identity must come from fighters, world, stage behaviour and one mechanic of our own. "Same rules, new skin" is exactly what he warns sends people back to the original.

---

## 3. Game Essence: risk, reward, squeeze, release

**Definition.** He uses "game essence" for risk and reward, the push and pull at the heart of games. [SOURCED: https://pokemonblog.com/2025/01/14/video-super-smash-bros-ultimate-director-masahiro-sakurai-defines-game-essence-as-risk-and-reward-and-explores-how-it-impacts-the-push-and-pull-at-the-heart-of-games-3/]

- **Closeness raises both.** Space Invaders: the nearer you are, the easier you are hit and the easier you hit. Mario: danger peaks just before the stomp, and the stomp is the reward. [SOURCED: https://news.denfaminicogamer.jp/kikakuthetower/171130b]
- **Proportion.** In a healthy balance, reward size is roughly proportional to risk size. Low risk, low return. High risk, high return. [SOURCED: https://news.denfaminicogamer.jp/kikakuthetower/171130b]
- **Winning a fighting game** = striking the risk inside the opponent's choice with your reward. [SOURCED: https://news.denfaminicogamer.jp/kikakuthetower/171130b/2]
- **Trade-off.** Deeper game essence narrows the audience. The job is choosing the point on that line. [SOURCED: https://pokemonblog.com/2023/09/19/video-super-smash-bros-ultimate-director-masahiro-sakurai-explains-how-deepening-game-essence-can-reduce-broad-appeal/]
- **It is one lens only.** He says story, spectacle and other pleasures sit outside it. [SOURCED: https://news.denfaminicogamer.jp/kikakuthetower/171130b/3]
- **Squeeze and release.** A game with nothing to stress the player is not fun. The way it stresses you should also be the way you clear the stress. [SOURCED: https://tvtropes.org/pmwiki/pmwiki.php/WebVideo/MasahiroSakuraiOnCreatingGames]
- **Flight needs falling.** Air movement feels good because you can drop. Any new ability needs its opposing element. (weak) [SOURCED: https://en.senkohome.com/sakurai-game-dev-gameplay/]
- **Strip test for depth.** With no walking and only one kind of punch, no mind game arises. (weak) [SOURCED: https://en.senkohome.com/sakurai-game-dev-gameplay/]

### Move audit sheet [INFERENCE]

Fill this in for every move in the data files. A move with an empty "danger" cell is not finished.

| Field | Question | Example, heavy side smash |
|---|---|---|
| reward | What does it win? | KO at about 90% from centre stage |
| danger | What can the opponent do to you, and when? | 40+ frames of recovery on miss |
| nearness | Is the danger in the same place and second as the reward? | Sweet spot is at the front edge, in reach of a counter |
| counter-read | Which common option beats it? | Spot-dodge, then grab |
| squeeze | What does the opponent feel before it lands? | Charge glow and rising tone |
| release | What marks success or escape? | Hitstop + launch trail, or whiff sound |

Checks to run on the finished table: (1) no move is best in more than one of startup, reach, damage, safety; (2) KO moves have either startup of 15+ frames or whiff recovery of 25+; (3) recovery moves that go far have no hitbox or a vulnerable end.

---

## 4. Fighter design

### 4.1 Choosing who gets in

His GDC 2008 criteria, translated: (1) the character shows personality in their own game, (2) there is something **only** that character can do, (3) development and balance problems are considered, (4) spread across franchises. [SOURCED: https://sourcegaming.info/2015/07/11/gdc-2008-translation/]

From his column vol. 430: if he can picture the character concretely in motion, it can be made. If it cannot be meaningfully told apart from the others, that is the end for it, however suited to fighting. [SOURCED: https://sourcegaming.info/2015/09/26/sakurai-on-character-choices/]

Chrom lost his place to Robin because he offered nothing Marth and Ike did not already have. [SOURCED: https://note.com/neverawakeman/n/n0ededa6190d3?hl=en]

### 4.2 The slogan

Each fighter got a short "marketing slogan": Meta Knight "Pointed Sword Dancer", Snake "Heavy Weapons Specialist", Ike "Burly Swordsman", Zero Suit Samus "Flexible Martial Artist". Ike and Snake were brought in to fill missing roles. [SOURCED: https://sourcegaming.info/2015/09/26/sakurai-on-character-choices/]

If the theme phrase cannot be made distinctive, the concept is rethought or dropped. [SOURCED: https://note.com/neverawakeman/n/n0ededa6190d3?hl=en] In the 2024 parameters video he repeats that characters should be unique enough to describe "in just a word or two". [SOURCED: https://www.eventhubs.com/news/2024/apr/10/smash-creator-unique-characters/]

### 4.3 Order of work

As described in a translated Game Maker's Toolkit breakdown [SOURCED: https://note.com/neverawakeman/n/n0ededa6190d3?hl=en and https://note.com/neverawakeman/n/n35acdaa6ad57?hl=en]:

1. Choose by distinct identity.
2. Write the theme phrase.
3. Set physics parameters first: run speed, friction, jump height, gravity. These alone change the feel completely.
4. Design the moves. This is where fighters become really distinct. All share one control scheme.
5. List every animation in one master sheet. Make key poses: idle, wind-up, attack, follow-through. Each must be cool, dynamic and informative. He photographs poseable figures for reference.
6. Unify the look. Silhouettes are made as easy to tell apart as possible because the camera zooms out. Saturation is lowered on the loudest characters. Scale is squeezed into a shared range (the article says about 3 to 9 feet).
7. Tune frame data as a separate layer.

GDC 2008 also covers posing 4-inch Micro Man figures, and four motion states: standby, wind-up, attack, follow-through. He argued that human-looking motion does not need human timing. [SOURCED: http://www.nintendoworldreport.com/news/15390/sakurai-speaks-on-brawl-character-development]

### 4.4 Distinct strengths

- "No differences, no fun." Fighters should cover a broad spectrum so the traits clash. [SOURCED: https://www.nintendolife.com/news/2024/04/random-no-differences-no-fun-sakurai-talks-unique-fighters-in-smash-ultimates-dlc]
- Start from neutral abilities, then push some of them as far as they go while the character still works in the game. Emphasise differences instead of small changes. [SUB 206] [CORRECTED: the "hexagon chart" comes only from EventHubs, https://www.eventhubs.com/news/2024/apr/10/smash-creator-unique-characters/ ; no such chart was found in the subtitles of 206, 218 or 247. It may be a picture on screen]
- Model case: Little Mac. Very high ground speed and power, poor jumps and air attacks, recovery that is deliberately easy to exploit. [SOURCED: https://note.com/neverawakeman/n/n35acdaa6ad57?hl=en], [SOURCED: https://www.eventhubs.com/news/2021/nov/13/masahiro-sakurai-philosophy-balance-ssbu/]

### 4.5 Parameter spread to start from [INFERENCE]

**[CORRECTED] For starting numbers use the absolute table in file 03 section 11.9.** The multipliers below, the ones in file 04 section 6 and that table were three different spreads. Keep this one for its rule only.

Multipliers on a "standard" fighter = 1.00. Ours, not Smash data. The rule: every fighter has at least two axes 20% or more from standard, at least one in each direction, and no two fighters share the same highest axis.

| Role | Run | Air speed | Fall speed | Gravity | Weight | Jump height | Startup | Damage per hit |
|---|---|---|---|---|---|---|---|---|
| Bruiser A (armour, slow) | 0.75 | 0.80 | 1.25 | 1.20 | 1.25 | 0.85 | 1.30 | 1.40 |
| Bruiser B (grappler, burst) | 0.90 | 0.75 | 1.10 | 1.05 | 1.35 | 0.90 | 1.10 | 1.20 |
| Acrobat A (ground rush) | 1.40 | 1.00 | 1.20 | 1.20 | 0.80 | 1.00 | 0.80 | 0.75 |
| Acrobat B (aerial) | 1.05 | 1.30 | 0.90 | 0.90 | 0.75 | 1.25 | 0.85 | 0.80 |
| Power user A (zoner) | 0.80 | 0.95 | 0.75 | 0.75 | 0.85 | 1.20 | 1.10 | 1.00 |
| Power user B (space control) | 0.95 | 1.10 | 0.85 | 0.75 | 0.95 | 1.05 | 1.25 | 1.20 |
| Gadgeteer (traps) | 0.95 | 0.95 | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 | 0.90 |
| Weapon expert (reach) | 1.05 | 1.05 | 1.05 | 1.05 | 0.95 | 1.00 | 1.05 | 1.05 |

The last two rows break the rule on purpose: their identity must come from a mechanic (placed objects, weapon states). If that mechanic is weak in testing they will feel average, so prototype it first.

---

## 5. Balance

**Method.** The "obvious solution" of trimming both strengths and weaknesses is sometimes unavoidable, but used too much it leads to a game's downfall. [SOURCED: https://www.eventhubs.com/news/2024/aug/31/masahiro-sakurai-balance-solution-traits/] Keep the strong part strong and add weaknesses elsewhere. [SOURCED: https://mynintendonews.com/2013/12/30/sakurai-talks-about-balancing-characters-in-super-smash-bros-3ds-wii-u/] More similar abilities start to feel like the same character. [SOURCED: https://www.nintendolife.com/news/2024/08/video-keep-your-peaks-and-valleys-sakurai-explains-fighter-balance-in-smash-bros]

**Fun first.** Making everyone play like Mario would be perfect balance and probably not much fun. (Famitsu vol. 480) [SOURCED: https://sourcegaming.info/2015/06/11/the-act-of-balancing-sakurai-famitsu-column-vol-480/]

**Distinct does not mean lopsided.** Ultimate online win rates: best fighter 51.43%, worst 47.18%. [SOURCED: https://www.gamespot.com/articles/super-smash-bros-director-sakurai-says-fairness-is-overrated/1100-6523636/] Earlier 2019 data for high-level 1v1: 43.7% to 56.8%. [SOURCED: https://www.nintendolife.com/news/2019/02/super_smash_bros_ultimates_balance_isnt_a_concern_for_masahiro_sakurai] These come from different datasets. He adds that win rates are not everything; feel matters.

**Balance several formats.** Some moves are useless in 1v1 and strong in a four-player match, so testing one format skews the game. [SOURCED: https://sourcegaming.info/2015/06/11/the-act-of-balancing-sakurai-famitsu-column-vol-480/] In 1999 he named Ness's PK Thunder as strong with four and nearly useless with two. [SOURCED: https://shmuplations.com/smashbros/]

**Scale damage by player count.** Tuning for four players makes 1v1 drag, so Ultimate raises 1v1 damage. [SOURCED: https://nintendoeverything.com/sakurai-on-smash-bros-ultimate-tempo-items-changes-and-additions-choosing-taunts-much-more/] The value is x1.2 in 1v1 without items. [SOURCED: https://www.ssbwiki.com/Ultimate]

**Who tunes.** Playtest reports feed in, one person decides, then the fighters are tested again. [SOURCED: https://sourcegaming.info/2015/06/11/the-act-of-balancing-sakurai-famitsu-column-vol-480/] Tuning around the best player on staff locks everyone else out, so he plays with one hand. [SOURCED: https://www.eventhubs.com/news/2024/oct/02/ssb-masahiro-sakurai-one-hand/]

**Our balance procedure [INFERENCE]**

1. Run CPU-vs-CPU round robin, both sides equal level, 200+ matches per pair, in 1v1. Repeat in 4-player.
2. Target 45-55% overall win rate per fighter. Accept single matchups of 35-65%.
3. Too strong: first deepen the listed weakness (recovery distance, landing lag, weight). Only then touch the strength.
4. Too weak: first raise the signature strength. Do not patch the weakness.
5. After each change, re-read the slogan. If the change makes it less true, revert.

CPU results show broken numbers, not fun. A person still has to play it.

---

## 6. Comebacks, handicap and beginners

- **[CORRECTED: was an open question] "Handicap Systems" [SUB 202].** Smash does **not** raise a trailing player's attack or lower the knockback they take, because the result should reflect skill. It does help them in two softer ways: the leader has a harder time getting a Smash Ball, and the Final Smash Meter charges faster for losing players. He recommends the forgotten auto-handicap option.
- **[CORRECTED: was an open question] "Being Kind to Beginners" [SUB 242].** This is the King of Fighters '95 story. Lesson: going easy on a beginner is not rude, lower the entry barrier until people are hooked, but do not over-guide them.
- **Why handicap exists.** In 1999 the team spent more effort on auto-handicap than on equalising characters, so beginners and experts could play together. [SOURCED: https://shmuplations.com/smashbros/]
- **Strength of help.** For casual modes, help whoever is behind. Where skill should decide, keep the correction weak. (weak) [SOURCED: https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/SKILL.md]
- **Randomness** keeps repetition fresh and gives anyone a chance, at a cost in fairness and acceptance. (weak) [SOURCED: https://senkohome.com/sakurai-game-dev-specification/]
- **Final Smash Meter** fills by dealing and taking damage. [SOURCED: https://www.ssbwiki.com/Rules] Sakurai framed it as a way for a player who has been hit to rebuild. [SOURCED: https://nintendoeverything.com/sakurai-on-smash-bros-ultimate-why-decidueye-wasnt-chosen-piranha-plant-character-changes-online-much-more/2/]
- **Player-chosen difficulty.** The Fiend's Cauldron lets you bet on difficulty for bigger rewards and lowers it when you fail. He admits it intimidated beginners. [SOURCED: https://nintendowire.com/news/2022/11/28/this-week-in-sakurai-11-21-11-27-smash-melee-difficulty-in-kid-icarus-and-team-communication/]
- **Command inputs.** The command Shoryuken is only a little stronger. More would hand wins to people who can do the input. [SOURCED: https://nintendoeverything.com/sakurai-simpler-doesnt-mean-easier-competitive-games/] SmashWiki lists 6 vs 3 frames of intangibility. [SOURCED: https://www.ssbwiki.com/Shoryuken]
- **Teach by playing,** not by a long manual. (weak) [SOURCED: https://senkohome.com/sakurai-game-dev-specification/] Fun should be clear in about the first three minutes. (weak) [SOURCED: https://note.com/rr_r612/n/n33db71a5408c]
- **Rank-only leaderboards discourage** everyone who is not first. (weak) [SOURCED: https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/SKILL.md]

**Our comeback design [INFERENCE]**

- Ultimate meter: **use the values in file 03 section 11.8** (0.35 per 1% taken, 0.25 per 1% dealt, kept through a KO). [CORRECTED: this file proposed 0.35 dealt / 0.60 taken with halving on KO, which gives about one per stock. Two files must not carry two rules. 03 wins because ultimates stay rare and there is no hidden halving rule]
- Ultimates must be aimed or earned: 12+ frames of startup after the flash and a real way to miss. A free hit is reward without risk.
- No hidden rubber-banding in standard matches. Offer a visible "Handicap" option (start percent, damage dealt x0.8 to x1.2) and an optional auto-handicap that moves one step after each result.
- No random tripping or random damage in fighters' kits. Randomness belongs in stage events the players can see coming, with a toggle.

---

## 7. Controls, frames and response

### 7.1 Inputs

- "The Potential of One Button" treats games using literally one button: mashing, timing, reacting, hold/release. Mashing is the weak one. [SOURCED: https://nintendowire.com/news/2022/12/26/this-week-in-sakurai-12-19-12-25-one-button-work-proposals-and-sora-ltd/] It is not about Smash controls; do not cite it for that.
- **Flick input:** the speed of the stick tilt decides strength. It turned a two-step input into one. Ultimate lets players adjust the sensitivity. (weak) [SOURCED: https://note.com/rr_r612/n/n620498a2d990]
- Extra buttons for smash attacks on the right stick came in later games. [SOURCED: https://news.denfaminicogamer.jp/projectbook/181221]

[INFERENCE] Buttons: move, jump, attack, special, shield, grab, plus a dedicated **smash button / right stick**. Keyboard has no analogue stick, so flick input cannot be the only way to smash. Flick rule on pad: stick passes 0.8 within 3 frames of leaving 0.3, setting from 2 to 5. [CORRECTED: this file said 4, file 06 said 2-3. He gives no number; he does say accidental dashes are the known cost and that Ultimate lets you change sensitivity [SUB 154]]

### 7.2 Frames

- 60 fps is "ideal", 30 "adequate". [SOURCED: https://www.nintendolife.com/news/2022/08/video-masahiro-sakurai-talks-about-frame-rates-in-games]
- "Learn to Count Frames!": even rough frame counting pays off, because frames control the flow of time. [SOURCED: https://gonintendo.com/contents/16485-sakurai-s-latest-game-dev-video-discusses-on-having-the-skill-to-count-frames]
- For each new attack he specifies four things: standby pose, attack pose, attack start frame, total frames until it can be cancelled. Cancel frames were not used in Smash until after Melee, which made earlier games feel heavy. (checked in the subtitles, [SUB 036] [CORRECTED: was weak]) [SOURCED: https://github.com/flossbud/sakurai-game-design/blob/main/episodes/notes/036-breaking-down-attack-animations.md]
- "Units of Speed": think in distance per frame. (weak) [SOURCED: https://senkohome.com/sakurai-game-dev-specification/] [INFERENCE] Store all speeds as pixels per frame at 60 Hz and run logic in a fixed 60 Hz step.

Data schema this implies [INFERENCE]. **[CORRECTED] Build the schema in file 03 section 11.12**, and add `cancel_frame` and `anim_end` from here:

```
startup          first active frame
active           list of [from, to] windows, each with hitboxes
cancel_frame     first frame any action is accepted   <- balance number
anim_end         last frame of the visual return      <- art number, always >= cancel_frame
landing_lag      frames after touching ground mid-move
autocancel       [before, after] windows with normal landing
hitstop_mult     default 1.0
```

Keep `cancel_frame` and `anim_end` apart. It lets animators keep a long, heavy follow-through while the player is already free to act.

### 7.3 Attack animation

- Snap into the wind-up on the first frame instead of easing in, so the press is acknowledged at once. [SOURCED: https://tvtropes.org/pmwiki/pmwiki.php/WebVideo/MasahiroSakuraiOnCreatingGames] Smooth wind-ups are mainly for bigger attacks and heavier characters. [SOURCED: https://nintendowire.com/news/2022/12/19/this-week-in-sakurai-12-12-12-18-impactful-windups-and-game-dev-jobs/]
- Follow-through is what makes the impact and can be surprisingly long. [SOURCED: https://pokemonblog.com/2023/03/31/video-super-smash-bros-ultimate-director-masahiro-sakurai-introduces-a-practical-method-he-uses-when-supervising-the-creation-of-graphical-assets/]
- Damage pose: first frame is an extreme pain pose unlike standby, held by hitstop so it reads from far away. (weak) [SOURCED: https://github.com/flossbud/sakurai-game-design/blob/main/episodes/notes/142-damage-animations.md]

### 7.4 Hitstop

From "Eight Hit Stop Techniques" (9 Dec 2022) as summarised by [SOURCED: https://nintendowire.com/news/2022/12/12/this-week-in-sakurai-12-5-12-11-fine-tuning-hit-stop-and-cheating-the-system/] and [SOURCED: https://senkohome.com/sakurai-game-dev-specification/]:

1. The victim shakes a lot, the attacker a little.
2. Only the visual shakes. The hurtbox does not move.
3. On the ground, shake sideways only (vertical would push feet into the floor). In the air, all directions: the subtitles say to "shake in all directions in the air" and that airborne fighters "shake up and down as well". [SUB 047, 01:33] [CORRECTED: conflict settled]
4. Shake shrinks to zero over the hitstop.
5. Each move has its own multiplier on top of damage.
6. The victim blends into the damage pose over about 4 frames.
7. The attacker is not fully frozen: a sword tip keeps creeping by a tiny amount.
8. The further out the camera, the larger the shake.

From Famitsu vol. 490: both fighters freeze for the same time; more damage gives more hitstop; blade tips and electric hits get more; he holds back because a freeze gives a third player a free hit. [SOURCED: https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/]

**Ultimate formula (community reverse-engineering):**
`frames = floor((damage x 0.65 + 6) x move_mult x electric)`, capped at 30. Players: x1.0 for 2, 0.925 for 3, 0.862 for 4, 0.75 for 8. The cap of 30 is applied **before** the player step. [SOURCED: https://www.ssbwiki.com/Hitlag] The player reduction applies only above 10 frames and grows linearly to full strength at 30. [SOURCED: https://www.ssbwiki.com/Talk:Hitlag] Electric x1.5 applies to attacker and victim in every game after Melee, Ultimate included. [SOURCED: https://www.ssbwiki.com/Hitlag] [CORRECTED: was given as Smash 4 only]

| Damage | 3 | 5 | 8 | 10 | 12 | 15 | 18 | 20 | 25 |
|---|---|---|---|---|---|---|---|---|---|
| Hitstop, 1v1 | 7 | 9 | 11 | 12 | 13 | 15 | 17 | 19 | 22 |
| Hitstop, 4 players | 7 | 9 | 10 | 11 | 12 | 14 | 16 | 17 | 20 |

(Table computed by us from the formula.) [INFERENCE] Use this as the starting curve. Shake size: use file 02 section 2.5. [CORRECTED: a second, different shake size was given here]

### 7.5 Jump

From "Jump Physics" (Nov 2022):

- Ordinary jump: one upward push, then constant gravity each frame. [SOURCED: https://tvtropes.org/pmwiki/pmwiki.php/WebVideo/MasahiroSakuraiOnCreatingGames]
- Smash Ultimate: an extremely strong initial rise, so jumping still works when the player reacts late. [SOURCED: https://game.watch.impress.co.jp/docs/news/1455513.html]
- The downward pull is also made very strong for a few frames, then returns to normal. (weak) [SOURCED: https://note.com/rr_r612/n/n8170b0560976]
- The crouch before take-off cannot be zero, or an up-smash input would jump instead. (weak) [SOURCED: https://note.com/rr_r612/n/n8170b0560976]
- That crouch is 3 frames for nearly everyone in Ultimate, 7 for Kazuya. [SOURCED: https://www.ssbwiki.com/Super%20Smash%20Bros.%20Ultimate] Mario's was 5 in Smash 4. [SOURCED: https://smashboards.com/threads/whats-marios-changes-from-smash4-to-ultimate.467290/]

**[CORRECTED] The front-loaded row below is too mild.** File 03 section 7.1 has the sourced figure: at least 55% of the full-hop height within the first 4 frames. This example reaches only 34%. Use the jump table in file 03 section 11.7. The rows stay only to show the data fields.

Worked example, our numbers [INFERENCE], units per frame at 60 Hz, same 32-unit apex:

| | Start speed | Gravity | Height at frame 4 | Height at frame 6 | Frames to apex |
|---|---|---|---|---|---|
| Plain jump | 2.48 | 0.10 | 9.3 | 13.4 | 25 |
| Front-loaded (too mild) | 3.20 | 0.30 for 4 frames, then 0.10 | 11.0 (+18%) | 14.9 (+11%) | 25 [CORRECTED: was 24, recomputed] |

Same height, same hang, but it clears a low attack sooner. Data fields: `jump_v0`, `launch_gravity`, `launch_frames`, `gravity`, `max_fall`, `fast_fall`, `jumpsquat = 3`. Use the same jumpsquat for all fighters. Vary height and gravity instead.

### 7.6 Landing lag, ledges, tempo

- He describes Ultimate's goal as tempo, not raw speed: launched fighters regain control sooner. [SOURCED: https://nintendoeverything.com/sakurai-on-smash-bros-ultimate-first-proposal-in-december-2015-faster-tempo-much-more/]
- Cutting a few frames from attack or landing recovery was difficult because online lag could no longer be absorbed. [SOURCED: https://www.famitsu.com/news/201812/17169087.html] **[INFERENCE] Our game is local only, so this limit does not apply. We can go tighter.**
- Short-hop aerials deal x0.85 in Ultimate, which offsets how safe they are. [SOURCED: https://www.ssbwiki.com/Ultimate]
- Melee may have been too fast for casual players and Brawl too slow for core ones. [SOURCED: https://www.eventhubs.com/news/2018/jul/12/masahiro-sakurai-retrospect-melee-may-have-been-geared-bit-too-much-towards-core-audience-talks-super-smash-bros-ultimates-game-speed/]
- Default timed match in Ultimate: 2:30. The original suited 3 minutes, Melee used 2. [SOURCED: https://news.denfaminicogamer.jp/projectbook/181221]
- "Behavior at Ledges": decide per action whether a fighter can fall off: only in certain moves, only if the player pushes outward, or auto-corrected. [SOURCED: https://tvtropes.org/pmwiki/pmwiki.php/WebVideo/MasahiroSakuraiOnCreatingGames]

Starting numbers [INFERENCE]:

| Item | Frames |
|---|---|
| Jab startup | 3-5 |
| Tilt startup | 6-10 |
| Smash startup | 12-24 |
| Landing lag, light aerial | 6-9 |
| Landing lag, heavy aerial | 14-20 |
| Plain landing | 2-3 |
| Input buffer | 9 [CORRECTED: was 6; Ultimate uses 9, see file 03 section 7.1, and 11.7 uses it for us] |
| Respawn to control | 60 or less |
| Rematch from results | 2 button presses, under 3 s |

Ledge flag per action: `edge = stop | slide_off | stop_unless_held`. Default: walking and standing attacks `stop`, dash attacks and rolls `stop`, run `slide_off`, dash-in specials `stop_unless_held`.

### 7.7 Camera and readability

- **"Don't Anchor Your Center Point"** [CORRECTED: official title]: the point the camera follows should follow vertical movement weakly or not at all, or the sense of height is lost. [SUB 061] [INFERENCE] Frame all fighters. Smoothing and vertical dead zone: use file 02 section 7 (0.30 s vertical, dead zone 0.5 fighter height). [CORRECTED: this file had 0.15 per frame and one body height]
- At CEDEC 2019 the Ultimate team explained that crisp shading reads better when zoomed out, and lighting is adjusted automatically by camera distance. [SOURCED: https://www.famitsu.com/news/201909/09182823.html] [INFERENCE] Tie cel-shade contrast and outline width to zoom.

---

## 8. Episode index

Titles and numbers from official compilation indexes reposted at pokemonblog.com (three posts: https://pokemonblog.com/2025/01/14/video-super-smash-bros-ultimate-director-masahiro-sakurai-defines-game-essence-as-risk-and-reward-and-explores-how-it-impacts-the-push-and-pull-at-the-heart-of-games-3/ , https://pokemonblog.com/2025/02/06/video-super-smash-bros-ultimate-director-masahiro-sakurai-talks-about-topics-to-consider-when-coming-up-with-game-ideas-and-mechanics-4/ , https://pokemonblog.com/2024/12/20/video-super-smash-bros-ultimate-director-masahiro-sakurai-delves-into-topics-that-dont-quite-fit-neatly-into-the-other-categories/) and listings on tvtime.com/show/424047. "?" = English title not confirmed. **Bold** = watch first for this project.

**B: Game Essence (29)**

| # | Title | Date | Use for us |
|---|---|---|---|
| 1 | **Risk and Reward** | 28 Aug 2022 | Section 3 |
| 2 | **Squeeze and Release** | 4 Sep 2022 | Section 3 |
| 3 | Game Essence in Role-Playing Games | 21 Sep 2022 | - |
| 4 | Fun Beyond Game Essence | | Spectacle counts too |
| 5 | The Fiend's Cauldron | Nov 2022 | Player-set difficulty |
| 6 | Let Players Cheat the System | Dec 2022 | Clever ways to gain without loss can be fun and memorable; do not remove all of them [SUB 048] [CORRECTED] |
| 7 | **Falling Sells the Feeling of Flight** | | Air movement |
| 8 | Do We Really Need Enemies? | | - |
| 9 | Consider Rewards First | | Design reward, then risk |
| 10 | **Do Competitive Games Have to Be Complex?** | | Trim rules, keep it casual too |
| 11 | Game Essence in Falling-Block Puzzle Games | | - |
| 12 | Dying Comes as a Relief? | | A defeat releases stress if the restart is quick [SUB 097] [CORRECTED] |
| 13 | Mountain Climbing Is More Than Just Climbing | | content not verified |
| 14 | Make Retries Quick | | Fast rematch |
| 15 | Is Your Game Appealing Enough to Start Over? | | Reason to replay |
| 16 | Game Essence in Shooting Games | | Limited shots create decisions: zoner ammo |
| 17 | **More Game Essence Means Less Broad Appeal** | 19 Sep 2023 | Depth vs reach |
| 18 | **The Shoryuken Command** | | Input risk |
| 19 | The Pros and Cons of Leaderboards | | - |
| 20 | What is "Play"? | 2 Jan 2024 | - |
| 21 | Faithfulness Comes First in Licensed Games | 6 Feb 2024 | - |
| 22 | Game Essence in Action Games | | - |
| 23 | Making "Work" Games Fun | | - |
| 24 | Better Than Not Being Able to Beat the Game | 3 May 2024 | Difficulty |
| 25 | Mandatory Strategies and Strategic Balance | 24 May 2024 | Prefers freedom over one fixed answer |
| 26 | Game Essence in Strategy Games | | - |
| 27 | How Good Were the Player's Actions? | Jul 2024 | Set reward and penalty by how hard the action was: a smash attack pays more than a jab because it is harder to land [SUB 238] [CORRECTED] |
| 28 | **Amplify Both Strengths and Weaknesses** | Aug 2024 | Section 5 |
| 29 | **Give Yourself a Handicap When Balancing Your Game** | 1 Oct 2024 | Section 5 |

**C: Planning & Game Design (30).** Numbers confirmed: 12 Don't Be Unresponsive, 13 Game Writing is Unique, 14 The Fun in Picking Sides, 15 Motion Sickness in 3D Games, 16 Staying Organized with Hierarchical Outlines, 17 Planning Your Game's Rewards, 18 Avoiding Comparison, 19 Making Sequels, 20 It's Easier If They Already Know, 27 In-Game Cutscenes, 28 Start with the Climax, 29 **Being Kind to Beginners** (13 Aug 2024), 30 Be Mindful of the Time Players are Giving You (10 Sep 2024). [CORRECTED: the rest, in the order of the full 261-episode index, https://github.com/flossbud/sakurai-game-design/blob/main/episodes/index.csv . The count comes out at exactly 30 and matches every number confirmed above.] 1 Frame Rates, 2 Just Let Them Play!, 3 Keeping Rewards in Sight, 4 Making a Living Making Games, 5 A Small Window Into the World, 6 The Potential of One Button, 7 Deconstruct, Analyze, and Rebuild, 8 Good Errands and Bad Errands, 9 **Learn to Count Frames!**, 10 Making Tutorials Feel Natural, 11 **Praise the Player!**, 21 Customization Lets Your Imagination Play, 22 Crafting "Similar" Games, 23 Presenting Scores, 24 **Using Parameters to Establish Characters** (9 Apr 2024), 25 A World with Less Color, 26 **Computer-Controlled Players** (28 May 2024).

**D: Design Specifics (18).** [CORRECTED: all titles now from the full index.] 1 **Stop for Big Moments!**, 2 Giving "Weight" to Buttons, 3 **Jump Physics**, 4 **Eight Hit Stop Techniques**, 5 **Don't Anchor Your Center Point**, 6 Say No to Slow!, 7 Units of Speed, 8 **Behavior at Ledges**, 9 Maps Are Game Screens, Too, 10 Unexpected Results, 11 Flick Input, 12 Teaching Players How to Play, 13 Randomness Spices Games Up, 14 **Handicap Systems**, 15 **Average and Mediocre Are the Same Thing**, 16 Online Updates, 17 Speedy Screen Transitions, 18 What Happens When You Shift the Center of Gravity? Order from [SOURCED: https://senkohome.com/sakurai-game-dev-specification/].

**G: Animation.** 1 Assigning Animations, 2 Too Much is Just Right, 3 Breaking Down Attack Animations, 4 Making Lead-ins Instant and Impactful, 5 Attack Poses, 6 Follow-Throughs Make the Impact. [SOURCED: https://pokemonblog.com/2024/09/10/video-super-smash-bros-ultimate-director-masahiro-sakurais-final-video-in-the-planning-game-design-category-focuses-on-being-mindful-of-the-time-players-are-giving-you/]

**A: Work Ethic.** How he prepares and approaches jobs. Titles seen: "Staying True to Your Concept", "Up is Down, and Down is Up". The useful habit for us: the Ultimate plan ran to 200+ pages, one specification per page, each with a diagram. [SOURCED: https://news.denfaminicogamer.jp/projectbook/181221]

---

### Videos to watch first, with links [CORRECTED: added]

Overall episode number = number in the 261-episode index. That is the numbering files 02 and 07 use. Video IDs were read from that index and not opened.

| No. | Title | Video |
|---|---|---|
| 006 | Risk and Reward | https://www.youtube.com/watch?v=FXqEykD5Ub4 |
| 009 | Squeeze and Release | https://www.youtube.com/watch?v=TYh5SJb5gWk |
| 036 | Breaking Down Attack Animations | https://www.youtube.com/watch?v=LewXWM7HDd8 |
| 037 | Jump Physics | https://www.youtube.com/watch?v=noKsDZ-UPq8 |
| 047 | Eight Hit Stop Techniques | https://www.youtube.com/watch?v=tycbMSjDDLg |
| 062 | Attack Poses | https://www.youtube.com/watch?v=99gdMDF7V2E |
| 077 | Follow-Throughs Make the Impact | https://www.youtube.com/watch?v=cIB0BUe6Ihk |
| 102 | Behavior at Ledges | https://www.youtube.com/watch?v=rcuihq0j7VM |
| 103 | Screen Shake | https://www.youtube.com/watch?v=2JXR7IASSog |
| 131 | Hit Marks | https://www.youtube.com/watch?v=B-P4ysHSjCg |
| 145 | Knockback in Super Smash Bros. | https://www.youtube.com/watch?v=HVktK4a9Yfo |
| 150 | The Perils of Interpolation | https://www.youtube.com/watch?v=oFwamE6Hy04 |
| 167 | Strong Attack, Light Reverb | https://www.youtube.com/watch?v=-nWjT49-cds |
| 206 | Using Parameters to Establish Characters | https://www.youtube.com/watch?v=zwiS1L6QVY0 |
| 218 | Average and Mediocre Are the Same Thing | https://www.youtube.com/watch?v=KW4x-_Y8BmM |
| 221 | Computer-Controlled Players | https://www.youtube.com/watch?v=uleauI0IwZM |
| 247 | Amplify Both Strengths and Weaknesses | https://www.youtube.com/watch?v=fc-hOvTBTCc |

**Missed in the first pass: 145 "Knockback in Super Smash Bros." (Programming & Tech).** What it says [SUB 145]: knockback grows with attack strength and with the target's percent. Direction is a parameter and can follow the attacker's movement, which keeps aerial strings connected. A minimum knockback makes upward launches work at 0%. The growth value is then lowered so the total does not get too big. Early hits of a multi-hit move use fixed knockback and only the last hit scales, as in Mario's Super Jump Punch. No formula and no numbers are given.

---

## 9. What it means for the pitch [INFERENCE]

1. **Write the slogan before the backstory.** Two or three words per fighter. Read all eight aloud: a listener should be able to guess who is who from play footage.
2. **One "only I can do this" each,** and make it visible without reading a menu.
3. **Fill roles, not themes.** Two heavies must differ in how they are dangerous (armour vs grabs), not just in armour colour.
4. **Heroes and villains must not be mirror pairs** with the same kit. A rival pair should answer the same role in opposite ways.
5. **Draw silhouettes first, solid black, at 64 px high.** Fail any pair that can be confused. Keep heights within about 1 : 2.5.
6. **Build signature risk into the fiction.** Overheating reactor, limited ammo, tethered jet, unstable gravity core. The weakness then explains itself.
7. **Space setting helps:** gravity, thrusters and airlocks make "ring-out" and "falling sells flight" literal. Keep stage gravity events telegraphed and optional.
8. **Bright and heroic fits his KO logic:** fighters are launched away, not beaten down. No blood, no slumped bodies. Launch lines, starbursts, a quick heroic respawn.
9. **Name:** avoid sounding like a Smash sequel or parody. He warns that sameness sends people back to the original.
10. **First build should be the most extreme fighter that still uses all shared systems,** not the average one. An average first fighter hides whether the parameters matter.

### Where we should differ from Sakurai

- **Tighter landing and recovery frames:** we have no online lag to absorb.
- **A dedicated smash button by default,** because keyboard is a first-class input.
- **No random punishment** of movement. He accepts more randomness than a two-player local versus game needs.
- **8 fighters, not 80:** each matchup is seen far more often, so a dull matchup hurts more. Spend the time on the 28 pairings (4 fighters = 6 pairings at first).

---

## 10. Open questions

| Question | What would settle it |
|---|---|
| Exact wording and examples in every video | Mostly settled: official subtitles, https://github.com/flossbud/sakurai-game-design . Pictures and on-screen numbers still need the video [CORRECTED] |
| Reasoning behind landing lag values | No statement by Sakurai found beyond the online-lag remark. Famitsu 2018 interview full text |
| Handicap Systems, Being Kind to Beginners, Computer-Controlled Players: actual content | **Settled** [SUB 202, 242, 221]: section 6 here and file 03 section 13 [CORRECTED] |
| Airborne shake direction (vertical or all) | **Settled**: all directions [SUB 047] [CORRECTED] |
| Electric multiplier in Ultimate | **Settled**: 1.5 for both fighters [SOURCED: https://www.ssbwiki.com/Hitlag] [CORRECTED] |
| Why Final Smashes got short in Ultimate | Only forum posts found |
| English titles of D-2, D-5, D-10, D-12, D-16, D-17 and C-1 to C-11, C-21 to C-26 numbering | **Settled** by the full index (section 8) [CORRECTED] |

Pages were blocked for direct reading in this session. Allowing youtube.com, sourcegaming.info, ssbwiki.com, news.denfaminicogamer.jp and senkohome.com would let the weak items be checked.
