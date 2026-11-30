-- Builds a stage-specific creature from primitives. Shared lineage: dark smooth core, forward sensory
-- points, and a luminous energy node. Affinity tints the glowing accents, not the silhouette.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))

local CreatureVisual = {}

local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon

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

-- Per-stage palette: body (core) and default accent (glow)
local PALETTE = {
	{Body = Color3.fromRGB(30, 120, 125),  Accent = Color3.fromRGB(170, 255, 60)},   -- Spark: deep teal, lime core
	{Body = Color3.fromRGB(45, 140, 150),  Accent = Color3.fromRGB(160, 255, 240)},  -- Drifter: blue-green, pale cyan
	{Body = Color3.fromRGB(88, 120, 70),   Accent = Color3.fromRGB(255, 170, 40)},   -- Stalker: moss, amber
	{Body = Color3.fromRGB(70, 105, 115),  Accent = Color3.fromRGB(255, 110, 40)},   -- Predator: charcoal teal, ember
	{Body = Color3.fromRGB(125, 138, 160), Accent = Color3.fromRGB(120, 220, 255)},  -- Titan: slate, biome seams
	{Body = Color3.fromRGB(95, 95, 110),   Accent = Color3.fromRGB(255, 140, 70)},   -- Colossus: dark stone, sparse glow
	{Body = Color3.fromRGB(44, 38, 64),    Accent = Color3.fromRGB(255, 200, 80)},   -- Primordial: near-black, vivid energy
	{Body = Color3.fromRGB(70, 50, 120),   Accent = Color3.fromRGB(255, 255, 255)},  -- Sovereign: deep tone, white core
}

-- Stage builders. h = helpers; each returns the energy node part (used for mutation effects).
-- Units are multiples of R (the creature's bounding radius). Ground is y = 0, forward is -Z.
local B = {}

B[1] = function(h) -- Spark: tiny hovering teardrop, two antennae, pulsing nucleus
	local hv = 0.5
	h.blob(1.5, 1.5, 1.9, 0, hv + 0.8, 0, h.body)
	h.blob(0.7, 0.7, 1.2, 0, hv + 0.75, 1.2, h.body)
	h.blob(0.35, 0.35, 0.7, 0, hv + 0.7, 2.0, h.body)
	local node = h.blob(0.75, 0.75, 0.75, 0, hv + 0.95, -0.45, h.accent, NEON)
	for _, s in ipairs({-1, 1}) do
		h.rod(s * 0.3, hv + 1.4, -0.7, s * 0.25, 0.8, -0.6, 0.8, 0.07, h.accent, NEON, true)
	end
	return node
end

B[2] = function(h) -- Drifter: low floating oval with a trailing ribbon membrane
	h.blob(1.7, 0.95, 2.1, 0, 0.85, 0, h.body)
	h.blob(0.35, 0.35, 1.2, 0, 0.8, 1.4, h.body)
	local node = h.blob(0.6, 0.6, 0.6, 0, 1.25, 0.25, h.accent, NEON)
	for i = 1, 4 do
		h.box(1.5 - i * 0.28, 0.04, 0.8, 0, 0.8 - i * 0.05, 1.2 + i * 0.7, h.accent, NEON, 0.35, CFrame.Angles(0, math.rad(i % 2 == 0 and 8 or -8), 0))
	end
	for _, s in ipairs({-1, 1}) do
		h.rod(s * 0.3, 0.95, -0.95, s * 0.1, 0.1, -1, 0.7, 0.07, h.accent, NEON, true)
	end
	return node
end

B[3] = function(h) -- Stalker: lean quadruped, low shoulders, long rear legs, swept horns, balancing tail
	h.blob(0.95, 0.85, 1.1, 0, 0.95, -0.35, h.body)
	h.blob(0.85, 0.85, 1.1, 0, 1.2, 0.65, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(0.22, 0.8, 0.28, s * 0.5, 0.4, -0.45, h.body)
		h.box(0.26, 1.1, 0.3, s * 0.45, 0.55, 0.8, h.body)
		h.blob(0.15, 0.15, 0.15, s * 0.2, 1.05, -1.45, h.accent, NEON)
		h.rod(s * 0.15, 1.2, -1.0, s * 0.35, 0.55, 0.8, 0.9, 0.1, Color3.fromRGB(70, 95, 55), SMOOTH)
	end
	h.blob(0.65, 0.55, 0.8, 0, 0.95, -1.1, h.body)
	h.rod(0, 1.2, 1.1, 0, 0.1, 1, 1.3, 0.16, h.body, SMOOTH)
	h.blob(0.3, 0.3, 0.3, 0, 1.3, 2.45, h.accent, NEON)
	return h.blob(0.45, 0.45, 0.45, 0, 1.6, 0.1, h.accent, NEON)
end

B[4] = function(h) -- Predator: broad chest, forward lean, split jaw, plated brow
	h.blob(1.5, 1.3, 1.5, 0, 1.25, -0.2, h.body)
	h.blob(1.0, 0.95, 1.1, 0, 1.0, 0.9, h.body)
	h.blob(1.0, 0.8, 1.1, 0, 1.55, -1.15, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(0.38, 0.22, 0.95, s * 0.28, 1.1, -1.15, h.body, SMOOTH, 0, CFrame.Angles(0, math.rad(s * 8), 0))
		h.box(0.5, 0.95, 0.6, s * 0.5, 0.45, 0.9, h.body)
		h.box(0.3, 0.3, 0.8, s * 0.85, 1.0, -0.9, h.body)
		h.blob(0.14, 0.14, 0.14, s * 0.3, 1.7, -1.65, h.accent, NEON)
		h.rod(s * 0.3, 1.9, -1.4, s * 0.1, 0.3, -1, 0.6, 0.07, h.accent, NEON, true)
	end
	h.box(0.1, 0.1, 0.9, 0, 1.2, -1.15, h.accent, NEON)
	h.box(1.1, 0.18, 0.55, 0, 1.92, -1.2, Color3.fromRGB(52, 76, 82))
	return h.blob(0.5, 0.5, 0.5, 0, 1.35, -0.85, h.accent, NEON)
end

B[5] = function(h) -- Titan: tall biped, heavy arms, shield-like shoulder mantle, biome-colored seams
	h.blob(1.5, 1.7, 1.1, 0, 1.55, 0, h.body)
	h.blob(1.1, 0.7, 0.9, 0, 0.9, 0, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(0.6, 0.95, 0.7, s * 0.4, 0.45, 0, h.body)
		h.box(0.5, 1.2, 0.5, s * 1.05, 1.5, 0, h.body)
		h.blob(0.75, 0.75, 0.75, s * 1.05, 0.7, -0.1, h.body)
		h.box(0.08, 0.9, 0.08, s * 1.05, 1.5, -0.27, h.accent, NEON)
		h.box(0.12, 0.07, 1.2, s * 1.3, 2.28, 0.05, h.accent, NEON)
		h.rod(s * 0.2, 2.85, -0.45, s * 0.1, 0.2, -1, 0.6, 0.07, h.accent, NEON, true)
	end
	h.box(2.7, 0.3, 1.4, 0, 2.4, 0.05, Color3.fromRGB(96, 106, 122))
	h.box(2.7, 0.07, 0.12, 0, 2.28, -0.7, h.accent, NEON)
	h.blob(0.75, 0.75, 0.8, 0, 2.8, -0.15, h.body)
	return h.blob(0.6, 0.6, 0.6, 0, 1.7, -0.55, h.accent, NEON)
end

B[6] = function(h) -- Colossus: massive four-limbed form, low center, asymmetrical dorsal spine crown
	h.blob(2.2, 1.3, 2.5, 0, 1.1, 0, h.body)
	for _, sx in ipairs({-1, 1}) do
		for _, sz in ipairs({-1, 1}) do
			h.box(0.75, 0.9, 0.75, sx * 0.95, 0.45, sz * 0.85, h.body)
		end
		h.blob(0.16, 0.16, 0.16, sx * 0.28, 1.3, -2.05, h.accent, NEON)
		h.box(0.1, 0.1, 0.8, sx * 0.7, 1.55, 0.2, h.accent, NEON)
	end
	h.blob(1.0, 0.85, 1.1, 0, 1.15, -1.6, h.body)
	local crown = {
		{-0.3, -0.9, 1.0, -0.2, 1, -0.2}, {0.2, -0.4, 1.5, 0.1, 1, 0}, {-0.1, 0.1, 1.2, -0.3, 1, 0.2},
		{0.4, 0.5, 1.8, 0.2, 1, 0.1}, {-0.35, 0.9, 1.1, -0.4, 1, 0.3}, {0.1, 1.2, 0.8, 0.3, 1, 0.4},
	}
	for _, c in ipairs(crown) do
		h.rod(c[1], 1.6, c[2], c[4], c[5], c[6], c[3], 0.28, Color3.fromRGB(74, 74, 86), SMOOTH)
	end
	return h.blob(0.5, 0.5, 0.5, 0, 1.7, 0.6, h.accent, NEON)
end

B[7] = function(h) -- Primordial: towering asymmetrical mass, levitating, broken halo of bone plates
	local lev = 0.7
	h.blob(1.7, 2.3, 1.5, 0.1, lev + 1.3, 0, h.body)
	h.blob(1.0, 1.5, 1.1, -0.9, lev + 0.9, 0.3, h.body)
	h.blob(0.9, 0.9, 0.9, 0.5, lev + 2.5, -0.1, h.body)
	local node = h.blob(1.0, 1.0, 1.0, 0, lev + 1.4, -0.6, h.accent, NEON)
	for _, s in ipairs({-1, 1}) do
		h.box(0.07, 0.9, 0.07, s * 0.45, lev + 1.8, -0.8, h.accent, NEON, 0, CFrame.Angles(0, 0, math.rad(s * 15)))
		h.rod(s * 0.3, lev + 2.2, -0.7, s * 0.1, 0.3, -1, 0.8, 0.07, h.accent, NEON, true)
	end
	for i = 0, 8 do
		if i ~= 3 and i ~= 4 then
			local a = math.rad(i * 40)
			h.box(0.7, 0.12, 0.4, math.cos(a) * 2.0, lev + 1.6 + (i % 2) * 0.25, math.sin(a) * 2.0, Color3.fromRGB(225, 215, 190), SMOOTH, 0,
				CFrame.Angles(0, -a, 0) * CFrame.Angles(math.rad(15), 0, 0))
		end
	end
	return node
end

B[8] = function(h) -- Sovereign: elegant upright apex, crest framing the core
	h.blob(0.95, 2.4, 0.9, 0, 1.9, 0, h.body)
	for _, s in ipairs({-1, 1}) do
		h.box(0.22, 1.0, 0.25, s * 0.22, 0.5, 0, h.body)
		h.rod(s * 0.4, 2.7, 0, s * 0.3, -1, -0.3, 1.2, 0.14, h.body, SMOOTH)
		h.rod(s * 0.15, 3.5, -0.25, s * 0.5, 1, -0.5, 1.4, 0.07, Color3.fromHSV(s == 1 and 0.55 or 0.9, 0.6, 1), NEON, true)
	end
	h.blob(0.6, 0.7, 0.6, 0, 3.3, -0.1, h.body)
	local node = h.blob(0.8, 0.8, 0.8, 0, 2.4, -0.5, Color3.new(1, 1, 1), NEON)
	for i = 0, 8 do
		local a = math.rad(-110 + i * 27.5)
		h.box(0.45, 0.14, 0.12, math.sin(a) * 1.5, 2.4 + math.cos(a) * 1.5, 0.2, Color3.fromHSV(i / 9, 0.6, 1), NEON, 0, CFrame.Angles(0, 0, -a))
	end
	return node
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
	local accent = pal.Accent
	local biome = affinityKey and affinityKey ~= "" and Config.Biomes[affinityKey] or nil
	if biome then
		accent = (stage == 5) and biome.Color or accent:Lerp(biome.Color, 0.5)
	end

	local model = Instance.new("Model")
	model.Name = "Creature"
	local G = hrp.CFrame * CFrame.new(0, -3, 0) -- ground point under the root
	local parts = {}

	local function add(p)
		p.Parent = model
		table.insert(parts, p)
		return p
	end

	local h = {body = pal.Body, accent = accent}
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
	function h.rod(fx, fy, fz, dx, dy, dz, len, thick, color, material, tip)
		local from = Vector3.new(fx * R, fy * R, fz * R)
		local dir = Vector3.new(dx, dy, dz).Unit
		local center = from + dir * (len * R / 2)
		local up = math.abs(dir.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
		local p = newPart({Shape = Enum.PartType.Cylinder, Size = Vector3.new(len * R, thick * R, thick * R), Color = color, Material = material or NEON,
			CFrame = G * (CFrame.lookAt(center, center + dir, up) * CFrame.Angles(0, math.rad(90), 0))})
		add(p)
		if tip then
			local t = newPart({Shape = Enum.PartType.Ball, Size = Vector3.one * thick * R * 2.4, Color = color, Material = NEON,
				CFrame = G * CFrame.new(from + dir * len * R)})
			add(t)
		end
		return p
	end

	local node = B[stage](h)
	local body = parts[1]
	body.Name = "Body"
	node = node or body

	-- mutation visuals sit on the energy node
	local mscale = math.sqrt(s.Scale)
	if mutationName == "Chromatic" then
		emitter(node, {Color3.fromRGB(255, 80, 200), Color3.fromRGB(80, 255, 255), Color3.fromRGB(255, 255, 100), Color3.fromRGB(180, 100, 255)}, 14, 3, 0.5 * mscale)
	elseif mutationName == "Volatile" then
		emitter(node, {Color3.fromRGB(255, 220, 80), Color3.fromRGB(255, 90, 20), Color3.fromRGB(120, 20, 0)}, 26, 6, 0.7 * mscale)
		local hl = Instance.new("Highlight")
		hl.FillTransparency = 1
		hl.OutlineColor = Color3.fromRGB(255, 120, 30)
		hl.Adornee = model
		hl.Parent = model
	elseif mutationName == "Celestial" then
		emitter(node, {Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 230, 150), Color3.fromRGB(150, 180, 255)}, 34, 5, 0.8 * mscale)
		local hl = Instance.new("Highlight")
		hl.FillTransparency = 1
		hl.OutlineColor = Color3.fromRGB(255, 255, 220)
		hl.Adornee = model
		hl.Parent = model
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
