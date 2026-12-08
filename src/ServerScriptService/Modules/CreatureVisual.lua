-- Builds a stage-specific creature from primitives (Rift-Born direction, see PRIMAL_SHIFT_UI_AND_IDENTITY.md).
-- Bodies are rich, non-glowing midtones. The rift is the brightest element: a warm bone-white core with a narrow edge
-- that biome affinity tints. Mutations change the rift: Chromatic = prismatic edge, Volatile = ember fissures,
-- Celestial = pale gold with star-like motes.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))

local CreatureVisual = {}

local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local RIFT_CORE = Color3.fromRGB(255, 246, 222)
local RIFT_EDGE = Color3.fromRGB(77, 202, 167) -- default edge when there is no biome affinity

local function newPart(props)
	local p = Instance.new("Part")
	p.Anchored = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do p[k] = v end
	return p
end

local function emitter(parent, colors, rate, speed, size)
	local e = Instance.new("ParticleEmitter")
	e.Rate = rate
	e.Lifetime = NumberRange.new(0.8, 1.5)
	e.Speed = NumberRange.new(speed * 0.5, speed)
	e.Size = NumberSequence.new(size)
	e.LightEmission = 1
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
	local keys = {}
	for i, c in ipairs(colors) do
		keys[i] = ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), c)
	end
	e.Color = ColorSequence.new(keys)
	e.Parent = parent
	return e
end

-- Body: rich non-glowing midtone. Detail: small accents (eyes, sensor tips).
local PALETTE = {
	{Body = Color3.fromRGB(30, 120, 125),  Detail = Color3.fromRGB(200, 255, 110)}, -- Spark
	{Body = Color3.fromRGB(45, 140, 150),  Detail = Color3.fromRGB(170, 255, 240)}, -- Drifter
	{Body = Color3.fromRGB(88, 122, 66),   Detail = Color3.fromRGB(255, 170, 40)},  -- Stalker
	{Body = Color3.fromRGB(66, 104, 116),  Detail = Color3.fromRGB(255, 120, 50)},  -- Predator
	{Body = Color3.fromRGB(92, 114, 158),  Detail = Color3.fromRGB(150, 215, 255)}, -- Titan
	{Body = Color3.fromRGB(122, 94, 80),   Detail = Color3.fromRGB(255, 150, 80)},  -- Colossus
	{Body = Color3.fromRGB(80, 62, 116),   Detail = Color3.fromRGB(255, 205, 95)},  -- Primordial
	{Body = Color3.fromRGB(104, 72, 158),  Detail = Color3.fromRGB(255, 235, 170)}, -- Sovereign
}

-- Stage builders. h = helpers; each returns the rift core part (mutation effects attach to it).
-- Units are multiples of R (the creature's bounding radius). Ground is y = 0, forward is -Z.
local B = {}

B[1] = function(h) -- Spark: vulnerable larval mote in a translucent shell, tiny warm-white pinprick
	local hv = 0.5
	h.blob(1.5, 1.5, 1.9, 0, hv + 0.8, 0, h.body)
	h.blob(0.7, 0.7, 1.2, 0, hv + 0.75, 1.2, h.body)
	h.blob(0.35, 0.35, 0.7, 0, hv + 0.7, 2.0, h.body)
	h.blob(2.0, 2.0, 2.4, 0, hv + 0.8, 0.1, h.light, SMOOTH, 0.6) -- translucent shell
	for _, s in ipairs({-1, 1}) do
		h.rod(s * 0.3, hv + 1.4, -0.7, s * 0.25, 0.8, -0.6, 0.8, 0.07, h.light, SMOOTH, true, h.detail)
	end
	return h.riftBlob(0.34, 0.34, 0.34, 0, hv + 0.9, -0.93)
end

B[2] = function(h) -- Drifter: soft glider with long veil fins; a ribbon of light through the membrane
	h.blob(1.7, 0.95, 2.1, 0, 0.85, 0, h.body)
	h.blob(0.35, 0.35, 1.2, 0, 0.8, 1.4, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(1.3, 0.04, 2.6, s * 1.3, 0.85, 0.7, h.light, SMOOTH, 0.35, CFrame.Angles(0, math.rad(s * -16), math.rad(s * 5)))
		h.rod(s * 0.3, 0.95, -0.95, s * 0.1, 0.1, -1, 0.7, 0.07, h.light, SMOOTH, true, h.detail)
		h.riftSeam(0.07, 0.04, 1.5, s * 0.95, 0.9, 0.75, CFrame.Angles(0, math.rad(s * -16), 0))
	end
	for i = 1, 3 do
		h.box(1.3 - i * 0.3, 0.04, 0.8, 0, 0.8 - i * 0.05, 1.3 + i * 0.7, h.light, SMOOTH, 0.4, CFrame.Angles(0, math.rad(i % 2 == 0 and 8 or -8), 0))
	end
	return h.riftSeam(0.14, 0.05, 2.2, 0, 1.34, 0.1)
end

B[3] = function(h) -- Stalker: low six-limbed hunter with hooked forelimbs; a narrow slit between shoulder plates
	h.blob(0.95, 0.85, 1.1, 0, 0.95, -0.35, h.body)
	h.blob(0.85, 0.85, 1.1, 0, 1.2, 0.65, h.body)
	h.blob(0.65, 0.55, 0.8, 0, 0.95, -1.1, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(0.22, 0.8, 0.28, s * 0.5, 0.4, 0.15, h.body)  -- mid legs
		h.box(0.26, 1.1, 0.3, s * 0.45, 0.55, 0.95, h.body) -- long rear legs
		h.rod(s * 0.5, 1.0, -0.75, s * 0.2, -0.6, -0.7, 0.9, 0.13, h.dark, SMOOTH)          -- forelimb
		h.rod(s * 0.69, 0.43, -1.42, s * -0.3, -0.5, -0.1, 0.42, 0.1, h.light, SMOOTH)       -- hook
		h.box(0.45, 0.3, 0.85, s * 0.45, 1.42, -0.3, h.light, SMOOTH, 0, CFrame.Angles(0, 0, math.rad(s * -14))) -- shoulder plate
		h.blob(0.15, 0.15, 0.15, s * 0.2, 1.05, -1.45, h.detail, NEON)
		h.rod(s * 0.15, 1.2, -1.0, s * 0.35, 0.55, 0.8, 0.9, 0.1, h.light, SMOOTH)           -- swept horns
	end
	h.rod(0, 1.2, 1.1, 0, 0.1, 1, 1.3, 0.16, h.body, SMOOTH)
	h.blob(0.3, 0.3, 0.3, 0, 1.3, 2.45, h.light, SMOOTH)
	return h.riftSeam(0.11, 0.62, 0.9, 0, 1.5, -0.3)
end

B[4] = function(h) -- Predator: heavy jawed quadruped with crown horns; a split seam along jaw and chest
	h.blob(1.5, 1.3, 1.5, 0, 1.25, -0.2, h.body)
	h.blob(1.0, 0.95, 1.1, 0, 1.0, 0.9, h.body)
	h.blob(1.0, 0.8, 1.1, 0, 1.72, -1.3, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(0.38, 0.22, 0.95, s * 0.28, 1.27, -1.3, h.body, SMOOTH, 0, CFrame.Angles(0, math.rad(s * 8), 0)) -- split jaw
		h.box(0.5, 0.95, 0.55, s * 0.62, 0.45, -0.55, h.body)
		h.box(0.5, 0.95, 0.6, s * 0.5, 0.45, 0.95, h.body)
		h.blob(0.14, 0.14, 0.14, s * 0.3, 1.87, -1.8, h.detail, NEON)
	end
	h.box(1.1, 0.18, 0.55, 0, 2.09, -1.35, h.light)
	for i = 0, 4 do -- crown horns
		local a = math.rad(-50 + i * 25)
		h.rod(math.sin(a) * 0.4, 2.07, -1.3, math.sin(a) * 0.8, 1, -0.1, i == 2 and 0.8 or 0.55, 0.1, h.light, SMOOTH)
	end
	h.riftSeam(0.09, 0.09, 0.95, 0, 1.34, -1.3)        -- along the jaw
	return h.riftSeam(0.09, 0.7, 0.1, 0, 0.92, -0.93)  -- down the exposed chest
end

B[5] = function(h) -- Titan: upright guardian, broad mantle, long arms; bright vertical core under a cracked breastplate
	h.blob(1.5, 1.7, 1.1, 0, 1.55, 0, h.body)
	h.blob(1.1, 0.7, 0.9, 0, 0.9, 0, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(0.6, 0.95, 0.7, s * 0.4, 0.45, 0, h.body)
		h.box(0.5, 1.2, 0.5, s * 1.05, 1.5, 0, h.body)
		h.blob(0.75, 0.75, 0.75, s * 1.05, 0.55, -0.1, h.body)
		h.box(0.06, 0.9, 0.06, s * 1.05, 1.5, -0.27, h.edge, NEON, 0.35)
		h.box(0.5, 1.15, 0.25, s * 0.33, 1.65, -0.58, h.light, SMOOTH, 0, CFrame.Angles(0, 0, math.rad(s * -4)))        -- breastplate halves
		h.box(0.04, 0.45, 0.28, s * 0.45, 1.45, -0.58, h.dark, SMOOTH, 0, CFrame.Angles(0, 0, math.rad(s * 35)))        -- cracks
		h.box(0.04, 0.35, 0.28, s * 0.25, 2.0, -0.58, h.dark, SMOOTH, 0, CFrame.Angles(0, 0, math.rad(s * -28)))
		h.rod(s * 0.2, 2.85, -0.45, s * 0.1, 0.2, -1, 0.6, 0.07, h.light, SMOOTH, true, h.detail)
	end
	h.box(2.7, 0.3, 1.4, 0, 2.4, 0.05, h.light)
	h.blob(0.75, 0.75, 0.8, 0, 2.8, -0.15, h.body)
	return h.riftSeam(0.13, 1.05, 0.2, 0, 1.65, -0.6)
end

B[6] = function(h) -- Colossus: low plated beast, uneven legs, dorsal ridges; dim fault lines converging at the spine
	h.blob(2.2, 1.3, 2.5, 0, 1.15, 0, h.body)
	for _, leg in ipairs({{-1, -1, 0.95}, {1, -1, 0.7}, {-1, 1, 1.05}, {1, 1, 0.6}}) do
		h.box(0.75, leg[3], 0.75, leg[1] * 0.95, leg[3] / 2, leg[2] * 0.85, h.body)
	end
	h.blob(1.0, 0.85, 1.1, 0, 1.15, -1.6, h.body)
	for _, s in ipairs({-1, 1}) do
		h.blob(0.16, 0.16, 0.16, s * 0.28, 1.3, -2.05, h.detail, NEON)
	end
	h.box(1.1, 0.22, 0.9, 0, 1.72, -0.2, h.dark, SMOOTH, 0, CFrame.Angles(0, math.rad(8), 0)) -- back plates
	h.box(0.9, 0.2, 0.8, -0.3, 1.75, 0.85, h.dark, SMOOTH, 0, CFrame.Angles(0, math.rad(-10), 0))
	h.box(0.7, 0.2, 0.7, 0.35, 1.7, 1.5, h.dark, SMOOTH, 0, CFrame.Angles(0, math.rad(14), 0))
	local ridges = {
		{-0.3, -0.9, 1.0, -0.2, 1, -0.2}, {0.2, -0.4, 1.5, 0.1, 1, 0}, {-0.1, 0.1, 1.2, -0.3, 1, 0.2},
		{0.4, 0.5, 1.8, 0.2, 1, 0.1}, {-0.35, 0.9, 1.1, -0.4, 1, 0.3}, {0.1, 1.2, 0.8, 0.3, 1, 0.4},
	}
	for _, r in ipairs(ridges) do
		h.rod(r[1], 1.75, r[2], r[4], r[5], r[6], r[3], 0.22, h.light, SMOOTH)
	end
	local spine = Vector3.new(0, 1.8, 0.6) -- fault lines converge here
	for _, s in ipairs({-1, 1}) do
		for _, z in ipairs({-0.5, 0.4, 1.3}) do
			local from = Vector3.new(s * 0.95, 1.3, z)
			local d = spine - from
			h.rod(from.X, from.Y, from.Z, d.X, d.Y, d.Z, d.Magnitude, 0.05, h.edge, NEON)
		end
	end
	return h.riftBlob(0.4, 0.4, 0.4, spine.X, spine.Y, spine.Z)
end

B[7] = function(h) -- Primordial: asymmetric hovering giant, orbiting fragments; an open rift ring, visibly incomplete
	local lev = 0.7
	h.blob(1.7, 2.3, 1.5, 0.1, lev + 1.3, 0, h.body)
	h.blob(1.0, 1.5, 1.1, -0.9, lev + 0.9, 0.3, h.body)
	h.blob(0.9, 0.9, 0.9, 0.5, lev + 2.5, -0.1, h.body)
	for _, s in ipairs({-1, 1}) do
		h.rod(s * 0.3, lev + 2.2, -0.7, s * 0.1, 0.3, -1, 0.8, 0.07, h.light, SMOOTH, true, h.detail)
	end
	for i = 0, 8 do -- orbiting fragments (a gap in the orbit)
		if i ~= 3 and i ~= 4 then
			local a = math.rad(i * 40)
			h.box(0.7, 0.12, 0.4, math.cos(a) * 2.0, lev + 1.6 + (i % 2) * 0.25, math.sin(a) * 2.0, Color3.fromRGB(225, 215, 190), SMOOTH, 0,
				CFrame.Angles(0, -a, 0) * CFrame.Angles(math.rad(15), 0, 0))
		end
	end
	h.riftRing(0, lev + 1.5, -0.85, 0.8, 12, {[3] = true, [4] = true, [5] = true}) -- open ring: three segments missing
	return h.riftBlob(0.45, 0.45, 0.45, 0, lev + 1.5, -0.8)
end

B[8] = function(h) -- Sovereign: graceful apex beast (not a humanoid), a complete luminous crown around the core
	h.blob(1.5, 1.0, 2.4, 0, 1.5, 0.2, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(0.24, 1.1, 0.27, s * 0.42, 0.55, -0.7, h.body)
		h.box(0.24, 1.1, 0.27, s * 0.42, 0.55, 0.95, h.body)
		h.rod(s * 0.12, 2.85, -1.35, s * 0.45, 1, 0.3, 1.0, 0.07, h.light, SMOOTH, true, Color3.fromHSV(s == 1 and 0.55 or 0.92, 0.55, 1))
	end
	h.rod(0, 1.75, -0.85, 0, 0.9, -0.5, 1.1, 0.38, h.body, SMOOTH)   -- long neck
	h.blob(0.55, 0.5, 0.85, 0, 2.66, -1.45, h.body)                    -- head
	h.rod(0, 1.6, 1.3, 0, 0.2, 1, 1.5, 0.2, h.body, SMOOTH)            -- tail
	for i = -1, 1 do
		h.rod(0, 1.75, 2.7, i * 0.35, 0.3, 1, 0.9, 0.06, h.light, SMOOTH, true, Color3.fromHSV(0.1 + i * 0.12, 0.5, 1))
	end
	h.riftRing(0, 1.95, -0.95, 0.85, 16)                                -- complete crown ring
	for i = -2, 2 do                                                    -- crown prongs
		local a = math.rad(i * 22)
		h.rod(math.sin(a) * 0.85, 1.95 + math.cos(a) * 0.85, -0.95, math.sin(a) * 0.6, math.cos(a), 0, 0.4, 0.07, RIFT_CORE, NEON, true, h.edge)
	end
	return h.riftBlob(0.5, 0.5, 0.5, 0, 1.6, -1.0)
end

function CreatureVisual.Apply(character, stage, mutationName, affinityKey)
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	local old = character:FindFirstChild("Creature")
	if old then old:Destroy() end

	-- hide the default avatar
	for _, d in ipairs(character:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Transparency = 1
		elseif d:IsA("Decal") then
			d.Transparency = 1
		end
	end

	local s = Config.Stages[stage]
	local R = 1.2 * s.Scale
	local pal = PALETTE[stage]
	local biome = affinityKey and affinityKey ~= "" and Config.Biomes[affinityKey] or nil

	local model = Instance.new("Model")
	model.Name = "Creature"
	local G = hrp.CFrame * CFrame.new(0, -3, 0) -- ground point under the root
	local parts, edges, cores = {}, {}, {}

	local function add(p)
		p.Parent = model
		table.insert(parts, p)
		return p
	end

	local h = {
		body = pal.Body, detail = pal.Detail,
		edge = biome and biome.Color or RIFT_EDGE,
		light = pal.Body:Lerp(Color3.new(1, 1, 1), 0.35),
		dark = pal.Body:Lerp(Color3.new(0, 0, 0), 0.35),
	}
	function h.blob(sx, sy, sz, px, py, pz, color, material, transp)
		local p = newPart({Size = Vector3.new(sx * R, sy * R, sz * R), Color = color, Material = material or SMOOTH, Transparency = transp or 0,
			CFrame = G * CFrame.new(px * R, py * R, pz * R)})
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return add(p)
	end
	function h.box(sx, sy, sz, px, py, pz, color, material, transp, rot)
		return add(newPart({Size = Vector3.new(sx * R, sy * R, sz * R), Color = color, Material = material or SMOOTH, Transparency = transp or 0,
			CFrame = G * CFrame.new(px * R, py * R, pz * R) * (rot or CFrame.identity)}))
	end
	function h.rod(fx, fy, fz, dx, dy, dz, len, thick, color, material, tip, tipColor)
		local from = Vector3.new(fx * R, fy * R, fz * R)
		local dir = Vector3.new(dx, dy, dz).Unit
		local center = from + dir * (len * R / 2)
		local up = math.abs(dir.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
		local p = newPart({Shape = Enum.PartType.Cylinder, Size = Vector3.new(len * R, thick * R, thick * R), Color = color, Material = material or NEON,
			CFrame = G * (CFrame.lookAt(center, center + dir, up) * CFrame.Angles(0, math.rad(90), 0))})
		add(p)
		if tip then
			add(newPart({Shape = Enum.PartType.Ball, Size = Vector3.one * thick * R * 2.4, Color = tipColor or color, Material = tipColor and NEON or (material or NEON),
				CFrame = G * CFrame.new(from + dir * len * R)}))
		end
		return p
	end
	-- Rift pieces: a warm bone-white core inside a slightly larger edge in the biome (or default) color.
	function h.riftBlob(sx, sy, sz, px, py, pz)
		local edge = h.blob(sx * 1.4, sy * 1.4, sz * 1.4, px, py, pz, h.edge, NEON, 0.45)
		table.insert(edges, edge)
		local core = h.blob(sx, sy, sz, px, py, pz, RIFT_CORE, NEON)
		table.insert(cores, core)
		return core
	end
	function h.riftSeam(sx, sy, sz, px, py, pz, rot)
		local edge = h.box(sx + 0.05, sy + 0.05, sz, px, py, pz, h.edge, NEON, 0.3, rot)
		table.insert(edges, edge)
		local core = h.box(sx, sy, sz + 0.04, px, py, pz, RIFT_CORE, NEON, 0, rot)
		table.insert(cores, core)
		return core
	end
	-- A ring of seam segments in the XY plane (facing forward). skip = set of segment indexes to leave out.
	function h.riftRing(cx, cy, cz, radius, count, skip)
		local arc = 2 * math.pi * radius / count
		for i = 0, count - 1 do
			if not (skip and skip[i]) then
				local a = i / count * 2 * math.pi
				h.riftSeam(arc * 0.8, 0.09, 0.1, cx + math.sin(a) * radius, cy + math.cos(a) * radius, cz, CFrame.Angles(0, 0, -a))
			end
		end
	end

	local node = B[stage](h)
	local body = parts[1]
	body.Name = "Body"
	node = node or body

	-- mutations change the rift itself
	local mscale = math.sqrt(s.Scale)
	if mutationName == "Chromatic" then -- prismatic edge
		for i, e in ipairs(edges) do e.Color = Color3.fromHSV((i * 0.11) % 1, 0.65, 1) end
		emitter(node, {Color3.fromRGB(255, 120, 210), Color3.fromRGB(110, 255, 255), Color3.fromRGB(255, 255, 130), Color3.fromRGB(190, 130, 255)}, 7, 2.5, 0.4 * mscale)
	elseif mutationName == "Volatile" then -- ember fissures
		for _, e in ipairs(edges) do e.Color = Color3.fromRGB(255, 110, 40) end
		for _, c in ipairs(cores) do c.Color = Color3.fromRGB(255, 226, 190) end
		for i = 1, 5 do
			local a = math.rad(i * 72 + 20)
			add(newPart({Size = Vector3.new(0.07 * R, 0.5 * R, 0.07 * R), Color = Color3.fromRGB(255, 120, 40), Material = NEON,
				CFrame = node.CFrame * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.55 * R, 0)}))
		end
		emitter(node, {Color3.fromRGB(255, 210, 90), Color3.fromRGB(255, 90, 20), Color3.fromRGB(120, 20, 0)}, 14, 4, 0.5 * mscale)
	elseif mutationName == "Celestial" then -- pale gold with star-like motes
		for _, e in ipairs(edges) do e.Color = Color3.fromRGB(255, 226, 150) end
		for _, c in ipairs(cores) do c.Color = Color3.fromRGB(255, 248, 218) end
		emitter(node, {Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 232, 150), Color3.fromRGB(255, 210, 110)}, 16, 3.5, 0.6 * mscale)
	end

	model.PrimaryPart = body
	model.Parent = character

	local function weld(a, b)
		local w = Instance.new("WeldConstraint")
		w.Part0 = a
		w.Part1 = b
		w.Parent = a
	end
	weld(hrp, body)
	for i = 2, #parts do weld(body, parts[i]) end
end

return CreatureVisual
