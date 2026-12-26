# 07. Online play

26 December 2026. Question: do we need online play, when, what is the cheapest good first step, and what does it cost?

**Marks.** [opened O1] = I read it on the page. [search S1] = only seen in a search result, which is a machine summary. [estimate] = my own sum, shown. [measured] = I ran it on a copy of our game today. [our choice] = judgment, no source.

**How far to trust this.** This machine opens GitHub only. Prices and engine facts come from the makers' own public files there. The developer blogs (Rivals of Aether, 2XKO, Skullgirls) are search text.

**Three words.** *Rollback*: your phone shows your move at once, guesses what the other player does, and if the guess was wrong it jumps back and recalculates before you notice. *Ping*: time for a message to go there and back. *Relay*: a server in the middle that passes messages on.

## 1. The answer in ten lines

1. **Online is not needed for the first public test, but it is for the release we want people to share.** Two people cannot comfortably play on one phone. The friend's phone is our sofa. [our choice]
2. **First step: one against one with a friend, by link.** Tap "Play a friend", send the link, fight. No account, no chat, no typed names.
3. **Solo play comes first all the same.** In two of three fighting games checked, only 16 and 24% of owners ever finished an online goal; in the third 39 to 60% (note 02, section 2.4).
4. **Start one part now: save and restore of the whole match, tested for every fighter, every day.** Each new fighter adds hidden memory. Added late, this cost others years.
5. **Our simulation is unusually ready.** I rolled six test matches back 900 times each without one difference, and the browser gave the same result as the PC, bit for bit. [measured]
6. **Technique:** phones talk directly (WebRTC), a small Cloudflare room brings them together, a relay helps when they cannot reach each other. We write the rollback part ourselves. No existing plugin fits.
7. **Feel:** 2 frames of delay online, chosen from 1 to 4 by ping, none offline. At most 7 frames of rollback. Playable up to about 300 ms ping.
8. **Strangers second, ranked third,** each only when enough people play (section 2.7). Playing strangers brings child safety law with it; a friend's link brings much less risk.
9. **Cost for 1,000 / 10,000 / 100,000 players a day: about $5 / $23 / $670 a month** with every match relayed, $5 / $5 / $190 with three in ten. [estimate]
10. **Good netcode does not save a game.** 2XKO, made by Riot, was built around it and stops active development this month. Steam against web is realistic later, consoles last.

## 2. Findings

### 2.1 Is online needed?

| Evidence for | Source |
|---|---|
| Guilty Gear XX Accent Core Plus R: at most 438 players at once before rollback, over 2,300 when the test version came out on 28 October 2020 | [search S1, S2] |
| CrazyGames, a web game site, says online games keep players twice as well in the long run. Its own claim, no data shown | [search S3] |
| Its guide wants the first player put straight into a private room, so that friends can join at once | [search S3] |
| Brawlhalla: phones, PC and consoles together since 6 August 2020, custom rooms for 8 friends by room code, "over 100 million players" (own claim) | [search S4] |

| Evidence against | Source |
|---|---|
| 2XKO (20 January 2026): server-based rollback. About half the team cut in February, active development ends December 2026, servers stay on. Riot: it costs "substantially more to operate than it brings in" | [search S5, S6] |
| MultiVersus: over 114,000 players at once in May 2024, online closed 30 May 2025. The offline mode still works | [search S7] |
| TowerFall: no online at all, over $500,000 in sales by 2014. The maker named technical hurdles and same-room play as reasons | [search S8] |
| Smash Ultimate: Sakurai tried rollback and passed, "the side effects were too big". Over 20 million sold by 2020 with the older method | [search S9] |

**Reading.** Online multiplies a game people already like. It does not make them like it. TowerFall and Smash had a sofa; a phone game has none.

### 2.2 What others paid for it

| Game | What happened | Source |
|---|---|---|
| Mortal Kombat X, Injustice 2 | Rollback added after release: 4 to 12 engineers for nine months, 7 to 8 person-years. One full person-year went into hunting differences between the two machines. Result: 3 frames of delay, up to 333 ms ping, enough for over 99% of matches | [opened O1] |
| Rivals of Aether 1 | August 2019: rollback stopped after "a ton of development time". Saving and loading was too slow, at first the game ran at 1 to 2 pictures a second. In the main game only on 3 February 2022 | [search S10] |
| Rivals of Aether II | Bought rollback technology (SnapNet) and rented servers. About 340 to 590 players at once on average, January to June 2026 | [search S11, S12] |
| Skullgirls (2011) | The player picks 0 to 8 frames of delay. The makers suggest 2 to 4 for most people | [search S13] |
| Them's Fightin' Herds | GGPO rollback and cross play on all platforms from the 2022 console release. Development still ended in November 2023 | [search S14] |
| Fightcade | Fan service for old arcade games on GGPO. User numbers: not found | [search S15] |
| **A browser fighter with four characters, in Godot, like ours** | Private rooms with 4-letter codes, WebRTC, rollback. Merged 28 October 2026. At about 165 ms ping and 1% loss: no differences, 4 to 5 tiny hitches per player a minute. **Not yet tried by two real people, relay untested** | [opened O2, O3] |

**Brawlhalla's and Slap City's makers on their netcode: not found.**

### 2.3 Will two phones calculate the same match?

Rollback only works if both devices reach exactly the same numbers.

| Question | Finding | Source |
|---|---|---|
| Browser against browser | The rules of WebAssembly fix all ordinary decimal arithmetic. Left open: the inner bits of "not a number", and a special instruction set | [opened O4] |
| Does our build use that set? | No. Godot 4.8 for the web switches on the normal one only | [opened O5] |
| Sine, cosine, power | These differ between systems. In the web build they are compiled in, so every browser gets the same ones | [opened O6, O7] |
| Phone app or PC against browser | Godot 4.8 switches off the usual trap (merged multiply and add) on Android, iPhone, Mac, Windows and Linux. Sine and cosine remain a risk | [opened O5] |
| Proof from others | A Melee port ran 7,619 frames between a PC and a Pixel 8 Pro without a difference, after that trap was off and the sine functions were its own. One rare difference in other long runs stayed unsolved | [opened O8] |
| The physics library Box2D | Same results everywhere since version 3.1, with the same two measures. "Determinism is brittle" | [opened O7] |

**Conclusion:** web against web needs nothing special. For web against Steam or app, replace sine, cosine and power in the simulation with our own. That is a handful of lines. The often repeated advice "you must use whole numbers" is not necessary for us.

### 2.4 How ready is our simulation?

I copied the simulation, wrote a simple save and restore, and let CPU players fight. Each match: 3,600 ticks (one minute). Every 4 ticks the copy played 7 wrong ticks, went back and went on. [measured]

| Test | Result |
|---|---|
| Same controls twice | Same match, 6 of 6 |
| 900 wrong guesses per match undone | No difference, 6 of 6 (Skip, Humph and Qualm; High Five is not in the game yet) |
| Control: one part left out on purpose | Found within the first second |
| PC build against browser build | All 60 fingerprints per match identical, 6 of 6 |

| Cost, two fighters | PC | Browser, same machine | Browser slowed 4x | Slowed 6x |
|---|---|---|---|---|
| One tick | 0.07 to 0.11 ms | 0.09 to 0.26 ms | 0.5 ms | 0.7 ms |
| Save | 0.2 to 0.3 ms | 0.3 to 0.7 ms | 1.5 ms | 2.1 ms |
| Restore | 0.2 to 0.4 ms | 0.3 to 0.7 ms | 1.6 ms | 2.3 ms |
| **Worst normal case: restore, 8 ticks, one save** [estimate] | 0.9 ms | 1.8 ms | **7.3 ms** | **9.8 ms** |

The last row and the slowed columns are Skip against Skip. Humph and Qualm cost 20 to 80% more on the PC. One picture at 60 per second has 16.7 ms, and drawing needs its share, so slow phones will be tight. My save method is the lazy one; a hand-written one should be clearly faster. **Four fighters at 4x slowdown took 15 ms on average and were over 16.7 ms in 26 of 90 cases. So online starts with two players.**

**Already right:** rules apart from picture and sound, whole frames, one random generator inside the match, numbers in data files, controls as the only input. That is what the GGPO guide asks for [opened O9].

**Missing:**

| Gap | Where | Size |
|---|---|---|
| No save or restore. 97 variables per fighter, 25 for the buttons, plus private ones: Humph 12, Qualm 14, Skip 5 | `sim_fighter.gd`, `sim_input.gd`, `kits/` | Medium |
| `state_hash()` looks at 28 values per fighter. Not at the button memory, not at the kits' private variables. It can miss a difference | `match_sim.gd` line 225 | Small |
| Kits point at objects (Skip's boot, Qualm's comet). A save must keep those links | `kits/*.gd` | Small, a rule for new kits |
| The stick is a raw decimal number. Both sides must use the same rounded value, also the one who pressed | `device_input.gd`, `match_scene.gd` | Small |
| Sine, cosine and power in the launch, launch steering, moving platforms, two ultimates | `sim_hits.gd` 238, `combat_math.gd` 65, `sim_stage.gd` 47, `skip.gd` 215, `qualm.gd` 238 | Small, only for web against app |
| Picture and sound react to every tick at once. In a rollback a hit would sound twice | `match_scene.gd` `step()`, `match_view.gd` | **Medium to large, the real work** |

**This pays off without online too:** training with a saved position, replays, a KO shown again, bug reports that can be replayed.

### 2.5 The connection

| Way | Good | Bad | Verdict |
|---|---|---|---|
| **WebRTC, phone to phone** | Built into Godot's web version [opened O10]. Lost messages do not block later ones | Needs a room to find each other, and a relay in some cases | **Yes** |
| Relay (Cloudflare TURN) | Works over UDP, TCP and TLS, picks the nearest city [opened O11] | $0.05 per GB after 1,000 GB free a month [opened O12] | **Yes, as part of it** |
| Everything through a room (WebSocket) | Simplest, no relay needed | One lost packet stops all that follow [opened O13]. Costs the most | Emergency exit only |
| WebTransport | Modern. In Safari since 26.4 [opened O14] | Only to a server, never phone to phone [opened O13]. Support in Cloudflare's rooms: not found | Not now |
| Own game servers | Best against cheats, hides addresses | Someone must run them day and night | Only if ranked becomes big |

**How many need the relay?** Vendors say 15 to 25%. Old data from 2015 and 2016 says 22% [search S16]. For mobile networks alone: not found. Plan for 30%.

**Mobile networks.** Ofcom (UK, data August 2025 to July 2026): average performance score 78% on 4G, 92% on 5G [search S17]. One summary gave the latency limit for "good" as 50 ms one way; I could not confirm it. Two such phones would sit at 100 ms one way. 2 frames of delay plus 7 of rollback cover 150 ms one way, 300 ms ping [estimate: 9 x 16.7 ms].

**Phones have one more trap:** the browser stops the game when the tab is no longer in front [opened O10]. A phone call freezes the match. Rule: wait 10 seconds with a visible countdown, then the match ends without a loss for anybody. In ranked play later: a loss.

### 2.6 Plugins for Godot

| Plugin | State | Fits? |
|---|---|---|
| Snopek's Godot Rollback Netcode | Godot 4 version still "alpha 10", May 2024. Nothing newer found [search S18] | Built around Godot's scene tree. Our simulation has none. Good to learn from |
| Delta Rollback | 0.5, November 2024 [search S18] | Same |
| netfox | Active, but for a server with clients [opened O15] | No |
| OrbitNet, GGRS and others in Rust | OrbitNet does not run in web builds [opened O16] | No |
| webrtc-native | Gives PC and phone apps the same connection as browsers [opened O17]. In the browser fighter, desktop against browser ran without differences [opened O3] | **Yes, later for Steam** |

### 2.7 Finding opponents

[estimate] A match with menus takes 5 minutes, so ten active players start two searches a minute and a newcomer waits about 30 seconds. Three regions need 30 people playing online at the same time. Three skill groups on top need 90. If 3 in 10 play online for 25 minutes a day, that means:

| Step | At the same time | Players a day, evenings only | Players a day, at any hour |
|---|---|---|---|
| Quick match with strangers | 30 | about 2,300 | about 5,800 |
| Ranked | 90 | about 7,000 | about 17,000 |

Sum: players a day x 0.3 x 25 / 1,440 = average at one time; evenings taken as 2.5 times that. **While somebody waits, let them fight the CPU,** and say openly that it is the CPU. Never pass a CPU off as a person. [our choice]

### 2.8 Server cost

Prices [opened O12, O18]: plan $5 a month; rooms $0.15 per million requests and $12.50 per million units of time, with a free share; room messages count as one twentieth.

| Players a day | Matches a month | Direct, 30% relayed | **All relayed** | Every button press through rooms |
|---|---|---|---|---|
| 1,000 | 22,500 | $5 (free plan may do) | **$5** | $13 |
| 10,000 | 225,000 | $5 | **$23** | $135 |
| 100,000 | 2,250,000 | $193 | **$666** | $1,350 |

[estimate] 3 in 10 play online, 5 matches of 4 minutes, two people. A room lives 10 seconds per match with 8 billed requests. One message is about 160 bytes, 60 a second, plus 30% for receipts: 12 KB a second to each phone, 6 MB per match. So 1,000 GB are about 166,000 relayed matches, and each further thousand costs 30 cents. Note 04 counts players per month and lands in the same region.

### 2.9 Cheating

- Nobody can simply set their own damage to zero: the two devices would no longer agree and the match would stop.
- Possible: programs that press buttons, pulling the plug, delaying on purpose, false results.
- Riot runs a copy of each match on a server for this reason [search S6]. **We can have the cheap version:** both send their button list after a ranked match, and the server replays only disputed ones. Four minutes take about 1 second of computing [estimate: 14,400 ticks x 0.07 ms].
- Against a friend: do nothing at all.

### 2.10 Children and the law

I am no lawyer, and this needs one before strangers can meet.

| Rule | What it means for us |
|---|---|
| **USA, COPPA**, changed rules binding since 22 April 2026 [search S19] | An identifier used only to run the service is allowed without a parent's consent if nothing else is collected and the notice says so |
| **UK, Online Safety Act** | Games in which people meet are covered. A law firm says Ofcom's guidance also names matchmaking with strangers. No exception for small firms: written risk assessment, a way to report [search S20] |
| **UK, Children's Code** | For services children are likely to use: private by default, others see a child's data only if the child changes that. No tricks to get data [search S21] |
| **EU, GDPR** | Consent age 13 to 16 depending on the country [from memory, not checked]. Without accounts and advertising we should hardly need consent |

**Direct play lets the other device see your internet address.** Browsers can be told to use the relay only [opened O19]. So: friends direct, **strangers always through the relay.** At our size that costs almost nothing.

**Rules for us:** no chat, only fixed signals. No typed names, only names from a list. No friends list in the first step. Room links end after 10 minutes. Delete connection records after 7 days. No play streaks for online. [our choice]

## 3. What the evidence does not show

- **No real phone was tested.** I slowed a PC browser down. The PC was also busy, so times vary. Heat, cheap Androids and iPhones are unknown.
- **Same results on a phone processor are expected, not measured by us.** PC and browser ran on the same kind of processor. Windows was not tested.
- **Nothing found proves that a private link makes a fighting game grow.**
- **How long our agents need: unknown.** I give sizes, not days.
- Not found: Sony's, Nintendo's and Microsoft's terms for playing against web players; relay share on mobile networks; what 200 ms ping feels like with touch buttons.

## 4. Options

| Option | The player gets | Work | Running cost | Risk |
|---|---|---|---|---|
| **A. Foundation only:** save, restore, daily rewind test, rounded stick | Training with a saved position, replays | Small to medium | $0 | Very low |
| **B. Replay by link:** "beat my run", "watch this KO" | Sharing without being online together | Small after A | under $5 | Old replays break when we change numbers |
| **C. Private match by link, 1 against 1** | The friend's phone as sofa | Medium to large after A. Most of it: picture and sound during a rollback | $5 | Bad mobile networks, first impression |
| **D. Quick match with strangers** | An opponent at any time | Medium after C, plus law and care | $5 to $670 | Empty queues, children, complaints |
| **E. Ranked** | A goal for the best | Medium after D | a little more | Splits a small crowd, cheats |
| **F. Steam against web** | One crowd | Small to medium after C | same | Own sine functions, same version on both sides |
| **G. Consoles** | New players | Large | own services; Epic's are free [opened O20] | Approval, contracts, no web players perhaps |
| **H. Own servers for all matches** | Fairest | Large | highest | Needs somebody on call |

**Recommended order**

1. **Now, beside the fighters: A.** Every kit must pass the rewind test before it counts as done.
2. **First public test:** without online. Measure how many play a second day.
3. **Before the release we promote: C.** B comes almost free with it.
4. **When about 2,300 people play each day: D,** at first in fixed evening hours, for example 19:00 to 22:00 in each region. An honest "it is quiet now, invite a friend" instead of an endless search.
5. **With the Steam version: F.** One crowd, no second one.
6. **Above about 7,000 a day: E.** Never sooner. **G** only with a partner. **H** not planned.

**When C is good enough** [our choice]

- Two people on two real phones, two different networks, ten matches in a row, no difference between the devices.
- 60 pictures a second at 150 ms ping and 1% lost messages, at most one hitch in 10 seconds. The browser fighter above had about one in 12.
- From tapping the link to the fight: under 20 seconds with the game loaded.
- Two phones in the same room must feel like offline.
- If the ping is over 300 ms: say so before the fight, in plain words.

**No microtransactions, also here.** And no achievement that needs online: servers close, queues empty. Note 02 says the same.

**Fighter rules that help online:** moves that need an answer in under 15 frames are unfair at a distance. Big moves with clear windups suit online play, because the first frames may be swallowed by a correction. [our choice]

## 5. Sources

### Opened (GitHub, read on 26 December 2026)

| | What it is | Date |
|---|---|---|
| O1 | NetherRealm, "8 Frames in 16ms", whole talk as text: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/7jb0FOcImdg.txt | GDC talk, date not on the page |
| O2 | Browser fighter, rollback change: https://github.com/teamquickcopy-dev/quick-fight/pull/2 | 28 Oct 2026 |
| O3 | Same project, results: https://raw.githubusercontent.com/teamquickcopy-dev/quick-fight/main/docs/online-prototype.md | autumn 2026 |
| O4 | WebAssembly, what is not fixed: https://raw.githubusercontent.com/WebAssembly/design/main/Nondeterminism.md | current |
| O5 | Godot 4.8 build files: https://github.com/godotengine/godot/tree/4.8-stable/platform (`detect.py` of web, android, ios, macos, windows, linuxbsd) | 4.8 |
| O6 | Emscripten settings, JS_MATH off by default: https://raw.githubusercontent.com/emscripten-core/emscripten/main/site/source/docs/tools_reference/settings_reference.rst . MDN on Math: https://raw.githubusercontent.com/mdn/content/main/files/en-us/web/javascript/reference/global_objects/math/index.md | current |
| O7 | Box2D questions: https://raw.githubusercontent.com/erincatto/box2d/main/docs/questions.md . Rapier on the same subject: https://raw.githubusercontent.com/dimforge/rapier.rs/master/docs/user_guides/templates/determinism.mdx | current |
| O8 | Melee PC port, netplay: https://github.com/999sian/melee-pc/pull/72 | 19 Sept 2026 |
| O9 | GGPO developer guide: https://raw.githubusercontent.com/pond3r/ggpo/master/doc/DeveloperGuide.md | current |
| O10 | Godot: WebRTC and web export: https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/networking/webrtc.rst , https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/export/exporting_for_web.rst | current; the first is marked "outdated" by Godot |
| O11 | Cloudflare TURN: https://raw.githubusercontent.com/cloudflare/cloudflare-docs/production/src/content/docs/realtime/turn/index.mdx | current |
| O12 | Cloudflare TURN prices: same folder, `faq.mdx` | current |
| O13 | WebTransport explained by its makers: https://raw.githubusercontent.com/w3c/webtransport/main/explainer.md | current |
| O14 | Browser support: https://raw.githubusercontent.com/mdn/browser-compat-data/main/api/WebTransport.json | current |
| O15 | netfox: https://raw.githubusercontent.com/foxssake/netfox/main/README.md | current |
| O16 | OrbitNet: https://github.com/crashtestbrandt/orbitnet . GGRS: https://raw.githubusercontent.com/gschup/ggrs/main/README.md | current |
| O17 | webrtc-native: https://raw.githubusercontent.com/godotengine/webrtc-native/master/README.md | current |
| O18 | Cloudflare plan and rooms: https://raw.githubusercontent.com/cloudflare/cloudflare-docs/production/src/content/docs/workers/platform/pricing.mdx , https://raw.githubusercontent.com/cloudflare/cloudflare-docs/production/src/content/partials/durable-objects/durable-objects-pricing.mdx | current |
| O19 | MDN, relay only: https://raw.githubusercontent.com/mdn/content/main/files/en-us/web/api/rtcpeerconnection/rtcpeerconnection/index.md | current |
| O20 | Epic Online Services for Godot: https://raw.githubusercontent.com/3ddelano/epic-online-services-godot/main/README.md | current |

### Only search text

| | Link | Date |
|---|---|---|
| S1 | https://fightersgeneration.com/news1/ggxx-oct20-2.htm (438 before) | Oct 2020 |
| S2 | Seen in a search about Fightcade, probably https://kotaku.com/classic-guilty-gear-sees-massive-spike-in-players-after-1845534446 (2,300) | Oct 2020 |
| S3 | https://docs.crazygames.com/requirements/multiplayer/ | undated |
| S4 | https://news.ubisoft.com/en-us/article/1kyM6xMlvLXtYa0un5XpKN/brawlhalla-now-available-on-mobile , https://apps.apple.com/za/app/id1491520571 | Aug 2020, undated |
| S5 | https://www.riotgames.com/en/news/2xko-active-development-ends-december-2026 , https://gameinformer.com/2026/02/09/riot-games-is-laying-off-around-80-2xko-employees-three-weeks-after-the-games-launch | Aug and Feb 2026 |
| S6 | https://2xko.riotgames.com/en-us/news/dev/how-2xko-handles-online-play/ , https://gamedev.net/news/5225/ | undated, Aug 2026 |
| S7 | https://www.videogameschronicle.com/news/multiversus-officially-closes-down-and-is-delisted-today/ | May 2025 |
| S8 | https://www.killscreen.com/towerfall-ascension-doesnt-have-online-multiplayer-and-s-ok/ , https://en.wikipedia.org/wiki/TowerFall | 2014 |
| S9 | https://inverse.com/gaming/smash-ultimate-rollback-netcode-vs-delay-based | Sept 2020 |
| S10 | https://rivalsofaether.com/new-netcode-open-beta-is-available-now-on-steam/ and the studio's news pages | Aug 2019, Feb 2022 |
| S11 | https://finalweapon.net/2023/08/04/rivals-2-uses-snapnet-rollback-netcode-reveals-maypul/ , https://edgegap.com/blog/rivals-of-aether-2-how-is-its-online-experience-is-so-good-netcode-rollback-dedicated-server-orchestration (seller's text) | 2023, undated |
| S12 | https://live-player-count.com/game/rivals-of-aether-ii | mid 2026 |
| S13 | https://skullgirls.com/2011/09/skullgirls-ggpo-and-you/ | Sept 2011 |
| S14 | https://www.nintendolife.com/news/2022/08/my-little-pony-inspired-thems-fightin-herds-gets-release-date-and-rollback-netcode , https://worthplaying.com/article/2023/11/24/news/139913-thems-fightin-herds-ends-active-development-story-mode-canceled-no-more-new-content-after-season-one-concludes | 2022, Nov 2023 |
| S15 | https://en.wikipedia.org/wiki/Fightcade | undated |
| S16 | https://www.forasoft.com/learn/video-streaming/articles-streaming/turn-bandwidth-calculator , https://sover-docs.pages.dev/annex-webrtc-p2p-direct-connection-rates-mobile-home-nat | May 2026, undated |
| S17 | https://www.ispreview.co.uk/index.php/2026/10/ofcom-reveals-worst-uk-local-authority-areas-for-mobile-performance.html | Oct 2026 |
| S18 | https://www.godotengine.org/asset-library/asset/2450 , https://godotengine.org/asset-library/asset/3107 | 2024 |
| S19 | https://www.federalregister.gov/documents/2025/04/22/2025-05904/childrens-online-privacy-protection-rule | April 2025 |
| S20 | https://www.lewissilkin.com/insights/2025/10/24/ofcom-issues-guidance-about-online-safety-act-in-video-gaming-context-102lr5v , https://www.cooley.com/news/insight/2025/2025-04-09-the-online-safety-act-child-access-duties-for-the-gaming-industry | 2025 |
| S21 | https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/faqs-on-the-15-standards-of-the-children-s-code/ | undated |

**To check first if these sites are ever allowed:** rivalsofaether.com, 2xko.riotgames.com, words.infil.net, www.ofcom.org.uk.
