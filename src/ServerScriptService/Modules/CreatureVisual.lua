local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))

local CreatureVisual = {}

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
	local scale = s.Scale
	local radius = 1.2 * scale
	local color = s.Color
	if affinityKey and affinityKey ~= "" and Config.Biomes[affinityKey] then
		color = color:Lerp(Config.Biomes[affinityKey].Color, 0.4)
	end

	local model = Instance.new("Model")
	model.Name = "Creature"

	-- body center sits so the creature's bottom touches the ground (root is ~3 studs above ground)
	local center = hrp.CFrame * CFrame.new(0, -3 + radius, 0)

	local body = newPart({Name = "Body", Shape = Enum.PartType.Ball, Size = Vector3.one * radius * 2, Material = Enum.Material.Neon, Color = color, CFrame = center})
	body.Parent = model
	local others = {}

	-- eyes (face is -Z)
	for _, side in ipairs({-1, 1}) do
		local eye = newPart({Name = "Eye", Shape = Enum.PartType.Ball, Size = Vector3.one * radius * 0.42, Material = Enum.Material.SmoothPlastic, Color = Color3.new(1, 1, 1),
			CFrame = center * CFrame.new(side * radius * 0.36, radius * 0.28, -radius * 0.82)})
		eye.Parent = model
		table.insert(others, eye)
		local pupil = newPart({Name = "Pupil", Shape = Enum.PartType.Ball, Size = Vector3.one * radius * 0.2, Material = Enum.Material.SmoothPlastic, Color = Color3.new(0, 0, 0),
			CFrame = center * CFrame.new(side * radius * 0.36, radius * 0.28, -radius * 0.98)})
		pupil.Parent = model
		table.insert(others, pupil)
	end

	-- spikes grow with stage
	if stage >= 3 then
		local n = (stage - 2) * 2
		for i = 1, n do
			local a = math.rad(25 + (130 * (i - 1) / math.max(n - 1, 1)))
			local dir = Vector3.new(0, math.sin(a), math.cos(a))
			local spike = newPart({Name = "Spike", Material = Enum.Material.Neon, Color = color:Lerp(Color3.new(1, 1, 1), 0.35),
				Size = Vector3.new(radius * 0.22, radius * 0.22, radius * 0.9),
				CFrame = center * CFrame.lookAt(dir * radius, dir * radius * 2)})
			spike.Parent = model
			table.insert(others, spike)
		end
	end

	-- mutation visuals
	if mutationName == "Chromatic" then
		emitter(body, {Color3.fromRGB(255, 80, 200), Color3.fromRGB(80, 255, 255), Color3.fromRGB(255, 255, 100), Color3.fromRGB(180, 100, 255)}, 14, 3, 0.5 * math.sqrt(scale))
	elseif mutationName == "Volatile" then
		emitter(body, {Color3.fromRGB(255, 220, 80), Color3.fromRGB(255, 90, 20), Color3.fromRGB(120, 20, 0)}, 26, 6, 0.7 * math.sqrt(scale))
		local h = Instance.new("Highlight")
		h.FillTransparency = 1
		h.OutlineColor = Color3.fromRGB(255, 120, 30)
		h.Adornee = model
		h.Parent = model
	elseif mutationName == "Celestial" then
		emitter(body, {Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 230, 150), Color3.fromRGB(150, 180, 255)}, 34, 5, 0.8 * math.sqrt(scale))
		local h = Instance.new("Highlight")
		h.FillTransparency = 1
		h.OutlineColor = Color3.fromRGB(255, 255, 220)
		h.Adornee = model
		h.Parent = model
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
	for _, p in ipairs(others) do weld(body, p) end
end

return CreatureVisual
