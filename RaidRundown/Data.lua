-- Boss notes. Facts checked 2026-12-22 (game version 1.60.1); see README.md for where they come from.
-- Each mechanic is {kind, name, text}. The kind picks the raid marker shown in front of it (see ICONS).
-- Keep texts short: a chat message can't be longer than 255 characters. tests/run.lua checks every one.
local _, ns = ...

ns.ICONS = {
	title = 1, -- star
	place = 2, -- circle: where to stand
	kill = 3,  -- diamond: adds and damage
	heal = 4,  -- triangle: healing and dispels
	phase = 5, -- moon: phase change
	tank = 6,  -- square: tanks
	move = 7,  -- cross: move or avoid
	deadly = 8, -- skull: kills you or wipes the raid
}

ns.RAIDS = {
	{
		name = "Hyjal Summit", instance = 2981, url = "hyjal-summit/",
		bosses = {
			{
				name = "Bandalar", url = "bandalar/",
				brief = {
					"Loop every minute: Treants, roots, then Heaven's Wrath on 3 players. Marked: get 10 yd from everyone within 6 sec.",
					"Rooted AND marked players can't run, so dispel those first. Keep everyone but the tank out of his front.",
				},
				mechanics = {
					{"place", "Positions", "Tank on the east side, boss turned away. Melee, healers and off-tank behind. Ranged start 10 yd apart so they never need to move."},
					{"heal", "Entangling Roots", "0:49, then every minute: 5 players stuck for 9 sec. Harmless alone, deadly if Wrath hits the same player."},
					{"deadly", "Heaven's Wrath", "3 sec after roots, 3 players marked. Each explodes after 6 sec within 10 yd, and two blasts can kill. Stay clear of each other too."},
					{"kill", "Force of Nature", "0:20, then every minute: 7 Treants. Off-tank brings them onto the melee to cleave. One on you? Walk it to the off-tank."},
					{"heal", "Thorns Aura", "Every melee swing on him hurts the attacker. Most of the damage in this fight, so aim group heals at melee."},
					{"tank", "Wild Slash", "Big cone in front, about every 20 sec. Fine for the tank, can kill anyone else."},
				},
			},
			{
				name = "Ancient of Decay", url = "ancientofdecay/",
				brief = {
					"Tank at the edge and rotate the fight clockwise. Mycosis: carry it out behind the boss, call for a dispel there, never step on a patch.",
					"Putrefaction (hands in the air): everybody walks clockwise until the last mushroom has burst. Tanks swap after every breath.",
				},
				mechanics = {
					{"place", "Positions", "Boss at the room's edge, facing away. Melee behind, ranged and healers 20 yd back. Plan at least 4 stops, going clockwise."},
					{"heal", "Mycosis", "Disease on 3 players, about every 12 sec. The dispel leaves a permanent patch, so go out behind him and call for it. No cleansing totems or Abolish."},
					{"move", "Mushroom patches", "Small, orange, hard to see. Touch one and you have Mycosis: take it to a safe spot like any other."},
					{"tank", "Rotting Breath", "Cone about every 18 sec, 25% less healing per stack. Taunt after every one."},
					{"tank", "Putrid Strike", "Hits the tank hard about every 13 sec. Keep the tank full."},
					{"deadly", "Putrefaction", "First at 0:29, then every 51 sec. 8 sec of mushrooms underfoot, each bursting 5 sec later. Keep walking clockwise, then spread out a little."},
				},
			},
			{
				name = "Time-Lost Battalion", url = "battalion/",
				brief = {
					"Vaelorian, Basaltus, Astraea take turns. The next one joins at about 45%: free tank grabs it, raid finishes the old one's turn.",
					"Tank them all at the west gap. Never line up in front of Basaltus, dispel Bloom at once, break Astraea's shield fast.",
				},
				mechanics = {
					{"phase", "Order", "New boss at about 45%, the old one stays 12 more sec: keep hitting it. In round 2 a boss only returns when the previous one dies."},
					{"place", "Positions", "Tank all three just inside the west gap where the Archers stop. Melee behind, ranged and healers 25 yd to the east."},
					{"kill", "Adds", "Melee kill the Archers first, they never move. Off-tank holds the Huntress and other adds. A third tank helps in round 2."},
					{"tank", "Vaelorian: Chaos Brand", "Other tank taunts. The burning tank leaves the group and trails the fire northward."},
					{"heal", "Vaelorian: Fel Kindling", "Magic on 5 players. Dispel it."},
					{"move", "Vaelorian: Metamorphosis", "Short demon form that hits random players with splash. Stay loosely spread, tank picks him up again."},
					{"deadly", "Basaltus: Boulder Toss", "Rolls the way he faces. Either hug him and slip past, or keep your distance and spread. No lines, no clumps."},
					{"heal", "Basaltus: Wave and Curse", "Top everyone up during the 4 sec Avalanche Wave cast. Decurse Curse of the Mountain."},
					{"heal", "Astraea: Arcane Bloom", "Dispel within 5 sec, or it bursts and leaves a damaging bloom for a minute."},
					{"kill", "Astraea: Prismatic Aegis", "Shield that strikes players every 2 sec until broken. All damage on it, a few yards apart."},
				},
			},
			{
				name = "Sylvestris", url = "sylvestris/",
				brief = {
					"Ranged and healers 10 yd apart for the WHOLE fight, never stacked with melee. Out of the arrow rain at once.",
					"80%: leave her, fight Stormwraith. 60%: she rides him, one tank each, stay on him. Decurse Ruination or that player dies.",
				},
				mechanics = {
					{"phase", "Phases", "Sylvestris alone to 80%, Stormwraith alone to 60%, then both. One shared health pool, so cleave counts."},
					{"place", "Positions", "Boss turned away, melee and off-tank behind, ranged and healers 25 yd back and 10 yd apart."},
					{"move", "Ricochet", "Every 11 sec, an arrow that jumps to players within 10 yd. Good spacing stops it."},
					{"tank", "Charged Shot", "4 sec cast every 17 sec. Very heavy hit with a knockback, walk straight back. Swap if the tank is low."},
					{"move", "Rain of Arrows", "About every 20 sec on someone's position. Leave right away. From 80% it lands on melee too."},
					{"tank", "Rupture", "Stormwraith bleeds his tank every 11 sec. Swap if it stacks up."},
					{"move", "Storm Leap", "Every 16 sec he jumps on a player: damage and slow within 10 yd. Tank stays put, he walks back."},
					{"deadly", "Ruination", "Curse on several players about every 33 sec, kills when it runs out. Mages and druids decurse first."},
					{"heal", "Riding phase (60%)", "Constant damage within 10 yd of him, and after each leap she shoots players near the landing. Heal them at once."},
				},
			},
			{
				name = "Old Gloomlurker", url = "gloomlurker/",
				brief = {
					"Stack close behind the boss, tank's back to a wall. Off-tank takes the Foglurker and scouts for Horrors.",
					"Horror every 44 sec: mark it, everyone but the tank and 2 healers goes to kill it. Keep the boss 30+ yd away from it.",
				},
				mechanics = {
					{"place", "Positions", "Tank with a wall behind, raid stacked close behind the boss. The mist hides anything far away and stacking is safe here."},
					{"tank", "Foglurker", "Shows up early. An off-tank keeps it all fight and doesn't need help killing it."},
					{"kill", "Beseech the Mists", "0:33, then every 44 sec: a Horror at a random spot. Off-tank finds and marks it, damage dealers switch. It never moves."},
					{"heal", "Writhing Agony", "The Horror hurts the whole raid until it dies. Leave 2 healers on the main tank, everyone else goes."},
					{"move", "Renewing Fog", "A Horror within 30 yd of the boss heals quickly. Tank drags the boss away first."},
					{"heal", "Gruesome Wail", "Raid damage about every 18 sec. Top up in between."},
					{"tank", "Mournful Blow", "Every 35 sec, up to 40 yd knockback in the open. With a wall behind you barely move. Off-tank ready if threat drops."},
				},
			},
			{
				name = "Gharalis", url = "gharalis/",
				brief = {
					"Spread along the water. Miasma: into the water, then OUT before Boiling Scream. Tanks swap after every Vicious Bite.",
					"Below 10% bring him to the middle. Kathris comes out for 30 sec: all cooldowns, get her to 40% and it's over.",
				},
				mechanics = {
					{"place", "Positions", "Tank along the water's edge. Melee behind near the water, ranged and healers spread on the land side."},
					{"move", "Rotting Spit", "About every 18 sec, leaves acid. Stay spread, step out, move him along the water when it piles up."},
					{"heal", "Boiling Scream", "Raid damage plus 30 sec of ticks, every 20-35 sec. It also boils the water, so nobody should be in it."},
					{"move", "Reeking Miasma", "3 players slowed and hurting those nearby. A dip in the water removes it. If it's the tank, the other one taunts."},
					{"tank", "Vicious Bite", "20 sec bleed, about every 20 sec. Swap each time, and somebody heals the bleeding tank."},
					{"phase", "Kathris", "Always appears in the middle, so have the tank there. Only melee hits, but loose she kills. Everyone on her, she leaves at 40%."},
					{"phase", "Unstable Possession", "Not at 40% in time? He revives fully healed, now taking 20% extra damage. Repeat; her health carries over."},
				},
			},
			{
				name = "Kathris the Haunted", url = "haunted/",
				brief = {
					"Kick every Shriek (two teams), decurse Tortured Mind, healing cooldowns for Haunt and after each Soul Tether.",
					"30/20/10%: ripped players leave the group past the raid, near each other but not stacked. Stun and kill the souls before they reach her.",
				},
				mechanics = {
					{"place", "Positions", "Tank her in the middle all fight. Melee at max range behind her, ranged and healers together behind them."},
					{"deadly", "Shriek", "About every 20 sec. If it goes off: heavy raid damage and no casting for 6 sec. Two kick teams take turns."},
					{"tank", "Shrouding Bolt", "Hits the tank plus 2 more close by. The next one within 15 sec doubles. Melee away from the tank, swap if they come fast."},
					{"heal", "Tortured Mind", "Curse on 5+ players about once a minute. After 12 sec it's mind control."},
					{"heal", "Haunt", "5 sec of heavy raid damage, about once a minute and right after every tether. Cooldown ready."},
					{"phase", "Soul Tether (30/20/10%)", "5, then 8, then 10 players ripped. She fears anyone too close, so melee stay at max range."},
					{"move", "Soul Rip", "Run past the stone ring. It bursts, then leaves a soul and a permanent pool. New spot each wave: right, middle, left."},
					{"deadly", "Fragmented Souls", "Stuns work, slows don't. Stun the front ones, Holy Wrath the pack. Any still alive after 30 sec blow up on the raid."},
					{"kill", "Last wave (10%)", "10 souls: kill them all, or ignore them and kill her before the tether ends. Decide before the pull."},
				},
			},
			{
				name = "Anara Chillwind", url = "anara/",
				brief = {
					"Whole raid stays close and circles clockwise. Marked: go to the edge FIRST, then dispel. Never touch what it leaves.",
					"Starfall: as the cast ends, all step a few yards clockwise. Tank with Fire: leave the raid, other tank taunts, dispel within 4 sec.",
				},
				mechanics = {
					{"phase", "Cycle", "Lunar, Umbral, Singularity, then Lunar again."},
					{"heal", "Lunar Mark", "3 players. Go to the edge, near each other but not stacked, get dispelled there, step away from the star it leaves."},
					{"tank", "Lunar / Umbral Fire", "Hits the raid every 4 sec and bursts when dispelled. Tank walks clear, the other taunts, dispel out there."},
					{"deadly", "Starfall", "A star locks on your spot as the cast ends and lands 3 sec later. Everyone moves clockwise, don't wait to see it."},
					{"move", "Lunar Cascade", "At about 1:03, 3 knockbacks away from the middle. Stand together on the side where you want to fight next."},
					{"move", "Umbral Mark", "Same as Lunar Mark but leaves a black hole that pulls. Line them up along the edge, never on top of each other."},
					{"deadly", "Singularity", "About 2:20: pulls everyone to the middle for 15 sec. Tank her away from it, stay far out, healing cooldowns."},
				},
			},
			{
				name = "Elder Minderel", url = "minderel/",
				brief = {
					"P1: heal Ala'ro to full. Huntress at 50% casts Lunar Rage: switch to the other. Ranged handle the Talons out on the icebergs.",
					"Every Druid of the Claw is kited and slowed, it kills tanks too. P2: burn him while frozen, swap on Faerie Fire, dispel everything.",
				},
				mechanics = {
					{"place", "Positions", "Huntresses tanked separately, not far from each other. Sylandris first for melee. Everyone else 15-20 yd north, unstacked."},
					{"kill", "Huntresses", "Sylandris to 50%, then Aelandra to 50%, then finish Sylandris, then Aelandra. Step off the spot where Lucent Beam hits."},
					{"deadly", "Lunar Rage", "Each Huntress once at half health: long, heavy damage around her. Everyone out, tank included."},
					{"kill", "Druids of the Talon", "2 every 30 sec on the icebergs, draining Ala'ro. Ranged kill them. Water Walking lets melee help."},
					{"deadly", "Druid of the Claw", "One a minute from 1:07. A hunter kites it, one player keeps a slow on it, the raid kills it."},
					{"tank", "Sentinels", "From the east. Tank gathers them before they reach the healers, melee cleave."},
					{"phase", "Phase 2", "Starts when Ala'ro is full. Minderel is frozen for 10 sec, again every 45 sec, taking extra Fire damage: burn him."},
					{"tank", "Faerie Fire", "Tank loses armor for 25 sec. Other tank taunts every time."},
					{"move", "Cyclone", "Goes out and comes back. Sidestep it twice or be stunned for 6 sec."},
					{"heal", "Affliction and Moonfire", "Cure poison and disease, decurse Enfeeble within 10 sec. Moonfire on 7 players can't be removed: heal them."},
				},
			},
			{
				name = "Tracker Stillwind", url = "stillwind/",
				brief = {
					"Melee always behind him. Sidestep the Multi-Shot cone, step off your frost trap within 3 sec, heal the bleeds.",
					"Howling Wind: use a frost patch and push against it, falling kills. Cooldowns at 15%, dead before 4:30.",
				},
				mechanics = {
					{"place", "Positions", "Boss turned away, melee behind, ranged 12-18 yd out with healers between. Keep away from the ridge edge."},
					{"move", "Multi-Shot (fire)", "4 sec cone toward a player. Step out sideways."},
					{"tank", "Burning Blade (fire)", "Hits everyone within 5 yd of the tank. Top the tank up before each switch to fire."},
					{"heal", "Serrated Barb", "Bleed on 5 players for 15 sec. Keep them topped up."},
					{"tank", "Pierce Armor (frost)", "Armor gone for 15 sec: other tank taunts. Without it, swap at 2 stacks of Chilling Blade."},
					{"move", "Freezing Arrow (frost)", "Traps arm after 3 sec, then freeze you for 6. Unused ones stay on the ground."},
					{"deadly", "Howling Wind (frost)", "Light push, then a strong one 7 sec later. One player sets off a trap mid-raid beforehand: its ice weakens the push."},
					{"phase", "Phases and enrage", "Fire and frost swap every 46 sec. Enrage at 15%, and berserk at about 4:30 wipes the raid."},
				},
			},
			{
				name = "Council of Thorns", url = "council/",
				brief = {
					"Two groups 40+ yd apart. South: Sendariel, paladin tank, 2 healers, hunters. North: Baelin next to Mave, raid cleaves.",
					"Starsong on a warlock tank to the north-east. Kick EVERY Tranquility. Cure Insect Swarm. South walks out of Hurricane.",
				},
				mechanics = {
					{"place", "Positions", "Shared health, one tank each. Sendariel south, Baelin and Mave north, Starsong north-east. Only the south gets Hurricanes."},
					{"deadly", "Mave: Tranquility", "1.5 sec cast about every 22 sec, heals all four massively. Her tank kicks, rogues and shamans back up."},
					{"tank", "Baelin: forms", "30 sec cat with bleeds, then 30 sec bear with huge Mauls. Tank cooldowns in bear form."},
					{"phase", "Baelin: Empowering Roar", "After bear form: all bosses and Treants hit harder for good. Then he's stunned for 10 sec."},
					{"tank", "Starsong: tank", "Warlock with Arcane resistance, Soul Link and Felhunter, from 25 yd. Heal the pet too. Others stay 20+ yd away."},
					{"heal", "Starsong: debuffs", "Dispel Moonfire off the tank, who steps out of the circle it leaves. Cure Mass Insect Swarm at once."},
					{"tank", "Sendariel: Force of Nature", "Treants grow from a green circle. Paladin Consecrates it and kites them around the south. Slow them, don't kill them."},
					{"move", "Sendariel: Hurricane", "30 sec of damage and slow near him. South group walks out."},
				},
			},
			{
				name = "Nythus the Dreambound", url = "nythus/",
				brief = {
					"Raid stacks on his east side, 1-2 ranged far out alone to take Emerald Lightning. Tanks swap on every breath.",
					"Brambles: all switch and free every player. Save cooldowns for Dreamless Waking (1:26, double damage). Ends at 10%.",
				},
				mechanics = {
					{"place", "Positions", "Tanks to the south, 25 yd from his middle. Everyone else in one stack to the east, 1-2 ranged far out."},
					{"move", "Emerald Lightning", "About every 16 sec at whoever is farthest out, jumps 12 yd. Far players keep 13 yd from anyone."},
					{"tank", "Breath of Decay", "Every 18 sec, then the tank takes 60% extra Nature damage for 30 sec. Taunt after each one, nobody else in front."},
					{"deadly", "Crushing Brambles", "0:30, then every 51 sec: 5 players trapped, dead after 25 sec. Stacked means all in reach. Ranged free the far ones."},
					{"heal", "Unstable Dream", "About 0:51, for 30 sec: haste and mana for everyone, but 15% more damage taken. Healers refill."},
					{"kill", "Dreamless Waking", "Right after the Dream: he's stunned for 10 sec and takes double damage. Everything goes here."},
				},
			},
			{
				name = "The Wild King", url = "wildking/",
				brief = {
					"Spider: stack and break cocoons. Lizard: spread, 10+ yd from the tank, flee the slam. Raven: tank swaps, dispel fears.",
					"From 65% kill each Wild Spirit as it appears, kite yours through the boss. 44%: Wild Form, avoid the green pools.",
				},
				mechanics = {
					{"place", "Positions", "Boss in the middle facing away. Off-tank with melee behind, healers 12 yd, ranged 18 yd."},
					{"tank", "Cosmic Wrath", "Between forms he keeps casting it at the tank. Grounding Totem absorbs one."},
					{"kill", "Spider form", "Stack within 10 yd. Cleanse Malignancy, then break 5 cocoons fast. Save sappers for one after 65%."},
					{"move", "Lizard: Chain Lightning", "Jumps 10 yd and grows. Melee and off-tank back away from the tank, ranged spread. Grounding Totem helps."},
					{"move", "Lizard: Savage Slam", "Leaps on a player, 3 sec later stuns everyone within 15 yd. Run out, melee don't chase."},
					{"tank", "Raven: Dire Laceration", "30 sec bleed and half healing. Swap after each one."},
					{"heal", "Raven: Dreadful Screech", "Fears up to 5 players. Tremor Totem or dispel. Keep Wild Spirits far away then."},
					{"heal", "Dreamfall (85%)", "Raid damage every 2 sec until he's dead. Nature resistance helps."},
					{"deadly", "Wild Spirits (65%)", "One every 8 sec, hunts a player and blows up within 10 yd. Ranged kill it, target kites it through the boss."},
					{"phase", "Wild Form (44%)", "Lightning, poison, bleed and spirits together, plus pools that hurt you and heal him. Hardest part, save cooldowns."},
				},
			},
		},
	},
	{
		name = "Barrow Deeps", instance = 3052, url = "barrow-deeps/",
		bosses = {
			{
				name = "Chillhowl", url = "chillhowl/",
				brief = {
					"5 yd apart all fight. Frigid Squall: run against the pull and be 20+ yd away when it ends.",
					"After each Smash the tank moves the boss off the ice, always the same way round. Swap at about 10 Bitter Cold.",
				},
				mechanics = {
					{"place", "Positions", "Boss turned away, melee fanned out at his back, the rest spread out. Always 5 yd between players."},
					{"tank", "Rime Slam", "Every 10 sec, stronger with each Bitter Cold stack, and those never drop. Swap at about 10, cooldowns from 15."},
					{"move", "Stalagmite Upheaval", "Every 10 sec on a random player, splashes 5 yd. Spacing is the whole answer."},
					{"move", "Snowlder Toss", "A snowball at whoever he faces. Is he looking at you? Move 6 yd, it lands 1.5 sec later."},
					{"move", "Frigid Squall", "About 0:40, 1:30, 2:20: pulls for 10 sec with raid damage. Run out, tanks too. Healing cooldowns."},
					{"deadly", "Furious Smash", "Ends every Squall: hits within 20 yd and leaves ice that stays. Tank takes him 30-50 yd on."},
				},
			},
			{
				name = "Elder Tangleclaw", url = "tangleclaw/",
				brief = {
					"Two totems every 45 sec. Kill order: Fire, Water, Wind, Earth. Single target only, cleave does nothing.",
					"Break every bubble. Spread 5 yd for Chain Lightning. At 30% all four totems return: cooldowns.",
				},
				mechanics = {
					{"place", "Positions", "One tank, boss stays put, melee on him. Ranged and healers behind, 5 yd apart."},
					{"move", "Chain Lightning", "About every 14 sec, jumps to up to 5 players. Spread, and it hits one."},
					{"deadly", "1. Fire Totem", "Raid damage that grows with each pulse. Always first."},
					{"heal", "2. Water Totem", "Bubbles a player, and the bubble outlives the totem. Break both. Blessing of Protection frees at once."},
					{"tank", "3. Wind Totem", "Boss attacks faster and faster until it's dead. Tank cooldowns."},
					{"tank", "4. Earth Totem", "Keeps spawning adds. Tank gathers them, they vanish with the totem."},
					{"phase", "Resurgence (30%)", "All four totems come back at full health. Close to 30%? Ignore totems and push, then kill them in order."},
				},
			},
			{
				name = "Khalith and Arrax", url = "khalith/",
				brief = {
					"Both must die within seconds of each other, or the other one wipes you. Most damage on Arrax.",
					"Khalith chases a player for 20 sec: kite through Arrax and the melee. Keep Khalith slowed the whole time.",
				},
				mechanics = {
					{"kill", "Die together", "About 10 sec after one dies, the other enrages and nobody survives that. Arrax has more health."},
					{"place", "Positions", "Arrax tanked in place, melee on Arrax. Ranged and healers 25-35 yd south."},
					{"move", "Fixate", "Every 21 sec, anyone can be picked, even the tank. Run through the melee so Khalith gets cleaved."},
					{"move", "Slow Khalith", "Hamstring, Crippling Poison, Frost Shock or Wing Clip. One player assigned, one backup."},
					{"deadly", "Coiled Gallows", "Caught players are webbed. Whoever is near breaks it right away."},
					{"tank", "Dreadful Pierce", "2 sec cast about every 15 sec. Shield or cooldown for each."},
					{"heal", "Ruinous Blight", "Every 25 sec, over half of all damage. Cleanse the poison fast, anti-venom works too."},
				},
			},
			{
				name = "Well of Sorrow", url = "well/",
				brief = {
					"Power Overwhelming: free casts and haste, but it hurts you and those near. Carry it while healers cope, clear at about 18 stacks.",
					"Clear in a green puddle, one player each. Kill the Tears apart. Spread 5+ yd. Enrage at 4-5 min.",
				},
				mechanics = {
					{"place", "Positions", "Melee loosely around the well but not behind it, healers can't see you there. Ranged and healers 20-35 yd west."},
					{"kill", "Power Overwhelming", "3 players every 30 sec, a new stack every 3 sec. Below 20% warriors keep it for free Executes."},
					{"tank", "Corrupted Tears", "3 adds from the west at 0:30, then every 40 sec. Tank picks them up, kill them apart so puddles don't touch."},
					{"heal", "Green puddles", "Clears your Power and is used up. One carrier per puddle."},
					{"heal", "Merciless Flood", "Big raid hit about every 28 sec. Top everyone up first."},
					{"tank", "Hydraulic Press", "Heavy hit on the tank about every 18 sec. Power carriers stay away from the tank."},
					{"deadly", "Violent Swell", "Heavy raid damage if nobody stays in melee range."},
				},
			},
			{
				name = "Amethrax", url = "amethrax/",
				brief = {
					"Two crystals a minute that never go away. After each one move him along the wall, always the same direction.",
					"Tank's back to the wall, everyone else behind the boss. Taunt after every Crystal Breaker.",
				},
				mechanics = {
					{"place", "Positions", "Tank against the wall, melee at the boss's back, everyone else 25-40 yd out."},
					{"heal", "Geode Pulse", "0:06 and 0:18 of each loop: raid hit plus ticks. Half of all damage in the fight."},
					{"move", "Attunement (0:30)", "Crystal next to him that burns anyone near. Move about 25 yd along the wall."},
					{"tank", "Crystal Breaker", "0:40, 0:50, 1:00: huge frontal hit with knockback. Tanks go A, B, A. Shield before each."},
					{"move", "Expulsion (1:01)", "Second crystal. Another 30-40 yd the same way."},
					{"deadly", "Soft enrage", "The room fills with crystals. Waste no space and kill him before it's full."},
				},
			},
			{
				name = "Del'lynar Songwood", url = "dellynar/",
				brief = {
					"Arcane Orb: tank crosses one group so 3 players block it on the way. Other tank taunts, next Orb uses the other group.",
					"He appears at one side: everybody to the OPPOSITE wall. Image lands on you: 8 yd away. Get him to 9% and you win.",
				},
				mechanics = {
					{"place", "Positions", "Two tight groups, melee opposite the ranged and healers, 3+ in each."},
					{"deadly", "Arcane Orb", "2 before each wall, 21 sec apart. Every player in its path weakens it, the rest hits the raid. 3 is right, a 4th is wasted."},
					{"tank", "Orb swap", "Tank 1 runs 20 yd through melee, tank 2 through ranged. Orb victims take much more for 30 sec, so swap every time."},
					{"move", "Arcane Images", "Jump onto players a few sec after each Orb, then blast within 8 yd for 20 sec. Walk away and stay away."},
					{"heal", "Runic Tempest", "One player and those within 5 yd take some damage. Heal it."},
					{"move", "Inexorable Advance", "0:47, then about every 67 sec: a wall sweeps across the room but stops short of the far side. Wait there."},
					{"phase", "Time Stop (9%)", "Everyone is stunned, he leaves, fight won."},
				},
			},
			{
				name = "Ravus and Darlissa", url = "ravus/",
				brief = {
					"One health bar, bosses 40+ yd apart. Physical on one, casters on the second, healers between them.",
					"Charmed player: hit them until free, NO DoTs. Bomb: edge of the room, overlapping an old pool if you can.",
				},
				mechanics = {
					{"place", "Positions", "Each boss on its own platform. Closer than 15 yd both go Love Crazed: much harder and faster hits."},
					{"tank", "Ravish", "About every 13 sec on both tanks. Full health before 0:25. Cooldowns when a healer is charmed."},
					{"heal", "Passion Nova", "About every 20 sec within 30 yd of each boss. Never stand near both."},
					{"move", "Out With a Bang", "0:15, then every 30 sec: 6 sec to get away from everyone. Leaves a pool for minutes. Overlapping pools cost no extra."},
					{"deadly", "Primal Attraction", "0:25, then every 40 sec: a far away player walks to the boss and dies there. Closest players bring them under half health."},
					{"place", "Stopping a charm", "Slow, root, stun all work. Fear, sheep and traps break on damage. It never wears off by itself."},
				},
			},
			{
				name = "Sonya Darkhallow", url = "sonya/",
				brief = {
					"Tank against a wall, all in melee range except 2 ranged 13+ yd out for the knives. Taunt after every Shadow Strike.",
					"75/50/25%: run to the tank, stack, move out together each time she appears. After 25% kill the Avatar fast, then burn her.",
				},
				mechanics = {
					{"tank", "Shadow Strike", "About every 20 sec after a kick: 95% armor gone for 14 sec, other tank taunts. A Grounding Totem absorbs it completely."},
					{"heal", "Fan of Knives", "About every 30 sec she blinks to someone outside melee: hit plus bleed. With 2 out it only gets one."},
					{"phase", "Enveloping Shadows", "75, 50 and 25%: darkness and 22 sec of raid damage. Stack at the tank, healing cooldowns."},
					{"deadly", "Shadow Barrage", "3 times, 6 sec apart: 3 sec to get 10 yd away together. Then stack right beside the pool, so all three end up in one place."},
					{"move", "Trap of Night", "Purple traps all over the floor. Rooted for 6 sec, freedom effects help."},
					{"move", "Mark of the Raven", "A beam follows one player for 10 sec. Run it away from everyone, but know the way back."},
					{"kill", "Avatar (25%)", "She takes 99% less damage while it lives. Off-tank grabs it, stun it, everything on it. Unkillable spirits pile up until it's dead."},
					{"kill", "Final burn", "Avatar dead: she's stunned for 10 sec and takes extra damage. Go all in."},
				},
			},
			{
				name = "Umbrinoth", url = "umbrinoth/",
				brief = {
					"Portals: 80% north, 60% east, 40% west, all three at 20%. Drag him to the next wall early. Berserk at about 8:30.",
					"Tank points every Slash at the raid and ALL soak. Doom: decurse at once. Chaos: run out to the wall, then dispel.",
				},
				mechanics = {
					{"place", "Positions", "Start north, his face to the wall. Raid close at his back and sides, 5 yd between players."},
					{"deadly", "Infernal Slash", "About every 20 sec, split between everyone hit. Tank turns him to the raid just before, at least 5 soak, then back."},
					{"heal", "Rain of Chaos", "6 sec on the whole raid about every 30 sec. More than half of all damage: Fire Resistance and cooldowns."},
					{"heal", "Mark of Doom", "Curse, deadly after 10 sec. Decurse right away, it hits within 5 yd."},
					{"move", "Mark of Chaos", "Drops an Infernal where you stand. Line them up along the walls, clockwise from the north. Tank meanwhile walks a tight zigzag for the fire."},
					{"kill", "80%: Imps", "12 of them, tank holds all. AoE them down fast or leave them alone. Half-dead ones blink and explode within 10 yd."},
					{"kill", "60%: Felguard", "Never tank it. A ranged kites it from 20 yd, melee stun it, raid kills it. Start moving east at 65%."},
					{"kill", "40%: Felhunters", "4 links heal him. Stun all four AFTER the links show, then leave them on the tank. Start moving west at 45%."},
					{"phase", "20%: everything", "Stun links, kite the Felguard, tank takes the rest, stay together and burn. Stun the Felguard during Cave In."},
				},
			},
		},
	},
	{
		name = "Onyxia's Lair", instance = 249, url = "onyxias-lair/",
		bosses = {
			{
				name = "Onyxia", url = "",
				brief = {
					"Her face to the back wall, raid tight on her LEFT side. Stay away from the caves, a tail hit into the eggs wakes whelps.",
					"65-40% she flies: AoE whelps, split the Lair Guards, leave the breath path early. 40%: only the main tank taunts.",
				},
				mechanics = {
					{"place", "Positions", "Run in along the left wall. Melee packed by her left legs, the others further out on that side."},
					{"tank", "Flame Breath", "2 sec cast, huge cone. Shield the tank as it starts. Wall behind the tank cancels the Wing Buffet knockback."},
					{"move", "Tail Sweep", "Throws anyone behind her across the room, maybe into the eggs. Off-tank and AoE ready for whelps."},
					{"phase", "Air phase (65%)", "Whelps from both side caves: off-tank gathers, raid AoEs. Ranged stay on her."},
					{"tank", "Lair Guards", "2 walk in: an off-tank for each, separated and turned away. Blast Nova: 5 sec to get 12 yd out."},
					{"move", "Fireball", "Random player, splashes. If it's you, get clear of others."},
					{"deadly", "Deep Breath", "She breathes straight ahead across the room. Each time she changes spots, get beside or behind her early."},
					{"phase", "Landing (40%)", "Main tank taunts and turns her to the wall. Nobody else taunts, no damage until she's held."},
					{"heal", "Bellowing Roar", "Fears within 35 yd: ranged and healers further out. Tremor Totem, Fear Ward, Berserker Rage for the tank."},
					{"move", "Lava cracks", "The floor cracks erupt in the last phase. Don't stand on them."},
				},
			},
		},
	},
}
