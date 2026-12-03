-- Claude-owned. Creates the ScreenGui and the regions views are placed in. Regions are laid out in "design pixels"
-- and scaled as a whole so they always fit the screen; views never size themselves against the viewport.
local Layout = {}

Layout.Bottom = {Width = 520, Height = 200}  -- design size of the bottom stack
Layout.Top = {Width = 600, Height = 170}     -- design size of the top stack
Layout.MinScale = 0.5
Layout.MaxScale = 1.2

-- Pure: scale so a region of designW x designH fits the viewport (96% of the width, at most half the height).
function Layout.ComputeScale(viewportW, viewportH, designW, designH)
	local s = math.min(viewportW * 0.96 / designW, viewportH * 0.5 / designH, Layout.MaxScale)
	return math.max(s, Layout.MinScale)
end

local function stack(gui, name, design, anchor, position, verticalAlignment)
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.AnchorPoint = anchor
	f.Position = position
	f.Size = UDim2.fromOffset(design.Width, design.Height)
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = verticalAlignment
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = f
	local scale = Instance.new("UIScale")
	scale.Parent = f
	f.Parent = gui
	return f, scale
end

-- Client only. Returns regions:
--   Bottom (stack, bottom-center), Top (stack, top-center): children use LayoutOrder and Size UDim2.new(1, 0, 0, height)
--   Toast  (full-screen layer for floating text), Overlay (full-screen layer for flashes)
function Layout.CreateRoot(player)
	local gui = Instance.new("ScreenGui")
	gui.Name = "PrimalUI"
	gui.ResetOnSpawn = false
	-- stay clear of Roblox's own top bar and device cutouts (this is also the engine default; if the member is missing the default stays)
	for _, name in ipairs({"CoreUISafeInsets"}) do
		if pcall(function() gui.ScreenInsets = Enum.ScreenInsets[name] end) then break end
	end

	local overlay = Instance.new("Frame")
	overlay.Name = "Overlay"
	overlay.BackgroundTransparency = 1
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.Parent = gui

	local toast = Instance.new("Frame")
	toast.Name = "Toast"
	toast.BackgroundTransparency = 1
	toast.Size = UDim2.fromScale(1, 1)
	toast.Parent = gui

	local bottom, bottomScale = stack(gui, "Bottom", Layout.Bottom, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -12), Enum.VerticalAlignment.Bottom)
	local top, topScale = stack(gui, "Top", Layout.Top, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), Enum.VerticalAlignment.Top)

	-- Scale from the real usable area (the gui's size after insets), not the raw viewport.
	gui.Parent = player:WaitForChild("PlayerGui")
	local camera = workspace.CurrentCamera
	local function update()
		local v = gui.AbsoluteSize
		if v.X < 1 or v.Y < 1 then v = camera.ViewportSize end
		bottomScale.Scale = Layout.ComputeScale(v.X, v.Y, Layout.Bottom.Width, Layout.Bottom.Height)
		topScale.Scale = Layout.ComputeScale(v.X, v.Y, Layout.Top.Width, Layout.Top.Height)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()

	return {Gui = gui, Bottom = bottom, Top = top, Toast = toast, Overlay = overlay}
end

return Layout
