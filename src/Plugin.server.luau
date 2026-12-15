local FX = require(script.AnimeFX)
local selection = game:GetService("Selection")
local button = plugin:CreateToolbar("AnimeFX"):CreateButton("AnimeFX Studio","Open effect designer","","AnimeFX")
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,320,510,240,280)
local panel = plugin:CreateDockWidgetPluginGuiAsync("AnimeFXStudioDesigner",info)
panel.Title = "AnimeFX Studio"
button.Click:Connect(function() panel.Enabled = not panel.Enabled end)
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.fromScale(1,1)
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.ScrollBarThickness = 5
list.BackgroundColor3 = Color3.fromRGB(16,19,31)
list.Parent = panel
local layout = Instance.new("UIListLayout")
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0,6)
layout.Parent = list
local order = 0
local function row(class, text, height)
	order += 1
	local item = Instance.new(class)
	item.LayoutOrder = order
	item.Size = UDim2.new(1,-20,0,height or 34)
	item.BackgroundColor3 = Color3.fromRGB(38,44,66)
	item.BorderSizePixel = 0
	item.TextColor3 = Color3.fromRGB(226,236,255)
	item.Font = Enum.Font.GothamMedium
	item.TextSize = 14
	item.TextWrapped = true
	item.Text = text
	item.Parent = list
	Instance.new("UICorner",item).CornerRadius = UDim.new(0,6)
	return item
end
local controls = {}
local function cycle(label, values)
	local i = 1
	local control = row("TextButton",label.."   /   "..values[i])
	table.insert(controls,control)
	control.Activated:Connect(function()
		i = i % #values + 1
		control.Text = label.."   /   "..values[i]
	end)
	return function() return values[i] end
end
row("TextLabel","ANIME FX    /    DESIGNER",42).TextColor3 = Color3.fromRGB(110,222,255)
local kind = cycle("Effect",{"Beam","Slash","Aura","Transform","Explosion","Shockwave","Particles"})
local preset = cycle("Palette",{"Azure","Ember","Orchid"})
local profile = cycle("Budget",{"PC","Mobile"})
row("TextLabel","Scale   /   seconds   /   particles")
local params = row("TextBox","1  1.2  36")
params.ClearTextOnFocus = false
local preview = row("TextButton","Preview selection")
preview.BackgroundColor3 = Color3.fromRGB(69,77,207)
local clear = row("TextButton","Clear preview")
local status = row("TextLabel","Select a part or model. A second selection sets the beam endpoint.",58)
local copy = row("TextBox","",128)
copy.PlaceholderText = "Preview to generate a Luau snippet."
copy.AutomaticSize = Enum.AutomaticSize.Y
copy.MultiLine = true
copy.ClearTextOnFocus = false
copy.Font = Enum.Font.Code
local current
local function reset()
	if current then current:destroy() current = nil end
end
local function invalidate()
	reset()
	copy.Text = ""
	status.Text = "Select a part or model, then preview the current settings."
end
for _, control in ipairs(controls) do
	control:GetPropertyChangedSignal("Text"):Connect(invalidate)
end
params:GetPropertyChangedSignal("Text"):Connect(invalidate)
local selectionChanged = selection.SelectionChanged:Connect(invalidate)
local function pivot(obj)
	assert(obj and (obj:IsA("BasePart") or obj:IsA("Model")) and obj:IsDescendantOf(workspace),"Select a part or model in Workspace")
	return obj:GetPivot()
end
local function show()
	invalidate()
	local selected = selection:Get()
	local frame = pivot(selected[1])
	local target
	if kind()=="Beam" then
		target = if selected[2] then pivot(selected[2]).Position else frame.Position+frame.LookVector*24
	end
	local a,b,c = params.Text:match("^%s*(%S+)%s+(%S+)%s+(%S+)%s*$")
	assert(tonumber(a) and tonumber(b) and tonumber(c),"Enter three numbers separated by spaces")
	current = FX.new(profile())
	local handle, reason = current:play(kind(),frame,target,preset(),{size=tonumber(a),duration=tonumber(b),count=tonumber(c)})
	assert(handle,if reason=="distance" then "Move the camera closer to the effect." else reason)
	local endpoint = if target then "Vector3.new("..tostring(target)..")" else "nil"
	copy.Text = string.format('fx:play("%s", CFrame.new(%s), %s, "%s", {size=%g, duration=%g, count=%d})',kind(),tostring(frame),endpoint,preset(),tonumber(a),tonumber(b),tonumber(c))
	status.Text = "Copy the call below into a script with an fx engine."
end
preview.Activated:Connect(function()
	local ok, err = pcall(show)
	if not ok then
		reset()
		status.Text = tostring(err):gsub("^.-:%d+: ","")
	end
end)
clear.Activated:Connect(reset)
panel:GetPropertyChangedSignal("Enabled"):Connect(function()
	button:SetActive(panel.Enabled)
	if not panel.Enabled then invalidate() end
end)
button:SetActive(panel.Enabled)
plugin.Unloading:Connect(function()
	selectionChanged:Disconnect()
	reset()
end)
