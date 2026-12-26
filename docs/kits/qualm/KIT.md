# QUALM. Light of a dead star

**Status: built in the simulation** (26 December 2026, see section 15: where it differs from the sections above it, section 15 and the files in `game/data/fighters/qualm/` win). Villain, power user, light and tall. Numbers live in `fighter.json` and `moves.json`; if this page and the files differ, the files win. Units u, frames at 60 per second, `f17` = first hit on frame 17. Hair, face and clothes are not described here: three designs are being drawn. What the rules need from the drawing is in `LOOK.md`.

**Pitch.** The light of a star still arrives when the star is long gone. So does her blow: it lands, and half a second later it lands again, from where she no longer is.

**The ten seconds.** Send her light past the opponent. Float back and wait until they stand between. One calm gesture throws them into the light, and the light throws them back. Finish, or be far away. Then her light has to come home, and for a moment she has only one blow like everybody else.

**The question every ten seconds:** where is my light, and who stands between us?

## 1. Three versions, one choice
| | A. Everything echoes | B. Puppet strings | **C. One late light (chosen)** |
|---|---|---|---|
| Idea | Every heavy and special leaves an image that repeats it later | She holds fighters and things in the air and throws them | One image, sent or left on purpose, repeats her next blow once |
| Player thinks | Nothing, it happens by itself | "Do I catch them?" | "Where do I put it, what do I give it?" |
| Seen in 3 seconds | No, images everywhere, worse with four players | Yes | Yes, never more than one image per Qualm |
| Opponent's say | Little, hits from old places | None while held | Leave the line, break it, topple her, or use the shield |

C keeps the best of the other two: a second blow (A) and one lane that moves people (B). **Holding the button sends the light ahead.** Without that she had to walk past the opponent first.

## 2. The three things around her: one object, one job
| Object | Job | When it is missing |
|---|---|---|
| **The moon**, the large piece of a broken moon. The stolen star shard burns inside it | Every heavy blow, b air, d air, the way home. **It grows in Go Big** | Never |
| **The comet** | Every quick blow. Falls in the neutral special | Back before the move ends |
| **The small shard** | Never strikes. It carries the late light | **With her: a blow can still arrive twice. Gone: the light is out there** |

- They hit and she does not. Her hands point, the objects obey, and in every contact pose there is clear air between hand and object.
- They are pictures, no bodies: they cannot be hit, except the moon in Go Big. Only the `echo` and the falling `comet` are things in the simulation.
- When she shields, all three close in front of her inside the shield. With the light out, one gap stays open. That is a picture: the shield is the same.
- Anything else that floats near her is dust: small, close to her, never dashed, never filled, never a hit.

## 3. The rules of the late light
1. **Down special, LATE LIGHT.** Tap: the light stays where she is. Hold: it glides ahead, at most 54 u, through everybody, harmless. She stands still meanwhile.
2. It always looks at her. If she stands in it, it looks where she looks.
3. **It repeats her next blow, once,** 30 frames after her own blow lands or would have landed. Not jabs, grabs, throws, ledge and get-up attacks. A held heavy counts from the release. Go Big is never repeated.
4. The repeat is always **one ring**, drawn in full from the moment it is loaded. Ring and damage: `echo` in each move.
5. It ends when it is used, called back (**GO DARK**, down special again), after 6 s, broken, or when a hit topples her. Then the small shard has to come home: 75, 30, 30, 120 and 75 frames.
6. **Anybody can break it, it has 6 hit points.** One tilt, three jabs, one flying boot of Skip, two shots of Humph or High Five. Every hit counts with its own damage, a shot once per pass.
7. If another kit removes it, the kit notices in the same tick and she waits the 120 frames of a broken one.

**What to teach a beginner:** *send it as far as it goes, and a sideways blow comes back. Keep it here, and an upward blow happens twice.* Against somebody who presses nothing (weights 80 and 100), f tilt, dash attack, all heavies, n air, f air and the lane connect at 15%. D tilt never throws far enough for a light sent all the way. At 0% d heavy, n air and f air fall short of a far light. At 30% f heavy and u heavy already throw too far. From 45% only n air and the lane still reach it: now it guards her slow moves and closes a space.

## 4. Floating
She hangs 1.4 u above the floor in every state and never touches it. That is a picture: for the rules she stands, and can be hit like anybody else. Knocked down, she lies flat a hand's breadth above the floor. At the ledge she hangs in the air, with the moon resting on the edge. No footsteps.

**Hover:** keep jump held for **6 frames after the top** of a jump, or press jump while falling with no jumps left (starts at once). She stands on the air for at most **48 frames per airtime**, at 0.6 of her air speed, and can use air attacks, the comet and the lane there. An attack never starts a hover, it only keeps one that runs. It comes back on the floor or the ledge, not from being hit. Let go or fast-fall to end it. Under her runs a thin orbit line in three parts, they go out one by one, 16 frames each.
Measured: letting go up to 5 frames after the top gives a normal jump of 58 frames. Holding on gives 111.

## 5. Moves
**One law for all effects: a dashed line means "not yet". A filled stroke means "it hurts, exactly here". Nothing hurts without a filled stroke.** Two shapes only: the **needle** (comet: blunt head, pointed tail) and the **sickle** (moon: hard outer edge, points towards the opponent). Fill: near-black core, hard edge in her cold light, one thin white line. Never red or orange, never purple. The fill is the hit area; a tail outside it is a thin line without fill. On 2s, gone in 8 to 12 frames.
Sound: glass for the comet, a low bowed synth note for the moon, softer or harder by `level`. She makes no effort sounds.

| Move | Job | Wind-up, each a different shape | Contact pose | What strikes, and its stroke |
|---|---|---|---|---|
| jab 1, 2, 3 f8, 6, 8 | Says stop. Slow but long | Closed hand at the breastbone, elbow in | Two fingers open; back of the hand; flat palm | Comet: short needle, needle back, one round burst |
| dash attack f10 | Catches a retreat | Leans back as if on a chair, legs ahead | Both palms press down, hips lead | Comet skims the floor ahead of her: low needle |
| f tilt f9 | Main poke, throws into the light | Hand across to the other shoulder, profile thin | Arm long, back of the hand out, she looks away | Comet: one long flat needle, 2 to 21 u |
| u tilt f7 | Starts the double upward | Chin down, one hand low at the hip | Arm straight up | Comet climbs in front of her: standing needle |
| d tilt f8 | Safest on a shield | Knees fold sideways, she sinks | Points at the floor, chin high | Comet: needle along the floor |
| f heavy f17 | KO to the side | **The moon swings far behind her, body a bow leaning back** | Arm thrown open, the moon stands upright 17 u ahead | Moon: tall sickle |
| u heavy f12 | KO up, covers a landing | **The moon under her like a bowl, both palms up at the hip** | Arms straight up in a V, moon flat overhead | Moon: lying sickle that rises |
| d heavy f11 | Clears both sides at once | **Arms crossed on her chest. The moon parts along its break, one half high left, one high right** | Arms at her sides, wrists out, perfectly straight | Both halves slam down beside her: two sickles |
| n air f6 | Get off me | Curls up, knees to chest | Opens like a star, head back | Comet once round her: a filled ring at the edge of the hit circle. Inside it hurts too, but nobody gets inside without touching the ring |
| f air f12 | Combo end | Both hands above the far shoulder | Two hands wipe down and forward | Comet: bent needle, top to front |
| b air f11 | KO in the air, long | None behind her: one thumb lifts, legs swing forward | **She does not look round.** Thumb over the shoulder | Moon: one long sickle, 20 u behind |
| u air f9 | Juggle | Arms hang, chin down | Wrists crossed overhead | Comet: an arch over her, front to back |
| d air f16 | Sends down off stage | Knees up, one palm at the ear | Palm straight down, body a plumb line | Moon: a post under her, 1 to 13 u |
| grab f9, dash grab f12 | Beats a shield | Hand opens, fingers down | Fingers close. They hang between moon and comet, touched by nothing | Two closing lines **without fill**: it holds, it does not hurt |
| pummel | | | Fingers tighten | The two objects move a hand's breadth closer |
| f, b throw | Off the stage | Palm turns; draws half a circle | Palm out; arm swings overhead, she looks elsewhere | |
| u throw | She hovers below, they have to come down past her | One finger lifts them | The finger snaps up | |
| d throw | Puts them low in front of her | Two fingers | Two fingers press down, they bounce | |
| get-up, ledge attack f17, f22 | Make room | Rises flat like a board; hands appear first | Both palms low; one long wipe | Comet: two low needles; one long one |

**No throw of hers leads to a certain hit** (all four air attacks, single and double jump after up throw, short and full jump after down throw, 0 to 80%; every start frame on Skip, every third on Humph and High Five). Up throw is a question: she waits below, they choose when to fall. Her sure hits come from the light.

**Neutral special, COLD COMET.** Job: danger at range, and off the ledge. She raises a hand and a dashed vertical line stands 16 u ahead, with a mark where it ends. Hold: it moves away, up to 64 u. Let go: 15 frames later the comet falls down the line through all platforms to the main floor. Standing people bounce up, people in the air are driven down. Wind-up shape: one arm high, the body a tall L. Contact: the palm drops to her hip. Sound: a high thin tone, silence, impact. Blind spot: everything nearer than 10 u.
On the floor it lifts 4 u at 0% and 22 u at 120%. On somebody coming home 88 u out it ends 18% of cases at 0% damage, 46% at 40, 71% at 60, 81% at 80.

**Side special, TIDE.** Job: puts people where she wants them. Two dashed lines run 40 u along the floor for 19 frames, then everything between them slides about 20 u: away from her, or **towards her if the stick is pulled back before frame 14**. From frame 14 the dashes run in that direction, so both players see it 6 frames ahead. The push is the same at every percent and never topples. They are free 5 frames before her. Pushed or pulled into a waiting light, the ring comes **14 frames after they are free**: shield, jump, both rolls and spot dodge all get out, and they may wait 11 frames with shield, roll and spot dodge, 5 with the jump. Somebody who does nothing is hit.
Free shots in the lane hang still for 45 frames and then go on. She never turns them round. Only real shots: never a jet, a hatch, a comet or an enemy ring. A pull moves loose things too, Skip's lying boot about 47 u. Wind-up: a slow bow with one arm out, open hand for push, closed for pull. A short hop clears it. The lane counts as a hit against an enemy light that is only loaded and breaks it.

**Up special, MOONRISE.** Job: getting home. The moon comes under her like a bowl and lifts her about 58 u, steered a little. The start knocks people up. Wind-up: she folds, both hands low. Contact: hands together, eyes up. No protected frames. From deep below the ledge she does not come back.

**Down special, LATE LIGHT / GO DARK.** Section 3. Wind-up: one hand flat on her chest, completely still. Then the hand opens and the small shard leaves with her image. To call it back she closes the hand. With nothing to call back the hand stays closed and the HUD window flickers once.

**Ultimate, SECOND ECLIPSE.** Two halves of a moon, each as tall as the platforms are high, rise from below and stand 62 u left and right of the place she aims at (60 frames to aim, a dashed frame on the floor). They close, it is dark, and everybody inside is held. They open. She has already turned away. Then the light of the first eclipse arrives, and it closes again, harder. Whoever escaped the first must stay out for the second: same place, 46 frames later. Dodge: leave the frame, jump over 80 u, or roll or air dodge through the first closing.
KO from 63% on Skip, 73% on Humph, 83% on High Five (damage before the first closing). She is protected for 153 frames, up to frame 162. From then on she can be hit, 20 frames before the second closing and 34 after. A hit there does not stop it, it only comes about 10 frames later.

## 6. Things on the stage
| Article | Life and speed | What the opponent can do |
|---|---|---|
| `echo` | 360 frames. 3.6 u per frame while sent. Standing in the air is allowed | Pass through it. Break it (6 damage). Leave the line between it and her. Shield or parry the ring. Topple her |
| `comet` | Falls 15 u per frame from 62 u above her, 4 to 9 frames | 20 frames of warning. Walk out, shield, parry, or come close to her |

**The late light in four pictures.** Idle: a flat outline of her figure, see-through, in the **player's** colour, with the real small shard turning slowly at chest height. Loaded: her contact pose of that very moment is stamped on it, turned round, and a dashed ring shrinks to its true size in 30 frames. Strike: ring filled for 5 frames, exactly the hit circle. Broken: the outline splits along three straight cracks and goes out, the shard drifts home. Sound: loading is two glass tones going **up**, the strike is the same two going **down**, an octave lower. You can hear a light behind you. Off screen: a small shard at the picture's edge. Last 90 frames: every second stroke of the outline is missing.
**Four players:** one outline and one ring per Qualm at most. Outline thickness half of a fighter's, no fill, drawn behind all fighters. Shape tells danger, colour only tells whose it is: her cold light may lie close to player colours 2 and 4.

## 7. HUD window (64 x 64)
One thin tilted orbit with a large disc in the middle (she) and a small disc on it (the light). `ready`: small disc filled, touching the large one. `idle`: small disc at the far end of the orbit, outline only. `loaded`: a short bar of light runs along the orbit from the large to the small disc in 30 frames. `strike`: small disc filled. `rest`: no small disc, the orbit line draws itself again from nothing to full. Below, three short bars for the hover, 16 frames each. Works without colour: place, outline and line length carry it.
`vars`: `echo` ("ready", "idle", "loaded", "strike", "rest"), `rest` (frames), `hover` (frames left), `hovering`, `line` (x while aiming the comet), `lane` (1 or -1), `aim` (x of the ultimate).

## 8. Name and originality
**Qualm**, a sudden doubt: the moment you notice that it has already happened. Keep it: short, one syllable. Other names: **Nadir** (the point of the sky under your feet), **Perigee** (the point where a moon comes closest), **Elapse** (time that has run out). Penumbra was dropped, several characters have that name. One web search, no trademark check.

| Closest known character | What is close | Outline | Colour | Idea | Moves |
|---|---|---|---|---|---|
| Rosalina | Tall, light woman of the stars, something that orbits her and hits, gravity, a star-like lift | No wide gown, no wand, no crown, no round friendly star at her side. Broken, pointed pieces | Near black and cold star light, no pale turquoise | A thief of a star, not its keeper | The light is no second body: it hits once, 30 frames late, from the other side. TIDE moves people, it does not call things to her. No small stars shot forward |
| Syndra | Floating woman, dark objects round her, a push that sends things | Objects are broken moon pieces and a comet with a tail, **never dark round balls** | No purple | Late light, not power without limits | Nothing is left lying to be thrown or pushed. Her push moves people, never her own objects, and never stuns |
| Mewtwo | Floating, calm villain who moves people with the mind | A person. No tail, ears, neck tube, round finger tips | No lilac or grey-lilac | She took what she has, nobody made her | No charged ball, no flip or reflect, no vanishing, no stun stare |

Near misses: Zed (a left image copies attacks: ours is one, slow, breakable, she never changes places with it), Scarlet Witch (moves things with glowing red hands: our force is flat, hard, cold, and the hands never glow and never wiggle), Sigma (stops shots: ours hang and go on). Her four specials together (a falling comet on a chosen line, a lane that pushes or pulls, a lift, an image that repeats once) match no set we know. From memory and wiki pages: **compare with pictures before the sculpt**, above all with the first two, because the space theme brings her closer to them.

## 9. Who she is
- She did not wait until a shard chose her. She took one. She does not want to light the star again: she wants to be the only light left.
- **Menace is stillness.** She moves one hand at a time, never hurries, never raises her voice, and looks down at everybody. The objects are fast, she is slow.
- **Voice:** low, close, slow. "You are looking at the past." "It has already happened." "Too late." When she is hurt: one short breath.
- **Idle:** hands behind her back, rises and sinks 0.4 u in 100 frames, the three objects go round her once in 200 frames. Every few seconds one of them stops for 10 frames, points at the opponent, and goes on.
- **Walk, run:** upright glide, only what hangs loose moves. Running, she leans forward like a falling line, one hand behind her back. She stops at once, the objects do not. **Crouch:** she sinks and folds her legs under her.
- **Shield:** she does not flinch, one hand raised. **Hurt:** the calm is gone at once, arms and legs everywhere, the objects lose their orbit. Then it closes over her again.
- **Taunt:** she opens a hand, the star shard comes out of the moon and burns above it, then she closes the hand and it is dark for half a second.
- **Victory:** she turns away and leaves. Her image stays, looks at the player, and goes out last. **Defeat:** hands behind her back, she looks at the winner's shard, not at the winner.
- **Entrance:** a point of light in the empty sky. The three objects arrive first, she arrives 30 frames later.

## 10. For the CPU
- **Distance:** wants 25 to 55 u. Nearer than 14 u: n air, d heavy, grab or away with hover, never jab first.
- **Send:** `echo` "ready", opponent 26 to 60 u away on the floor and not running at her: hold down special 25 frames (full). Tap when they are above her or when she lands near them.
- **With the light out:** opponent between: f tilt inside 18 u, lane push from 18 to 44 u, dash attack from 20. Under 30% and close, light on her spot: u tilt or d tilt. After a ring that hit: the table in section 11, first choice by percent.
- **Comet:** opponent 20 to 64 u away and standing, landing or hanging near the ledge. Hold (distance - 16) / 1.6 frames. Not when they are closer than 20 u.
- **Lane pull:** only if the light stands behind her, or the opponent is at the ledge with his back to the stage. **Hold shots:** a shot comes in and is 15 to 45 u away.
- **Go dark:** when the light is more than 80 u away or nobody has been near its line for 2 s.
- **Up throw,** then stay below with hover. **Off stage:** hover only while higher than the ledge, up special before 85 u below it. New jobs for `ai.json`: `send`, `line`, `lane`. It must be able to hold a special for n frames.

## 11. Three combos and their price (trial simulation, weights 80 and 100, no input from the victim)
| Combo | When | Damage | Price |
|---|---|---|---|
| **Caught Between:** full send, f tilt, *ring*, f heavy (safer: f tilt again) | 0 to 40% | 36% (26%) | 39 frames standing still first. The light is spent for 75 frames after the ring. Misses from 45% |
| **Twice Up:** tap, u tilt, *ring*, jump, f air or u air | 0 to 20% | 26% (24%) | Needs somebody next to her, where she is weakest |
| **Last Arrival:** full send, n air, *ring*, u heavy | 20 to 60%; at 80% a KO on weight 100, but Skip (80) already flies out of reach | 30% | She must jump at them with an 8 damage move. A shielded u heavy leaves her 26 frames behind |

A lane push into the light is **not** a combo: everything gets out (section 5). If somebody sleeps through it, f tilt (22%) or f heavy (30%) follows, a KO from 80%.
Without the light her longest true string is 2 hits (500 random strings each against Skip and High Five), no KO under 30%.

## 12. Counterplay, and the answers to the main fears
- **Up close she is slow.** First jab on 8, up heavy out of shield on 12. Tall and light: easy to juggle, gone early.
- **Hiding behind traps:** one light, 6 s, 6 damage. Comet and lane need her to stand still, and one jump clears them. A toppling hit takes the light too, so running at her is always right. A script that only backs off, sends, falls and pushes lost all 17 matches against the level 7 CPU (3 KOs to 51).
- **Hovering for ever:** 48 frames per airtime, shown under her, no refill from hits. Longest time off the floor with random input: 248 frames, Skip 258.
- **Unseen hits from behind:** 30 frames of ring and a rising sound every time, more for slow moves. The light is harmless until she strikes.
- **Being thrown about:** only the lane moves people, about 20 u, and five answers work after it. Grabs can be mashed out of as with anybody.
- **Too much on screen:** one outline, one ring, one line, three objects with one job each. The dashed or filled law. No loose particles.
- **At the ledge:** send her low. From about 100 u below she is lost (80 u from very far out). Her way up is slow, straight and unprotected.

## 13. For the kit script
All of this ran in a trial copy. Hooks of today are enough, plus the **one shared field** that the review decided for all kits: `var shot := false` in `sim_article.gd`, true only while a thing is a free flying shot.
- **Lane:** holds `a.shot` with a hit in it, nothing else. A pull moves things that are `hurt`, have no hit and are no shot. Her own `echo` and `comet` keep `shot = false`, so no hatch can send them back. There is no `vars.ult` rule any more.
- **Pointer to the light:** first thing in `tick`: `if light != null and not light.alive:` drop it and rest for `rest_broken`. Tested idle, loaded and striking.
- Hover: `stat()` gives 0 for `gravity` and `fall` while hovering. `hold` counts frames with jump held after the speed has turned to 0 or below, only in jump, double jump and fall. Use up the pending jump press, or she jumps on landing.
- Holding (comet, light): `move_frame` puts `f.move_frame` back by one while special is held.
- `echo.at` = frame that loads, else the first hit frame. **The lane loads on 21, one frame after its hit, on purpose:** then her own freeze counts too and the ring comes 10 frames later. `echo` in a move is one circle. Set radius and offset of the ring only on the strike frame: before that they are the body that can be broken. All rings share the hit id `echo`, so they go stale together.
- Breaking: `article_hurt` for fighters, a distance check in the kit for articles. Both take `hit.damage` off `hp`; the same article counts again after 12 frames at the earliest.
- Pull: `modify_hit` turns `hit.dir` round (comment for `kit.gd` in the review). Keys: `line {hold_frame, near, far, speed, max, below}`, `lane {turn_until, hold_shots}`, `send {frame, speed, max}`, `call {frame}`. Ultimate: `first` and `stomp` are the two closings at `impact` and `again`, `safe_until` = last protected frame, `rise` = distance of the halves.
- `steps` have empty `at` lists: she makes no footsteps. Their `len` is a placeholder until the glide is animated. `big_bones`: `moon` 1.0.
- `fx` names: `qualm_` plus `leave load strike crack break home lost dark hover hover_end line comet lane_push lane_pull held rise ult_rise ult_clap`.
- **View:** pose `hover` while `vars.hovering` and not in a move (same place as `_off` for Skip). The light can use `FxGhost.snap` twice: when it leaves, and on the load frame, mirrored.
- Code words are plain on purpose (`echo`, `comet`, `moon`, `lane`, `line`, `send`, `call`), so a new theme does not change them.

**Knobs, in this order.** Is the light fun and fair? `delay` 30 (24 makes it more certain), `rest_used` 75, `hp` 6. Lane unfair: `echo.at` first, then its `bkb` (18 pushes 19 to 20 u, 10 pushes 13 to 14 u). `set_kb` does little (12 to 6: 16 u). Comet too strong off stage: `bkb` 22, `kbg` 55.

## 14. Review
| Point | Answer |
|---|---|
| Lane into a waiting light | Done. `echo.at` 21, five ways out, push and pull, against all four bodies at 0, 50 and 100% |
| Press kills too early | Done. `bkb` 22, `kbg` 55 |
| Lane holds only real shots, dead pointer | Done, with the shared `shot` field |
| Faster heavies, same damage | Done. f 17 of 53, up 12 of 49, down 11 of 49. Jab stays f8 as her weakness |
| Two state signs, no loose debris that confuses | Done with three objects, one job each (section 2), new strokes, new HUD sign |
| Close to Scarlet Witch | Force is flat, hard and cold, hands never glow or wiggle. New nearest ones after the theme change: section 8 |
| Ultimate earliest of all, protected longest | Done. `stomp.kbg` 52, `safe_until` 162 instead of 182 |
| Breaking the light too cheap for shooters | Done. Shots count with their damage, `rest_broken` 120 |
| Wrong knob named | Done, knobs measured again above |
| Hover starts by habit | Done. 6 frames after the top. Still to test on a phone |
| Ring only 2 to 4% of her damage in CPU play | Not changed. Still so. The grey fight has to answer it with people, first knob `delay` 24 |
| One height | 19 u. Hair, cloak and the three objects are never a hurtbox |
| d throw, jump, u air is a shared route | Not hers: it connects at no percent before the victim can act. Up throw into hover is a wait below them, not a sure hit |
| Rest after use 75 or 60 | Stays 75. The reviewer's last set had 60: over the same 20 matches against High Five that gave 4:16 instead of 3:17, no more than chance. It stays a knob |

**CPU against CPU, level 7, today's CPU plus small helpers, no tuned `ai.json`.** Few matches, so read them as a direction, not as balance:
| Against | Result | Note |
|---|---|---|
| Skip | 2:8 | |
| High Five, set of the review | 4:20 | The reviewer's own copy: 4:16 on the first 20 of the same seeds, his report said 11:19 on others |
| High Five, newer moves and body | 3:9 | His new `kit` block was replaced by the old one so that the old trial script runs |
| Humph, set of the review | 7:7 | |
| Humph, his files of today | 8:0 | Only 8 matches, his numbers of today on the trial script of the review |

She loses to Skip and High Five here and beats today's Humph. This CPU does not know how to use the light (ring: 2 to 4% of her damage), so a part of it is the player, not the kit. **Do not tune her by these numbers before `ai.json` knows section 10.** Afterwards this is the first thing to measure again.
**Not tested:** feel and speed at real time, readability on screen with four players, touch, whether 30 frames is the right wait, whether people like the light at all.

## 15. In the game
Built: `game/src/sim/kits/qualm.gd`, `game/data/fighters/qualm/` (`fighter.json`, `moves.json`, `guide.json`, `ai.json`, `anim.json` with lengths only), tests `game/tests/t_qualm.gd`, measuring tool `game/tests/qa_qualm.gd` (`-- ko`, `ring`, `price`, `lane`, `loops`, `home`, `soak <seed> <minutes>`). `fighter.json` and `moves.json` in this folder stay as the paper version. All rules of section 3 to 5 are in, unless this section says otherwise.

### What HUD, effects, sound and view read
**`f.vars`, always there**
| Name | Meaning |
|---|---|
| `echo` | `ready` (with her), `idle` (out, waits), `loaded` (will strike), `strike`, `rest` (shard on its way home) |
| `rest`, `rest_of` | frames until it is home, and out of how many (30, 75 or 120): the filling of the window |
| `hover` | frames of hover left, 48 to 0: three orbit parts of 16 |
| `hovering` | she stands on the air now: pose `hover` when no move runs |

**`f.vars`, only while it lasts** (ask with `has`)
| Name | Meaning |
|---|---|
| `line`, `line_y` | COLD COMET, frame 9 to 23: x of the dashed line, and y where it ends (floor, or 30 u below her off the stage). `line` moves while the button is held and stands still after that |
| `lane` | TIDE, from frame 14 on: 1 push, -1 pull. Before that the direction is open, draw the dashes without one |
| `aim` | SECOND ECLIPSE, from its start to its end: x of the place |

**Things (`sim.articles`)**
| Kind | `vars` |
|---|---|
| `echo` | `state` (`idle`, `loaded`, `strike`), `left` (frames to live while idle, the last 90 blink), `hp`, `hp_max`, `move` (whose blow it repeats), `ring_at` (from `pos`), `ring_r`, `ring_in` (30 to 0: the ring shrinks to `ring_r`), `t`. `facing` = where it looks. `vel` is not zero while it is being sent |
| `comet` | `floor` (y where it ends), `down` (0 while it falls, then counts: it lies there 6 frames, harmless) |
| `eclipse` | the two halves: each stands `gap` u left and right of `pos`; `part` 0 rising, 1 between the closings, 2 after the second; `radius`, `height`. It is only a picture, the blow comes from the kit |

**Events.** All `fx`, with `fighter`, `at`, and `name` =
| Name | When, and what else it carries |
|---|---|
| `qualm_leave`, `qualm_sent` | the light leaves her; it stands. `far`: it was sent |
| `qualm_load` | her blow is stamped on it, 30 frames before the ring. `move`, `radius` |
| `qualm_strike` | the ring. `move`, `radius` |
| `qualm_crack`, `qualm_break` | hit but still there, `left` 0 to 1; broken |
| `qualm_home`, `qualm_dark`, `qualm_lost`, `qualm_empty` | too old; called back; a toppling hit took it; called back with nothing out |
| `qualm_hover`, `qualm_hover_end`, `qualm_rise` | hover begins, ends; MOONRISE starts |
| `qualm_comet_falls`, `qualm_comet` | it starts at the top; it lands, also when it hits nobody |
| `qualm_lane_push`, `qualm_lane_pull` | direction decided, 6 frames before the hit. `at` to `to` is the lane, `radius` |
| `qualm_held` | a shot hangs still. `article` |
| `qualm_ult_rise`, `qualm_ult_clap` | halves appear; a closing. `radius`, `second` |

Besides the shared `move`, `hit`, `block`, `ult_start`, `ult_hit` (`second`), `ult_end`. A hit of the ring has `id` `echo`. There is no event for the start of the comet's line: `move` with `n_special`, then `vars.line`.

### What differs from the paper, and why
| What | Paper | Now | Why |
|---|---|---|---|
| Angle 361 | 361 | `auto` | TUNING.md |
| Charge of the heavies | 60, x1.4 | 48, x1.35 | TUNING.md |
| f heavy | 18, 28 + 97 | 16.5, 30 + 84 | ended Skip at 69 from the middle, now 90 (edge 65, full charge 60 and 41) |
| u heavy, d heavy | 15, 14 | 14, 12.5 | 86 on Skip; 103, at the edge 75 |
| f tilt | 9.5, 35 + 97 | 9, 46 + 70 | throws far enough for a far light at 0% and not too far at 30%. It is no way to end a fight any more (175%) |
| u tilt | 7.5, 38 + 112 | 7, 44 + 92 | same: the ring on her own spot connects at 15% |
| Other blows | jab 2.5 2.5 5, dash attack 10 / 7, d tilt 6.5, n air 8, f air 11.5, b air 13.5, u air 9.5, d air 12.5 / 9 | 2.3 2.3 4.5, 9 / 6.5, 6, 7.5, 10.5, 12.5, 9, 11.5 / 8.5 | the same cut Skip got. Rings and throws keep the paper damage |
| `echo.hp` | 6 | 5.5 | Skip's down tilt does 5.5 now, and one tilt has to break it. One jab cracks it, a string of jabs breaks it |
| TIDE `set_kb` | 12 | 46 (ring 40) | knockback is counted differently now, 12 moved them 1.5 u. Measured: 19 to 23 u, the same at every percent |
| TIDE length, `echo.at` | 42, 21 | 45, 25 | the shorter stun of today: victims are free 4 to 6 frames before her, the ring comes 13 to 15 frames after they are free |
| Ring of TIDE | 15 ahead, radius 8.5 | 12.5 ahead, radius 9.5 | somebody pushed from 28 u flew just past it |
| COLD COMET `near` | 16 | 19 | bodies push each other to 7 u, so the blind spot of 10 u did not exist. Now it does |
| Hover | speed 0.6 | also `brake` 0.05 | the speed of the jump lasted for 38 of 48 frames |
| Ultimate `stomp.kbg` | 52 | 49 | Skip out from 65% (steps of 5; the paper said 63) |
| Arms | nothing to hit | `limbs`, radius 1.5, on the fourteen moves with a stretched arm | reach needs a price: a jab from 21 u finds the arm. Written by hand, `limb_boxes.gd` replaces them after the model |
| Numbers that stood in the script | - | `echo.stand_in` 6, `echo.shot_again` 12, `spawn.life` 40, `spawn.stay` 6, `lane.back` 0.5, `ultimate.aim_from` 34, `aim_edge` 14, `under` 10 | numbers live in JSON |

**Faults of the trial script that are gone:** Go Big was repeated; the ring came after 29 frames instead of 30; hover went on through the freeze of a hit; GO DARK during the strike gave the short rest; the comet stayed after a KO; its line followed her after letting go; a lying boot was kicked the wrong way by a pull; the ultimate froze her as well.

### Measured in the simulation of today
- **Ring, victim does nothing, light sent the whole way:** f tilt 0 to 30%, dash attack 0 to 15, f heavy 0 to 15, d heavy 15 to 30, n air 15 to 60, f air 0 to 30 (15 on another Qualm), TIDE and COLD COMET at every percent up to 75 (TIDE always). b air only at 30 on Skip: do not teach it. **Light on her spot:** u tilt and d tilt 0 to 15, u heavy, u air and MOONRISE only at 0.
- **After TIDE into the light** shield, jump, both rolls and spot dodge all get out, push and pull, at 0, 50 and 100%. They may wait 12 frames with the shield, 6 with the jump, 8 to 9 with the others.
- **Price of TIDE:** a hop up to frame 9 clears it, and every hop that clears it also lands on her. After a shield a dash attack reaches her from about 22 to 26 u. **From 30 u on nothing reaches her after a shield:** the answer there is only to walk in, she is free 18 frames later than they are. Knob: `total` (48: from 30 u too, 51: from 34, but then a pull is more dangerous for her).
- **Way home** with double jump, hover and MOONRISE: from 60 to 90 u below the edge, depending on how far out. Without the jump from 50 to 65. The 100 u of section 12 are no longer true.
- **Ultimate** from 65% on Skip and Qualm, 75 on weight 100 (damage before the first closing).
