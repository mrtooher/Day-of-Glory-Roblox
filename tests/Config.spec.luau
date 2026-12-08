local Config = require("../src/shared/Config")

return function(t)
	t.test("8 characters, each with a configured power", function()
		t.eq(#Config.Characters, 8)
		for _, c in Config.Characters do
			t.truthy(Config.Powers[c.power], "power config for " .. c.id)
		end
	end)

	t.test("every power has a positive cooldown and a display name", function()
		for id, p in Config.Powers do
			t.truthy(p.cooldown > 0, id .. " cooldown")
			t.truthy(type(p.displayName) == "string", id .. " displayName")
		end
	end)

	t.test("brief values", function()
		t.eq(Config.PointsToWin, 7)
		t.eq(Config.MatchDurationSeconds, 600)
		t.eq(Config.DroppedFoodSeconds, 10)
		t.eq(Config.MinPlayersPerTeam, 4)
		t.eq(Config.MaxPlayersPerTeam, 8)
		t.eq(Config.MaxSameCharacterPerTeam, 2)
		t.eq(#Config.Teams, 2)
		t.eq(#Config.FoodTypes, 4)
		t.eq(Config.Powers.Yell.radius, 12) -- retuned 2026-10-19: 4.5 studs was touch range
		t.eq(Config.Powers.Vanish.durationSeconds, 5)
		t.truthy(Config.Powers.Vanish.cooldown > Config.Powers.Vanish.durationSeconds, "vanish cooldown longer than vanish")
		t.eq(Config.Powers.SlowMo.durationSeconds, 3)
		t.eq(Config.Powers.SlowMo.passiveJumpMultiplier, 1.7)
	end)

	t.test("team slots fit within character limits", function()
		t.truthy(#Config.Characters * Config.MaxSameCharacterPerTeam >= Config.MaxPlayersPerTeam)
	end)

	t.test("team display names match the bases (Jim 2026-10-20)", function()
		t.eq(Config.teamName("Red"), "Pizza Palace")
		t.eq(Config.teamName("Blue"), "Taco Town")
		t.eq(Config.teamName("Green"), "Green") -- unknown id falls back to itself
	end)

	t.test("every sound effect has an uploaded asset id (Jim 2026-10-21)", function()
		local needed = { "score", "countdownBeep", "countdownGo", "beacon" }
		for id in Config.Powers do
			table.insert(needed, id)
		end
		for _, name in needed do
			local v = Config.Audio.sfx[name]
			t.truthy(type(v) == "number" and v > 0, "sfx." .. name .. " = " .. tostring(v))
		end
	end)

	t.test("arenas: City, Water World, Candy Factory (Jim 2026-12-07)", function()
		local ids = {}
		for _, a in Config.Arenas do
			table.insert(ids, a.id)
		end
		t.eq(table.concat(ids, ","), "City,Water,Candy")
		t.eq(Config.arenaName("Candy"), "CANDY FACTORY")
		t.eq(Config.arenaName("Nope"), "Nope") -- unknown id falls back to itself
	end)

	t.test("knee-deep liquid (wading slow + rings) only in Water and Candy", function()
		t.eq(Config.arenaHasWater("City"), false)
		t.eq(Config.arenaHasWater("Water"), true)
		t.eq(Config.arenaHasWater("Candy"), true)
		t.eq(Config.arenaHasWater("Nope"), false)
		t.eq(Config.arenaHasWater(nil), false)
	end)

	t.test("jump pads clear the tallest roof beside a pad (Bank parapet 19.2)", function()
		local g = 196.2 -- Workspace.Gravity default
		local apex = Config.Pads.jumpVelocity ^ 2 / (2 * g)
		t.truthy(apex >= 19.2 + 1, "apex " .. apex)
	end)
end
