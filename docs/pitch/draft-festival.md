# Pitch draft: SUNUP (angle: the great contest)

**In one line:** nine worlds that have never seen daylight gather around a hatching sun, and fight, in front of everyone they love, over who takes it home.

**What you feel in a match:** every bout is a sunrise. It starts in the first pink light and each ring-out cracks the shell a little wider, until the last KO lands in full noon.

Status: draft for the lead. Every number is a starting value that nobody has played yet.

---

## 1. Name candidates

| Name | Say it like | What it means |
|---|---|---|
| **SUNUP** (first choice) | "Sun-up!" | Plain word for sunrise. Name of the festival, and the start call of every match: "SUN'S UP!" Five simple letters, and SUN and UP stack into a square logo |
| **DAYMAKERS** | "Day-makers" | The people who make the day. Names the cast, not the event |
| **LAST SUN STANDING** | "Last Sun" | Last one standing, with a sun in it. Funny and instantly understood. The full name is long, the nickname is not |
| **SUNFAIR** | "Sun-fair" | A sun, a fairground, and fair play. Friendliest of the five |
| **BIG MORNING** | "Big Morning" | The biggest morning in 400 years. Odd, warm, hard to forget |

One light web search per name found no game with exactly these names. That is not a trademark check. Two near neighbours: "Dawnmaker" (a city builder on Steam) sits close to Daymakers, and "Outshine" was dropped because a Steam game already has it.

## 2. The world

The old sun burned out four hundred years ago. Nine worlds have drifted in the dark ever since, living by lamp and furnace. Once in a lifetime a wild sun-egg floats up out of the deep. Whoever tows it home gives their people daylight. Last time, the worlds went to war for it and broke it. So they swore an oath: never by war again. Now they moor their moons and ships around the egg and settle it in the open, while every family watches by lamp-ship. They call it Sunup. The shell has cracked, and people are standing in daylight for the first time in their lives. The heroes want one sun for all nine worlds. The villains each want it for themselves.

**The heroes have a plan, and it needs all four of them.** Tully tows the worlds in close. Bellamy blows the lens that spreads the light. Penny carries the word so all nine agree. Lark climbs up and lights it. Everyone says it cannot be done.

**The villains have bad manners.** The crowd gives each of them a nickname after their worst habit: Hoard, Barge, Preen, Gripe.

**Poster hero:** Lark, a lamplighter who is fighting to make her own job unnecessary. **Main villain:** Hoard, who owns the lamps, rents out light by the hour, and would be ruined by a free sun. He used to be her boss.

## 3. Why ring-outs, why percent

* **Percent is lost weight.** The oath gave every fighter a **ballast band**. Any blow that should wound you comes out as lost weight instead. Nobody bleeds, they get lighter. At 0% you stand like a rock. At 150% a sneeze could send you. The crowd calls the number your **lift**.
* **Ring-outs are the rule of the oath.** Leave the ring and you lose the bout. The light ones fly far, so catch boats wait outside with nets, a blanket and hot soup.
* **Stocks are lines.** Each fighter is moored to the ring by three lines. Every ring-out snaps one.

## 4. Signature mechanic: the Sunspot

One crack in the shell lets out one beam of real sunlight. It lands on the stage as a hard-edged band of gold, and it moves.

**The rule in two sentences.** Land a hit while you stand in the light and you earn double ultimate meter. Get hit while you stand in the light and you fly 15% farther.

* Band about 40 u wide, a quarter of the first stage. Holds 8 seconds, glides 4 seconds.
* The path is fixed per stage and the next stop is marked on the deck 3 seconds ahead. Never random.
* Some stops hang half over the ledge. That is where the best moments will be.
* The attacker's own body has to be inside. Shooting into the light from safety earns nothing.
* Fighters inside switch to their sunlit colours with a hard gold rim. The crowd gets louder the moment anyone steps in.

**Why it fits.** The stake of the whole story is literally on the floor, and everybody wants to stand in it. Danger and reward are the same patch of ground. A beginner understands "go to the light". An expert baits people into it.

**What 15% does.** With the knockback formula in our notes, a side smash that KOs from the centre at 95% would KO at about 78% in the light. Calculated, not played.

**The risk.** It can become a king-of-the-hill scrum, or feel like the stage picked the winner. Heavies may like it too much. On bright stages, light on light can be hard to see, so we darken the deck around the band and give it a hard edge instead of adding glow.

**How we find out.** Grey boxes first, same two CPU players with and without it. If more than about 60% of KOs happen in the light, cut the launch bonus to 10%. If it still feels unfair, drop it and build the Slingshot from research file 04 (a launched fighter whips around a mooring buoy and comes back). We did not lead with Slingshot because it makes matches longer and undoes KOs, and the KO is our best moment. The Sunspot is also much cheaper to build. It gets an off switch either way.

We searched once and found no platform fighter with a moving light like this. Say "we have not found one", not "nobody has done it".

## 5. The fighters at a glance

| Fighter | Side, class | Slogan | Signature shape | Dominant colour | Largest area | Weight | Run |
|---|---|---|---|---|---|---|---|
| **LARK** | Hero acrobat | Sky-High Lamplighter | A pole longer than she is | Red `#CC1B2B` | Dark | 82 | 2.20 |
| **TULLY** | Hero bruiser | Gentle Moon Hauler | A small moon on her shoulder | Yellow `#FFDC28` | Light | 116 | 1.80 |
| **BELLAMY** | Hero power | Big-Lunged Glassblower | Pleated accordion chest | Lilac `#B6A8F7` | Light | 90 | 1.50 |
| **PENNY** | Hero gadget | Relentless Special Delivery | Mailbox head with a flag | Royal blue `#1B4DC4` | Dark | 102 | 1.85 |
| **HOARD** | Villain power | Crooked Shadow Baron | A bent street lamp in a coat | Bottle green `#0C3A33` | Dark | 95 | 1.55 |
| **BARGE** | Villain bruiser | Unwelcome House Guest | One giant claw, stolen lighthouse | Orange `#E08A2A` | Light | 130 | 1.60 |
| **PREEN** | Villain acrobat | Instant Replay Star | Mirror fan tail | Magenta `#C92A88` | Dark | 78 | 2.40 |
| **GRIPE** | Villain gadget | Cranky Noise Eater | A head shaped like a saucer | Mint `#86EBC0` | Light | 88 | 1.65 |

* Run is in units per frame, close to the table in research file 03 section 11.9.
* Two bare human faces: Lark and Tully. The limit is three.
* One gun (Gripe). No blades. No helper pets.
* We checked the eight colours against three kinds of colour blindness in a simulation. The closest pair is Lark and Hoard, and the pattern on each fighter's flag also tells them apart.
* Watch point: the four light fighters lean on their ink line against bright skies. Test them at 64 px before painting any detail.

### Same class, opposite answers

| Class | Hero | Villain |
|---|---|---|
| Bruiser | Tully ties herself down and pulls people back | Barge walks forward and pushes people out |
| Acrobat | Lark goes up, and builds her own footholds | Preen stays low, and re-uses the past |
| Power | Bellamy makes one solid thing that anyone can touch | Hoard strikes something with no body at all |
| Gadget | Penny plans the exit before she throws the punch | Gripe plans nothing and feeds on the racket |

---

## 6. The fighters

### LARK. Hero, acrobat. "Sky-High Lamplighter"

* **Shape and build:** small, wiry, all legs. One long diagonal: a two-and-a-half-metre lamplighter's pole with a round hook. A stiff swept-back crest of hair, like the bird.
* **Colours:** red (dominant, dark), cream trousers, lamp-yellow accent.
* **Materials:** stiff red canvas jacket with a high collar, brass hook, cork-soled boots. Bare human face: dark freckled skin, thick brows, a gap-toothed grin.
* **Trailing part:** one spare lamp wick, two metres long, with a glowing ember at the tip.
* **Only she can:** hang lanterns in the air and jump off them. Two at a time.
* **Honest weakness:** any hit puts a lantern out. With none lit she has the shortest recovery and the weakest finishing power in the cast.
* **Neutral, Hang a Light:** she hooks a lantern onto nothing, just ahead of her, and it stays.
* **Side, Long Way Over:** plants the pole, vaults clean over you, kicks on the way down.
* **Up, Next Rung:** hooks the nearest lantern and flings herself off it. No lantern, small hop.
* **Down, Trim the Wick:** whips the burning wick in a low circle, and every lantern flares with it.
* **Ultimate, Every Lamp in Town:** she dives, and if it lands the crowd throws up hundreds of lanterns. She kicks off all of them, through you, and hangs the last one on your head.
* **Feel:** light, fast, best in the air. **Signature hit:** a heel drop off a lantern. Glass pop, ember burst, straight down.
* **Personality:** cheerful, stubborn, never looks down. Says "nearly there" at every height, including the ones that are not nearly there.
* **Backstory:** she lights nine hundred lamps a night on a world with no morning, and she would love to be out of a job.
* **Instrument:** tin whistle.

### TULLY. Hero, bruiser. "Gentle Moon Hauler"

* **Shape and build:** broad as a door, small feet, enormous hands. A bell-shaped oilskin and a wide storm hat, with a cratered moon the size of a beach ball riding on one shoulder.
* **Colours:** oilskin yellow (dominant, light), navy wool, flare-red accent. The moon is chalk white.
* **Materials:** waxed oilskin, thick knitted wool, rope, chalky rock. Bare human face: sixty-something, wind-burned, one gold tooth.
* **Trailing part:** the tow rope between her belt and the moon.
* **Only she can:** put down an anchor she is tied to. While the moon sits on the stage, a launch ends when the rope runs out and she snaps back.
* **Honest weakness:** the rope works both ways. Each snap drags the moon toward the edge, and anyone can shove it. If the moon goes over, so does Tully.
* **Neutral, Park the Moon:** sets it down with a thud, or picks it up again.
* **Side, Full Swing:** one huge slow circle on the rope. Do not be on the outside of it.
* **Up, Moon Shot:** throws the moon up and gets dragged after it, waving.
* **Down, Heave-Ho:** hauls in the rope, plus whoever is standing in the way.
* **Ultimate, Bring It Home:** she throws a line off screen, leans back, and tows a full-sized moon across the stage.
* **Feel:** heavy, but quicker than she looks. **Signature hit:** moon to the ribs. Longest freeze among the heroes, a low thud, then half a second of nothing.
* **Personality:** everybody's favourite aunt. Apologises before she hits you, and means it. The moon is called Biscuit.
* **Backstory:** forty years as a rescue tug captain and she has never once let go of a rope.
* **Instrument:** tuba.

### BELLAMY. Hero, power user. "Big-Lunged Glassblower"

* **Shape and build:** a fairground organ that learned to walk. Tall, top-heavy, on thin legs, with a pleated chest that swells to twice its size and squeezes flat again.
* **Colours:** lilac (dominant, light), brass and brown leather, molten-orange accent.
* **Materials:** painted wood, leather bellows, brass pipes, real glass. No human face: two round smoked-glass goggles tilt like eyebrows over a brass pipe moustache.
* **Trailing part:** one long rubber air hose from chest to blowpipe.
* **Only he can:** make one thing with three lives. A soft bubble burns and bounces you. Cooled, it is hard glass you can stand on. Hit, it is flying shards.
* **Honest weakness:** he needs a full second of breath, standing still. Anyone may break the glass, and shards always fly away from whoever broke it. That can be toward him.
* **Neutral, Deep Breath:** hold to blow one molten bubble. Longer breath, bigger bubble.
* **Side, And Out:** a long gust that pushes bubbles and people.
* **Up, Hot Air:** fills his own chest and floats up, honking.
* **Down, Quench:** a blast of steam sets the bubble hard on the spot.
* **Ultimate, The Masterpiece:** he blows a bubble around you, as wide as the stage. Steps back. Signs it. Taps it with a very small hammer.
* **Feel:** floaty, slow to start, wonderful when it works. **Signature hit:** the shatter. One bright crack, then clean silence.
* **Personality:** a grand artist with no indoor voice. He names every bubble and has lost thousands of friends.
* **Backstory:** the last fairground went dark, so he taught himself to blow lamps for half the nine worlds.
* **Instrument:** fairground organ.

### PENNY. Hero, gadget and weapon expert. "Relentless Special Delivery"

* **Shape and build:** a walking mailbox with the posture of a sergeant. Tall, square-shouldered, arched head, one flag on the side. She carries a rubber stamp the size of a door on a long handle. She is a full-size fighter and nobody's little helper robot.
* **Colours:** royal blue (dominant, dark), paper cream, red accent on the flag and stamp.
* **Materials:** chipped enamel over cast iron, a wooden handle, red rubber. Two lamp eyes peer out of the letter slot, and the flap is her eyelid. The flag goes up when she is cross.
* **Trailing part:** a long tape of address labels feeding out of her back.
* **Only she can:** move the launch. She stamps an address on you. Her next smash hit posts you down a chute, and you fly out of her drop box, wherever she put it.
* **Honest weakness:** no box, no knockout. It is the only way she finishes early. Hit the box once and it turns to face the other way. Hit it twice and it breaks.
* **Neutral, Junk Mail:** a short, rude fan of envelopes in your face.
* **Side, First Class:** a lunging stamp. You now have an address for five seconds.
* **Up, Air Mail:** she posts herself upward. If her box is standing she can choose to pop out of it instead.
* **Down, Drop Box:** plants the box, with a big arrow that shows which way it throws. One at a time.
* **Ultimate, The Backlog:** one stamp, and if it lands, four hundred years of undelivered mail finds its address. The address is you.
* **Feel:** middleweight, tidy, precise. **Signature hit:** the overhead stamp. A flat THUNK, and for a moment the hit mark reads PAID.
* **Personality:** treats fighting as a delivery problem. Never late, never rude, never stops.
* **Backstory:** mail ships kept nine dark worlds talking, and she still carries one unopened letter addressed to "Whoever brings back the sun".
* **Instrument:** post horn.

### HOARD. Villain, power user, main villain. "Crooked Shadow Baron"

* **Shape and build:** a street lamp that went into business. Very tall, very thin, bent over at the top like a hook, with a glass lantern hanging where a head should be. Long stiff coat, one brass cane.
* **Colours:** bottle green (dominant, dark), tarnished brass, amber accent.
* **Materials:** iron, waxed wool, old brass, dirty glass. The flame inside the lantern is his face. It narrows, flares and goes thin when he lies.
* **Trailing part:** one brass pull chain hanging from his lantern.
* **Only he can:** hurt you through your shadow. He hangs a lamp, everyone on the ground throws a long black shadow away from it, and when he strikes the shadow you feel it.
* **Honest weakness:** shadows live on the floor. Stay in the air, or break his one lamp, and he is a slow old man with a stick. The lamp gives him a shadow too, and you may stamp on it.
* **Neutral, Lamp for Hire:** hangs one lamp on one post. The closer you stand, the longer your shadow.
* **Side, Long Arm:** the cane skims along the floor and hits any shadow it crosses.
* **Up, Rising Prices:** his neck stretches up, hooks on, and hauls the rest of him after it.
* **Down, Fine Print:** he stands on your shadow and you cannot leave. Briefly.
* **Ultimate, Lights Out:** he pulls his own chain. The stage goes black except for him, every shadow runs from edge to edge, and he takes one long swing. Jump, or pay.
* **Feel:** slow feet, huge reach on the ground. **Signature hit:** the cane taps a shadow four metres away and its owner folds in half.
* **Personality:** perfect manners, no kindness. Charges for eye contact and sends receipts.
* **Backstory:** he owns every lamp on nine worlds and rents out light by the hour, so a free sun is the worst thing that could ever happen to him.
* **Instrument:** harpsichord.

### BARGE. Villain, bruiser. "Unwelcome House Guest"

* **Shape and build:** a hermit crab two metres wide. One claw as big as the rest of him, one tiny one that he uses for pointing. He wears the top of a stolen lighthouse as a shell, and its lamp swings around to look where he looks.
* **Colours:** orange (dominant, light), whitewashed cream, sea-green accent.
* **Materials:** glossy shell plate, chipped whitewash, iron railing. Two stalk eyes under a heavy brow plate.
* **Trailing part:** a string of festival bunting. It got caught on him. Nobody dares say so.
* **Only he can:** lose half his moves on purpose. An open claw grabs and carries. A shut claw is an armoured battering ram. Every big snap shuts it.
* **Honest weakness:** everybody can see which half is missing. Claw shut means no grab is coming. He also turns around slowly.
* **Neutral, Anyone Home?:** open, he snaps you up and walks off with you. Shut, he knocks like a debt collector.
* **Side, Barge In:** a shoulder charge that takes everyone along for the ride.
* **Up, Moving Day:** the lighthouse burner lifts him, house and all. Straight up, no steering.
* **Down, Elbow Room:** slams the deck, shoves people back, and pops the claw open again.
* **Ultimate, Evicted!:** he picks you up, carries you the full length of the stage, wipes his feet, and throws you out.
* **Feel:** the heaviest and longest-lasting body in the game. **Signature hit:** the shut-claw ram. It sounds like a front door slamming.
* **Personality:** talks like an estate agent. "Lovely light. Good bones. Shame about the neighbours."
* **Backstory:** he has outgrown his lighthouse, and he does not even want the sun, he wants the shell, so he needs it to stop hatching.
* **Instrument:** kettledrums.

### PREEN. Villain, acrobat. "Instant Replay Star"

* **Shape and build:** long legs, tiny waist, chin up. A folding tail of mirror blades that opens into a full fan.
* **Colours:** magenta (dominant, dark), mirror silver, lemon accent.
* **Materials:** lacquered dance armour, polished mirror, porcelain. Preen's face is a mask, swapped for a new one with every mood: smile, bigger smile, pity, outrage.
* **Trailing part:** the mirror tail, stiff when folded, a fan when open.
* **Only Preen can:** make the past hit you. The last attack plays again as a mirror image, in the exact spot where it happened.
* **Honest weakness:** the replay never changes, so if you watched the first one you know the second. Hit the image and Preen takes the damage.
* **Neutral, Instant Replay:** the last attack happens again, right where it was.
* **Side, Catwalk:** a gliding strut that slips behind you, or stops short if pressed again.
* **Up, Grand Entrance:** a spinning leap with the fan wide open.
* **Down, No Photos:** snaps the fan open. Hit it, and your blow comes straight back.
* **Ultimate, The Highlights:** a bow. If it touches you, Preen's last eight hits of the match all play again at once, on you.
* **Feel:** very light, quickest runner, falls fast, fights low. **Signature hit:** a heel kick that lands twice, once from Preen and once from a second ago.
* **Personality:** gracious to the camera and to nobody else. Thanks the crowd for noticing. Stops mid-fight to be noticed again.
* **Backstory:** the most watched face on nine worlds has never shown its face, and cannot allow anything in the sky to be brighter.
* **Instrument:** electric guitar, strutting.

### GRIPE. Villain, gadget and weapon expert. "Cranky Noise Eater"

*The requested alien with a jetpack and a blaster.*

* **Shape and build:** waist-high, with a head shaped like a flying saucer: wide, flat, thick in the middle, a rim all the way round. Sleepy half-shut eyes glare from under the rim. Quilted dressing gown. Slippers.
* **Colours:** mint skin (dominant, light), burgundy dressing gown, polished-brass accent.
* **Materials:** smooth skin, quilted velvet, dented copper, brass. A sleep mask is pushed up on his rim. The jetpack is a hot-water boiler with a pull cord. The blaster is a brass ear trumpet on a pistol grip, called **the Hush**.
* **Trailing part:** the cord of his dressing gown.
* **Only he can:** load a gun with noise. Every hit that lands anywhere on stage adds a glowing ring to the horn. Three rings is a blast across the whole stage.
* **Honest weakness:** quiet starves him. If nobody lands a hit he has nothing, and the gun goes "pip". Patient players drive him mad, which he already was.
* **Neutral, Pipe Down!:** fires every ring he has at once. The music ducks just before the big one, so your ears get a warning too.
* **Side, Off My Lawn:** a jetpack lunge, rim first.
* **Up, Cold Start:** pulls the cord. The boiler coughs. Then it goes, mostly upward.
* **Down, What Was That?:** holds the horn to his ear and swallows one shot as a full ring.
* **Ultimate, Quiet, Please:** everything stops. No music, no crowd, no effects, one full second. Then one thin white line crosses the stage. If it hits you, he says "Thank you."
* **Feel:** light, awkward, twitchy, sudden. **Signature hit:** the three-ring blast after the music drops out.
* **Personality:** a hotel guest at three in the morning. He speaks in an offended whisper that keeps cracking into a shout, and he writes everyone's name down.
* **Backstory:** nine hundred years ago he bought the emptiest spot in space for the peace and quiet, then a sun hatched on it and nine worlds turned up with a brass band.
* **Instrument:** muted trumpet.

**How he stays clear of Crypto.** The client asked for the attitude, so we keep it: short, big head, cranky, saucer jokes. Everything else is ours.

| | Crypto | Gripe |
|---|---|---|
| Head | Tall bare grey dome, red eyes | Wide flat mint saucer with a rim, sleepy brass-yellow eyes |
| Clothes | Tight dark suit | Burgundy dressing gown and slippers |
| Species | Furon | A Dimmer: people of the gaps between worlds, who like it dark |
| Weapon | Zaps, disintegrates, probes, lifts minds | Eats noise and fires it back. None of the others |
| Role | Invader | The angry homeowner who was there first |
| Saucer joke | He flies one | His head is one, and people keep reporting him |
| Voice | Gravelly tough guy | Hoarse, tired, offended whisper |

---

## 7. Stages

1. **Daybreak Deck (bright, the main stage).** A round, brass-railed raft moored right in front of the cracking sun-egg. Two side platforms and one on top. Peach clouds, pale turquoise sky, and a ring of little boats full of people with flags. The boats rock when somebody flies over them. Flat, fair, no surprises except the Sunspot.
2. **Washday (bright).** A floating market street. It is the first sunny day in four hundred years, so everybody has hung out their washing. White sheets, striped awnings, wind. The awnings are platforms that sag and spring back. People lean out of windows and complain, then cheer.
3. **Private Property (bright).** Gripe's front lawn: a tiny round moon with a white picket fence, a saucer-shaped bungalow and nine worlds' worth of badly parked ships. Every so often the lawn sprinklers go off, with a warning hiss first, and push everyone gently sideways. If Gripe is fighting here, he gets booed at his own house.
4. **The Long Tow (bright, late afternoon).** The deck of Tully's tug at full pull, with a whole city on the end of the rope behind it. Platforms are the wheelhouse roof and the rope itself, which dips when you stand on it. Buoys and cheering ferries slide past. The horn sounds before every turn and the deck tilts a little.
5. **Lamp Street (night).** Lark's home world, still in the dark, watching by lamp-ship. Deep blue rooftops, black sky, one warm window. The Sunspot is sent here by mirror, and it is the first real sunlight this street has ever had. The sky stays dark. Every KO lights more windows instead, and by the last one the whole hill is awake. It is the quiet, beautiful one, and it shows what the fight is for.

All moving parts are announced in picture and sound, always on the same timing, and can be switched off. Skies stay very light or very dark, never in the middle grey where red and blue fighters vanish.

## 8. Audience, broadcast, UI and the KO

**The hosts.** **Big Nell** is a harbour foghorn the size of a house. She shouts, and never more than two words: "SUN'S UP!" "WISH!" "LAST LINE!" Her keeper **Pim** is a tiny, dry man in enormous earmuffs who explains at length what she meant. Nell is the announcer. Pim is menus, tutorials and results.

**The crowd is the scoreboard.** Every fighter has a flag with its own colour and its own pattern. The stands wave the flag of whoever is winning them over. You can read a match with the HUD turned off. The crowd never changes the rules of the fight.

**The HUD.** Each fighter's flag is pinned along the bottom of the screen. The damage number floats above it, tied down by up to three strings. Those strings are your stocks. At 0% the number sits heavy on the flag. As you lose weight it rises, strains and turns from navy to hot red. When you are knocked out one string snaps and the number drops back to 0 with a thud. The ultimate meter is a small lantern on the corner of the flag, and it lights when full.

**The look.** Hand-cut poster letters, cream paper, navy ink, one hot red, slightly misprinted edges. Real cloth flags crack across the screen between menus in under ten frames. Angled strips and lots of empty space. No hexagons, no neon, no shiny round buttons, no coins.

**The KO, called a wish.** These people have no sun. A shooting star is the best thing their sky ever gave them, so they wish on every one. When you are knocked out, you are the shooting star.

1. The hit freezes. The number jumps.
2. You leave in a hard streak of your own colour, along the true direction of the launch.
3. At the edge, one solid starburst with a dark core. Big Nell: **"WISH!"**
4. The crowd on that side lifts its lanterns, and the light runs around the stands like a wave.
5. A small paper slip pins itself beside the winner's flag with one wish from one person in the crowd: "Real tomatoes." "For Dad to see this." "To find out what colour my door is." "My hat back." On Gripe's lawn, always: "Quiet."
6. The shell cracks one step wider and the whole stage gets one step brighter. (On Lamp Street, windows light up instead.)

The burst and the wave take under a second and never stop play. The slip stays about two seconds. It is not a star KO as in Smash: nobody shrinks into the background and twinkles. We want a hundred or more wishes, and players will quote them.

**The last KO.** The sound drops out for a beat, the shell opens, and it is noon. The results screen is up within three seconds. The winner holds the tow rope. The losers sit in the catch boat in a blanket with a cup of soup, each in their own way. Hoard is being charged for his.

**Music.** One brass-band main theme at 160 BPM, rearranged for every fighter with their own instrument in the lead. It adds players as the sky brightens.

## 9. Build this first

**Lark on Daybreak Deck.**

* She is the poster, so her look decides whether the client says yes.
* She is an extreme fighter who still uses every shared system: running, jumping, air attacks, a placed object, a trailing part, a big fall.
* She has a bare human face, which is the least proven part of our art method. Better to learn that now than on fighter six.
* Daybreak Deck is flat and simple, and it holds everything that is ours: crowd, flags, Sunspot, wish, sunrise.
* Her sparring partner is a grey block with Barge's weight and size. If a light fast fighter and a 130-weight wall feel different in grey, the rest will work. Barge is the second real fighter.

**The test:** one thirty-second clip. Lark hangs a lantern, kicks off it, catches the block in the Sunspot, and knocks it out. The crowd wave runs, a wish appears, the sky gets lighter. If that clip makes someone smile without any explanation, we build the game.

## 10. Honest notes for the lead

* **Nearest look-alikes we know of.** Barge: Another Crab's Treasure is a game about hermit crabs in found shells, and Banjo-Kazooie has a giant hermit crab. Ours is a grabbing heavyweight in a lighthouse. Hoard: Thresh in League of Legends also carries a lantern. Penny: a fan-made "Mail Bird" fighter also swings a stamp. Preen's afterimage has cousins in many games, but we know of none that repeats your own last move and can be hit back.
* **Hardest to build:** Preen's replay needs a short recording of position and move. Hoard's shadow is easy, a flat strip on the floor that counts as part of your body. Bellamy's chest needs good stretch frames.
* **Four-player warning:** Gripe loads from every hit on stage, so in a crowd he loads too fast. Three rings is the hard limit, and in matches of three or four he should gain one ring for every two hits.
* **Quiet moments need pictures.** Gripe's silence also drains the colour from the stage, so nobody needs sound to read it.
* **Not checked:** trademarks, and whether the fighter names clash with small indie casts.
