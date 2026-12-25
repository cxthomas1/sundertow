# Research audit

25 December 2026. Covers notes 00 to 14 and `PIPELINE.md`. The auditor is an AI agent that did not write the notes, not an outside company.

## The answer first

**The research is broad and mostly honest, but it leans on one voice.** Everything on your list is covered. Only **design documents** is still thin. Where we could open a source again, the notes were right in 22 of 24 cases and off by one detail in the other two.

The weak spot is access. Only GitHub pages open on this machine. All other sites are blocked, so **nearly three quarters of the sources (633 of 868) were seen only as search text, not opened.** The notes mark this. What we did open is mostly Sakurai's subtitles and transcripts of talks. **Nobody here has watched a video.**

## Coverage

"Opened" is Sakurai episodes + other sources. "Search text" was never opened. Different sources, counted by a script from the marks in the notes, after this audit's additions. One source can count in several rows.

**Strong:** rests mainly on opened sources from several teams. **Adequate:** usable, but leans on search text or on one voice. **Thin:** too few opened sources to trust alone.

| Your list | Grade | Opened | Search text | Best three sources |
|---|---|---|---|---|
| Game design | Adequate | 12 + 2 | 138 | Sakurai 206 (characters through parameters), 218 (average is mediocre), 247 (amplify strengths and weaknesses) |
| How fighting games are made | Adequate | 14 + 5 | 87 | Skullgirls animation talk; Guilty Gear Xrd art talk; Sakurai 068 (parameters in brackets) |
| Sakurai's "Creating Games" | **Strong** (one voice by nature) | 145 cited | - | Note 08 reports 169 of 261 episodes read in full and the rest searched by keyword. Best: 029, 050, 068 |
| Talks and postmortems | Adequate | 56 + 40 | 165 | Volition, Vertical Slice Challenge; Rare, Sea of Thieves testing; NetherRealm, rollback |
| Pre-production to polish | Adequate | 51 + 16 | 100 | Volition talk; Sakurai 029 (spec changes); Eiserloh, camera shake |
| Design documents | **Thin** | 15 + 5 | 7 | Sakurai 038 (proposals); Sakurai 068 (specs); a retelling of Librande's one-page designs |
| Prototyping | Adequate | 10 + 4 | 34 | Barrett, rapid prototypes; Sakurai 046 (easy tuning); Sakurai 029 |
| Playtesting and balance | Adequate | 15 + 6 | 62 | Jaffe, PlayStation All-Stars balance; Naughty Dog playtests; de Jongh, "Evil Data" |
| Team and hand-offs, as a whole | **Strong** | 56 + 30 | 53 | Sakurai 050 (jobs); Skullgirls talk; Sakurai 225 (animator to designer) |
| - Director | Adequate, Sakurai only | 25 + 0 | 2 | Sakurai 050, 114, 158 |
| - Game design | Adequate, Sakurai only | 21 + 0 | 2 | Sakurai 036, 068, 247 |
| - Animation | **Strong** | 28 + 13 | 31 | Skullgirls talk; Xrd talk; Sakurai 036 |
| - Art | Adequate | 14 + 1 | 14 | Xrd talk; Sakurai 050, 236 |
| - Effects | **Strong** | 5 + 4 | 2 | Riot effects team talk; Xrd talk; Sakurai |
| - Audio | **Strong** | 5 + 6 | 1 | Killer Instinct audio; Turner, sound and feel; Sakurai 107 |
| - UI | **Strong** | 3 + 9 | 5 | The Division UI; DICE UI art; God of War Ragnarok UI notes |
| - Programming | **Strong** | 4 + 6 | 2 | NetherRealm rollback; Killer Instinct CPU fighter; GGPO guide |
| - QA | **Strong** | 5 + 4 | 1 | Sea of Thieves; Retro City Rampage; Sakurai 208 (bug testing) |
| Platform fighter mechanics | Adequate | 3 + 3 | 68 | Ultimate calculator code; hitstun script with measurements; SmashWiki (search text) |
| Cel-shading | Adequate | 0 + 11 | 95 | Xrd talk; Hi-Fi Rush talk (GDC 2024); Godot documentation |

Before the audit, the cel-shading file rested on **no** opened source for the look itself.

## Sample check: 32 claims drawn at random

| Result | Count |
|---|---|
| Confirmed in the cited source | 22 |
| Confirmed in another opened source, cited page blocked | 2 |
| Right idea, one detail wrong, now fixed | 2 |
| Could not open | 6 |
| Wholly wrong | 0 |

- **Confirmed (22).** Sakurai: 029 (two claims), 036 (two claims), 043/123, 046, 050 (two claims), 067, 068, 107, 158, 206, 225, 234, 236. Others: The Division UI, Borderlands 3 slider, Sea of Thieves test mix, short click before sounds, Godot script reloading, flash safety rule.
- **Confirmed elsewhere (2).** Xrd edited normals; Godot 2D skeletons.
- **Detail wrong (2).** Sakurai 248 and Killer Instinct sound, see below.
- **Could not open (6).** A new search agreed on three: Xbox text size, Slap City, Guilty Gear Strive menus. It gave only related coverage for two: Street Fighter 4 aims, Arc System Works job advert. It did not find the sixth again: Schell Games, "answer 'What do you think?'". That one is now marked unconfirmed.

**What this does not prove:** the sample says little about search-text claims in general, because we cannot open them.

## Corrected

All marked [CORRECTED] in the notes.

1. **Note 10:** Skullgirls cut a *super move* from 45 to 29 frames, not a punch. The punch went from 7 to 6. This was plainly wrong. Found by reading the talk, outside the sample.
2. **Note 05:** Hi-Fi Rush needed two key lights in the end, not one. Also outside the sample.
3. **Note 08:** Sakurai spoke of children's *well-being*, not privacy.
4. **Note 12:** "within milliseconds" was not said about Killer Instinct.

## Added

- **05:** how Xrd and Hi-Fi Rush really shade, with a method for clean face shadows.
- **13:** how three studios playtest, where they disagree, and a check for "which fighter will everybody pick?" to run on our CPU matches. Its script is not written yet.
- **09:** six lessons on vertical slices, two on documents. **10:** newcomers in fighting games. **14:** camera shake and group camera.
- **03:** a list of the formulas that match the calculator's code.

**One gap in the plan, not changed:** gate G4 in `PIPELINE.md` sets no speed budget. Volition did not fix theirs early, and Saints Row 1 ran at 10 to 15 frames a second three weeks before launch.

## Still unverified

- **Smash frame data, weights, speeds, shield and ledge numbers.** Wiki search text only. The formulas are checked, but against a fan calculator, not Nintendo.
- **Riot, Capcom, Rivals of Aether, MultiVersus, Sirlin and Valve.** Search text only.
- **Librande's own talk on one-page designs,** and any real studio design document.
- **Everything visible only on screen in the talks.** Transcripts are made by machine and miss slides. Some talks were read only in part. The notes say which.
- **Our own limits and targets.** They are guesses until you have played.

## What would help most

Allow these sites for this project, in this order: `www.ssbwiki.com`, `ultimateframedata.com`, `dragdown.wiki`, `media.gdcvault.com`, `www.gamedeveloper.com`, `2xko.riotgames.com`. Or watch two talks yourself: Guilty Gear Xrd (https://www.youtube.com/watch?v=yhGjCzxJV3E) and Skullgirls (https://www.youtube.com/watch?v=Mw0h9WmBlsw).
