--!strict
-- MapCandy: the "Candy Factory" arena theme (Jim 2026-12-07: a level that
-- feels like the old candy-factory movie; built as an original candy factory,
-- no film names or characters). Builds only the Theme layer; the Core (both
-- kitchens, rooftop food stands + stairs, burger spawns, dash/jump pads) comes
-- from MapBuildings.buildCore and is shared with the other arenas.
--
-- Same street grid as City / Water World so tools/arena-check holds:
-- peppermint main street Z -20..20, caramel promenades Z ±(20..35), candy
-- shops Z ±(35..65) with the four rooftop-food shops at X ±120 (30x30x13,
-- same parapet gaps as Water World) and four more at X ±70, chocolate canals
-- in the side streets X ±(85..105), corner plazas, licorice back lane
-- Z ±(65..79) and a gumdrop garden up to the factory walls.
--
-- The chocolate river fills exactly Water World's wading zones
-- (Config.Map.water: both bays |X| < 50, the middle under the bridge, the four
-- canals), knee-deep and non-colliding, so Shared/Rules/Wading slows you in
-- it the same way. Cookie islands at (0, ±50) and wafer docks are the dry
-- spots Config lists. A wafer bridge carries the main street over the river
-- (BridgeDeck: the golden burger appears there).
local MapBuildings = require(script.Parent.MapBuildings)
local K = MapBuildings.kit

local MapCandy = {}

type Spec = { [string]: any }

local V, CF, C, M = K.V, K.CF, K.C, K.M
local ry, UP = K.ry, K.UP
local solid, deco, flat, neon = K.solid, K.deco, K.flat, K.neon
local cyl, vcyl, ball, wedge = K.cyl, K.vcyl, K.ball, K.wedge
local light, newFolder = K.light, K.newFolder
local sign, faceCF, awning = K.sign, K.faceCF, K.awning
local WHITE, BLACK = K.WHITE, K.BLACK
-- Offline (tools/arena-check) Enum may be missing; signs fall back to their default font.
local FONT: Enum.Font? = if Enum then Enum.Font.FredokaOne else nil

local function rz(deg: number): CFrame
	local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
	return CF(0, 0, 0, c, -s, 0, s, c, 0, 0, 0, 1)
end

-- Squashed sphere (Ball parts stay round): a block with a sphere mesh.
-- Non-colliding.
local function ellipsoid(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?): BasePart
	local p = deco(parent, name, size, cf, color, mat)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- Palette -------------------------------------------------------------------
local CHOC_DARK = C(70, 38, 20)
local CHOC = C(122, 66, 32)
local CHOC_MILK = C(150, 92, 52)
local CARAMEL = C(220, 155, 75)
local WAFER = C(228, 186, 128)
local CREAM = C(255, 246, 228)
local PINK = C(255, 118, 182)
local BUBBLEGUM = C(255, 168, 212)
local MINT = C(120, 228, 190)
local LEMON = C(255, 228, 90)
local GRAPE = C(160, 95, 215)
local CHERRY = C(228, 38, 60)
local ORANGE = C(255, 150, 50)
local SKY = C(140, 200, 255)
local LICORICE = C(45, 30, 38)
local MEADOW = C(118, 214, 100)
local CANDY = { CHERRY, LEMON, MINT, GRAPE, ORANGE, PINK, SKY }

-- Deterministic pseudo-random numbers (Park-Miller), so every build matches.
local seed = 20261207
local function rnd(): number
	seed = (seed * 16807) % 2147483647
	return seed / 2147483647
end
local function rrange(a: number, b: number): number
	return a + (b - a) * rnd()
end
local function pick<T>(list: { T }): T
	return list[math.floor(rnd() * #list) + 1]
end

-- Chocolate river pieces -------------------------------------------------------

-- Knee-deep chocolate: a block from just above the bed up to `top`.
local LIQUID_BOTTOM = 0.08 -- clear of the bed parts (tops <= 0.045)
local function chocolate(parent: Instance, name: string, x1: number, x2: number, z1: number, z2: number, top: number): BasePart
	local p = flat(parent, name, V(x2 - x1, top - LIQUID_BOTTOM, z2 - z1), CF((x1 + x2) / 2, (LIQUID_BOTTOM + top) / 2, (z1 + z2) / 2), CHOC, M.SmoothPlastic)
	-- Opaque, barely glossy: any transparency or reflectance let the sky and
	-- the pink haze through and read grey in Studio (2026-12-07 playtest).
	p.Reflectance = 0.04
	return p
end

local function chocolateWithHole(parent: Instance, name: string, x1: number, x2: number, z1: number, z2: number, hx1: number, hx2: number, hz1: number, hz2: number, top: number)
	hx1, hx2 = math.max(hx1, x1), math.min(hx2, x2)
	hz1, hz2 = math.max(hz1, z1), math.min(hz2, z2)
	local function piece(a1: number, a2: number, b1: number, b2: number)
		if a2 - a1 > 0.05 and b2 - b1 > 0.05 then
			chocolate(parent, name, a1, a2, b1, b2, top)
		end
	end
	piece(x1, x2, z1, hz1)
	piece(x1, x2, hz2, z2)
	piece(x1, hx1, hz1, hz2)
	piece(hx2, x2, hz1, hz2)
end

-- Props -----------------------------------------------------------------------

-- Candy cane: striped shaft plus a hook of beads curling toward `yawDeg`.
-- Only the bottom segment collides (when `collide`).
local function candyCane(parent: Instance, base: Vector3, h: number, d: number, yawDeg: number, collide: boolean?)
	local f = newFolder(parent, "CandyCane")
	local seg = d * 2.6 -- stripe length (part budget: canes are the biggest prop count)
	local n = math.max(2, math.floor(h / seg))
	seg = h / n
	for i = 1, n do
		vcyl(f, "CaneShaft", seg, d, CF(base.X, base.Y + (i - 0.5) * seg, base.Z), if i % 2 == 0 then WHITE else CHERRY, M.SmoothPlastic, collide == true and i == 1)
	end
	local r = d * 1.6
	local frame = CF(base.X, base.Y + h, base.Z) * ry(yawDeg)
	for i = 0, 4 do
		local a = math.rad(i * 180 / 4)
		ball(f, "CaneHook", d * 1.25, frame * CF(r - math.cos(a) * r, math.sin(a) * r, 0), if i % 2 == 0 then CHERRY else WHITE)
	end
end

-- Lollipop: white stick and a swirl disc facing along `yawDeg` (0 = faces +Z).
local function lollipop(parent: Instance, base: Vector3, h: number, d: number, yawDeg: number, a: Color3, b: Color3, collide: boolean?)
	local f = newFolder(parent, "Lollipop")
	vcyl(f, "LolliStick", h, math.max(0.4, d * 0.09), CF(base.X, base.Y + h / 2, base.Z), CREAM, M.SmoothPlastic, collide)
	local disc = CF(base.X, base.Y + h + d / 2 - 0.3, base.Z) * ry(yawDeg + 90)
	cyl(f, "LolliDisc", V(d * 0.16, d, d), disc, a, M.SmoothPlastic)
	for i, k in { 0.78, 0.56, 0.34 } do
		cyl(f, "LolliSwirl", V(d * 0.16 + 0.04 * i, d * k, d * k), disc, if i % 2 == 1 then b else a, M.SmoothPlastic)
	end
end

-- Gumdrop: sugared dome half sunk into the ground.
local function gumdrop(parent: Instance, pos: Vector3, d: number, color: Color3, collide: boolean?)
	local p = ball(parent, "Gumdrop", d, CF(pos.X, pos.Y, pos.Z), color, M.Sand, collide)
	p.CastShadow = d > 2
	return p
end

-- Gummy bear (generic candy, translucent), facing -Z of cf.
local function gummyBear(parent: Instance, cf: CFrame, s: number, color: Color3, collide: boolean?)
	local f = newFolder(parent, "GummyBear")
	local function g(name: string, d: number, at: CFrame, col: boolean?)
		local p = ball(f, name, d * s, at, color, M.Glass, col)
		p.Transparency = 0.2
		return p
	end
	g("GummyBody", 3, cf * CF(0, 2.2 * s, 0), collide)
	g("GummyBelly", 2.4, cf * CF(0, 1.9 * s, -0.5 * s))
	g("GummyHead", 2.3, cf * CF(0, 4.4 * s, -0.1 * s))
	g("GummySnout", 1, cf * CF(0, 4.1 * s, -1.05 * s))
	for _, sx in { -1, 1 } do
		g("GummyEar", 0.85, cf * CF(sx * 0.85 * s, 5.4 * s, 0))
		g("GummyArm", 1.2, cf * CF(sx * 1.4 * s, 2.9 * s, -0.5 * s))
		g("GummyLeg", 1.35, cf * CF(sx * 0.85 * s, 0.6 * s, -0.4 * s))
	end
end

-- Cupcake: ridged wrapper, swirl of frosting, a cherry on top.
local function cupcake(parent: Instance, cf: CFrame, s: number, wrapper: Color3, frosting: Color3, collide: boolean?)
	local f = newFolder(parent, "Cupcake")
	vcyl(f, "CupcakeWrapper", 3 * s, 5 * s, cf * CF(0, 1.5 * s, 0), wrapper, M.SmoothPlastic, collide)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		deco(f, "CupcakeRidge", V(0.25 * s, 3 * s, 0.4 * s), cf * CF(math.cos(a) * 2.5 * s, 1.5 * s, math.sin(a) * 2.5 * s) * ry(-math.deg(a)), WHITE)
	end
	vcyl(f, "CupcakeCake", 0.6 * s, 5.4 * s, cf * CF(0, 3.2 * s, 0), CHOC_MILK)
	for i, k in { 5.6, 4.4, 3.2, 2 } do
		ball(f, "CupcakeFrosting", k * s, cf * CF(0, (3.3 + i * 0.85) * s, 0), frosting, M.SmoothPlastic)
	end
	ball(f, "CupcakeCherry", 1.1 * s, cf * CF(0, 7.4 * s, 0), CHERRY)
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2
		deco(f, "Sprinkle", V(0.5 * s, 0.16 * s, 0.16 * s), cf * CF(math.cos(a) * 2 * s, 4.6 * s, math.sin(a) * 2 * s) * ry(i * 40), CANDY[(i - 1) % #CANDY + 1])
	end
end

-- Wrapped candy: a ball with twisted wrapper ends along cf's X.
local function wrappedCandy(parent: Instance, cf: CFrame, d: number, color: Color3, stripe: Color3, collide: boolean?)
	local f = newFolder(parent, "WrappedCandy")
	ball(f, "CandyBall", d, cf, color, M.SmoothPlastic, collide)
	cyl(f, "CandyStripe", V(d * 0.25, d * 1.01, d * 1.01), cf, stripe)
	for _, sx in { -1, 1 } do
		cyl(f, "CandyTwist", V(d * 0.3, d * 0.32, d * 0.32), cf * CF(sx * d * 0.6, 0, 0), color)
		cyl(f, "CandyWrapEnd", V(d * 0.12, d * 0.8, d * 0.8), cf * CF(sx * d * 0.82, 0, 0), stripe)
	end
end

-- Striped pipe between two points (any direction), with ball joints.
local function pipe(parent: Instance, a: Vector3, b: Vector3, d: number, c1: Color3, c2: Color3, stripe: number?)
	local dir = b - a
	local len = dir.Magnitude
	local n = math.max(1, math.floor(len / (stripe or 4) + 0.5))
	local step = len / n
	local rot = CFrame.lookAt(a, b) * ry(90) -- cylinder axis (X) along a -> b
	rot = rot - rot.Position
	for i = 1, n do
		local mid = a + dir * ((i - 0.5) / n)
		cyl(parent, "Pipe", V(step + 0.02, d, d), CF(mid.X, mid.Y, mid.Z) * rot, if i % 2 == 0 then c2 else c1)
	end
	ball(parent, "PipeJoint", d * 1.15, CF(a.X, a.Y, a.Z), c1, M.Metal)
	ball(parent, "PipeJoint", d * 1.15, CF(b.X, b.Y, b.Z), c1, M.Metal)
end

-- Gear on a wall: disc facing along cf's -Z with teeth around the rim.
local function gear(parent: Instance, cf: CFrame, d: number, color: Color3)
	local f = newFolder(parent, "Gear")
	cyl(f, "GearDisc", V(0.6, d, d), cf * ry(90), color, M.Metal)
	cyl(f, "GearHub", V(0.9, d * 0.3, d * 0.3), cf * ry(90), CREAM, M.Metal)
	for i = 0, 5 do
		local a = i / 6 * 360
		deco(f, "GearTooth", V(d * 0.16, d * 0.16, 0.6), cf * rz(a) * CF(0, d / 2 + d * 0.05, 0), color, M.Metal)
	end
end

-- Candy mushroom: stem and a spotted cap.
local function mushroom(parent: Instance, base: Vector3, h: number, capD: number, cap: Color3, collide: boolean?)
	local f = newFolder(parent, "CandyMushroom")
	vcyl(f, "MushroomStem", h, capD * 0.28, CF(base.X, base.Y + h / 2, base.Z), CREAM, M.SmoothPlastic, collide)
	local capCf = CF(base.X, base.Y + h, base.Z)
	ellipsoid(f, "MushroomCap", V(capD, capD * 0.55, capD), capCf, cap, M.SmoothPlastic)
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2
		ball(f, "MushroomSpot", capD * 0.16, capCf * CF(math.cos(a) * capD * 0.32, capD * 0.2, math.sin(a) * capD * 0.32), WHITE)
	end
end

-- Cotton-candy cloud (non-colliding puffs).
local function cloud(parent: Instance, center: Vector3, s: number, color: Color3)
	for i = 1, 5 do
		local p = ball(parent, "CottonCloud", s * rrange(0.7, 1.2), CF(center.X + rrange(-1.2, 1.2) * s, center.Y + rrange(-0.25, 0.3) * s, center.Z + rrange(-0.8, 0.8) * s), color, M.SmoothPlastic)
		p.CastShadow = false
	end
end

-- Shops ---------------------------------------------------------------------

-- Giant candy on a roof, local frame of the shop (front half only: the
-- rooftop food stands sit at local z +7, the stairs land at local z 4.6..9.6).
local function roofCandy(f: Instance, bcf: CFrame, b: Spec)
	local h: number = b.h
	local kind: string = b.roof
	local at = bcf * CF(0, h, -8)
	if kind == "fudge" then
		for i = 0, 2 do
			solid(f, "FudgeBlock", V(5.5, 3, 5.5), at * CF(-7 + i * 7, 1.5 + (i % 2) * 0.6, 0) * ry(i * 12), if i == 1 then CHOC_MILK else CHOC, M.SmoothPlastic)
			deco(f, "FudgeDrizzle", V(5.7, 0.3, 5.7), at * CF(-7 + i * 7, 3.15 + (i % 2) * 0.6, 0) * ry(i * 12), CREAM)
		end
	elseif kind == "gumdrops" then
		for i, col in { CHERRY, LEMON, MINT, GRAPE } do
			gumdrop(f, (at * CF(-9 + i * 4, 0, (i % 2) * 2)).Position, 4.4, col, true)
		end
	elseif kind == "taffy" then
		for i, col in { PINK, MINT, LEMON } do
			wrappedCandy(f, at * CF(-7 + (i - 1) * 7, 2, 0) * ry(i * 20), 3.6, col, WHITE, true)
		end
	elseif kind == "lollipops" then
		for i, col in { CHERRY, GRAPE, SKY } do
			lollipop(f, (at * CF(-8 + (i - 1) * 8, 0, 0)).Position, 5 + i, 5, 0, col, WHITE, true)
		end
	elseif kind == "cocoa" then
		vcyl(f, "CocoaMug", 6, 7, at * CF(0, 3, -1), CREAM, M.SmoothPlastic, true)
		vcyl(f, "CocoaTop", 0.2, 6.4, at * CF(0, 6, -1), CHOC_MILK)
		for i = 0, 2 do
			ball(f, "Marshmallow", 1.6, at * CF(-1.5 + i * 1.5, 6.3, -1 + (i % 2)), WHITE)
		end
		cyl(f, "CocoaHandle", V(1, 3.4, 3.4), at * CF(4.3, 3, -1) * ry(90), CREAM)
	elseif kind == "jellybeans" then
		for i = 1, 14 do
			ellipsoid(f, "JellyBean", V(2.2, 1.4, 1.4), at * CF(rrange(-9, 9), 0.7 + rrange(0, 1.6), rrange(-3, 3)) * ry(rrange(0, 180)), pick(CANDY), M.SmoothPlastic)
		end
		vcyl(f, "BeanJar", 5, 4.6, at * CF(8, 2.5, 0), C(200, 235, 255), M.Glass, true).Transparency = 0.5
	elseif kind == "bubblegum" then
		ball(f, "GumBubble", 7, at * CF(0, 4, -1), BUBBLEGUM, M.SmoothPlastic, true)
		for i = 1, 6 do
			ball(f, "Gumball", 1.6, at * CF(-9 + i * 1.6, 0.8, 2.5), pick(CANDY))
		end
	elseif kind == "cottoncandy" then
		for i, col in { PINK, SKY } do
			local x = -5 + (i - 1) * 10
			vcyl(f, "CottonStick", 4, 0.6, at * CF(x, 2, 0), CREAM)
			cloud(f, (at * CF(x, 5.4, 0)).Position, 3, col)
		end
	end
end

-- Facade decorations: gumdrops along the front, candy canes at the corners.
local function facadeCandy(f: Instance, bcf: CFrame, b: Spec)
	local front = faceCF(bcf, b.w, b.d, "front")
	for _, sx in { -1, 1 } do
		candyCane(f, (front * CF(sx * (b.w / 2 + 0.2), 0.8, -1.2)).Position, b.h - 2, 1.1, if sx > 0 then 0 else 180)
	end
	for i, u in { -11, -6.5, 6.5, 11 } do
		gumdrop(f, (front * CF(u, 0.8, -1.6)).Position, 1.6, CANDY[(i + #b.name) % #CANDY + 1])
	end
	-- Wrapped candy on the roof edge above the sign.
	wrappedCandy(f, front * CF(0, b.h + 2.4, 1.6), 2.2, b.awningColors[1], WHITE)
end

local function shopExtras(f: Instance, bcf: CFrame, b: Spec)
	roofCandy(f, bcf, b)
	facadeCandy(f, bcf, b)
end

-- Shop specs. The four rooftop-food shops keep Water World's geometry exactly
-- (30x30x13 at X ±120, Z ±50, same parapet settings); the other four stay
-- inside X ±(55..85), Z ±(35..65). Names are original candy shops.
local SHOPS: { Spec } = {
	{
		name = "FudgeWorks", x = -120, z = 50, w = 30, d = 30, h = 13,
		wall = C(160, 100, 62), wallMat = M.Brick, trim = CREAM, door = CHOC_DARK,
		awningColors = { CHOC, CREAM },
		sign = "FUDGE WORKS", signBg = CHOC_DARK, signFg = CREAM, signStroke = BLACK, signBorder = CARAMEL,
		font = FONT, noParapet = true, sideRows = { 4.5 }, roof = "fudge", extras = shopExtras,
	},
	{
		name = "CocoaMill", x = -70, z = 50, w = 30, d = 30, h = 16,
		wall = C(205, 160, 120), wallMat = M.Brick, trim = CHOC, door = CHOC_DARK,
		awningColors = { CHOC_MILK, CREAM },
		sign = "COCOA MILL", signBg = CHOC, signFg = LEMON, signStroke = CHOC_DARK, signBorder = CARAMEL,
		font = FONT, sideRows = { 4.5 }, roof = "cocoa", extras = shopExtras,
	},
	{
		name = "JellyBeanBar", x = 70, z = 50, w = 30, d = 30, h = 13,
		wall = C(255, 225, 140), wallMat = M.Plaster, trim = GRAPE, door = GRAPE,
		awningColors = { GRAPE, LEMON },
		sign = "JELLY BEAN BAR", signW = 20, signBg = GRAPE, signFg = LEMON, signStroke = C(60, 20, 90), signBorder = MINT,
		font = FONT, sideRows = { 4.5 }, roof = "jellybeans", extras = shopExtras,
	},
	{
		name = "TaffyPull", x = 120, z = 50, w = 30, d = 30, h = 13,
		wall = C(170, 235, 215), wallMat = M.Plaster, trim = PINK, door = PINK,
		awningColors = { PINK, WHITE },
		sign = "TAFFY PULL", signW = 16, signBg = PINK, signFg = WHITE, signStroke = C(130, 20, 70), signBorder = LEMON,
		font = FONT, sideRows = { 4.5 }, sideGap = { 1, 4.6, 9.6 }, roof = "taffy", extras = shopExtras,
	},
	{
		name = "GumdropBakery", x = -120, z = -50, w = 30, d = 30, h = 13,
		wall = C(255, 190, 150), wallMat = M.Plaster, trim = WHITE, door = MINT,
		awningColors = { MINT, WHITE },
		sign = "GUMDROP BAKERY", signU = -4, signW = 18, signBg = MINT, signFg = CHERRY,
		signStroke = WHITE, signBorder = LEMON, font = FONT,
		sideGap = { 1, 4.6, 9.6 }, sideRows = { 4.5 }, roof = "gumdrops", extras = shopExtras,
	},
	{
		name = "BubbleGumCo", x = -70, z = -50, w = 30, d = 30, h = 14,
		wall = BUBBLEGUM, wallMat = M.Plaster, trim = WHITE, door = SKY,
		awningColors = { SKY, WHITE },
		sign = "BUBBLE GUM CO.", signW = 20, signBg = SKY, signFg = WHITE, signStroke = C(20, 70, 140), signBorder = PINK,
		font = FONT, sideRows = { 4.5 }, roof = "bubblegum", extras = shopExtras,
	},
	{
		name = "CottonCandyShop", x = 70, z = -50, w = 30, d = 30, h = 12,
		wall = C(200, 225, 255), wallMat = M.Plaster, trim = PINK, door = PINK,
		awningColors = { PINK, SKY },
		sign = "COTTON CANDY", signBg = WHITE, signFg = PINK, signStroke = C(60, 110, 200), signBorder = SKY,
		font = FONT, sideRows = { 4.5 }, roof = "cottoncandy", extras = shopExtras,
	},
	{
		name = "LollipopLab", x = 120, z = -50, w = 30, d = 30, h = 13,
		wall = C(250, 250, 245), wallMat = M.Plaster, trim = CHERRY, door = CHERRY,
		awningColors = { CHERRY, WHITE },
		sign = "LOLLIPOP LAB", signW = 18, signBg = CHERRY, signFg = WHITE, signStroke = C(90, 10, 20), signBorder = LEMON,
		font = FONT, sideRows = { 4.5 }, sideGap = { -1, 4.6, 9.6 }, roof = "lollipops", extras = shopExtras,
	},
}

local function buildShops(root: Instance)
	local shops = newFolder(root, "Shops")
	for _, b in SHOPS do
		local f, bcf = K.buildShop(shops, b)
		awning(f, "Awning", faceCF(bcf, b.w, b.d, "front"), 0, 8.4, b.w - 2, 3.6, 1.3, b.awningColors, 3)
		for _, c in f:GetChildren() do
			if c:IsA("BasePart") then
				if c.Name == "Plinth" then
					c.Color = CHOC_DARK
					c.Material = M.SmoothPlastic
				elseif c.Name == "RoofCap" then
					c.Color = WAFER
					c.Material = M.Sand
				elseif c.Name == "BackStep" then
					c.Color = CARAMEL
				elseif c.Name == "BackDoor" then
					c.Color = CHOC
				end
			end
		end
	end
end

-- Boundary and ground ---------------------------------------------------------

local function buildBoundary(root: Instance, m: { [string]: any })
	local f = newFolder(root, "Boundary")
	local wallHeight: number = m.wallHeight or 20
	local L2, W2 = m.fieldLength / 2, m.fieldWidth / 2
	-- Factory walls: wafer brick with a chocolate base and a frosting cap.
	local walls: { { name: string, size: Vector3, cf: CFrame } } = {
		{ name = "WallNorth", size = V(m.fieldLength, wallHeight, 2), cf = CF(0, wallHeight / 2, W2) },
		{ name = "WallSouth", size = V(m.fieldLength, wallHeight, 2), cf = CF(0, wallHeight / 2, -W2) },
		{ name = "WallEast", size = V(2, wallHeight, m.fieldWidth), cf = CF(L2, wallHeight / 2, 0) },
		{ name = "WallWest", size = V(2, wallHeight, m.fieldWidth), cf = CF(-L2, wallHeight / 2, 0) },
	}
	for _, w in walls do
		solid(f, w.name, w.size, w.cf, C(236, 196, 150), M.Brick)
		deco(f, "WallBase", V(w.size.X + 0.6, 3, w.size.Z + 0.6), w.cf * CF(0, -wallHeight / 2 + 1.5, 0), CHOC, M.SmoothPlastic)
		deco(f, "WallFrosting", V(w.size.X + 1.4, 1, w.size.Z + 1.4), w.cf * CF(0, wallHeight / 2 + 0.5, 0), BUBBLEGUM, M.SmoothPlastic)
	end
	-- Frosting drips under the cap and round factory windows on the long walls.
	for _, zs in { -1, 1 } do
		local z = zs * (W2 - 1.05)
		for x = -180, 180, 20 do
			ball(f, "FrostingDrip", 1.6, CF(x, wallHeight - 0.3, z), BUBBLEGUM)
		end
		for x = -170, 170, 34 do
			local wcf = CF(x, 13, z) * (if zs > 0 then CF() else ry(180))
			cyl(f, "FactoryWindowFrame", V(0.3, 6, 6), wcf * ry(90), CHOC_MILK, M.Metal)
			local g = cyl(f, "FactoryWindow", V(0.35, 5, 5), wcf * CF(0, 0, -0.05) * ry(90), C(255, 225, 160), M.Neon)
			g.Transparency = 0.25
		end
	end
	-- Gears on the end walls behind the bases (high up, out of the way).
	for _, xs in { -1, 1 } do
		local x = xs * (L2 - 1.05)
		for i, z in { -60, -20, 20, 60 } do
			gear(f, CF(x, 12 + (i % 2) * 2, z) * ry(if xs > 0 then 90 else -90), 5 + (i % 2) * 2, if i % 2 == 0 then CARAMEL else C(190, 195, 205))
		end
	end
end

local function buildGround(root: Instance, m: { [string]: any })
	local L2 = m.fieldLength / 2
	solid(root, "Ground", V(m.fieldLength, 1, m.fieldWidth), CF(0, -0.5, 0), MEADOW, M.Grass)
	-- Team floors: strawberry and blueberry tiles.
	solid(root, "RedBaseFloor", V(40, 0.2, m.fieldWidth), CF(-L2 + 20, 0.1, 0), C(240, 140, 150), M.SmoothPlastic)
	solid(root, "BlueBaseFloor", V(40, 0.2, m.fieldWidth), CF(L2 - 20, 0.1, 0), C(140, 170, 240), M.SmoothPlastic)
	local f = newFolder(root, "BaseTiles")
	for _, xs in { -1, 1 } do
		local cx = xs * (L2 - 20)
		local tile = if xs < 0 then C(255, 200, 205) else C(200, 220, 255)
		for zi = -4, 4 do
			for xi = -2, 1 do
				if (zi + xi) % 2 == 0 then
					flat(f, "BaseTile", V(9.8, 0.04, 9.8), CF(cx + (xi + 0.5) * 10, 0.22, zi * 20), tile)
				end
			end
		end
		flat(f, "BaseTrim", V(0.8, 0.06, m.fieldWidth), CF(xs * (L2 - 40.2), 0.22, 0), CREAM)
	end
end

local function buildStreets(root: Instance, m: { [string]: any })
	local f = newFolder(root, "Streets")
	-- Peppermint main street (the river bridge spans |X| < 38).
	for _, xs in { -1, 1 } do
		solid(f, "MainStreet", V(122, 0.1, 40), CF(xs * 99, 0.05, 0), C(255, 236, 240), M.SmoothPlastic)
		for i = 0, 11 do
			flat(f, "PeppermintStripe", V(4, 0.04, 40), CF(xs * (42 + i * 10.5), 0.12, 0), C(240, 70, 90))
		end
		for _, zs in { -1, 1 } do
			solid(f, "StreetEdge", V(122, 0.4, 0.6), CF(xs * 99, 0.2, zs * 20.3), CHOC, M.SmoothPlastic)
		end
	end
	-- Caramel promenades Z ±(20..35) and wafer sun decks on the corner plazas.
	for _, zs in { -1, 1 } do
		for _, xs in { -1, 1 } do
			solid(f, "Promenade", V(110, 0.3, 14.4), CF(xs * 105, 0.15, zs * 27.8), CARAMEL, M.SmoothPlastic)
			solid(f, "WaferDeck", V(23, 0.3, 32), CF(xs * 148.5, 0.15, zs * 51), WAFER, M.Sand)
			for k = -1, 1 do
				flat(f, "WaferGrid", V(23, 0.04, 0.4), CF(xs * 148.5, 0.32, zs * 51 + k * 8), C(200, 150, 95))
			end
		end
		-- Licorice back lane Z ±(65..79) (bot lanes and alley dash pads).
		solid(f, "LicoriceLane", V(320, 0.1, 14), CF(0, 0.05, zs * 72), LICORICE, M.SmoothPlastic)
		for x = -144, 144, 24 do
			flat(f, "LicoriceDash", V(5, 0.04, 0.8), CF(x, 0.12, zs * 72), CHERRY)
		end
	end
	-- Chocolate canals in the side streets X ±(86..104), Z ±(36..66), with a
	-- wafer deck under each jump pad.
	for _, zs in { -1, 1 } do
		for _, xs in { -1, 1 } do
			local x1, x2 = xs * 95 - 9, xs * 95 + 9
			local z1, z2 = if zs > 0 then 36 else -66, if zs > 0 then 66 else -36
			local px = if xs > 0 then 99 else -91
			local pz = zs * 50
			flat(f, "CanalBed", V(18, 0.02, 30), CF(xs * 95, 0.02, zs * 51), CHOC_DARK)
			chocolateWithHole(f, "ChocolateCanal", x1, x2, z1, z2, px - 5.5, px + 5.5, pz - 5.5, pz + 5.5, m.water.depth)
			cyl(f, "PadDeck", V(0.08, 11, 11), CF(px, 0.06, pz) * UP, WAFER, M.Sand).CastShadow = false
			for _, ex in { x1 - 0.5, x2 + 0.5 } do
				flat(f, "CanalEdge", V(1, 0.12, 30), CF(ex, m.water.depth - 0.04, zs * 51), CREAM)
			end
			-- Marshmallows bobbing in the canal.
			for i = 1, 3 do
				local mz = zs * (38 + i * 8)
				if math.abs(mz - pz) > 7 then
					local mm = vcyl(f, "Marshmallow", 1.4, 1.8, CF(xs * 95 + (if i % 2 == 0 then -5 else 5), m.water.depth + 0.3, mz), WHITE)
					mm.CastShadow = false
				end
			end
		end
	end
	-- Lollipop trees along the promenades, candy-cane lamps by the street.
	for _, zs in { -1, 1 } do
		-- Lollipop trees in the gaps between shop fronts (not in the river).
		for i, x in { -150, -95, -53.5, 53.5, 95, 150 } do
			local col = CANDY[(i + (if zs > 0 then 0 else 3)) % #CANDY + 1]
			lollipop(f, V(x, 0.3, zs * 33), 9, 5, if zs > 0 then 180 else 0, col, WHITE, true)
		end
		-- Candy-cane lamps: the hook curls over the street, a lemon drop hangs off it.
		for _, x in { -145, -100, -60, 60, 100, 145 } do
			candyCane(f, V(x, 0.3, zs * 21.6), 10, 0.8, if zs > 0 then 90 else -90, true)
			local bulb = neon(f, "CaneLamp", V(1.2, 1.2, 1.2), CF(x, 0.3 + 10 - 0.9, zs * (21.6 - 2.56)), LEMON)
			light(bulb, C(255, 230, 160), 16, 0.9)
		end
	end
	-- Banners across the main street held by giant candy canes.
	for _, xs in { -1, 1 } do
		for _, x in { 66, 120 } do
			for _, zs in { -1, 1 } do
				candyCane(f, V(xs * x, 0.1, zs * 22.4), 13, 1, if zs > 0 then 270 else 90, true)
			end
			K.bunting(f, "CandyFlags", CF(xs * x, 0, 0) * ry(90), -21.2, 12.6, 21.2, 12.6, 0, 9, true)
		end
	end
	-- Gummy bears and wrapped candies along the back lane (outside the bot lane).
	for i, p in { V(-128, 0, 80.5), V(-62, 0, 80.5), V(62, 0, -80.5), V(128, 0, -80.5) } do
		gummyBear(f, CF(p) * (if p.Z > 0 then ry(180) else CF()), 1, CANDY[i + 1], true)
	end
end

-- Chocolate river and bridge ---------------------------------------------------

-- Lift a finished island by dy (above the knee-deep chocolate) and give it a
-- solid cookie base with two low steps. Widest step radius = Config island r.
local function raiseIsland(folder: Instance, cx: number, cz: number, diameter: number, dy: number)
	for _, d in folder:GetDescendants() do
		if d:IsA("BasePart") then
			d.CFrame = d.CFrame + V(0, dy, 0)
		end
	end
	local top = dy + 0.1
	vcyl(folder, "IslandBase", top, diameter, CF(cx, top / 2, cz), C(205, 150, 85), M.Sand, true)
	vcyl(folder, "IslandStep", top * 2 / 3, diameter + 2, CF(cx, top / 3, cz), C(185, 128, 70), M.Sand, true)
	vcyl(folder, "IslandStep", top / 3, diameter + 4, CF(cx, top / 6, cz), CHOC_MILK, M.Sand, true)
end

local function buildRiver(root: Instance, m: { [string]: any })
	local f = newFolder(root, "ChocolateRiver")
	local D = m.water.depth
	local SURF = D + 0.02
	for _, zs in { -1, 1 } do
		flat(f, "RiverBed", V(100, 0.02, 43), CF(0, 0.02, zs * 41.5), CHOC_DARK)
		chocolate(f, "ChocolateRiver", -50, 50, if zs > 0 then 20 else -63, if zs > 0 then 63 else -20, D)
		-- Caramel shore and a frosting edge.
		flat(f, "CaramelShore", V(104, 0.02, 2), CF(0, 0.012, zs * 64), CARAMEL)
		for _, xs in { -1, 1 } do
			flat(f, "CaramelShore", V(2, 0.02, 30), CF(xs * 51.2, 0.012, zs * 50), CARAMEL)
			for _, z in { 23, 29, 35 } do
				candyCane(f, V(xs * 50.6, 0, zs * z), 2.6, 0.45, if xs > 0 then 0 else 180)
			end
		end
		-- Swirls on the chocolate.
		for i = 1, 5 do
			local r = flat(f, "ChocoSwirl", V(rrange(4, 8), 0.02, 0.4), CF(rrange(-40, 40), SURF, zs * rrange(24, 60)) * ry(rrange(-30, 30)), CHOC_MILK)
			r.Transparency = 0.2
		end
	end
	flat(f, "RiverBed", V(76, 0.02, 40), CF(0, 0.02, 0), CHOC_DARK)
	chocolate(f, "ChocolateRiver", -38, 38, -20, 20, D)
	-- Cookie rafts under the burger spawns.
	for _, zs in { -1, 1 } do
		vcyl(f, "BurgerCookie", 0.1, 10, CF(0, 0.08, zs * 30), WAFER, M.Sand)
	end

	-- Chocolate falls: striped pipes come over the north and south walls and
	-- pour into the bays (all walk-through scenery).
	for _, zs in { -1, 1 } do
		for _, xs in { -1, 1 } do
			local x, zEnd = xs * 30, zs * 57
			pipe(f, V(x, 26, zs * 112), V(x, 26, zEnd), 3.2, CHERRY, WHITE, 5)
			local fall = deco(f, "ChocoFall", V(2.4, 25 - D, 1.4), CF(x, (25 + D) / 2, zEnd), CHOC, M.SmoothPlastic)
			fall.CastShadow = false
			cyl(f, "ChocoFoam", V(0.06, 7, 7), CF(x, SURF, zEnd) * UP, CHOC_MILK).CastShadow = false
			for i = 1, 3 do
				ball(f, "ChocoSplash", rrange(1.2, 2), CF(x + rrange(-2.5, 2.5), D + 0.2, zEnd + rrange(-2.5, 2.5)), CHOC_MILK)
			end
			-- Tank outside the wall feeding the pipe.
			vcyl(f, "ChocoTank", 26, 18, CF(x, 13, zs * 118), C(200, 205, 215), M.Metal)
			vcyl(f, "ChocoTankBand", 1.2, 18.4, CF(x, 20, zs * 118), CHERRY, M.Metal)
			ellipsoid(f, "ChocoTankDome", V(18, 8, 18), CF(x, 26, zs * 118), C(200, 205, 215), M.Metal)
			pipe(f, V(x, 26, zs * 112), V(x, 26, zs * 110), 3.2, CHERRY, WHITE, 5)
		end
	end

	-- North island: candy meadow with mushrooms and lollipop trees.
	local ni = newFolder(f, "NorthIsland")
	vcyl(ni, "IslandMeadow", 0.12, 26, CF(0, 0.08, 50), MEADOW, M.Grass)
	mushroom(ni, V(-5, 0.2, 55), 5, 6, CHERRY, true)
	mushroom(ni, V(5, 0.2, 54), 3.5, 4.5, PINK, true)
	mushroom(ni, V(7, 0.2, 45), 2.6, 3.4, GRAPE, true)
	lollipop(ni, V(-8, 0.2, 45), 7, 4, 180, LEMON, PINK, true)
	lollipop(ni, V(1, 0.2, 60), 8, 4.5, 180, MINT, WHITE, true)
	for i, p in { V(-2, 0.2, 44), V(3, 0.2, 48), V(-9, 0.2, 52), V(9, 0.2, 52), V(-3, 0.2, 59) } do
		gumdrop(ni, p, 1.4, CANDY[i])
	end
	raiseIsland(ni, 0, 50, 26, D)

	-- South island: a giant cupcake and gummy bears.
	local si = newFolder(f, "SouthIsland")
	vcyl(si, "IslandMeadow", 0.12, 28, CF(0, 0.08, -50), MEADOW, M.Grass)
	cupcake(si, CF(0, 0.2, -52), 1.4, PINK, CREAM, true)
	gummyBear(si, CF(-8, 0.2, -46) * ry(200), 0.9, CHERRY, true)
	gummyBear(si, CF(8, 0.2, -46) * ry(160), 0.9, LEMON, true)
	gummyBear(si, CF(6, 0.2, -58) * ry(20), 0.7, MINT, true)
	for i, p in { V(-6, 0.2, -58), V(-10, 0.2, -52), V(10, 0.2, -52) } do
		gumdrop(si, p, 1.3, CANDY[i + 2])
	end
	raiseIsland(si, 0, -50, 28, D)

	-- Wafer docks (deck above the chocolate, x ±38..48, step x ±48..50).
	for _, zs in { -1, 1 } do
		for _, xs in { -1, 1 } do
			local dz = zs * 45
			local deckTop = D + 0.1
			solid(f, "WaferDock", V(10, 0.5, 4), CF(xs * 43, deckTop - 0.25, dz), WAFER, M.Sand)
			solid(f, "WaferDockStep", V(2, deckTop / 2, 4), CF(xs * 49, deckTop / 4, dz), WAFER, M.Sand)
			for k = -2, 2 do
				flat(f, "WaferLine", V(0.25, 0.04, 4), CF(xs * 43 + k * 2, deckTop + 0.01, dz), C(200, 150, 95))
			end
			for _, ox in { -5.5, 5.5 } do
				candyCane(f, V(xs * 44 + ox, 0, dz - zs * 2.2), 2.2 + D, 0.5, 0)
			end
		end
	end
	-- Marshmallows bobbing at the surface (the donut floaties are the real
	-- pickups from PickupService, so no look-alike scenery here).
	for i = 1, 6 do
		local zs = if i % 2 == 0 then 1 else -1
		local mm = vcyl(f, "Marshmallow", 1.4, 1.8, CF(rrange(-44, 44), D + 0.3, zs * rrange(24, 32)), WHITE)
		mm.CastShadow = false
	end
	sign(f, "RiverSign", V(8, 2.4, 0.3), CF(47, 4.6, 36) * ry(-90), CHOC_DARK, "CHOCOLATE RIVER\nKNEE DEEP!", CREAM, CHOC_DARK, CARAMEL, FONT, true)
	deco(f, "RiverSignPost", V(0.35, 4, 0.35), CF(47, 2, 36), CREAM)
end

-- Wafer bridge on the main street (names Bridge*/Ramp* may sit in the main
-- street corridor). Deck top 7, ramps 30 long rising 7.
local function buildBridge(root: Instance)
	local f = newFolder(root, "Bridge")
	local top, rampLen, halfDeck, width = 7, 30, 8, 20
	solid(f, "BridgeDeck", V(halfDeck * 2, 0.8, width), CF(0, top - 0.4, 0), WAFER, M.Sand)
	for k = -3, 3 do
		flat(f, "BridgeWafer", V(0.3, 0.04, width), CF(k * 2, top + 0.02, 0), C(200, 150, 95))
	end
	local rx0 = halfDeck + rampLen / 2
	wedge(f, "RampWest", V(width, top, rampLen), CF(-rx0, top / 2, 0) * ry(90), C(255, 236, 240), M.SmoothPlastic, true)
	wedge(f, "RampEast", V(width, top, rampLen), CF(rx0, top / 2, 0) * ry(-90), C(255, 236, 240), M.SmoothPlastic, true)
	local slope = math.atan(top / rampLen)
	local slopeLen = math.sqrt(rampLen * rampLen + top * top)
	-- Peppermint stripes up the ramps (walk-through, just above the slope).
	for _, xs in { -1, 1 } do
		for i = 1, 5 do
			local along = (i - 0.5) / 5 * rampLen -- distance from the deck end
			local x = xs * (halfDeck + along)
			local y = top - along * top / rampLen + 0.05
			flat(f, "RampStripe", V(2.2, 0.04, width), CF(x, y, 0) * rz(xs * -math.deg(slope)), C(240, 70, 90))
		end
	end
	-- Pillars under the deck: stacked chocolate drops.
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			vcyl(f, "BridgePillar", top - 0.8, 1.6, CF(sx * (halfDeck - 0.9), (top - 0.8) / 2, sz * (width / 2 - 0.9)), CHOC, M.SmoothPlastic, true)
		end
	end
	-- Candy-cane rails.
	for _, zs in { -1, 1 } do
		local z = zs * (width / 2 - 0.2)
		deco(f, "BridgeRail", V(halfDeck * 2, 0.35, 0.35), CF(0, top + 3, z), CHERRY)
		deco(f, "BridgeRail", V(slopeLen, 0.35, 0.35), CF(-rx0, top / 2 + 3, z) * rz(math.deg(slope)), CHERRY)
		deco(f, "BridgeRail", V(slopeLen, 0.35, 0.35), CF(rx0, top / 2 + 3, z) * rz(-math.deg(slope)), CHERRY)
		for x = -36, 36, 6 do
			local y = top - math.max(0, math.abs(x) - halfDeck) * top / rampLen
			deco(f, "BridgeRailPost", V(0.4, 3, 0.4), CF(x, y + 1.5, z), if (x / 6) % 2 == 0 then WHITE else CHERRY)
			ball(f, "BridgeRailGumdrop", 0.8, CF(x, y + 3.3, z), CANDY[(math.floor(x / 6) % #CANDY) + 1])
		end
	end
	-- CANDY FACTORY arch: two giant candy canes hold the banner.
	for _, zs in { -1, 1 } do
		candyCane(f, V(0, 0, zs * 13), 19, 1.6, if zs > 0 then 270 else 90, true)
	end
	sign(f, "BridgeArchBeam", V(29, 3.6, 1.5), CF(0, 21, 0) * ry(90), PINK, "CANDY FACTORY", WHITE, CHOC_DARK, LEMON, FONT, true)
	for i = -3, 3 do
		gumdrop(f, V(0, 23.2, i * 3.8), 1.6, CANDY[(i + 4) % #CANDY + 1])
	end
	wrappedCandy(f, CF(0, 25, 0) * ry(90), 3, LEMON, CHERRY)
end

-- Gardens, plazas, factory scenery --------------------------------------------

local function buildGardens(root: Instance)
	local f = newFolder(root, "Gardens")
	-- Gumdrop garden strip Z ±(79..89) along the factory walls.
	for _, zs in { -1, 1 } do
		for i, x in { -150, -116, -84, -40, 0, 40, 84, 116, 150 } do
			local z = zs * rrange(82.5, 86.5)
			if i % 3 == 0 then
				mushroom(f, V(x, 0, z), rrange(3, 5), rrange(4, 6), pick(CANDY), true)
			elseif i % 3 == 1 then
				lollipop(f, V(x, 0, z), rrange(7, 10), rrange(4, 5), if zs > 0 then 180 else 0, pick(CANDY), WHITE, true)
			else
				for k = 0, 2 do
					gumdrop(f, V(x + k * 2.4 - 2.4, 0, z + (k % 2) * 1.2), rrange(1.6, 2.4), pick(CANDY))
				end
			end
		end
	end
	-- Corner plazas |X| 146..160: cupcake, wrapped candy, gumball machine.
	for _, zs in { -1, 1 } do
		for _, xs in { -1, 1 } do
			local function P(x: number, z: number): CFrame
				return CF(xs * x, 0.3, zs * z)
			end
			cupcake(f, P(153, 40), 0.8, pick(CANDY), CREAM, true)
			wrappedCandy(f, P(154, 52) * CF(0, 1.6, 0) * ry(90), 3, pick(CANDY), WHITE, true)
			-- Gumball machine.
			local base = P(153, 62)
			vcyl(f, "GumballStand", 3, 1.6, base * CF(0, 1.5, 0), CHERRY, M.Metal, true)
			local globe = ball(f, "GumballGlobe", 3.6, base * CF(0, 4.6, 0), C(220, 240, 255), M.Glass)
			globe.Transparency = 0.5
			for i = 1, 6 do
				ball(f, "Gumball", 0.8, base * CF(rrange(-0.9, 0.9), 4.1 + rrange(-0.3, 0.8), rrange(-0.9, 0.9)), pick(CANDY))
			end
			vcyl(f, "GumballCap", 0.5, 1.4, base * CF(0, 6.5, 0), CHERRY, M.Metal)
		end
	end
	-- Team yards: giant cupcakes (Red's north, Blue's south: point-symmetric).
	cupcake(f, CF(-182, 0.2, 70), 1.6, CHERRY, BUBBLEGUM, true)
	cupcake(f, CF(182, 0.2, -70), 1.6, SKY, CREAM, true)
end

local function buildFactory(root: Instance, m: { [string]: any })
	local f = newFolder(root, "Factory")
	local L2, W2 = m.fieldLength / 2, m.fieldWidth / 2
	-- Striped pipes running along the tops of the long walls (inside, high).
	for _, zs in { -1, 1 } do
		pipe(f, V(-L2 + 6, 22.2, zs * (W2 - 3)), V(L2 - 6, 22.2, zs * (W2 - 3)), 2, MINT, WHITE, 16)
		for x = -160, 160, 80 do
			pipe(f, V(x, 22.2, zs * (W2 - 3)), V(x, 22.2, zs * (W2 + 24)), 2, MINT, WHITE, 6)
		end
	end
	-- Smokestacks outside the walls puffing cotton-candy clouds.
	for i, p in { V(-150, 0, 112), V(-80, 0, 116), V(80, 0, -116), V(150, 0, -112), V(-224, 0, -40), V(224, 0, 40) } do
		local h = 44 + (i % 3) * 8
		for k = 0, 3 do
			vcyl(f, "Smokestack", h / 4, 7, CF(p.X, h / 8 + k * h / 4, p.Z), if k % 2 == 0 then CHERRY else WHITE, M.Brick)
		end
		vcyl(f, "SmokestackRim", 1.2, 8.2, CF(p.X, h, p.Z), CHOC_DARK, M.Metal)
		cloud(f, V(p.X, h + 6, p.Z), 7, if i % 2 == 0 then PINK else SKY)
	end
	-- Cotton-candy clouds over the field.
	for _, c in { { -110, 58, 30 }, { -20, 64, -50 }, { 60, 60, 40 }, { 140, 56, -20 }, { -160, 62, -60 } } do
		cloud(f, V(c[1], c[2], c[3]), 8, if c[1] % 3 == 0 then PINK else C(255, 220, 240))
	end
end

local function buildSignage(root: Instance)
	local f = newFolder(root, "Signs")
	local ads = {
		{ x = -90, z = 1, text = "FRESH FUDGE DAILY!", bg = CHOC, fg = CREAM },
		{ x = 90, z = 1, text = "TAFFY: PULLED BY HAND", bg = PINK, fg = WHITE },
		{ x = -90, z = -1, text = "GUMDROPS 2 FOR 1", bg = MINT, fg = CHERRY },
		{ x = 90, z = -1, text = "LICK A LOLLIPOP!", bg = CHERRY, fg = LEMON },
	}
	for i, ad in ads do
		local cf = CF(ad.x, 15.5, ad.z * 88.4) * (if ad.z > 0 then CF() else ry(180))
		sign(f, "Billboard" .. i, V(34, 7, 0.5), cf, ad.bg, ad.text, ad.fg, BLACK, WHITE, FONT)
		for _, u in { -14, 14 } do
			deco(f, "BillboardStilt", V(0.8, 12.8, 0.8), cf * CF(u, -6.4, 0.5), if u > 0 then CHERRY else WHITE)
		end
	end
end

-- Theme ------------------------------------------------------------------------

function MapCandy.buildTheme(folder: Instance, m: { [string]: any })
	seed = 20261207 -- same layout every build
	buildBoundary(folder, m)
	buildGround(folder, m)
	buildStreets(folder, m)
	buildRiver(folder, m)
	buildBridge(folder)
	buildShops(folder)
	buildGardens(folder)
	buildFactory(folder, m)
	buildSignage(folder)
end

-- Lighting ---------------------------------------------------------------------
-- Same properties the other themes set: a warm, sweet afternoon with a pink
-- haze, saturation a little above Water World.
function MapCandy.lighting()
	local Lighting = game:GetService("Lighting")
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 2
	Lighting.Ambient = C(84, 70, 78)
	Lighting.OutdoorAmbient = C(140, 124, 134)
	Lighting.ColorShift_Top = C(60, 38, 30)
	Lighting.ExposureCompensation = -0.1
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.85

	local function effect(className: string, name: string): any
		local e = Lighting:FindFirstChild(name)
		if e and e.ClassName ~= className then
			e:Destroy()
			e = nil
		end
		if not e then
			e = Instance.new(className :: any)
			e.Name = name
			e.Parent = Lighting
		end
		return e
	end
	local atm = effect("Atmosphere", "Atmosphere")
	atm.Density = 0.2
	atm.Offset = 0.1
	atm.Color = C(255, 210, 230)
	atm.Decay = C(255, 190, 170)
	atm.Glare = 0.2
	atm.Haze = 0.5
	local bloom = effect("BloomEffect", "Bloom")
	bloom.Intensity = 0.4
	bloom.Size = 24
	bloom.Threshold = 1.5
	local cc = effect("ColorCorrectionEffect", "ColorCorrection")
	cc.Saturation = 0.3
	cc.Contrast = 0.06
	cc.Brightness = 0.01
	cc.TintColor = C(255, 246, 246)
	local rays = effect("SunRaysEffect", "SunRays")
	rays.Intensity = 0.08
	rays.Spread = 0.7
end

return MapCandy
