# 09. Phone and web players

26 December 2026. Question: what must our web release do in the first 60 seconds, the first day and the first week, and which numbers tell us that it works, without collecting personal data?

**Marks.** [opened O1] = read on the page. [search S1] = only seen as text in a search result, weaker. [estimate] = own calculation, shown. [our data] = from our own files. [our choice] = judgement, nobody has tested it.

**How far to trust this.** As far as we tried, this machine opens only GitHub and the developer sites of Apple and Google. So browser and store rules are solid. **What players say, and nearly all numbers from Poki, CrazyGames and GameAnalytics, is search text** (one Poki paper is on GitHub and was read). Pages were mostly read as extracts, not line by line. Checked and corrected on 26 December, see section 6.

## 1. The answer in ten lines

1. **The first 60 seconds:** title within 5 seconds if we can, never later than 10. A fighter moves one tap later, first KO within 60. One tap from the title into a fight: Skip against an easy opponent. No account, no fighter choice, no install request, no lesson page before it.
2. **The start is our weakest point.** We load 18.7 MB and then rehearse a whole match behind the loading picture. Cut both before adding content. The two cures we know are not enough for 5 seconds (section 2.5).
3. **Keep the thumb stick and the buttons, no swipe controls.** They fit a platform fighter and Apple's advice. Test five buttons, without HEAVY, against today's six.
4. **Touch first, controller as a gift.** Everything must be winnable with thumbs. Online, keep touch and controller players apart by default.
5. **The first day:** a second match in under 4 seconds, saving after every match, and after match three the offer "Put it on your home screen".
6. **The first week:** give a reason to return before day 7, because after seven days of browsing without a tap on our page Safari may delete the save.
7. **Sharing is our only free advertising.** Every link needs a picture and must open straight into a fight. Today our page has no preview picture.
8. **Main risk: iPhones.** Sound crash, memory, no true full screen, no vibration. Thirty minutes on two real phones come before any release.
9. **Measure with counts, never with people.** Seven numbers are enough. Judge nothing below 500 new players.
10. **App stores later, as real apps built by Godot, not as a wrapped web page.** Apple refuses "a repackaged website".

## 2. Findings

### 2.1 Control schemes on touch screens

| Game | How it is played | Praised | Hated |
|---|---|---|---|
| Street Fighter IV, iPhone, March 2010 | Pad on the screen, four buttons, movable | "Surprisingly responsive" [search S1] | "Clearly inferior" to real buttons [search S1] |
| Brawlhalla, phones, Aug 2020 | Stick and buttons, movable, controllers | Free layout, controllers [search S2] | Standard layout "horrendously positioned", dodge hard to do, touch players at a disadvantage [search S2, S3] |
| Smash Legends | Stick plus four commands, 3 minute matches | "Incredibly responsive" [search S4] | Players miss a block button [search S4] |
| Flash Party | Movable buttons, controllers | Free layout, played tutorial [search S5] | Technical problems [search S5] |
| Brawl Stars, 2017 to 2018 | From tapping to two sticks, sideways | Changed for better return rates, says Supercell [search S6] | Upright version was a hindrance [search S6] |
| Skullgirls Mobile | Taps and swipes, no pad on purpose. **Jumping was taken out for it** [search S7] | "Everything is responsive" [search S7] | "Unresponsive", losses that feel unfair [search S7] |
| Mortal Kombat / Shadow Fight 2 | Taps and swipes / stick | Not found | More control wanted / touch "abysmal" [search S8] |

**What this says.** Swipe schemes leave no room for free movement: Skullgirls gave up jumping. We cannot, because jumping and coming back to the stage are half of our game. The complaints are about standard layouts, missing defence buttons and unfair opponents more than about sticks.

**Against our first impression:** a 2019 talk on Brawl Stars was announced with the claim that, by the player numbers, any of six versions could have worked [search S6]. The six are versions of the controls *and* of the reward system together. So this is only a hint that the scheme alone does not decide success.

**Thumbs on glass are slower.** In a 2010 study players finished a level 42 percent faster on a Nintendo DS than on an iPhone, died far less often and preferred its buttons [search S9]. One game, twelve people, old devices.

**Apple's advice, June 2025** [opened O1], next to our state:

| Apple says | We have [our data] | Verdict |
|---|---|---|
| Stick appears "wherever the player lands their thumb" | Yes | Keep |
| Frequent buttons at least 44 x 44 points | 62 to 92 | Good |
| Pictures of the action, not letters like A or X | Picture and word | Good |
| Press must be seen, heard and felt | Seen | iPhones cannot vibrate from a web page [opened O2]. Add a soft click |
| Hide what cannot be used now | Ultimate appears only when full | Good |
| Avoid pressing several buttons at once. Its example: hold the attack button for the stronger attack | ATTACK and HEAVY are separate. A flick + ATTACK already gives the heavy attack | Test: leave out HEAVY |

**Not grab = shield + attack.** That is the double press Apple warns of. Our rules know it already, but on our glass both buttons lie under the same thumb, so a player with two thumbs could no longer grab out of the shield. Keep the GRAB button [our data, our choice].

**Button size** [estimate]. Research asks for 9.2 to 9.6 mm for thumbs [search S10]. On an iPhone with 460 dots per inch and 3 dots per point our smallest button is 62 x 3 / 460 x 25.4 = **10.3 mm**. Enough, **but only at full height.** Our page shrinks all buttons with the height of the window (height / 390, at least 0.8) [our data]. With Safari's bars on the screen, for example at 340 points, 62 becomes 54 points = **9.0 mm**; at the lower limit 50 points = **8.2 mm**. Apple's 44 points are 7.3 mm. **Goal: no fighting button under 58 points on the glass (9.6 mm), also in the browser tab.** Today GRAB, ULTIMATE and SHIELD miss it there.

**Accidents.** Jumping by pushing up is off in our settings: right. Quick flicks have a price, says Sakurai: "when you dash by accident" [opened O3]. Offer their sensitivity in the options.

### 2.2 Controllers on phones

- Browsers support them, but a controller is found only after a button on it is pressed [opened O4]. Write "Press any button on your controller".
- **Share of phone players with a controller: not found.** Apple warns that not everybody has one [opened O1].
- Reviewers found Brawlhalla on phones much better with one [search S2]. Call of Duty: Mobile answered the unfairness in 2019 by matching touch players with touch players [search S11].

### 2.3 How long and how often people play

| Number | Value | Source |
|---|---|---|
| One visit to a phone game, middle of all games, 2025 data | about 3.1 to 3.5 minutes | [search S12] |
| Same, best quarter | 5.2 minutes | [search S12] |
| Same report a year earlier, middle | 5 to 6 minutes | [search S12], perhaps counted differently |
| Play time a day, middle | about 12 minutes; another summary says 22 | [search S12], not settled |
| Goal in an engine maker's guide for Poki | 5 minutes or more; 7 to 10 is very strong | [opened O5] |
| Average game on Poki, its own guide | 6 minutes or more | [search S33] |
| Successful games on CrazyGames | often 10 minutes or more | [search S14] |
| One visit to CrazyGames in the US, May 2025 to May 2026 | 30 minutes, several games together. Time away from the keyboard counts too | [search S13] |

**For us:** a match with two lives takes about 1.5 to 2.2 minutes, with three lives 2.3 to 3.4 (report 08). A visit of 3.5 minutes holds about two short matches or one long one. **Two lives is right for phones.**

### 2.4 How many come back

| | Next day | Day 7 | About day 30 | Source |
|---|---|---|---|---|
| Phone games, middle | about 22% | just under 4% | 0.7 to 0.8% | [search S12] |
| Phone games, best quarter | just above 30% | 6 to 7% | 1.6 to 1.8% | [search S12] |
| Strong web games on CrazyGames | **10 to 15%** | not found | not found | [search S14] |
| Fighting games on phones | not found | not found | not found | |

**This corrects report 04.** It says: if fewer than 1 in 10 return after a week, improve the game first. If that means day 7, the bar is above the best quarter of all phone games. Use section 2.9.

### 2.5 Loading time

| Fact | Source |
|---|---|
| Share of visitors who start playing, Poki: at least 65% before a review, **70% is its average game**, above 80% exceptional | [search S15, S33] |
| **Games that arrive as one big program file, like ours:** Poki says of Unity that even well packed ones reach about 60 to 65% | [search S33] |
| Poki's advice: about 5 MB before the start, 8 MB in all; after 10 seconds people leave | [search S33] |
| Same, guide for Poki: 65% or more. "Can the player start having fun within ten seconds?" | [opened O5] |
| Stickman Hook: 40 MB, 29.5 seconds: 50% started. Rebuilt with 6 MB, 3.7 seconds: 72%. Cannon Clash with 2.4 MB: 81% | [search S15] |
| Poki, 174 games, **played on computers only**, 2019: with 10 MB about 80% saw the loading through in the US, 70% in Brazil, under 60% in Egypt. Below 10 MB every megabyte counts | [opened O24] |
| Websites, not games. BBC: 10% of users lost for every extra second. Google 2016: 53% leave after 3 seconds | [opened O6], [search S17] |
| CrazyGames: at most 50 MB at the start, 20 MB for its phone front page | [search S18] |

**Our 18.7 MB** [estimate]: 18.7 x 8 = 149.6 megabits.

| Connection | Seconds only for loading |
|---|---|
| World median on phones, about 110 to 113 megabits a second, 2026 [search S19] | 1.3 |
| 20 | 7.5 |
| 10 | 15 |

Then the program has to start. In a browser on our machine without a graphics chip the rehearsal match alone took 12 to 26 seconds [our data]. A phone is faster, how much is unknown.

**What to expect** [estimate]: a straight line between the two Stickman Hook points gives 72 - (18.7 - 6) x 22 / 34 = **about 64 percent**. One game, two points: a direction, not a forecast. It fits Poki's 60 to 65 percent for Unity games. We may lose a third or more before the first fight.

**Two cures our teams already named:** show the title first and rehearse in small steps behind the menu; pack the program better (2.9 MB less, report 05).

**They are not enough for 5 seconds** [estimate]. 18.7 - 2.9 = 15.8 MB take 6.3 seconds at 20 megabits, before anything starts. If starting takes 1.5 seconds (a guess), 3.5 seconds are left = **8.75 MB before the title**. The packed program alone is 6.7 MB, so **only about 2 MB of pictures, letters and sound may come before the title**, today it is about 9. The rest has to load while people look at title and menu. From the second visit on the game starts from the phone itself [our data], so this is a problem of the first visit.

### 2.6 Safari and other traps on phones

| Fact | What we do |
|---|---|
| Safari deletes what a page stored after seven days of browser use without a tap on it [opened O7] | Home screen, transfer code (report 02) |
| Home screen apps have their own storage, progress from the tab stays behind [search S20]. **But since iOS 17.2 cookies are copied when the page is put on the home screen** [opened O25] | Write the save into a cookie at the moment we show the guide. The new app reads it at its first start. About 83 characters are enough (report 02). To be tested on a real iPhone |
| The icon opens the fixed address in our own settings file, not the page the player was on [opened O26, our data] | So a transfer link will most likely **not** reach the home screen app. Keep it for moving to another phone |
| Since iOS 26 every page on the home screen opens like an app [search S21]. Safari never offers it by itself [opened O8] | Our own picture guide |
| Links in Instagram or TikTok open in a small browser of their own, where "Add to Home Screen" may be missing [search S22] | Let people play, then say "Open in Safari to keep your progress" |
| True full screen exists on the iPad, **not on the iPhone** [opened O9]. Safari cannot lock the picture sideways [opened O10] | Home screen version is the full picture |
| Links from chats open **upright**. We then show "Turn your phone sideways" [our data]. The guide for Poki wants phone games to work upright [opened O5] | One more step in the first ten seconds. Show "Turn your phone" already **while loading**, and make the first fight playable upright. We have an upright layout: test it |
| Low Power Mode halves the pictures: 30 instead of 60 on a 60 Hertz screen. Strong heat does the same [opened O11] | Our rules keep the right speed and the picture size is not cut for nothing [our data]. Feel must be tested |
| Sounds played for 10 to 30 minutes crashed the page on an iPhone 12, Godot 4.5.1, still open [opened O12]. Another open report: an iPad after 10 to 15 minutes [opened O13] | Our hits use the affected way of playing, the music does not [our data]. Test, switch if needed |
| Developers report reloads above about 300 MB of memory [search S23], others only from 0.4 to 3 GB (report 05). No official limit found | We counted 350 to 375 MB before the last savings [our data] |

### 2.7 How people find web games

- Portals are large. Poki: over 100 million players a month (June 2026) [search S24]. In its survey of 2,000 web players in the US and UK, 62% had downloaded or bought a game they first met on the web, and 54% often play with friends or family [search S24].
- **The price:** Poki prefers to be the only web page with the game. Its own page says seven years, others say five [search S25].
- **A platform fighter can be big in a browser:** Super Smash Flash 2, free, was reported at 400,000 plays a day in 2012 and over a million on one day in January 2013 [search S34]. But it was a fan game with Nintendo's famous fighters, on computers. We have to earn that attention with our own.
- Quiet launches stay quiet: "barely anyone came", wrote one team. Another web game reached 130,000 players a month without marketing, then fell to 90,000, or 50,000 by the author's second account [search S26].
- On itch.io the better games (better than 70 of 100) were played by 37% of visitors in the browser, but only by 6% where a download was needed [search S27]. The best single case was 67%.
- **Share of players who come through a friend's link: not found.** Nor is there a solid test of preview pictures. They cost us little, so make one.

### 2.8 From web page to app stores

| Point | Google Play | Apple App Store |
|---|---|---|
| Fee (report 04) | $25 once | $99 a year |
| Quick way | A thin app that opens our page in Chrome. Allowed, same limits as the browser [opened O14] | A thin app around the page. Apps must go "beyond a repackaged website" [opened O15]. One developer reports ten refusals [search S28, not found again] |
| Better way | Godot builds a real app: bundle file and own signing key [opened O16] | Godot builds a real app, **only on a Mac with Xcode** [opened O17] |
| Waiting time | New private accounts: 12 testers for 14 days in a row [search S29] | Review, can be repeated |
| Technical bar | Android 16 as target since 31 August 2026 [opened O18]. Less visible above 1.09% crashes or 0.47% freezes, or 8% on one phone model [opened O19]. Later also below 20 pictures a second [opened O20] | Complete app, privacy page, no new code loaded later [opened O15] |
| Extra | Voluntary "Level Up" programme asks for 10 achievements, 60 pictures a second, full controller **and** keyboard or mouse support, Google's own overlay, tablets, PC, and free reward pieces that Google hands out [opened O21]. Too much for a first version, and the rewards touch our rule that pieces are earned in the game | |

### 2.9 The numbers that tell us it works

**Counting without knowing anyone.** The phone keeps the day of its first visit for itself. It sends only bare counts, such as "a visit on day 1, iPhone, browser tab, version 12", each kind once. No name, no number for the person, no internet address kept by us, no company besides our host. *Came back next day* = "day 1" counts today, divided by "day 0" counts yesterday.

Cloudflare's counting service is free up to 100,000 entries a day and keeps them for three months [opened O22, O23]. At 10 entries a visit that is 10,000 visits a day [estimate]. At the moment even more is not billed [opened O22].

**The law.** In the EU even reading a date from the phone may need consent. France exempts pure audience counts if people are told and can refuse [search S30]. A similar EU rule is being negotiated [search S31]. So: one honest sentence, an off switch, and a lawyer's look before release.

| Number | Alarm | Works | Very good | Basis |
|---|---|---|---|---|
| Saw the title, of all who opened the page | under 60% | 70% | 80% | Poki, whose 2019 number ends where the loading ends |
| Started a fight, of all who opened the page | under 50% | 65% | 75% | [our choice]. Stricter than Poki's number: title and one tap come on top |
| Finished the first match, of those who started | under 60% | 75% | 85% | [our choice] |
| Started a second match, of those who finished one | under 40% | 60% | 75% | [our choice] |
| Average play time per visit | under 3 min | 5 min | 8 min | Guide for Poki (5 is its lower limit, 6 its average), GameAnalytics |
| Back the next day | under 7% | 12% | 20% | CrazyGames, GameAnalytics |
| Back at least once on days 1 to 6 | under 12% | 20% | 30% | [our choice] |

**Health, watched beside it:** page reloads during a match, below 1% of visits; matches with more than a quarter of pictures slower than 34 thousandths of a second (Google's measure [opened O20]), below 5% [our choice]; seconds to the title in three groups (under 5, 5 to 15, over 15).

**Why days 1 to 6 and not day 7:** Safari may have deleted the date by then, and a returning player would look new. For the same reason we will count slightly too many new players.

**How many players before we believe a number** [estimate], error = 1.96 x square root of (p x (1 - p) / n):

| New players | A true 20% shows as | A true 4% shows as |
|---|---|---|
| 100 | 12 to 28% | useless |
| 500 | 16.5 to 23.5% | 2.3 to 5.7% |
| 2,000 | 18.2 to 21.8% | 3.1 to 4.9% |

### 2.10 What the release has to do

| When | It must | Not |
|---|---|---|
| **0 to 5 s** (10 at worst) | Show name, hero and "Turn your phone" at once from a few small files, then the title | An empty bar |
| **One tap later** | FIGHT, then Skip moves | Fighter select, logos, questions |
| **Up to 60 s** | Weakest opponent. Three hints by doing: move, attack, launch. First KO by the player | More than eight words at once |
| **1 to 5 min** | Result, rematch ready, one next goal, other three fighters offered | Reward windows on top of each other |
| **After match 3** | Home screen offer that takes the save along (cookie), once, with "Later" | Asking on arrival |
| **First day** | Ladder with one fighter, saved after each fight. "Share this fight": the link opens the same fighters against the computer | Forced sharing, e-mail |
| **First week** | The Daily, no streak. A visible next cosmetic. On day 3 to 5 at the latest one friendly reminder in the game to secure the save | Notifications nobody asked for |

## 3. What the evidence does not show

- **No numbers for a free platform fighter in a phone browser,** and none for Godot games on the portals. No return rate, no play time. Our limits are borrowed.
- Poki and CrazyGames write about their own, mostly simple games, and they profit from the story that the web is growing.
- The reviews of touch controls are mostly from 2010 to 2020. Our own newest layout has not been judged by a person on a phone.
- How many players put a web game on their home screen: **not found.** Chrome says only that installs more than doubled after a new design [search S32].
- Whether Godot 4.8 cured the iPhone sound crash: not found.
- Whether Apple would accept a wrapped game page today: no proven case, for or against.

## 4. Options

| Option | Cost | Risk | What the player gets | Advice |
|---|---|---|---|---|
| **A. Own page, shared by link** | $0 to 5 a month | Nobody finds it | Everything, no advertising | **Yes, first** |
| **B. Title before rehearsal, better packing** | Small | A first effect may stutter | Seconds less waiting, how many is unknown | **Yes, before release** |
| **B2. At most 2 MB of pictures and sound before the title, the rest behind the menu** | Medium: the data has to be cut in two | A tap on FIGHT may have to wait on a slow line | Title in about 5 seconds at 20 megabits | **Yes, before release** |
| **C. Five buttons, without HEAVY, against six** | Small: flick + ATTACK works today | The heavy attack is found later | Less clutter, larger buttons | **Test with the owner and five newcomers** |
| **D. Home screen guide that takes the save along by cookie; transfer link for a new phone** | Medium | Some ignore it. Cookie way untested by us | Progress is safe, bigger picture | **Yes, before release** |
| **E. Counting without persons** | Small, free service | Law still moving | Nothing seen, better updates | **Yes, before release** |
| **F. One portal without exclusivity** | Their software, advertising | Off style, sharing may be restricted | Plays where they already are | Later, as a test, only if A stays small |
| **G. Exclusive portal deal** | Our own page would have to go | Five to seven years bound | Large audience | **No** |
| **H. Google Play, real Godot app** | $25, two to three weeks | 12 testers | Vibration, safe save, own icon | When next day is 12% or more |
| **I. App Store, real Godot app** | $99 a year, access to a Mac | Refusal, repairs | As H | After H |
| **J. Page wrapped as an app** | Small | Refusal by Apple, no better picture | Only an icon | **No** |

**Why the web release may fail, most likely first** [our choice]: people leave while loading; the iPhone reloads the page; the first opponent beats them; touch feels late; nobody hears of it; the save is gone. The first four can be tested on two phones with five newcomers.

**Decisions for the owner:** (1) May we count visits without persons, with an off switch? (2) Which iPhone and which cheap Android phone can we test for 30 minutes? (3) Is a Mac within reach for a later App Store version?

## 5. Sources

All read or searched on 26 December 2026. MDN = Mozilla's manual, WebKit = Safari's program code, both on GitHub.

**Opened**

| No. | What | Date |
|---|---|---|
| O1 | Apple, game controls: https://developer.apple.com/design/human-interface-guidelines/game-controls.md . Also read: https://developer.apple.com/videos/play/wwdc2026/358/ (2026) and Designing for games, same guidelines | June 2025 |
| O2 | MDN data, vibration, share, storage: https://raw.githubusercontent.com/mdn/browser-compat-data/main/api/Navigator.json | current |
| O3 | Sakurai 154, Flick Input: https://raw.githubusercontent.com/flossbud/sakurai-game-design/main/episodes/transcripts/154-flick-input.md | 2022 to 2024 |
| O4 | Godot, exporting for the web: https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/export/exporting_for_web.rst | current |
| O5 | Defold, best practices for Poki: https://raw.githubusercontent.com/defold/extension-poki-sdk/master/docs/best-practices.md | current |
| O6 | Google, why speed matters: https://raw.githubusercontent.com/GoogleChrome/web.dev/main/src/site/content/en/fast/why-speed-matters/index.md | July 2020 |
| O7 | MDN, storage and deletion: https://raw.githubusercontent.com/mdn/content/main/files/en-us/web/api/storage_api/storage_quotas_and_eviction_criteria/index.md . Code: https://raw.githubusercontent.com/WebKit/WebKit/main/Source/WebKit/NetworkProcess/Classifier/ResourceLoadStatisticsStore.cpp | current |
| O8 | Web Almanac 2025, web apps: https://raw.githubusercontent.com/HTTPArchive/almanac.httparchive.org/main/src/content/en/2025/pwa.md . Also MDN, installing: https://raw.githubusercontent.com/mdn/content/main/files/en-us/web/progressive_web_apps/guides/making_pwas_installable/index.md | 2025, current |
| O9 | MDN data, full screen: https://raw.githubusercontent.com/mdn/browser-compat-data/main/api/Element.json | current |
| O10 | MDN data, locking the direction: https://raw.githubusercontent.com/mdn/browser-compat-data/main/api/ScreenOrientation.json | current |
| O11 | WebKit, picture rate: https://raw.githubusercontent.com/WebKit/WebKit/main/Source/WebCore/platform/graphics/AnimationFrameRate.cpp and AnimationFrameRate.h | current |
| O12 | Godot 116750, iPhone sound crash: https://github.com/godotengine/godot/issues/116750 . Older, closed: issue 107390 | Feb 2026 |
| O13 | Godot 110187, iPad crash: https://github.com/godotengine/godot/issues/110187 | Sept 2025 |
| O14 | Google, web page as an app: https://developer.android.com/develop/ui/views/layout/webapps/trusted-web-activities . Tool: https://github.com/GoogleChromeLabs/bubblewrap | current |
| O15 | Apple, review rules: https://developer.apple.com/app-store/review/guidelines/ | 16 Oct 2026 |
| O16 | Godot, Android: https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/export/exporting_for_android.rst | current |
| O17 | Godot, iOS: https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/export/exporting_for_ios.rst | current |
| O18 | Google, Android version: https://developer.android.com/google/play/requirements/target-sdk | 2026 |
| O19 | Google, quality limits: https://developer.android.com/games/optimize/vitals | 2026 |
| O20 | Google, slow sessions: https://developer.android.com/google/play/vitals/slow-session.md.txt | current |
| O21 | Google, Level Up: https://developer.android.com/games/guidelines | 2026 |
| O22 | Cloudflare, counting service, prices: https://raw.githubusercontent.com/cloudflare/cloudflare-docs/production/src/content/docs/analytics/analytics-engine/pricing.mdx | current |
| O23 | Same, limits: `analytics-engine/limits.mdx` | current |
| O24 | Poki, Size Matters, paper for the W3C: https://raw.githubusercontent.com/w3c/games-workshop/master/papers/size-matters.html (added by the checker, was S16) | 2019 |
| O25 | Apple, Safari 17.2, what is new (entry 104438319): https://developer.apple.com/documentation/safari-release-notes/safari-17_2-release-notes (added by the checker) | Dec 2023 |
| O26 | MDN, start address of a web app: https://raw.githubusercontent.com/mdn/content/main/files/en-us/web/progressive_web_apps/manifest/reference/start_url/index.md (added by the checker) | current |

**Only search text.** The tool sums up several pages at once. Where two links stand together we cannot always say which holds the number.

| No. | What |
|---|---|
| S1 | https://gamesradar.com/street-fighter-iv-iphone-review , https://kotaku.com/street-fighter-iv-iphone-review-a-party-for-one-5494850 (2010) |
| S2 | https://ee.pocketgamer.com/articles/084083/brawlhalla-review-a-mobile-port-done-right/ , https://www.148apps.com/reviews/brawlhalla-review (Aug 2020) |
| S3 | https://www.taptap.io/ru/post/1763892 , https://apps.apple.com/au/app/brawlhalla/id1491520571 (players) |
| S4 | https://www.pocketgamer.com/smash-legends/smash-legends-mobile-vs-pc-comparison , https://apps.apple.com/app/id1492660284 |
| S5 | https://www.pocketgamer.com/flash-party/review/ , https://m.taptap.io/post/4966022 |
| S6 | https://toucharcade.com/2018/03/21/brawl-stars-landscape-balance-update-attempts-to-improve-long-range-brawlers/ , https://gdcvault.com/play/1025751 (talk, 2019), https://classcentral.com/course/youtube-designing-two-tasty-cores-three-times-over-the-case-of-brawl-stars-158077 |
| S7 | https://www.pocketgamer.biz/skullgirls-hidden-variable-interview/ , https://giantbomb.com/wiki/Games/Skullgirls_Mobile , https://www.metacritic.com/game/skullgirls-mobile-version/ (reviews, added by the checker) |
| S8 | https://apps.apple.com/hk/app/mortal-kombat/id949701151 , https://phonearena.com/news/4-iOSAndroid-fighting-games-that-are-times-better-than-Mortal-Kombat-X_id68576 |
| S9 | Zaman, Natapov, Teather, 2010: https://www.csit.carleton.ca/~rteather/pdfs/fp2010.pdf |
| S10 | Parhi, Karlson, Bederson, 2006: https://www.microsoft.com/en-us/research/?p=155150 |
| S11 | https://blog.activision.com/call-of-duty/2019-11/Announcing-Controller-Support-for-Call-of-Duty-Mobile |
| S12 | GameAnalytics, January 2026: https://gamedevreports.substack.com/p/gameanalytics-mobile-and-pc-game , https://voxbooster.com/blog/mobile-game-retention-rate-statistics-2026 , https://www.gamigion.com/2026-mobile-pc-gaming-benchmarks-report-by-gameanalytics/ . Year before: https://gamedevreports.substack.com/p/gameanalytics-mobile-gaming-benchmarks |
| S13 | https://www.gamespress.com/Browser-game-platform-CrazyGames-releases-extensive-analysis-of-US-bro (2026) |
| S14 | https://docs.crazygames.com/resources/basic-launch-metrics/ (Nov 2026) |
| S15 | https://poki.com/blog/how-we-made-cannon-clash-load-fast-and-boosted-conversion (70 and 80 percent, Cannon Clash), https://poki.com/blog/what-makes-high-quality-browser-game (May 2026), https://poki.com/blog/building-web-browser-games-2026 (June 2026) |
| S17 | https://blog.google/products/admanager/the-need-for-mobile-speed/ (Sept 2016) |
| S18 | https://docs.crazygames.com/requirements/technical/ |
| S19 | https://www.statista.com/statistics/896779/average-internet-connection-speed-worldwide/ |
| S20 | https://bugs.webkit.org/show_bug.cgi?id=181849 |
| S21 | https://webkit.org/blog/17333/webkit-features-in-safari-26-0/ (Sept 2025) |
| S22 | https://frontendmasters.com/blog/the-pitfalls-of-in-app-browsers/ , https://dev.to/jplogix/escaping-instagrams-in-app-browser-on-ios-and-why-its-so-hard-58om |
| S23 | https://forum.godotengine.org/t/game-crashes-randomly-on-ios-devices-html-export/114043 and other threads there (2024 to 2026) |
| S24 | https://poki.com/blog/state-of-web-gaming-report-2026 , https://mobidictum.com/the-state-of-web-gaming-study/ (June 2026) |
| S25 | https://sdk.poki.com/bonus , https://sdk.poki.com/deals |
| S26 | https://www.indiehackers.com/post/6d51341527 , https://dev.to/yitao/post-mortem-how-my-web-game-hit-130k-mau-with-0-marketing-and-survived-an-adsense-ban-883 |
| S27 | https://howtomarketagame.com/2025/05/12/benchmark-itch-io-traffic/ |
| S28 | https://developer.apple.com/forums/thread/806726 |
| S29 | https://support.google.com/googleplay/android-developer/answer/14151465 |
| S30 | https://www.cnil.fr/en/sheet-ndeg16-use-analytics-your-websites-and-applications |
| S31 | https://ppc.land/eu-council-agrees-4-month-cookie-re-ask-wait-for-digital-omnibus-talks/ (autumn 2026) |
| S32 | https://developer.chrome.com/blog/pwa-install-features (about 2021) |
| S33 | Poki's guide for developers: https://developers.poki.com/guide/how-testing-works , https://developers.poki.com/guide/reading-results , https://developers.poki.com/guide/web-engine , https://developers.poki.com/guide/requirements-quality (added by the checker) |
| S34 | https://handwiki.org/wiki/Software:Super_Smash_Flash (added by the checker) |

**To make this stronger:** allow `developers.poki.com`, `poki.com`, `docs.crazygames.com`, `www.gameanalytics.com`, `webkit.org` and `www.pocketgamer.com` for this project, then check the numbers marked S12 to S15 and S33.

## 6. Checked

26 December 2026, by an AI agent that did not write the report. `poki.com` and `docs.crazygames.com` do not open here, so market numbers got a second search instead. **Result: honest work, nothing invented. The rules of browsers and stores were right. Two pieces of advice were wrong and are changed.**

**Read on the page and right:** Safari's seven days; no vibration, no full screen and no sideways lock on the iPhone; half the pictures in Low Power Mode and in strong heat; both Godot crash reports; the guide for Poki; Apple's advice on touch buttons and its rule on repackaged websites; Google's crash limits, Android 16 and slow sessions; Cloudflare's free counting; a Mac for iOS; Sakurai 154; BBC. Our own data: 18.7 MB, 12 to 26 seconds, 350 to 375 MB, no preview picture, sounds and music played in different ways.

**Right in a second search:** GameAnalytics (22%, just under 4%, 0.7 to 0.8%, 3.1 to 3.5 and 5.2 minutes), CrazyGames 10 to 15% and 50 / 20 MB, Stickman Hook, Poki's 100 million, 62% and 54%, its seven or five years, the DS study, thumb sizes, 12 testers for 14 days, home screen apps in iOS 26, the French rule and the EU talks, Call of Duty: Mobile.

**Corrected**
1. Grab = shield + attack was called Apple's advice. Apple advises the opposite. The test is now "without HEAVY".
2. The transfer link would most likely not reach the home screen app. Apple copies cookies since iOS 17.2: new way.
3. "Title in 5 seconds" did not fit the two cures. Now with a sum and a goal: 2 MB before the title.
4. 10.3 mm holds only at full height. In a browser tab our smallest button is 8.2 to 9.0 mm.
5. Poki's 65% is its lower limit, 70% its average, and its 2019 number ends before our title. One number added to the table.
6. Added: Poki's 60 to 65% for games with one large program file.
7. Brawl Stars: six versions of controls and rewards, not six control schemes.
8. itch.io: 37 against 6 percent instead of the single best case.
9. The game with 130,000 players: 90,000 or 50,000 later, two accounts.
10. Google's Level Up asks for much more than the three points named.
11. World median on phones: date open, 110 to 113.
12. Skullgirls gave up jumping for its swipes. Super Smash Flash 2 was missing.

**Not found again:** "horrendously positioned" (Brawlhalla), the ten refusals by Apple. **Not checked:** S5, S8, S17, S22, S23 and the quiet launch in S26.

**Still open:** nobody has tried the cookie way, the upright layout or the loading time on a real phone. No number exists for Godot games on the portals.
