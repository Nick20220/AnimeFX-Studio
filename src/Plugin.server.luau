local FX = require(script.AnimeFX)
local selection = game:GetService("Selection")
local button = plugin:CreateToolbar("AnimeFX"):CreateButton("AnimeFX Studio","Open effect designer","","AnimeFX")
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,390,700,300,320)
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
local selectionChanged = selection.SelectionChanged:Connect(function()
	if list.Visible then invalidate() else copy.Text="" end
end)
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

-- Timeline mode and Quick mode share the same dock and preview ownership.
local function buildTimeline()
	local bg=Color3.fromHex("101321")
	local tile=Color3.fromHex("252D45")
	local cyan=Color3.fromHex("72E4FF")
	local violet=Color3.fromHex("5149C9")
	local function widget(class,parent,name,text)
		local v=Instance.new(class)
		v.Name=name
		v.BorderSizePixel=0
		v.BackgroundColor3=tile
		v.Parent=parent
		if text then
			v.Text=text
			v.TextColor3=Color3.fromHex("EFF4FF")
			v.TextSize=13
			v.TextWrapped=true
			v.Font=Enum.Font.GothamMedium
		end
		Instance.new("UICorner",v).CornerRadius=UDim.new(0,5)
		return v
	end
	local header=widget("Frame",panel,"Views")
	header.BackgroundColor3=bg
	header.Size=UDim2.new(1,0,0,38)
	local page=widget("ScrollingFrame",panel,"Timeline")
	page.BackgroundColor3=bg
	page.CanvasSize=UDim2.new()
	page.AutomaticCanvasSize=Enum.AutomaticSize.Y
	page.ScrollBarThickness=5
	for _,view in {list,page} do
		view.Position=UDim2.fromOffset(0,38)
		view.Size=UDim2.new(1,0,1,-38)
	end
	local function fit(v,i,n)
		v.Size=UDim2.new(1/n,-5,1,-4)
		v.Position=UDim2.new((i-1)/n,2,0,2)
		return v
	end
	local quick=fit(widget("TextButton",header,"Quick","Quick"),1,2)
	local timeline=fit(widget("TextButton",header,"Timeline","Timeline"),2,2)
	local flow=Instance.new("UIListLayout",page)
	flow.SortOrder=Enum.SortOrder.LayoutOrder
	flow.HorizontalAlignment=Enum.HorizontalAlignment.Center
	local lineNo=0
	local function line(name,h)
		lineNo+=1
		local f=widget("Frame",page,name)
		f.BackgroundTransparency=1
		f.LayoutOrder=lineNo
		f.Size=UDim2.new(1,-16,0,h or 34)
		return f
	end
	local function buttonRow(name,labels)
		local f=line(name)
		local buttons={}
		for i,label in ipairs(labels) do
			buttons[i]=fit(widget("TextButton",f,label,label),i,#labels)
			buttons[i].TextScaled=true
			buttons[i].TextWrapped=false
			Instance.new("UITextSizeConstraint",buttons[i]).MaxTextSize=13
		end
		return table.unpack(buttons)
	end
	local function label(name,title)
		local v=fit(widget("TextLabel",line(name,27),"Caption",title),1,1)
		v.TextXAlignment=Enum.TextXAlignment.Left
		v.BackgroundTransparency=1
		v.TextColor3=cyan
		return v
	end
	local title=label("Title","")
	local play,loop,stop=buttonRow("Transport",{"Play","Live off","Stop"})
	play.BackgroundColor3=violet
	local message=fit(widget("TextLabel",line("Status",44),"Info","Select a source and optionally a target."),1,1)
	message.TextSize=12
	local undo,redo=buttonRow("History",{"Undo","Redo"})
	local export,import=buttonRow("ExchangeButtons",{"Export","Import"})
	label("Library","ATTACK PRESETS")
	local storm,solar,blade=buttonRow("Presets",{"Storm","Solar","Blade"})
	local scaleLabel=label("Scale","")
	local tracks=line("Tracks",120)
	local add,duplicate,remove=buttonRow("Actions",{"+ Layer","Clone","Remove"})
	local kindButton,anchor,curve=buttonRow("Layer",{"Kind","Anchor","Curve"})
	local swatch=label("Tint","COLOR")
	local chips=line("Colors",29)
	local inputFields={}
	local function inputs(name,keys,h)
		local f=line(name,h or 50)
		for i,key in ipairs(keys) do
			local cell=fit(widget("Frame",f,key),i,#keys)
			local caption=widget("TextLabel",cell,"Caption",key:upper())
			caption.Size=UDim2.new(1,0,0,16)
			caption.TextScaled=true
			caption.TextWrapped=false
			Instance.new("UITextSizeConstraint",caption).MaxTextSize=10
			caption.TextColor3=cyan
			local box=widget("TextBox",cell,"Value","")
			box.ClearTextOnFocus=false
			box.TextWrapped=false
			box.Position=UDim2.fromOffset(0,16)
			box.Size=UDim2.new(1,0,1,-16)
			box.BackgroundColor3=Color3.fromHex("192039")
			inputFields[key]=box
		end
	end
	inputs("Time",{"at","duration","size"})
	inputs("Style",{"color","count","priority"})
	inputs("Media",{"asset","grid","volume"})
	local budget=buttonRow("Quality",{"Budget  /  PC"})
	label("Exchange","ATTACK JSON   /   select all to copy or paste")
	local json=fit(widget("TextBox",line("JSON",158),"Document",""),1,1)
	json.MultiLine=true
	json.ClearTextOnFocus=false
	json.Font=Enum.Font.Code
	json.TextSize=12
	json.TextYAlignment=Enum.TextYAlignment.Top
	json.PlaceholderText="Export fills this box. Paste a complete document here and click Import."
	local types={"NovaBeam","Lightning","Charge","Supernova","Debris","Impact","Shake","Sound","Trail","Mesh","Flipbook","Beam","Slash","Aura","Transform","Explosion","Shockwave","Particles"}
	local curveNames={"Linear","In","Out","Smooth"}
	local function layer(effect,at,duration,color,where)
		return {kind=effect,at=at,duration=duration,size=1,count=40,priority=1,color=color,anchor=where or "source",curve="Linear"}
	end
	local blue,orange,purple="39DFFF","FF773F","C180FF"
	local library={
		{name="Storm",version=1,layers={layer("Charge",0,.65,blue),layer("NovaBeam",.55,1,blue),layer("Lightning",.65,.5,purple),layer("Explosion",.75,.75,blue,"target")}},
		{name="Solar",version=1,layers={layer("Charge",0,.8,orange),layer("Supernova",.72,1.2,orange,"target"),layer("Sound",.72,1.3,orange,"target"),layer("Shake",.72,.35,orange,"target")}},
		{name="Blade",version=1,layers={layer("Trail",0,.65,purple),layer("Slash",.08,.5,purple),layer("Impact",.28,.16,blue),layer("Particles",.27,.65,purple)}},
	}
	local doc=FX.decode(FX.encode(library[1]))
	local selected=1
	local history,future={},{}
	local quality="PC"
	local playing,live,position=nil,false,nil
	local function halt()
		reset()
		playing=nil
		if position then position.Visible=false end
	end
	local function run()
		halt()
		local ok,err=pcall(function()
			local chosen=selection:Get()
			local cf=pivot(chosen[1])
			local endpoint=if chosen[2] then pivot(chosen[2]).Position else cf.Position+cf.LookVector*24
			current=FX.new(quality)
			playing=current:attack(doc,cf,endpoint)
			message.Text="Previewing "..#doc.layers.." layers"
		end)
		if not ok then halt() message.Text=tostring(err):gsub("^.-:%d+: ","") end
	end
	local function refresh()
		halt()
		title.Text=doc.name.."    /    "..#doc.layers.." layers"
		local defaults={Azure=.55,Ember=.7,Orchid=.42}
		local function seconds(l) return l.duration or defaults[l.preset or "Azure"] or .55 end
		local maxTime=0
		for _,l in ipairs(doc.layers) do maxTime=math.max(maxTime,l.at+seconds(l)) end
		scaleLabel.Text=string.format("TIME    0 – %.2f s",maxTime)
		tracks:ClearAllChildren()
		tracks.Size=UDim2.new(1,-16,0,28*#doc.layers)
		for i,l in ipairs(doc.layers) do
			local r=widget("TextButton",tracks,"Layer"..i,"")
			r.Size=UDim2.new(1,0,0,26)
			r.Position=UDim2.fromOffset(0,(i-1)*28)
			r.BackgroundColor3=if i==selected then violet else tile
			local bar=widget("Frame",r,"Span")
			bar.Position=UDim2.new(l.at/maxTime,0,1,-5)
			bar.Size=UDim2.new(seconds(l)/maxTime,0,0,4)
			bar.BackgroundColor3=Color3.fromHex(l.color or blue)
			r.Text=string.format("%02d    %s    %.2f s",i,l.kind,l.at)
			r.Activated:Connect(function() selected=i refresh() end)
		end
		position=widget("Frame",tracks,"Playhead")
		position.Size=UDim2.new(0,2,1,0)
		position.BackgroundColor3=Color3.new(1,1,1)
		position.ZIndex=4
		position.Visible=false
		local l=doc.layers[selected]
		kindButton.Text=l.kind
		anchor.Text=l.anchor or "source"
		curve.Text=l.curve or "Linear"
		swatch.Text="LAYER "..selected.."    /    "..(l.color or l.preset or "Azure")
		swatch.TextColor3=Color3.fromHex(l.color or blue)
		for key,box in pairs(inputFields) do box.Text=tostring(l[key] or "") end
		if live and page.Visible and panel.Enabled then run() end
	end
	local function snapshot() return {data=FX.encode(doc),selected=selected} end
	local function commit(change)
		local previous=snapshot()
		local copyDoc=FX.decode(previous.data)
		local ok,idx=pcall(change,copyDoc,copyDoc.layers[selected])
		if not ok then message.Text=tostring(idx) return end
		local valid,err=FX.validate(copyDoc)
		if not valid then message.Text=err return end
		table.insert(history,previous)
		if #history>60 then table.remove(history,1) end
		table.clear(future)
		doc,selected=copyDoc,idx or selected
		message.Text="Updated "..doc.name
		refresh()
	end
	local function travel(from,to)
		local entry=table.remove(from)
		if not entry then return end
		table.insert(to,snapshot())
		doc,selected=FX.decode(entry.data),entry.selected
		message.Text="Restored "..doc.name
		refresh()
	end
	undo.Activated:Connect(function() travel(history,future) end)
	redo.Activated:Connect(function() travel(future,history) end)
	for i,b in ipairs({storm,solar,blade}) do
		b.Activated:Connect(function()
			commit(function(d) local presetDoc=FX.decode(FX.encode(library[i])) d.name,d.layers=presetDoc.name,presetDoc.layers return 1 end)
		end)
	end
	local function nextOf(values,v) return values[(table.find(values,v) or 0)%#values+1] end
	kindButton.Activated:Connect(function()
		commit(function(_,l)
			l.kind=nextOf(types,l.kind)
			l.asset=nil
			if l.kind=="Lightning" or l.kind=="NovaBeam" or l.kind=="Beam" then l.anchor="source" end
		end)
	end)
	curve.Activated:Connect(function() commit(function(_,l) l.curve=nextOf(curveNames,l.curve or "Linear") end) end)
	anchor.Activated:Connect(function() commit(function(_,l) l.anchor=if l.anchor=="target" then "source" else "target" end) end)
	add.Activated:Connect(function() commit(function(d,l)
		table.insert(d.layers,layer("Particles",l.at,.5,l.color or blue))
		return #d.layers
	end) end)
	duplicate.Activated:Connect(function() commit(function(d,l)
		table.insert(d.layers,selected+1,table.clone(l)) return selected+1
	end) end)
	remove.Activated:Connect(function() commit(function(d)
		table.remove(d.layers,selected) return math.min(selected,#d.layers)
	end) end)
	for i,hex in ipairs({blue,"3CF7B1","D3FC53","FFCB56",orange,"FF5180",purple,"FFFFFF"}) do
		local chip=fit(widget("TextButton",chips,hex,""),i,8)
		chip.BackgroundColor3=Color3.fromHex(hex)
		chip.Activated:Connect(function() commit(function(_,l) l.color=hex end) end)
	end
	for k,box in pairs(inputFields) do
		box.FocusLost:Connect(function()
			local raw=box.Text:match("^%s*(.-)%s*$")
			if raw==tostring(doc.layers[selected][k] or "") then return end
			commit(function(_,l)
				if raw=="" then l[k]=nil
				elseif k=="color" then l.color=raw:gsub("^#",""):upper()
				elseif k=="asset" then l.asset=if raw:match("^%d+$") then "rbxassetid://"..raw else raw
				else l[k]=assert(tonumber(raw),"Enter a number") end
			end)
			box.Text=tostring(doc.layers[selected][k] or "")
		end)
	end
	budget.Activated:Connect(function()
		quality=if quality=="PC" then "Mobile" else "PC"
		budget.Text="Budget  /  "..quality
		refresh()
	end)
	export.Activated:Connect(function()
		json.Text=FX.encode(doc)
		message.Text="Exported JSON below. Select all and copy."
	end)
	import.Activated:Connect(function()
		commit(function(d)
			local loaded=FX.decode(json.Text)
			d.name,d.layers=loaded.name,loaded.layers
			return 1
		end)
	end)
	local function toggle(on)
		live=on
		loop.Text=if live then "Live on" else "Live off"
	end
	play.Activated:Connect(run)
	stop.Activated:Connect(function() toggle(false) halt() message.Text="Stopped" end)
	loop.Activated:Connect(function() toggle(not live) if live then run() else halt() end end)
	local function showTimeline(open)
		toggle(false)
		halt()
		page.Visible,list.Visible=open,not open
		quick.BackgroundColor3=if open then tile else violet
		timeline.BackgroundColor3=if open then violet else tile
		if open then refresh() end
	end
	quick.Activated:Connect(function() showTimeline(false) end)
	timeline.Activated:Connect(function() showTimeline(true) end)
	showTimeline(true)
	local selectedSignal=selection.SelectionChanged:Connect(function()
		if page.Visible then halt() if live and panel.Enabled then run() end end
	end)
	local tick=game:GetService("RunService").Heartbeat:Connect(function()
		if not page.Visible or not panel.Enabled or not playing then return end
		position.Visible=true
		position.Position=UDim2.fromScale(math.min(playing.elapsed/playing.duration,1),0)
		if playing.finished then
			message.Text=string.format("%d played   /   %d skipped",playing.played,playing.skipped)
			halt()
			if live then run() end
		end
	end)
	panel:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not panel.Enabled then toggle(false) halt() end
	end)
	plugin.Unloading:Connect(function() selectedSignal:Disconnect() tick:Disconnect() halt() end)
end
buildTimeline()
