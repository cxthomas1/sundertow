# 12. World, story and what this can become

26 December 2026. Marks: **[opened]** = read on the page itself. **[search text]** = only seen in a search result, weaker. **[estimate]** = own calculation, shown. **[our choice]** = judgement, no source. Codes like O1 and S1 point to the source list.

**Checked and corrected on 26 December**, list at the end. [C] = corrected, [ADDED] = put in by the checker.

**Limit of this report.** This machine opens GitHub pages only. Developers' talks were read as machine-made transcripts, through a tool that returns extracts. Nearly all sales and film figures are search text. Fighters are planned in `UNIVERSE.md` and the plot in `STORY.md` (still being written [C]); this file decides neither.

## 1. The answer in ten lines

1. **Choose Future A, "One Sky": one game that grows for years and is then truly finished.** The web version stays free, the full game has one price, there is no shop.
2. **The game makes the brand, not the other way round.** No series and no big comic before people love playing. Famous names and expensive films did not save weak games. A series can lift a big game that is already good and on sale, but that costs far more than we have. [C]
3. **Build a setting, not a plot.** One page with at most five fixed facts, and open questions left open on purpose.
4. **Tell the story where players already look:** two lines before the fight, the stage picture, the victory pose, the Ladder ending. The lines before the fight alone are 44 for four fighters, 184 for eight, 420 for twelve; Ladder and victory lines come on top. [C]
5. **Relations before biographies.** Every fighter needs three ties: someone he owes, someone he wronged, someone who is his mirror.
6. **One sign for the whole project: the sky.** It starts nearly dark. Players together light it again, star by star. Nothing is ever taken away.
7. **Extras, small and in this order:** four clips of 20 seconds from our own models, the soundtrack, then one comic of 12 pages.
8. **Let players share colours first,** as a short text code. Player-made fighters only on computers and only after the full game. No level editor while all stages share one layout.
9. **A second game not before year three,** and only if its own play is good. In one case our genre's fans hardly followed: about 1 to 2 in 100.
10. **Keep everything in the owner's hand:** the name, the source files, proof of human work. A lawyer checks the name before the public launch.

## 2. Findings

### 2.1 Do films, series and famous names carry a game?

This was my first idea. The numbers are mixed: they speak for it when a famous, finished game gets a hit series, and against it for everybody else. [C: the first version left out the two strongest cases in favour, rows 3 and 4]

| Case | What happened | Source |
|---|---|---|
| League of Legends, *Arcane* | About $250 million for two seasons (disputed: Riot's co-founder says it includes marketing; other estimates give $150 to 187 million for production alone [C]). Income about $108 million, or 43% of the high figure: 18 episodes x about $6 million [estimate from the reported fees]. New players mostly left again. Riot calls it a success | [search text] S1 |
| The same series, inside the game | Vi was picked in 5.9% of matches before and 18.2% eleven days later (Nov 2021). Free skins and free access helped | [search text] S2 |
| *Cyberpunk 2077*, series *Edgerunners*, Sept 2022 | About one million players a day and 20 million sold within weeks, then the maker's best third quarter ever. A big update and a 50% discount came at the same time | [search text] S24 [ADDED] |
| *Fallout 4*, TV series, April 2024 | Sales in Europe up 7,500% from one week to the next, number one nine years after release. From a low base, with heavy discounts | [search text] S25 [ADDED] |
| *Street Fighter* film, 16 Oct 2026 | About $103 million in cinemas, $82 million budget. If cinemas keep half, about $51 million came back [estimate]. The press puts break-even at $200 to 205 million [C] | [search text] S3 |
| *Street Fighter 6* | 8 million sold by December 2026, level with part V. It shipped with a large solo mode | [search text] S4 |
| *Guilty Gear Strive* | Over 3 million sold. Its 2025 anime: mixed reviews, 5.6 of 10 on IMDb from only 164 votes | [search text] S5 |
| *MultiVersus* | Some of the most famous characters in the world, a toy promotion, a comic. Written down by over $100 million (one report counts a second game in), closed 30 May 2025 [C] | [search text] S6 |
| *2XKO* (League fighters) | Full launch 20 Jan 2026. About 80 people, close to half the team, cut three weeks later. **On 20 August Riot announced the end of active development for December 2026 and refunds**: it "costs substantially more to operate than it brings in". The *Arcane* faces did not save it [C: the end was missing] | [search text] S7 |
| *Concord*, Aug 2024 | Weekly story films were planned. About 25,000 copies (estimate), closed after two weeks. Critics: fighters nobody could remember. One reviewer praised the designs | [search text] S8 |
| *Cuphead* | 5 million sold two years after launch, 6 million by 2020 [C], all before its Netflix series (2022). Effect of the series on sales: not found | [search text] S9 |

**What this means [C].** A story outside the game can bring people in large numbers, but only to a game that is finished, good and easy to buy that week. It does not repair a weak game or keep players in one that does not hold them (*2XKO*, *MultiVersus*). All winners here were already famous and paid millions, so for a small new game this stays unproven in both directions. A strong look is needed, but not enough.

### 2.2 What makes people love a cast

| Rule | Evidence | For us |
|---|---|---|
| **Readable in black** | A shape that can be confused with another one is "not good enough" (Sakurai) [opened] O1 | Already our 64 pixel test |
| **Character through acts** | Special traits "should not come from dialogue alone", and flaws make people relatable (GDC 2017) [opened] O2 | The way they fight is the character. Humph slides backwards from his own shot |
| **Gaps** | It is "valuable to leave intentional empty space" for the players' own theories [opened] O2 | Do not explain Skip's other boot too early |
| **Ties** | An ensemble must "reflect and shape one another" (GDC 2020) [opened] O3 | Three ties each. Not worked out for our four yet: the questions stand in `docs/story/CONTINUITY.md` [C] |
| **A bond that mirrors the player** | In *Hades*, Megara's story follows the player's own repeated tries. She has the third most lines [opened] O4 | A rival who remembers how often you lost to her |
| **Small details** | A lost little figure on one *Magic* card became a favourite. "If everyone likes your game but no one loves it, it will fail" [opened] O5 | One small thing per stage that nobody mentions |
| **Music as part of the world** | *Splatoon* invented bands for its world. Fans drew them, new songs and concerts followed, about 5,000 people at one [opened] O6 | One tune per fighter that can be hummed |
| **Time** | "Emotional connection will always take time" [opened] O2 | Show one fighter at a time |

No study about fighting games in particular was found (section 3).

**Villains and sides.** We have three heroes and one villain. *Splatoon* pitted its two most loved figures against each other, players chose a side, and "the results carried over into the story" of part two [opened] O6. *Overwatch* built its 2026 story year round the same idea: a five week war between two sides [search text] S10. A side must therefore be worth joining. Our rule that every villain is right from where they stand (`docs/story/CONTINUITY.md`) is the right one. By eight fighters we want at least three villains [our choice].

### 2.3 Cheap ways to tell it inside the fight

| Example | Size | Lesson |
|---|---|---|
| *Kid Icarus: Uprising* | "Almost the whole story unfolds as you're playing"; "like listening to a radio program" [opened] O7 | Talk beside the action, can be switched off |
| *Hades* | Over 21,000 spoken lines, about 300,000 words, 30 voiced characters, a little over three years [opened] O4 | Short pieces, many conditions. The amount is out of our reach |
| *Smash Brawl* story, 2008 | "Almost like making another whole game" [opened] O8. For *Ultimate* the same again "would be impossible" [opened] O9 | No second game inside the game |
| *Guilty Gear* story modes | A film without fights, made because many fans want the story, and some of them hardly play [search text] S11 [C] | Good for old fans. The arcade routes that change with your play fit us better |
| *Them's Fightin' Herds*, *Rivals of Aether II* | The first promised a story, delivered one chapter and cancelled the rest on 22 Nov 2023; its new reviews turned negative. The second listed chapter 1 in 2024 and now shows it for 2028 (`08`) [search text] S26 [ADDED] | The two closest cases to us. Show a story only when it is finished |
| *Overwatch* | Big story mode dropped in 2023. In 2026 its director said a full campaign would need a whole new game [search text] S10 | Do not announce it |

Sakurai adds: every scene must be skippable, even the credits [opened] O10.

**Line budget [estimate].** Three short exchanges of two lines per pair, plus two lines when a fighter meets himself: n x (n - 1) / 2 x 6 + n x 2.

| Fighters | Pairs | Lines | Words at 12 per line |
|---|---|---|---|
| 4 | 6 | 36 + 8 = **44** | 528 |
| 6 | 15 | 90 + 12 = 102 | 1,224 |
| 8 | 28 | 168 + 16 = **184** | 2,208 |
| 12 | 66 | 396 + 24 = **420** | 5,040 |
| 16 | 120 | 720 + 32 = 752 | 9,024 |

Twelve fighters need 2% of the lines of *Hades* (420 / 21,000). Lines grow much faster than fighters: from 12 to 16 costs 332 new ones. Another reason to stop there (see `01-roster-size.md`). Every line exists again in every language.

### 2.4 Small games that lasted

| Case | Numbers | Lesson |
|---|---|---|
| *Fallen London* (browser game) | Ten years old and "still profitable" in 2019, three people for content. "Instead of creating a set of stories, we've created a setting for stories." It is "launchpad for standalone sequels": over 10,000 backers, funded in four hours [opened] O11 | **Closest example to us.** But it lives from a subscription and a paid currency. We can copy its world, not its till |
| The same game, the price | Very roughly 10,000 words of free text a year plus about 20,000 for the seasons, and 100,000 for subscribers, by three people who were writing another game too. They call it "a content burden" [opened] O11 [C] | Never promise a rhythm |
| *Kingdom of Loathing* (browser) to *West of Loathing* | 15 years, then seven people and about two years for a solo game they "didn't have to maintain for the rest of our lives" [opened] O12 | A solo game can be finished, a live one cannot. But it was no way out: four of the seven kept the old game running the whole time [C] |
| Spiderweb Software | Since 1994. 16 new games and 8 remakes, two full-time people. "I am merciless about reusing assets" [opened] O13 | Reuse is the business of small teams |
| *Hollow Knight* | About 15 million sold. Only 2.8 million of them before 2019, so about 81% later: 12 / (12 + 2.8) [estimate] | Love grows late. Finish well [search text] S12 |
| *Silksong* | Began as an extra playable character, grew into its own game. 7 million in three months, first expansion free | [search text] S12 |
| *Undertale*, *Deltarune* | At least 5 million for the first. Chapter 5 of the second (24 June 2026): 291,816 people at once on Steam | Chapters can work without a shop [search text] S13 |

### 2.5 Second products and warnings

| Case | Result | Source |
|---|---|---|
| *BlazBlue Entropy Effect*: solo action game with fighters from a fighting series | Over 1 million sold by March 2025 | [search text] S14 |
| *Dungeons of Aether*: solo dice game in the world of an indie platform fighter | About 15,000 copies (tracker guess, July 2026). The fighter itself sold 0.77 to 1.6 million (guesses in `04`). So 0.9 to 2.0% [estimate: 15,000 / 1,600,000 and / 767,000] | [search text] S15 |
| *Friday Night Funkin'* | Game jam 5 Oct 2020, quick updates until 18 April 2021, the next story level only on 30 April 2024. Newest entry: version **0.8.7**, 23 Aug 2026 [opened] O14. Raised $2.25 million, goal $60,000 | [search text] S16 |
| *Skullgirls*: comic and ownership | Web comic: 144,000 subscribers, almost 2 million views (undated), several breaks. In January 2025 the developer stopped games and comic in a dispute with the publisher, who owns the brand (public since March). Claim: $1.23 million. The publisher says the games go on; no outcome found [C] | [search text] S17 |
| *Rivals of Aether* player-made fighters | Over 1,600 before the official Steam start of the feature (**not confirmed**: three new searches did not find the number again). Four were chosen in April 2021 and came into the game, free, in February 2022 [C] | [search text] S18 |

**On sequels.** "If you just make the same thing over again, you can expect your sales to be roughly halved." The good reason for a sequel is that the systems already exist [opened] O15. The same person warns that part two sells as well as part one was made.

### 2.6 What the extras cost if we buy them

| Item | Price | Source |
|---|---|---|
| Drawn animation | About $5,000 to 15,000 per finished minute. Mostly advertising pages of studios | [search text] S19 |
| Comic, 12 pages | Artist $100 to 140 plus colour $80 to 120 per page: 12 x 180 = $2,160 to 12 x 260 = $3,120 [estimate from asking prices] | [search text] S20 |
| Soft toy | One known maker starts at 200 orders (a customer's blog, not its terms) | [search text] S21 |
| Consoles | Godot's console tools become free "sometime in 2027", only for developers licensed by the console maker. PlayStation 5 and Xbox Series first; **Nintendo Switch is still being worked on** [C] | [opened] O16 |
| US trade mark | $350 per class of goods, official fee since 18 Jan 2025 | [search text] S22 |
| The same with a lawyer | "Around $1,500" (talks of 2016 and 2018) | [opened] O17, O18 |

### 2.7 Originality and names, in general terms

This is not legal advice.

- **Ideas are free, their form is not.** Copyright covers characters, pictures, music, writing and code. It does not cover the idea [opened] O17.
- **If you can protect only one thing, protect the name of the game,** as a word, not as a logo [opened] O17. In US law all video games count as the same kind of product [opened] O17.
- **US rights begin with selling, or with filing.** Filing can hold a name for up to three years before use. An internet address gives no right [opened] O17.
- **Similar is enough for trouble.** German law forbids a sign that is identical *or similar* if people may confuse them. Protection lasts ten years, can be renewed for a fee, and can be lost after five years without use [opened] O19.
- **Plain words are weak.** Our working title is the dictionary word for a type of star, and all four fighters carry dictionary words as names [C]. Easy to remember, hard to find in a search, hard to defend alone [our choice]. Our own name research already found a games studio with a similar name and a company that owns the same word for other goods: the lawyer starts there [ADDED]. The picture and the name together must do the work.
- **AI pictures have weak protection** (`06-better-art.md`). Nobody pays for a licence to something that may not be ours. Save sketches, decisions and corrections by people from today.
- **Read contracts for "derivative works".** The words cover toys and other goods; a publisher may ask for 30%, for example [opened] O18.

## 3. What the evidence does not show

- **No proof that a short or a comic sells an indie game.** Nobody separates its effect from a normal trailer. View numbers and costs of the *Overwatch* shorts: not found.
- **No study of why people love fighting game characters.** The rules in 2.2 come from makers, mostly of story games.
- **Survivors talk.** Every game in 2.4 is a success. Dead browser games give no talks.
- **The 1 to 2% in 2.5 is one case** made of two guesses, and that game was a different genre.
- **Share of players who build things:** not found. **Income from soundtracks:** only "a low single-digit percentage", from a blog without data [search text] S23.
- **None of the lasting games was made mainly by AI.** How fans treat such a world over years is unknown.
- **"One Sky" is our idea.** No source tests it.

## 4. Options

### 4.1 Three futures

Fighter numbers [estimate]: at most four new ones a year (`01`), so 4 + 4 = 8 after one year at best. Plan with half that speed: 4 + 2 x years = **6 after one year, 8 after two, 10 after three, 12 after four.** Then stop. More than eight only if players come (`11`).

| | A. One Sky | B. A journey in the same world | C. A world beyond the game |
|---|---|---|---|
| **In one sentence** | One fighting game grows, then gets an ending | A second game: one hero, one player, our fighting rules | Comics, shorts, music and goods carry the name |
| **After 1 year** (end of 2027) | Free web version, Ladder with an ending for every fighter, the sky, shared colours. 6 fighters, at best 8 | Nothing. At most one grey test | Four clips, soundtrack, one 12 page comic |
| **After 3 years** (2029) | Full game at one price, sold since the eighth fighter. 8 to 10 fighters, computers, app stores, then consoles | A game of 3 to 5 hours at its own price | A yearly comic, a figure or soft toy on pre-order |
| **After 5 years** (2031) | 8 fighters if few people came, 12 if many did. Last chapter, **the star burns again**. Runs without our servers | Second journey, or a sequel with new rules | A series, only if somebody else pays and we keep the rights |
| **Costs** | Our work, small running costs. The owner: at least 80 hours up to eight fighters, 140 up to twelve (`11`) [ADDED] | High: enemies, places, a second balance. A second game in effort | Low in our own style, very high as real film |
| **Biggest risk** | Few players, slow growth | Fans do not follow (2.5) | Work on the shell while the game is unloved (2.1) |
| **What the player gets** | A game that only gets better and never asks again | A story with a beginning and an end | More time with people they like |
| **Fits "no microtransactions"?** | **Yes, best.** One price, all looks earned | Yes. Its own honest price | Yes, as separate goods, never as an advantage in the game |
| **What it needs now** | Story lines as data with an ID each. A table "who meets whom". Sky with free places for stars. Saves without a server | Keep rules and picture separate, as they are now. No own movement numbers for solo modes | Print-size pictures from our models. Files, dates and human corrections kept |

A fourth future, a game that lives from a shop, is ruled out by the owner. The evidence agrees (2.1).

**Recommendation: A. C only as its voice, in small. B stays an open door.** The gate for B [our choice]: the full game is out, it earns its running costs, and a grey test of 15 minutes is fun without any story. Do not count on existing owners: 10,000 of them would bring 100 to 200 buyers at the rate in 2.5.

### 4.2 One Sky, in detail [our choice]

> **Does not fit the world yet [ADDED].** `UNIVERSE.md` was last saved two minutes after this file, so the author may not have seen its final rules. There, *one* star burst, not all of them; its light and its dark travel, so every world loses it on its own day (rules 2 and 3); the shards join only at one place and all together (rule 8); a second star must not solve everything (rule 10). "One big star returns per fighter" breaks this. The mechanic can stay if other lights come back, for example beacons (rule 9), and the hypergiant only at the very end. The comic about "the night the star burst" has the same problem. Whoever writes `STORY.md` decides.

- The title screen shows a black sky with one ember. One big star can return for every fighter we finish. The ending must work with eight as well as with twelve.
- Every finished match anywhere adds a spark. First star at 10,000 matches: with 1,000 players and 5 matches a week that is two weeks [estimate].
- When a star returns, everybody gets the same three things for good: a new light in the stage pictures, one short scene, one look that can be earned.
- **Never:** a countdown, a loss, a display of how few people play. Too few players? The next update lights the star anyway.
- Without internet the game shows the last sky it knew. The goal board drawn as a star chart (`02`) is the personal version of the same picture.
- Later, players choose which star comes first: the heroes' or the villains'. The result stays in the story.

### 4.3 Single steps

Size: S = small, on what we have. M = a new system or a set of pictures. L = work for every fighter. XL = a second game.

| Option | Size | Risk | What the player gets | Verdict |
|---|---|---|---|---|
| Two lines before each fight | S | Jokes that tire: three variants, can be switched off | Finds out who hates whom | **Now** |
| Ladder ending, about 5 still pictures each | M | Most expensive art of the first version | A reason to play all four | **Now**, as in `08` |
| One hidden detail per stage | S | None | Something to discover | **Now** |
| The sky | M | Looks dead with few players | A share in the story | First update |
| Four clips of 20 s | S to M | Shows weak faces close up | Meets the fighters before playing | After the new models |
| Soundtrack | S | Few buyers | The tunes at home | With the paid version |
| Comic, 12 pages, free | M | Another style than the game | What happened the night the star burst | After the first release |
| Colours as a code: 8 colours x 24 bits = 192 bits = 32 characters | S | Fighters look alike: keep the glow fixed, check contrast | "This is mine", without server or picture checks | First update |
| Short story mode, **the owner's own idea of 26 December** | L | Promise trap (2.3). Not in the smallest or the full size, only "if it lives" (`11`) | 25 to 30 fights with still pictures, 2 to 3 hours (`08`) | **Later**, after the eighth fighter. Announce it only when finished. It could also serve as the cheap test for future B [our choice] [ADDED from `08` and `11`] |
| Player-made fighters | L | Stolen characters, unsafe files. Steam says makers must guard against "malicious or unsafe content" and weigh an approval step [opened] O20 | Endless variety | Computers only, after the full game |
| Level editor | L | Useless while one layout is the rule | Little | **No**, unless that rule falls |
| Real animated short | L | $5,000 to 15,000 a minute if bought | A moment to share | Not before year two |
| Soft toys, figures | S | Order minimum, shipping, returns | Something to hold | Pre-order only, when people ask |
| Crowd funding | M | *Friday Night Funkin'* is still at 0.8.7 | Little | **No** |

### 4.4 How to test whether anyone cares

1. **Next-day test:** ten strangers play ten minutes. The day after, each describes every fighter he remembers. Goal: three of four on average [our choice]. Below that, change the cast's look or moves, not the story.
2. **After release:** how many finish one Ladder, and start one with a second fighter.
3. **Before spending money on goods:** do people draw our fighters without being asked?

**Decisions for the owner:** (1) Is "the star burns again and the game is finished" the right end? (2) May a counter of all matches run on our server? (3) Who, by name, owns the brand and the files?

## 5. Sources

Raw transcript pages: `T/` = https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/ , `K/` = https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/ (Sakurai's episodes carry no date there).

**Opened (22, of which 20 used)**

| Code | Link | What it is, date |
|---|---|---|
| O1 | K/243-establishing-characters-through-their-design.md | Sakurai on character design |
| O2 | T/YyQfP1GjdJ8.txt | Harrison Pink, "Snap to Character", GDC 2017 |
| O3 | T/oT0Pz4fJ3WM.txt | Hannah Nicklin, writing for ensembles, GDC 2020 |
| O4 | T/m5KJSAj4afg.txt | Kasavin and Korb, dialogue of *Hades*, GDC 2021 |
| O5 | T/QHHg99hwQGY.txt | Mark Rosewater, "Twenty Years, Twenty Lessons", GDC (2016 by memory) |
| O6 | T/2VwTVIEge1g.txt | Hisashi Nogami, *Splatoon*, GDC 2018 |
| O7 | K/125-kid-icarus-uprising.md | Sakurai on *Kid Icarus: Uprising* |
| O8 | K/108-super-smash-bros-brawl.md | Sakurai on *Brawl* |
| O9 | K/160-super-smash-bros-ultimate.md | Sakurai on *Ultimate* |
| O10 | K/233-in-game-cutscenes.md | Sakurai on scenes |
| O11 | T/pZp9g7Iumj8.txt | Olivia Wood, *Fallen London*, GDC 2019 |
| O12 | T/htkO6wUCBT8.txt | Zack Johnson, *West of Loathing*, GDC 2018 |
| O13 | T/stxVBJem3Rs.txt | Jeff Vogel, Spiderweb Software, GDC (2018 by memory) |
| O14 | https://raw.githubusercontent.com/FunkinCrew/Funkin/main/CHANGELOG.md | Official change list, 2020 to 23 Aug 2026 |
| O15 | K/164-making-sequels.md | Sakurai on sequels |
| O16 | https://raw.githubusercontent.com/godotengine/godot-website/master/collections/_article/godot-foundation-receives-donation-of-console-porting-technology-from-w4-games.md | Godot Foundation, 4 Dec 2026 |
| O17 | T/ePQcAjuiSEo.txt | Chris Reid, IP law 301, GDC 2018, mostly US law |
| O18 | T/8eAW-7Js7NA.txt | Law 101 for indie developers, GDC 2016, US law |
| O19 | https://raw.githubusercontent.com/bundestag/gesetze/master/m/markeng/index.md | German trade mark act, paragraphs 14, 26, 47, 49. This copy may not be the newest |
| O20 | https://raw.githubusercontent.com/SteamTracking/SteamworksDocumentation/HEAD/docs/features/workshop.html | Valve's guide to the Steam Workshop, copy |

Read, not used: T/MDYh2mnDCIM.txt (Alexis Kennedy, growing a studio, GDC 2018), T/TvYQQ5okA88.txt (Danny Day, "Shipping Kills Studios", GDC 2016).

**Search text only (26 groups)**

| Code | Links | About, date |
|---|---|---|
| S1 | https://www.aol.com/news/riots-250-million-arcane-tv-204129124.html , https://gameworldobserver.com/2024/12/24/arcane-budget-250-million-riot-co-founder-reacts | *Arcane*, Dec 2024 |
| S2 | https://mein-mmo.de/en/lol-netflix-fans-play-4-champs-from-arcane-much-more-often-but-they-fail-with-one,750583 | Pick rates, Nov 2021 |
| S3 | https://screenrant.com/street-fighter-2026-box-office-final-total/ , https://en.wikipedia.org/wiki/Street_Fighter_(2026_film) | Film, late 2026 |
| S4 | https://www.gematsu.com/2026/12/street-fighter-6-sales-top-eight-million | Dec 2026 |
| S5 | https://www.kitguru.net/tech-news/mustafa-mahmoud/guilty-gear-strive-officially-surpasses-3-million-copies-sold , https://imdb.com/title/tt35508195 | *Strive* and its anime |
| S6 | https://www.esports.net/news/fighting-games/multiversus-financial-failure/ , https://www.avclub.com/multiversus-shut-down-cancelled | Nov 2024, Jan 2025 |
| S7 | https://gameinformer.com/2026/02/09/riot-games-is-laying-off-around-80-2xko-employees-three-weeks-after-the-games-launch , https://www.riotgames.com/en/news/2xko-active-development-ends-december-2026 | 9 Feb and 20 Aug 2026 |
| S8 | https://www.creativebloq.com/3d/video-game-design/what-went-wrong-with-concord , https://digitaltrends.com/?p=3751585 | 2024 |
| S9 | https://mcvuk.com/business-news/cuphead-celebrates-second-anniversary-and-5-million-copies-sold/ | 2019 |
| S10 | https://overwatch.blizzard.com/en-us/news/24246206 , https://www.gamesradar.com/games/fps/overwatch-director-would-never-discount-the-return-of-pve-content-but-another-story-driven-campaign-would-need-a-whole-new-game/ | 2026 |
| S11 | https://www.nme.com/reviews/guilty-gear-strive-review-a-well-considered-reboot-looks-to-revitalise-the-series-2963429 , https://www.siliconera.com/guilty-gear-strive-arcade-mode-will-have-branching-stories/ | 2021 |
| S12 | https://www.nintendolife.com/news/2025/08/hollow-knight-has-now-sold-almost-15-million-copies , https://www.pcgamer.com/games/action/silksong-has-sold-more-than-7-million-copies-in-3-months-and-no-thats-not-counting-game-pass/ , https://www.acmi.net.au/stories-and-ideas/from-ludum-dare-to-pharloom/ | Aug to Dec 2025 |
| S13 | https://www.wikiwand.com/en/articles/Undertale , https://frvr.com/blog/news/deltarune-player-counts-see-unprecedented-2085-rise-from-peak-2528-over-undertales-as-chapter-5-launches/ | June 2026 |
| S14 | https://worthplaying.com/article/2025/3/13/news/145421-blazblue-entropy-effect-reaches-one-million-units-sold-milestone | 13 March 2025 |
| S15 | https://raijin.gg/app/1668290/Dungeons_of_Aether | Tracker, 22 July 2026 |
| S16 | https://www.kicktraq.com/projects/funkin/friday-night-funkin-the-full-ass-game/ | Campaign page |
| S17 | https://exneralert.substack.com/p/15-time-keeps-on , https://www.siliconera.com/hidden-variable-ends-work-on-skullgirls-updates/ , https://wccftech.com/skullgirls-developer-hidden-variable-stops-work-over-dispute-with-publisher/amp/ | Comic writer undated; dispute early 2025, claims not settled |
| S18 | https://rivalsofaether.com/steam-workshop-open-beta-is-now-available/ , https://www.nintendolife.com/news/2021/04/four_of_the_best_community-made_fighters_are_joining_the_rivals_of_aether_roster_later_this_year | 2019 (page marked out of date), April 2021; release: https://dotesports.com/fgc/news/rivals-of-aether-adds-four-new-fighters-rollback-netcode-for-pc-on-feb-3 |
| S19 | https://bluecarrot.io/blog/cost-of-2d-animation-per-minute/ , https://www.b2w.tv/blog/how-much-does-animation-cost-in-2025 | 2025 |
| S20 | https://globalcomix.com/talent/projects/for-hire/?p=36 | Asking prices, 2025 |
| S21 | https://deanwesleysmith.com/a-little-group-help/ | Undated |
| S22 | https://www.uspto.gov/trademarks/fees-payment-information/summary-2025-trademark-fee-changes | US office, 2025 |
| S23 | https://bugnet.io/blog/is-a-soundtrack-dlc-worth-it-for-indie-devs | Undated |
| S24 | https://pcgamer.com/cyberpunk-edgerunners-helped-push-cd-projekt-to-the-best-third-quarter-in-our-entire-history , https://mobidictum.com/cyberpunk-2077-crosses-20-million-sales-milestone/ | *Edgerunners*, autumn 2022 |
| S25 | https://www.pushsquare.com/news/2024/04/fallout-4-sales-up-7500percent-in-europe-as-bethesda-series-dominates | April 2024 |
| S26 | https://www.gamingonlinux.com/2023/12/story-mode-for-thems-fightin-herds-cancelled-and-active-development-to-cease | Nov to Dec 2023 |

Own files used: `01`, `02`, `04`, `06`, `08`, `11` in this folder, `docs/ROSTER.md`, `docs/story/CONTINUITY.md`.

## 6. Checked

**26 December 2026, by a second agent who did not write this report. Result: usable as a direction, not yet as a business decision. 7 of 10 after the corrections.**

**How.** All 20 used "opened" sources were fetched again and the quotes and numbers searched in the raw text. For the "search text" claims two pages were tried, both blocked, so 20 of the 23 groups were searched again. That is a second search, not a reading of the page.

**Confirmed in the source itself:** Sakurai (silhouette, *Kid Icarus*, *Brawl*, *Ultimate*, scenes, sequels), flaws and empty space, ensembles, *Hades* (21,000 lines, 300,000 words, 30 voices, third most lines), Rosewater, *Splatoon*, *Fallen London*, *West of Loathing*, Spiderweb, the *Friday Night Funkin'* dates, Godot's console tools, US and German trade mark rules, Steam Workshop. No invented quote was found.

**Confirmed by a second search:** *Street Fighter* film ($102.6 to 103 million) and game (8 million), *Arcane*, Vi (5.9 to 18.2%), *Cuphead*, *Strive*, *MultiVersus*, *Concord*, *Overwatch*, *Hollow Knight*, *Silksong*, *Deltarune*, *Undertale* (at least 5 million; a tracker now guesses 6.4 on Steam alone), *BlazBlue Entropy Effect*, *Dungeons of Aether* (tracker), *Skullgirls*, the campaign of *Friday Night Funkin'*, the US fee, animation prices (other price pages run from $1,000 to 60,000 a minute).

**Corrected**
1. *2XKO*: the end of development was missing.
2. *Edgerunners* and *Fallout* were missing, both against the report's second recommendation. Its reasoning is now narrower, the advice stays.
3. *Fallen London*: 20,000 words of free seasonal text a year were left out.
4. *West of Loathing* was no exit from the old game.
5. 44, 184 and 420 lines count only the talk before fights.
6. Godot's console tools do not cover the Nintendo Switch yet.
7. *Rivals* fighters: in the game since February 2022, not 2021. The number 1,600 is unconfirmed.
8. Smaller ones: *Arcane* budget, break-even of the film, *MultiVersus* write-down, *Cuphead* 6 million, *Skullgirls* dates, four dictionary names, not three, why *Guilty Gear*'s story is a film, a pointer to a table of ties that did not exist.

**Still open**
- **"One Sky" contradicts the rules of our world** (note in 4.2). Settle this before anybody builds it.
- **The advice "relations before biographies" is not applied:** no tie between Skip, Humph, High Five and Qualm is named.
- **No money side.** No future says what it could earn or how many buyers it needs. `04` has the price and the share per copy, but nobody has put them together.
- **Thin where the task asked for numbers:** goods, soundtrack, level editor and the cost of a solo game (future B) rest on one weak source each or on none.
- **Not checked again:** the IMDb figure of the *Guilty Gear* series, comic prices, soft toys, soundtrack income.
- The next-day test in 4.4 (three of four fighters remembered) is a guess, like all our goals.
