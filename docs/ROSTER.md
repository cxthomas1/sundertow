# HYPERGIANT: world, rules and roster

**World (new, 25 December, evening; client: "more sci-fi and space themed", no bolts).** The hypergiant was the largest star in the sky and lit a thousand worlds. One night it burst. Shards of its heart fell through space, and a few of them chose somebody. Whoever carries a shard carries a piece of a star in one limb, one weapon or one machine. The heroes want to bring the shards together and light the star again. The villains want its power for themselves. Tone: serious and grand, bright and full of colour, with a dry line now and then in the voices, never in the bodies. There is no giant person in this world. The hypergiant is a star.

**The game tells its story itself (client, 26 December): "Lay out a story board of what the actual story of the game is too. The maps and the characters and their descriptions can explain this world instead of just us saying what it is straight up. The game should tell the story itself through visuals and characters. Future of the game could maybe be a short story mode."** So no text in the game explains the world. Places, bodies, objects, entrances, last words and pictures show it. The story and who shows which part of it: `docs/STORY.md` (being written); if anything here or in `docs/UNIVERSE.md` disagrees with it, STORY.md wins.

**All backstories are parts of one event (client, 26 December): "Make sure across all characters their story and backstories make sense conceptually too for the grand scheme of things."** `docs/story/CONTINUITY.md` holds the questions that every character, present and later, has to answer. Read it before you write a word about anybody.

**Damage percent = how unstable your core is.** Hits shake the shard. The light flickers, leaks, then flares. Past the edge the core goes out and the beacon brings you back. Nobody is hurt. Lives are called **cores**.

**Signature mechanic: GO BIG.** Hold a heavy attack to full charge and the shard flares: the limb, weapon or machine that carries it grows to 2.5x in hard light for that one hit. It reaches far and hits hard, but it is also a target: hit it and its owner flies 1.3x as far. Two that meet clash. It replaces the normal full charge. Line width stays normal. There is no shrinking afterwards.

**One launch change per hit.** Go Big, a target penalty, and kit effects never stack on the same hit: the largest applies.

## Stages (rule from the user, 2026-12-25)
**Every stage uses the classic three-platform layout for now:** one flat main floor, two low side platforms, one higher centre platform. No hazards, nothing moves that you can stand on. Only the picture changes from stage to stage, and the picture is our own.
Measurements for all stages: floor x -80..80, y 0. Side platforms x -60..-22 and 22..60, y 27. Top platform x -19..19, y 54. Ledges at +-80. Blast zones l -240 r 240 t 200 b -140. Camera l -175 r 175 b -70 t 140.
First stage: **The Open Palm**. Later stages (Left Ear Lane, The Milky Teeth, Crown Property) keep these measurements.

## Playable in the first release

**New look for the whole cast (client, 2026-12-25, evening). It replaces every older line about looks below.** The client saw the first drawings and sent pictures with a clear message: less joke in the bodies, more hero. Cool, self-assured characters with a believable build, layered clothes or armour, a serious or sly face and a strong outline. The dry humour stays in the story, the voices and the moves. The rules of the kits stay.
**Heroes and villains are not drawn alike (client, 2026-12-25): "a more serious look overall and make the villains sort of menacing."** Everybody looks serious. Heroes look heroic: open stance, chest and face to the light, eyes that promise help. Villains do not look heroic, they look menacing: calm, still, sure that they have already won. They look down on you, their face lies partly in shadow, their eyes are the brightest point, their outline has points and hooks that lean towards the opponent, their colours are darker and colder, their aura is cold and creeps. No clowns, no cute props, no wink. Menace comes from control, not from gore or horror. This holds for Qualm now and for every later villain (Morsel, Miss Direct, Blare, King Caput). New drawings: `art/concepts/v2/`.
- **APPROVED by the client: High Five and Humph** as drawn on 25 December, 21:27 (`docs/concepts/v2/`). Body, face, hair, clothes, armour, colours and pose stay. Only the old theme goes: every brass bolt becomes a small glowing core or disappears, worn enamel and chipped paint become clean pearl-white or coloured hull plates.
- **Skip (hero): CHOSEN by the client, 26 December: direction C, "The Star Thief", with a blonde wolf cut.** The client's words in order: "Do skip B but make her white with blonde hair a wolf cut", then "Actually do Skip C with blonde hair wolf cut" (fair skin carried over by the lead). A cocky thief of about 24: soft, natural, calm young face; pale blonde wolf cut that lies close to the head, wispy fringe, layers round the face, just below the shoulders (client, 26 December, on the first head: "Her face has to be fixed. And the hair is too tall ... It's too extreme", with a mood photo; we take the type, never the likeness of a real person); half of a stolen captain's coat in ochre with one long tail and a star chart as lining, graphite flight trousers, red line on a drum at the hip, a winged pearl-white boot on the left leg that is far too good for her, with the star shard and blue fire. Drawing: `docs/concepts/v3/skip.png` once it is finished.
- **High Five (hero):** a knightly hero machine with a dark visor, a high crest, a coral mantle and a beam sword. Five pilots, five lights in one line on the crest. His shard sits in the right forearm, which is older than the rest of him and pearl white.
- **Humph (hero):** a small, wiry space invader who takes himself completely seriously. He rented a quiet rock in the light of the star for 900 years. Now the light is gone and he wants his deposit back. Swept-back skull, amber eyes, plum flight suit, ray blaster, jetpack with a gauge. His shard feeds the tank. The ear on the jetpack becomes a listening dish.
- **Qualm (villain, menacing): CHOSEN by the client, 26 December: direction B, "The Comet".** Her hair and mantle are one long comet tail of ice and light that sweeps round her like a scythe. Dark meteorite glass at shoulders, collar and forearms with cold light in the cracks, blue-grey night skin, white eyes without a pupil, long claws. Pieces of a broken moon hang round her, points towards the opponent. She took her shard, it was not given to her. Her idea: *the light of a star still arrives when the star is long gone*, so her blows land twice. Nothing from the earth is near her. Drawing: `docs/concepts/v3/qualm.png` once it is finished.

**Proportions (2026-12-25).** The user asked for a normal foot for Skip, with an aura or a special shoe instead. The lead applies the same idea to everyone: no oversized body parts. Every fighter has normal, heroic proportions. The star shard shows as a small core and in an **aura**: drawn flames round that part, low at rest, bright when it strikes, gone when the part is gone. Only Go Big makes it large, for one hit.

### Skip. The left boot. Hero, acrobat, light. Archetype G (weight 80, run 2.3)
Look: being redrawn (above). Signature part: the left boot of normal size with the star shard in its rocket heel, a line that brings it home, blue fire.
- **Boot on / boot off.** She can kick the boot off and leave it on the stage. On: heavy kicks. Off: run x1.12, one extra jump, but kick damage x0.7 and no Go Big. The boot lies on stage as an object: she can stand on it or fetch it. A grounded opponent can kick it away (any hit moves it). Off stage it comes back to her after 5 s.
- N special **Kick Off**: the boot flies as a big slow shot. Press again: it is yanked back by the lace. It does not hit on the way home. Boot off and far away: a quick whistle that starts the same return.
- Side special **Skipping Stone**: rides the boot in three low skips, each harder. Boot off: a fast sliding kick.
- Up special **Rocket Heel**: a high arc from the heel rocket. Boot off: throws the lace and zips to the boot.
- Down special **Heel Drop**: straight down heel first, meteor in the air. Boot off: hops back into the boot if near, else a small stomp.
- Ultimate **The Other Shoe**: whistles, and the lost right boot of the pair comes down from the sky as a giant of hard light where she pointed.

### Humph. Wants his deposit. Hero, gadget. Weight 90, 14 u, slow feet, superb in the air
**Everything that burns star fuel throws him the other way.** Ray blaster and jetpack drink from one tank of 100. The shot goes forward and he slides back; the jet burns whoever is behind him and he flies ahead.
- N **Warning Shot** (tap) / **Final Notice** (hold). Side **No Visitors**: a hatch plate that sends shots back. Up **Full Burn**: steered flight. Down **Red Line**: pumps the tank, too long and it blows out. Ultimate **Paid in Full**: a satellite sends five light pillars and one wide column.
- After an air attack that hits, up special cuts straight into flight (**Afterburn**). Go Big: the listening dish. Kit: `docs/kits/humph/KIT.md`.

### High Five. Five pilots, one blade. Hero machine with a beam sword. Weight 110, 20 u with the crest
**Every kind of attack lights one of five lamps** (throw, special, heavy, air, quick). With all five the next heavy or side special strikes with the full blade and spends them. Only Go Big or his own KO puts them out.
- N **Guiding Light**: beam from the palm. Side **Sword Hand**: jet dash and one cut. Up **Lift Off**: one straight line. Down **Stand Tall**: the hero pose; untouched to the end lights a lamp. Ultimate **Five as One**.
- Go Big: the right forearm. Kit: `docs/kits/high_five/KIT.md`.

### Qualm. Light of a dead star. Villain, floating psychic. Weight 84, 19 u
**Her blow lands, and half a second later it lands again, from where she no longer is.** She floats, points, and the sky does the hitting: a broken moon for the heavy blows, a comet for the quick ones, a small shard that carries her late light.
- Down **Late Light**: leaves or sends the light, one at a time, visible for both, breakable (6 hp). It repeats her next blow once. Side **Tide**: a lane that pushes or pulls people and holds shots. N **Cold Comet**. Up **Moonrise**. Ultimate **Second Eclipse**.
- Weak when touched, slow to start, one blow like everybody else while the light is gone. Go Big: the moon. Kit: `docs/kits/qualm/KIT.md`.

## Designed, not built yet (ideas from before the space theme; names and stories need a new version)
Ticker (heart, hero, power on the beat), Miss Direct (left pointing finger, villain, acrobat), Blare (voice, villain, power, and the biased announcer), King Caput (the crown who thinks he is the head, main villain, gadget). Kits: `docs/pitch/panel.json` with the panel's fixes.

Morsel (jaw, villain, super heavy): was in the first release until the user chose a psychic villain. Full note and picture: `docs/later/MORSEL.md`.

## Later fighters
Not before the first four are finished. Ideas, rules of the universe and the order in which new fighters come are written in `docs/UNIVERSE.md` (science fiction research in `docs/research/future/13-scifi-*.md`). Any other plan takes its fighters from there and does not invent a second list. The owner on 26 December: "Let's get a good basic foundation from this and then figure out the engine upgrades, art, all of that stuff after in the pipeline."
