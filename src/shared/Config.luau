--!strict
-- All tunable game values live here. Pure data: no Roblox API calls, so it
-- loads in Lune tests and in Studio alike.

local Config = {}

-- Teams ---------------------------------------------------------------------
Config.Teams = {
	-- id: internal key (markers, attributes); displayName: what players see
	-- (Jim 2026-10-20: named after the bases).
	{ id = "Red", displayName = "Pizza Palace", color = "Bright red" },
	{ id = "Blue", displayName = "Taco Town", color = "Bright blue" },
}

-- Player-facing name for a team id ("Red" -> "Pizza Palace").
function Config.teamName(id: string): string
	for _, t in Config.Teams do
		if t.id == id then
			return t.displayName
		end
	end
	return id
end
Config.MinPlayersPerTeam = 4 -- bots fill up to this
Config.MaxPlayersPerTeam = 8
Config.MinHumansToStart = 1 -- Jim 2026-10-22: solo players start vs bots (was 2: solo joiners sat on "Waiting", no music)

-- Match ---------------------------------------------------------------------
Config.PointsToWin = 7 -- Jim 2026-11-04: was 10
Config.MatchDurationSeconds = 10 * 60
Config.IntermissionSeconds = 15
Config.PostMatchSeconds = 8

-- Food ----------------------------------------------------------------------
Config.FoodTypes = { "Pizza", "Burger", "Taco", "Sushi" }
Config.PantrySlotsPerType = 1 -- pieces of each food shown in a pantry at once
-- Where each team's food sits (Jim 2026-10-19: "two at the base and two other
-- items at the nearest buildings on top"). roof[k] sits on Arena part
-- <Team>RoofFood<k>: k=1 north building (Sushi Bar / Sunny Apts),
-- k=2 south building (Burger Joint / Arcade). Stairs lead up to each.
Config.FoodLayout = {
	base = { "Pizza", "Taco" },
	roof = { "Sushi", "Burger" },
}
Config.PantryRestockSeconds = 4
Config.DroppedFoodSeconds = 10
Config.CarrierSpeedMultiplier = 0.75

-- Movement ------------------------------------------------------------------
Config.BaseWalkSpeed = 20 -- 400-stud field: 16 felt like a long walk
Config.BaseJumpPower = 50

-- Tagging -------------------------------------------------------------------
Config.TagRange = 4 -- studs between root parts that counts as a touch
Config.TagImmunitySeconds = 3 -- after respawn

-- Field pickups -------------------------------------------------------------
Config.BurgerBoost = {
	speedMultiplier = 1.6,
	durationSeconds = 3,
	respawnSeconds = 12,
}

-- Characters & powers -------------------------------------------------------
-- Reference values from the Unity game: Yell radius 4.5, cooldowns 5 s,
-- Vanish 3 s, Slow-Mo 3 s, jump x1.7. Treat as starting points.
Config.MaxSameCharacterPerTeam = 2
Config.DefaultCooldownSeconds = 5

Config.Characters = {
	{ id = "Kelly", power = "Yell" },
	{ id = "Sol", power = "Fireball" },
	{ id = "Vex", power = "Vanish" },
	{ id = "Pim", power = "SlowMo" },
	{ id = "Cop", power = "Whistle" },
	{ id = "Dog", power = "Sniff" },
	{ id = "PizzaMan", power = "PizzaToss" },
	{ id = "Cook", power = "GreaseSpill" },
}

Config.Powers = {
	Yell = {
		displayName = "YELL",
		cooldown = 5,
		radius = 12, -- Unity 4.5 was Unity units; 4.5 studs = touching only
		knockback = 85, -- horizontal impulse speed (studs/s)
	},
	Fireball = {
		displayName = "FIREBALL",
		cooldown = 5,
		speed = 75,
		range = 90,
		stunSeconds = 2,
	},
	Vanish = {
		displayName = "VANISH",
		cooldown = 10, -- longer than the vanish so Vex can't stay invisible forever
		durationSeconds = 5,
	},
	SlowMo = {
		displayName = "SLOW-MO",
		cooldown = 5,
		radius = 16,
		durationSeconds = 3,
		speedMultiplier = 0.5,
		passiveJumpMultiplier = 1.7,
	},
	Whistle = {
		displayName = "STUN GUN",
		cooldown = 5,
		speed = 80, -- bolt fired straight ahead; stuns the first enemy it hits
		range = 60,
		freezeSeconds = 2,
	},
	Sniff = {
		displayName = "SNIFF",
		cooldown = 5,
		durationSeconds = 4,
		speedMultiplier = 1.7,
	},
	PizzaToss = {
		displayName = "PIZZA KNIFE",
		cooldown = 5,
		speed = 60,
		range = 70,
		slowSeconds = 2.5,
		speedMultiplier = 0.5,
	},
	GreaseSpill = {
		displayName = "GREASE",
		cooldown = 5,
		lifetimeSeconds = 15,
		radius = 6,
		slowSeconds = 2,
		speedMultiplier = 0.4,
		maxActivePerCook = 2,
	},
}

-- Map (placeholder arena; MapService builds it if Workspace has no "Arena") --
-- Field runs along X. Red owns X < centerX, Blue owns X > centerX.
Config.Map = {
	centerX = 0,
	neutralHalfWidth = 1, -- center strip where nobody can tag
	negativeSideTeam = "Red",
	positiveSideTeam = "Blue",
	fieldLength = 400,
	fieldWidth = 180,
	wallHeight = 20,
	pantryX = 180, -- distance from center line
	dropoffX = 150,
	dropoffZ = 0,
	spawnX = 190,
	spawnZ = 0,
	burgerSpawns = { { x = 0, z = 30 }, { x = 0, z = -30 } },
	-- Water World wading (Jim 2026-11-04: water should do something). Knee-deep
	-- water over the normal ground; walking through it slows you. MapWater
	-- draws the water from these zones and Shared/Rules/Wading reads the same
	-- numbers, so what you see is what slows you.
	water = {
		depth = 1.2, -- water top above the sand, studs
		speedMultiplier = 0.7, -- counts as a slow: strongest slow wins
		zones = {
			{ x1 = -50, x2 = 50, z1 = 20, z2 = 63 }, -- north bay
			{ x1 = -50, x2 = 50, z1 = -63, z2 = -20 }, -- south bay
			{ x1 = -38, x2 = 38, z1 = -20, z2 = 20 }, -- under the bridge
			{ x1 = 86, x2 = 104, z1 = 36, z2 = 66 }, -- canals in the side streets
			{ x1 = 86, x2 = 104, z1 = -66, z2 = -36 },
			{ x1 = -104, x2 = -86, z1 = 36, z2 = 66 },
			{ x1 = -104, x2 = -86, z1 = -66, z2 = -36 },
		},
		holes = {
			-- Round decks under the canal jump pads (11 across).
			{ x1 = 93.5, x2 = 104.5, z1 = 44.5, z2 = 55.5 },
			{ x1 = 93.5, x2 = 104.5, z1 = -55.5, z2 = -44.5 },
			{ x1 = -96.5, x2 = -85.5, z1 = 44.5, z2 = 55.5 },
			{ x1 = -96.5, x2 = -85.5, z1 = -55.5, z2 = -44.5 },
		},
		-- Lagoon docks (step + deck, shore to x ±38): water is drawn under
		-- them, but standing on one is dry.
		docks = {
			{ x1 = 38, x2 = 50, z1 = 43, z2 = 47 },
			{ x1 = 38, x2 = 50, z1 = -47, z2 = -43 },
			{ x1 = -50, x2 = -38, z1 = 43, z2 = 47 },
			{ x1 = -50, x2 = -38, z1 = -47, z2 = -43 },
		},
		islands = {
			{ x = 0, z = 50, r = 15 }, -- north island (palms, hammock), lowest step included
			{ x = 0, z = -50, r = 16 }, -- south island (volleyball)
		},
		-- Swim-ring pickups (Jim 2026-11-05): grab one for 8 s with no water
		-- slow. Mirrored across x = 0; they come back after respawnSeconds.
		swimRing = {
			seconds = 8,
			respawnSeconds = 20,
			radius = 4, -- horizontal studs from the ring to grab it
			spots = {
				{ x = -20, z = 38 },
				{ x = 20, z = 38 },
				{ x = -20, z = -38 },
				{ x = 20, z = -38 },
			},
		},
	},
}

-- Golden Burger (Jim 2026-11-05): once a match, 3 minutes in, a golden
-- burger appears on the bridge (both arenas). Anyone can grab it; bringing it
-- to your own drop-off scores `points`. Dropped, it waits droppedSeconds,
-- then goes back to the bridge. taggableAnywhere: its carrier can be tagged
-- by any enemy, not only in the enemy's half (otherwise grabbing it and
-- running home would be a free 2 points).
Config.GoldenBurger = {
	appearAfterSeconds = 3 * 60,
	points = 2,
	droppedSeconds = 10,
	pickupRadius = 4,
	taggableAnywhere = true,
}

-- Arenas (Jim 2026-11-04): same kitchens, rooftop food and pads in every
-- arena; the look around them changes. Players vote before each match
-- (Shared/Rules/ArenaVote: most votes wins, tie = random, no votes = keep).
-- water = true: the arena has knee-deep liquid in Config.Map.water.zones
-- (wading slow, splashes, swim-ring pickups). Candy Factory (Jim 2026-12-07)
-- fills the same zones with a chocolate river; its rings are donut floaties.
Config.Arenas = {
	{ id = "City", displayName = "CITY STREETS", water = false },
	{ id = "Water", displayName = "WATER WORLD", water = true },
	{ id = "Candy", displayName = "CANDY FACTORY", water = true },
}
Config.DefaultArena = "City"

local function arenaEntry(id: string?): { id: string, displayName: string, water: boolean }?
	for _, a in Config.Arenas do
		if a.id == id then
			return a
		end
	end
	return nil
end

function Config.arenaName(id: string): string
	local a = arenaEntry(id)
	return if a then a.displayName else id
end

function Config.arenaHasWater(id: string?): boolean
	local a = arenaEntry(id)
	return a ~= nil and a.water == true
end

-- Mid-match character switch only within this many studs of your own spawn,
-- and not while carrying food. Between matches you can switch anywhere.
Config.HomeSwitchRadius = 20

Config.FoodPickupRadius = 4 -- studs from a DROPPED food piece to touch it
-- Grabbing from a pantry counter: horizontal distance from your body to a
-- food slot, plus a height window (food sits on a counter top).
Config.FoodGrab = { radius = 6, maxHeight = 6 }

-- Map pads (parts named DashPad1.. / JumpPad1.. in the Arena).
Config.Pads = {
	radius = 4, -- horizontal studs from the pad centre
	dashMultiplier = 1.6,
	dashSeconds = 2,
	jumpVelocity = 105, -- studs/s up: apex ≈ 105²/(2·196.2) ≈ 28 studs, clears the tallest roof by a pad (Bank, 18)
	cooldownSeconds = 1.5, -- per actor per pad
}
Config.DropoffRadius = 6
Config.BurgerPickupRadius = 4
Config.ProjectileHitRadius = 3

-- Bots ----------------------------------------------------------------------
Config.Bots = {
	repathSeconds = 0.75,
	defenderShare = 0.25, -- fraction of a team's bots that guard home
	powerUseChance = 0.35, -- per think tick when a target is in range
	debugLogSeconds = 0, -- >0: print "[Bot]" status lines this often (debugging bots in Studio)
}

-- Audio ---------------------------------------------------------------------
-- Roblox asset IDs (numbers). 0 = no sound yet: that sound is skipped.
-- Music plays in the listed phases; it keeps playing (no restart) when the
-- phase moves from Intermission to Playing.
Config.Audio = {
	musicVolume = 0.5,
	sfxVolume = 0.8,
	fadeSeconds = 1,
	musicPhases = { "Intermission", "Playing" },
	-- Playlist plays in musicPhases, shuffled, next song when one ends.
	-- Names from the Roblox asset details (creator Nuggetdog447).
	playlist = {
		{ id = 140350912499061, name = "Feast for your life" },
		-- 107858682693210 "Kishi In My Kuna" removed: taken down by Roblox moderation 2026-10-19
		{ id = 89048811438062, name = "Neon Horizon" },
	},
	loadTimeoutSeconds = 10, -- skip a song that hasn't loaded by then
	winMusic = 0, -- PostMatch; 0 = silence after the match
	-- SFX: original synth sounds uploaded by Nuggetdog447 2026-10-21 (DayOfGlory-SFX)
	sfx = {
		score = 104319939845966,
		countdownBeep = 88261243911726, -- last seconds of the pre-match countdown
		countdownGo = 92653538543755, -- match start
		beacon = 135704714670908, -- near-food ping (pitch-shifted in GameFeel); 0 = built-in tick
		-- one per power, played when that power is used (keys = Config.Powers ids)
		Yell = 74454215440980,
		Fireball = 112995250124903,
		Vanish = 74496440932830,
		SlowMo = 94335486841614,
		Whistle = 111746266657825,
		Sniff = 119641056144633,
		PizzaToss = 82751620473287,
		GreaseSpill = 79711271195171,
	},
	countdownBeepSeconds = 3,
}

-- Food beacon: "metal detector" ping when you're near enemy food you can grab.
Config.Beacon = {
	nearStuds = 8,
	farStuds = 45,
	slowSeconds = 1.0,
	fastSeconds = 0.15,
	lowPitch = 1.0,
	highPitch = 1.8,
	volume = 0.6,
	builtinSound = "rbxasset://sounds/volume_slider.ogg", -- ships with Roblox
}

-- Input ---------------------------------------------------------------------
Config.PowerKeys = { "Q", "ButtonX" } -- Enum.KeyCode names

return Config
