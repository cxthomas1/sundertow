# 05. Engine and technology

26 December 2026. Marks: **[opened]** = read on the page. **[search text]** = only seen in a search result. **[estimate]** = own calculation, shown. **[measured]** = we ran it today. **[judgement]** = my opinion. Codes like S7 point to the source list.

**Limit of this report.** On this machine only GitHub pages open. Godot keeps its manual, blog and bug list there, so those parts are solid. Unity, Unreal, Apple, Nintendo and news pages are search text. Pages were read through a tool that returns extracts, not line by line.

**Words.** *Engine*: the ready-made program our game runs on (Godot). *Renderer*: the part that draws. *WebGL 2*: the older way a browser draws 3D. *WebGPU*: the newer, faster way. *Rollback*: online play that guesses the other player's press and quietly corrects itself.

## 1. The answer in ten lines

1. **Stay on Godot.** No other engine gives a phone player something we cannot give now. A move would mean rebuilding about 69 percent of our code.
2. **The danger is not the engine, it is the phone browser.** Open bugs hit exactly what we use: sound on iPhones, moving figures on some Android phones. Test both before new content.
3. **Stay on version 4.8, the older "Compatibility" renderer and one thread.** In a browser it is the only choice, and our flat ink look does not need more.
4. **Next engine step: Godot 4.9, after its first repair release.** It should shorten the first loading on Android.
5. **Do not switch on 4.9's new "separate rendering thread".** It can add up to one frame of delay, and a fighting game lives from quick answers.
6. **Free gain now:** pack the engine file with Brotli instead of gzip. It saves 2.9 MB of 18.7 MB before the title.
7. **WebGPU: wait.** Official Godot does not have it. It would bring us speed and richer glow, not a better drawing style.
8. **Consoles just became cheaper.** On 4 December the Godot Foundation received the console technology as a gift. Free tools are promised for 2027. Plan consoles for after that.
9. **Online play is possible with what we have.** Our rules gave bit-identical results on a computer and in a browser over 40,000 steps. Missing: saving and restoring a match in one step.
10. **Six small preparations keep every door open** (section 5). None needs a new engine.

## 2. Findings

### 2.1 What Godot can and cannot do in a browser today

| Question | Fact | Source |
|---|---|---|
| Which renderer? | Only Compatibility, on WebGL 2. "Godot currently does not support WebGPU" | [opened] S1, S2 |
| Newest version | 4.8, 10 December 2026. The first test version of 4.9 came on 23 December | [opened] S3, S4 |
| When is 4.9 finished? | No date. 452 of 767 listed items closed (59 percent) | [opened] S5 |
| 4.9's separate rendering thread | Draws one picture while the next is computed. On only for new projects. A comment in Godot's own problem list names delay among "the biggest ongoing issues". One extra frame: [search text], page not identified | [opened] S4, S53 |
| Threads | Optional. They need special server settings. The one-thread version "works very well on macOS and iOS too", the older threaded one "always had compatibility issues" | [opened] S1 |
| Preparing drawing programs (shaders) in advance | Not in Compatibility. The tools for it work only in the two stronger renderers | [opened] S6 |
| What Compatibility lacks | Bright-light range in 2D, smooth 2D edges, compute, own full-screen effect steps. Glow works | [opened] S2 |
| Memory a phone needs for a Godot web game | At least 2 GB, better 4 GB, for *simple* projects | [opened] S7 |
| C# in the browser | Not in official versions. We use GDScript, so this does not touch us | [opened] S8 |

### 2.2 Known problems that touch our game

I compared the open bug list with our own code.

| Problem | State | Do we use that part? |
|---|---|---|
| **iPhone: page crashes when sounds are played for long.** Reported on an iPhone 12, iOS 26.3, Godot 4.5.1, after 10 to 30 minutes. Playing sounds as "Stream" instead of "Sample" avoids it | Open since 25 Feb 2026 [opened] S9. Related leaks were repaired in 4.8 [opened] S10, S11. Whether that cures this one: **not found** | **Yes.** Our music uses Stream, all hits and menu sounds use Sample |
| **Android: moving figures vanish**, in Chrome, mostly from the second start on. Pixel 7a, 8a, Samsung A35 | Open since Sep 2025 [opened] S12. A second report was closed without a repair on 14 Sep 2026 [opened] S13 | **Yes.** Every fighter is such a figure |
| **Android: long first loading.** Pixel 5, Godot 4.7.2: drawing each material once took 15.6 seconds in one test project | Open [opened] S14. A rewrite planned for 4.9 cut the longest stall from 3.1 to 1.6 seconds on that phone. Its author had not yet tested it on the web [opened] S15 | **Yes.** We have about 20 shaders of our own |
| **iPhone: picture is lost** when a small 3D window sits inside the menu | Open since Dec 2024, no known cause [opened] S16 | **Partly.** Title, fighter select and move pages use a close relative of it |
| iPhone: rounded, smoothed boxes lose the picture | Open. Square corners avoid it [opened] S17 | No. Ours are already square and unsmoothed |
| Firefox on Linux: small hitches | Open since Oct 2026 [opened] S18 | Minor for phones |

**iPhone memory.** I found no limit published by Apple. Reports run from about 0.4 GB to 3 GB [search text] S19. In one test an iPhone 16 Pro killed a page in 4 of 4 runs [opened] S20. The player only sees the page reload.

### 2.3 Our own measurements today

Only the rules, on a copy of the game, with random presses.

| Test (10,000 steps per run) | Computer program | Chrome 159 |
|---|---|---|
| 2 fighters, average time per step, three runs | 0.079 / 0.080 / 0.076 ms | 0.202 / 0.145 / 0.126 ms |
| 4 fighters | 0.131 ms | 0.191 ms |
| Result fingerprint, 4 runs, compared at 5 points each | reference | **identical, all 20** |

What it means:
- **Computing the rules is not our problem.** One step may take 16.7 ms. We use about one percent of that.
- **Rollback is affordable.** Repeating 8 steps costs 8 x 0.158 = 1.3 ms here. If a phone is four times slower (my assumption), 5 ms of 16.7 [estimate].
- **Between browsers the results should match.** The web standard allows differences only in special cases such as invalid numbers [opened] S21, and the sine and power functions travel inside our own file.
- **Between a browser and an iPhone or Windows program they may differ,** because about ten places in our rules use sine, cosine or power, and each system brings its own version [judgement].

Limits: only Skip, only the test arena, no computer opponents, no real phone, a shared and busy machine.

| Loading | Size |
|---|---|
| Before the title today | 18.7 MB, 9.5 of it the engine (from `docs/PIPELINE.md`) |
| Engine file, gzip (today) | 9.62 MB [measured] |
| Engine file, Brotli | 6.67 MB [measured], 2.95 MB or 31 percent less |

For comparison: one web publisher advises about 8 MB at most, Facebook's instant games under 3 MB [search text] S22. In a survey of May 2026, 46 percent of web players had left a mobile game because it loaded too slowly [search text] S23. Even with Brotli we stay twice as heavy as the 8 MB advice.

### 2.4 The other engines, compared for *this* game

| Engine | In the browser, December 2026 | Smallest engine size | Cost | What a move would bring us |
|---|---|---|---|---|
| **Godot 4.8** | WebGL 2 | 6.7 to 9.6 MB [measured] | Free | - |
| **Unity 6.6** | WebGPU no longer experimental since 1 Sep 2026, but off by default [search text] S24 | About 2 MB after hard trimming, 7 to 11 MB as delivered (Unity 6.0, 2024) [opened] S25 | $2,310 per person and year above $200,000 income [search text] S26 | WebGPU, long console practice. New language, all pictures and menus rebuilt |
| **Unreal 5.9** | Browser building is new since 10 Dec 2026, experimental, C++ projects only, asks for iOS 27 [search text] S27 | Not found | 5 percent above $1 million per game [search text] S26 | Best console and online tools. For phones far too early |
| **Defold 1.14** | WebGL, WebGPU in progress [search text] S28 | About 3.3 MB [opened] S29 | Free | An engine file a third to half the size. Weak in 3D figures, no advantage in looks [judgement] |
| **PlayCanvas** | WebGPU with WebGL 2 as a fallback [opened] S30 | Not found | Free | Made for browsers. Consoles: not found |
| **Bevy** | Both | Not found | Free | Breaking changes "approximately once every 3 months" [opened] S31 |
| **Own web engine** | What we write | Smallest possible | Our own work | Full control, but menus, sound, stores and consoles would all be ours to build |

**Old advice corrected:** "Unreal cannot do browsers" is wrong since this month. It does not change our answer.

**What we would have to rebuild.** 11,558 lines of code. Rules and computer opponents: 3,590. Picture, menus, sound, input and tools: 7,934 = 69 percent, plus about 20 shaders [measured]. The models and the numbers would survive, because they live in our own files.

### 2.5 What engine changes cost others

| Game | Change | Result |
|---|---|---|
| Slay the Spire 2 | Unity to Godot after two years | 3 million sold in the first week, March 2026 [search text] S32 |
| Road to Vostok | Unity to Godot | 615 hours of work [search text] S33 |
| Sigil of Kings | Unity to Godot | Six months. Largest part: drawing code and shaders [search text] S34 |
| Caves of Qud | Unity to Godot, trial | About 14 to 16 hours to a first start, no finished version found [search text] S35 |
| Dreamfall Chapters | Unity 4 to Unity 5 | About four months and over $100,000. The director said it nearly ended the studio [search text] S36 |
| Football Manager 25 | Own engine to Unity | Cancelled 7 Feb 2025 after two delays, partly caused by the move [search text] S37 |

Two patterns [judgement]:
- **Drawing code and shaders cost most, rules that stand apart cost least.** Ours stand apart. That is our best insurance.
- **Those who moved had a hard reason:** a broken licence or a wall they could not pass. "The new one is nicer" is not on the list.

### 2.6 Phones as apps, computers, consoles

| Target | Facts |
|---|---|
| **Android and iPhone app** | Godot builds real apps. Two games fell from about 4 percent crashes to under 1 percent after repairs (April 2026). Official add-ons for the stores exist [opened] S38. Apple rejects apps that are only a packed website [search text] S39, so build a real app, do not wrap the page |
| **Computer, Steam Deck** | We already export Windows and Linux. If a Linux version exists, Valve tests that one [search text] S40. Deck measurements for Godot: **not found** |
| **PlayStation 5, Xbox Series** | The company W4 gave its console technology to the Godot Foundation on 4 Dec 2026. Free for developers the console maker has approved, "sometime in 2027" [opened] S41. Before: from $800 a year [search text] S42 |
| **Switch, Switch 2** | The Foundation is "actively working" on it [opened] S41. W4 has had a Switch 2 test version since 17 Oct 2025 [search text] S43 |
| **Proof** | Brotato, a Godot game, runs on phones, Switch, PlayStation and Xbox [search text] S44 |

Even with free tools, the console maker must approve us as a company and lend or sell a test device. Prices: not found.

### 2.7 WebGPU: what is really there

- **Players:** 86.7 percent of the world's browsers have it, 3.3 percent partly [opened, read twice] S45. iPhones need iOS 26 or newer. Firefox on Android does not have it.
- **Godot:** the official request is open since April 2023 and marked "implementer wanted" [opened] S46. Godot's plan page names WebGPU as a goal, without a date [search text] S47.
- **A volunteer's version** (May 2026) claims up to 5 times the speed of WebGL, measured on a very strong Mac [opened] S48. The same author writes about 15 seconds of preparation at the first start, "mostly (wip)" on phones, and no automatic tests [opened] S49. Another developer calls it dormant since 13 May [opened] S50. **Not for a released game.**

## 3. What the evidence does not show

- **How our game runs on any real phone.** Nothing here replaces that test.
- **Whether 4.8 cured the iPhone sound crash.** The report is open and was made on 4.5.1.
- **A released real-time fighting game in Godot with online play.** Not found. *Your Only Move Is Hustle* (2023) is a Godot fighting game, but in turns [search text] S54. Godot is not proven in our exact kind.
- **How much smaller a trimmed Godot would be.** The manual gives percentages for parts we need [opened] S51. We would have to build it once.
- **Whether Cloudflare hands out our cut-up engine file in Brotli.** Chrome cannot unpack Brotli inside a page yet [search text] S52, so the server must do it.
- Unity and Unreal facts come from search text, partly from blogs. Check them before any decision that hangs on them.

## 4. Options

| Option | Cost | Risk | What the player gets |
|---|---|---|---|
| **A. Stay, test, repair, then 4.9** (recommended) | Low | Low | A game that does not crash, starts faster |
| B. Stay and use the volunteer's WebGPU version | Medium, again with every Godot update | High: one author, silent since May | Perhaps smoother, but a longer first start |
| C. Stronger renderer for the computer version only | Medium: our colour code must be split, pictures approved twice | Medium: two looks to care for | Richer glow, cleaner 2D edges on large screens |
| D. Move to Unity | High: 69 percent rebuilt, yearly fee if successful | High: long time without visible progress | At first the same game |
| E. Move to Unreal | Very high | Very high for phones | Nothing on phones now |
| F. Own web engine | Very high | High: consoles and stores become our problem | Faster loading |

### Upgrades in order

The owner's order stands: foundation first. Steps 1 and 2 *are* foundation. The rest waits.

| # | When | Step | Done when |
|---|---|---|---|
| 1 | Now | **Phone test.** One iPhone, one Pixel or Samsung A-class phone, Chrome and Safari: 30 minutes of play, then close and open it three times | No reload, no missing fighter, first start noted in seconds |
| 2 | Now | **Brotli** for the engine file | About 15.7 MB before the title (18.7 - 2.95) |
| 3 | When it appears | **Godot 4.8.1** or later repair release | All tests pass, same fingerprints |
| 4 | 4.9 plus its first repair release | **Godot 4.9**, rendering thread left off | First start on Android measurably shorter, pictures unchanged |
| 5 | After the web release | **Computer version**, same renderer | Same look on Steam Deck |
| 6 | When people come back to play | **Real phone apps** | Under 1 percent crashes |
| 7 | When two people want to play from afar | **Online with rollback** | Same fingerprints on both sides for a whole match |
| 8 | With the art upgrade | **Option C as a trial** | The owner prefers it side by side |
| 9 | 2027 or later | **Consoles** | Approved by the maker, free tools exist |
| 10 | See triggers | **WebGPU** | Official in Godot |

### If X, then Y

| If | Then |
|---|---|
| The page reloads on an iPhone during step 1 | Play all sounds as Stream and compare. Price: slightly later sound |
| A fighter vanishes on an Android phone | Draw the figures without the engine's skeleton (our own code already computes the poses). No engine change |
| First start on a middle-class phone takes over 10 seconds after 4.9 | Build a trimmed Godot, combine shaders |
| The game stays under 60 pictures a second on a three-year-old phone at the lowest picture size | First fewer triangles and shaders. Only then think about technology |
| Rules use over 1 ms per step on a phone (8 repeats = 8 ms, half of the time we have) | Move the rules, and only them, into C++. Needs our own Godot build for the web |
| **Official** Godot has WebGPU, two repair releases old, and 95 percent of players can use it | Switch it on, keep WebGL 2 as the fallback |
| Free console tools are out and the web game has a loyal audience | Apply to one maker, PlayStation or Xbox first |
| A publisher demands consoles before the free tools exist | Pay a porting company. Do not change the engine |
| Two of these are true at once: official Godot without WebGPU by the end of 2028, a wall that players notice, a licence change | Rebuild one fighter in another engine as a trial. Decide after that, not before |

The limits in this table are my own first guesses.

## 5. Prepare now, so that every door stays open

1. **Keep the wall between rules and picture.** It is the reason why a move, online play and phones are possible at all. No engine types beyond simple ones in `game/src/sim/`.
2. **Save and restore a match in one step.** Today the rules can compute a fingerprint but not a copy. Online play, rewinding and "try again" in training need it. The later it comes, the more fighter code must be changed.
3. **Put today's fingerprint test into the regular checks:** same presses on the computer and in the browser, every fighter, every build. It ran in under a minute.
4. **Own sine, cosine and power for the rules,** about ten places. Then every device computes the same. Best done before balance values are final.
5. **One place for colour output.** The same small function for the Compatibility renderer is copied into three shaders and also used in scenery code. In one shared file, option C becomes a matter of one switch.
6. **Record replays as presses, plus game version and fingerprint.** Small files, good for bug reports, later the base for online play.

Also: write the exact Godot version into the build script, keep 4.7.2 as retreat, and never update the engine in the same week as new content.

## 6. Sources

"Opened" pages were read on 26 December 2026. The date is that of the content.

| Code | Link | What | Date | Seen |
|---|---|---|---|---|
| S1 | https://raw.githubusercontent.com/godotengine/godot-docs/stable/tutorials/export/exporting_for_web.rst | Godot manual, web | 4.8 | opened |
| S2 | https://raw.githubusercontent.com/godotengine/godot-docs/stable/tutorials/rendering/renderers.rst | Godot manual, renderers | 4.8 | opened |
| S3 | https://github.com/godotengine/godot/releases/tag/4.8-stable | Release 4.8 | 10 Dec 2026 | opened |
| S4 | https://raw.githubusercontent.com/godotengine/godot-website/master/collections/_article/dev-snapshot-godot-4-9-dev-1.md | 4.9 first test version, rendering thread | 23 Dec 2026 | opened |
| S5 | https://github.com/godotengine/godot/milestones | Work left for 4.9 | Dec 2026 | opened |
| S6 | https://raw.githubusercontent.com/godotengine/godot-docs/stable/tutorials/performance/pipeline_compilations.rst | Manual, shader stutter | 4.8 | opened |
| S7 | https://raw.githubusercontent.com/godotengine/godot-docs/stable/about/system_requirements.rst | Manual, requirements | 4.8 | opened |
| S8 | https://raw.githubusercontent.com/godotengine/godot-website/master/collections/_article/live-from-godotcon-boston-web-dotnet-prototype.md | C# in the browser | 9 May 2025 | opened |
| S9 | https://github.com/godotengine/godot/issues/116750 | iPhone sound crash | 25 Feb 2026 | opened |
| S10 | https://github.com/godotengine/godot/issues/106098 (repair: https://github.com/godotengine/godot/pull/123996) | Sound memory leak | 29 Oct 2026 | opened |
| S11 | https://github.com/godotengine/godot/pull/124857 | Sounds no longer copied each time | 5 Nov 2026 | opened |
| S12 | https://github.com/godotengine/godot/issues/110197 | Vanishing figures | Sep 2025 to Sep 2026 | opened |
| S13 | https://github.com/godotengine/godot/issues/122256 | The same, Samsung A35 | Aug to Sep 2026 | opened |
| S14 | https://github.com/godotengine/godot/issues/86731 | Slow shader preparation | Jan 2024 to Oct 2026 | opened |
| S15 | https://github.com/godotengine/godot/pull/124566 | Rewrite for 4.9 | Oct to Dec 2026 | opened |
| S16 | https://github.com/godotengine/godot/issues/100272 | iPhone, lost picture | 11 Dec 2024 | opened |
| S17 | https://github.com/godotengine/godot/issues/105945 | iPhone, rounded boxes | 30 Apr 2025 | opened |
| S18 | https://github.com/godotengine/godot/issues/124611 | Firefox hitches | Oct 2026 | opened |
| S19 | https://github.com/Nehanth/pooled/issues/207 (opened, reports 1.5 to 3 GB); https://www.gameunity.dev/2026/10/Fixing-Unity-WebGL-Crashes-Memory-Black-Screen-Guide.html (384 to 450 MB) | iPhone memory reports | Sep, Oct 2026 | both |
| S20 | https://github.com/frankhinek/webkit-wasm-compiler-memory-repro | iPhone page killed | 2026 | opened |
| S21 | https://raw.githubusercontent.com/WebAssembly/design/main/Nondeterminism.md | Where browsers may differ | current | opened |
| S22 | https://developers.facebook.com/docs/games/build/instant-games/game-performance ; https://docs.frvr.com/engines/unity/optimization/ | Load sizes | undated | search text |
| S23 | https://poki.com/blog/state-of-web-gaming-report-2026 | Player survey | 25 Jun 2026 | search text |
| S24 | https://app.cinevva.com/news/2026-09-01-unity-6-6-webgpu-production | Unity 6.6 and WebGPU | 1 Sep 2026 | search text |
| S25 | https://gist.github.com/aras-p/740c2d4f9977ce92b7de72b1394dd365 | Unity web sizes, by a former Unity engineer | Oct 2024 | opened |
| S26 | https://tech-insider.org/unity-vs-unreal-vs-godot-2026/ | Prices | 2026 | search text |
| S27 | https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-9-release-notes ; https://forums.unrealengine.com/t/unreal-engine-5-9-released/2880274 | Unreal 5.9 | 10 Dec 2026 | search text |
| S28 | https://defold.com/2026/05/04/Defold-1-12-4/ | Defold | 4 May 2026 | search text |
| S29 | https://raw.githubusercontent.com/defold/build-size/master/engine_report.csv | Defold sizes | 2026 | opened |
| S30 | https://github.com/playcanvas/engine | PlayCanvas | current | opened |
| S31 | https://raw.githubusercontent.com/bevyengine/bevy/main/README.md | Bevy | current | opened |
| S32 | https://pcgamer.com/games/card-games/slay-the-spire-2-ditched-unity-for-open-source-engine-godot-after-2-years-of-development ; https://www.gamingonlinux.com/2026/03/the-godot-powered-slay-the-spire-2-has-already-hit-over-3-million-sales | Slay the Spire 2 | 2024, Mar 2026 | search text |
| S33 | https://pcgamer.com/hardcore-survival-shooter-road-to-vostok-is-looking-really-good-after-switching-engines-from-unity-to-godot | Road to Vostok | 2024 | search text |
| S34 | https://byte-arcane.itch.io/sigil-of-kings/devlog/701930/unity-to-godot-port-complete | Developer's diary | 2024 | search text |
| S35 | https://fullcleared.com/news/caves-of-qud-developer-live-tweets-porting-game-to-godot | Caves of Qud | 2023 | search text |
| S36 | https://medium.com/@ragso/dreamfall-chapters-extreme-makeover-edition-or-the-rocky-road-to-unity-5-48e1f22ea62 | Director's own report | Nov 2015 | search text |
| S37 | https://www.pocketgamer.biz/sega-cancels-football-manager-25-over-development-challenges | Football Manager 25 | Feb 2025 | search text |
| S38 | https://raw.githubusercontent.com/godotengine/godot-website/master/collections/_article/godot-mobile-update-apr-2026.md | Godot on phones | 11 Apr 2026 | opened |
| S39 | https://developer.apple.com/app-store/review/guidelines/ | Apple rule 4.2 | current | search text |
| S40 | https://www.gamingonlinux.com/2022/02/valve-clarifies-how-they-test-native-linux-or-proton-for-steam-deck/page=2 | Steam Deck tests | Feb 2022 | search text |
| S41 | https://raw.githubusercontent.com/godotengine/godot-website/master/collections/_article/godot-foundation-receives-donation-of-console-porting-technology-from-w4-games.md | Console gift | 4 Dec 2026 | opened |
| S42 | https://automaton-media.com/en/news/open-source-game-engine-godot-to-make-console-porting-tools-free-of-charge-eliminating-fees-of-at-least-800-per-year/ | Old price | Dec 2026 | search text |
| S43 | https://www.w4games.com/blog/w4-games-news-1/w4-consoles-beta-support-for-the-nintendo-switch-2-87 | Switch 2 | 17 Oct 2025 | search text |
| S44 | https://wikimili.com/en/Brotato | Brotato's platforms | 2025 | search text |
| S45 | https://raw.githubusercontent.com/Fyrd/caniuse/main/features-json/webgpu.json (also https://github.com/gpuweb/gpuweb/wiki/Implementation-Status) | WebGPU in browsers | Dec 2026, 2 Oct 2026 | opened |
| S46 | https://github.com/godotengine/godot-proposals/issues/6646 | Request for WebGPU | since 6 Apr 2023 | opened |
| S47 | https://godotengine.org/priorities/ | Godot's plans | undated | search text |
| S48 | https://github.com/dwalter/godotwebgpu | Volunteer's WebGPU version | 10 May 2026 | opened |
| S49 | https://raw.githubusercontent.com/dwalter/godotwebgpu/webgpu-4.6.2/webgpu_site/FAQ.md | Its limits | 2026 | opened |
| S50 | https://github.com/davtamay/Godot_WebGPU/issues/24 | Weekly watch by another developer | 23 Nov 2026 | opened |
| S51 | https://raw.githubusercontent.com/godotengine/godot-docs/stable/engine_details/development/compiling/optimizing_for_size.rst | Manual, smaller Godot | 4.8 | opened |
| S52 | https://caniuse.com/mdn-api_decompressionstream_decompressionstream_brotli | Brotli inside a page | Dec 2026 | search text |
| S53 | https://github.com/godotengine/godot/issues/126031 | Known problems of the rendering thread | Dec 2026 | opened |
| S54 | https://steamdb.info/app/2212330 | Your Only Move Is Hustle | 2 Feb 2023 | search text |

Opened: 33 of 54 entries fully, one in part.
