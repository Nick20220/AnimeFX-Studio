-- AnimeFX Studio | seven scenes on a self-contained orbital stage.
-- Run in StarterPlayerScripts in a dedicated demo place.
local player = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local FX = require(game.ReplicatedStorage:WaitForChild("AnimeFX"))
if not game:IsLoaded() then game.Loaded:Wait() end
local fx = FX.new()
local cam = workspace.CurrentCamera
local center = Vector3.new(0,500,0)
local function pos(x,y,z) return center + Vector3.new(x,y,z) end
local stage = Instance.new("Folder")
stage.Name = "OrbitalGallery"
stage.Parent = workspace
local rgb = Color3.fromHex
local function solid(cf,size,color,neon)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true,false,false,false,false
	p.CFrame,p.Size,p.Color = cf,size,rgb(color)
	p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Parent = stage
	return p
end
local function disc(y,r,h,color,neon)
	local p = solid(CFrame.new(pos(0,y,0))*CFrame.Angles(0,0,math.pi/2),Vector3.new(h,r*2,r*2),color,neon)
	p.Shape = Enum.PartType.Cylinder
	return p
end
solid(CFrame.new(pos(0,-2,0)),Vector3.new(250,1,250),"090E22")
solid(CFrame.new(pos(0,25,-42)),Vector3.new(250,70,1),"080E25")
disc(-.75,11,1.3,"14223C")
local rim = disc(-.10,11,.08,"58E1FF",true)
disc(-.04,10.93,.07,"182B48")
disc(0,6.2,.04,"355479")
disc(.03,6.14,.04,"14243E")
disc(.06,2.9,.04,"213758")
local rng = Random.new(19)
for i=1,100 do
	local x = rng:NextNumber(-60,60)
	local height = rng:NextNumber(2,14)
	solid(CFrame.new(pos(x,height/2-2,-rng:NextNumber(24,40))),Vector3.new(rng:NextNumber(.6,3),height,2),if i%2==0 then "101C39" else "182947")
	local star = solid(CFrame.new(pos(x,rng:NextNumber(3,35),-22)),Vector3.one*rng:NextNumber(.025,.095),"849AC6",true)
	star.Shape = Enum.PartType.Ball
end
for i=1,60 do
	local base=CFrame.new(center)*CFrame.Angles(0,math.pi*i/30,0)
	solid(base*CFrame.new(0,.02,10.3),Vector3.new(.07,.04,if i%5==0 then .85 else .28),"6286AC",true)
end
local core = solid(CFrame.new(pos(0,3.6,0)),Vector3.one*1.45,"ACEAFF",true)
core.Shape = Enum.PartType.Ball
local gui = Instance.new("ScreenGui")
gui.Name,gui.ResetOnSpawn,gui.IgnoreGuiInset = "AnimeFXGallery",false,true
gui.Parent = player:WaitForChild("PlayerGui")
local function caption(name,y,h,size)
	local t=Instance.new("TextLabel")
	t.Name=name
	t.Position=UDim2.fromScale(.047,y)
	t.Size=UDim2.fromScale(.9,h)
	t.BackgroundTransparency=1
	t.TextColor3=rgb("EAF6FF")
	t.Font=Enum.Font.GothamBold
	t.TextXAlignment=Enum.TextXAlignment.Left
	t.TextScaled=true
	t.Text=""
	local limit=Instance.new("UITextSizeConstraint")
	limit.MaxTextSize=size
	limit.Parent=t
	t.Parent=gui
	return t
end
local heading=caption("Edition",.12,.036,18)
heading.Text="ANIMEFX   /   STUDIO     +     0.1.0"
local title=caption("Effect",.166,.085,50)
local index=caption("Scene",.88,.044,20)
local progress=Instance.new("Frame")
progress.BorderSizePixel=0
progress.Position=UDim2.fromScale(.047,.94)
progress.Parent=gui

local scenes={
	{"Beam","Azure","60E5FF",1.7},
	{"Slash","Orchid","CA88FF",1.8},
	{"Aura","Ember","FF955C",1.6},
	{"Transform","Azure","60E5FF",1.25},
	{"Explosion","Ember","FF955C",1.35},
	{"Shockwave","Orchid","CA88FF",1.05},
	{"Particles","Azure","60E5FF",2.2},
}
local elapsed=0
local seconds=2.6
local function present(i)
	local scene=scenes[i]
	local kind,palette,accent,scale=table.unpack(scene)
	local color=rgb(accent)
	rim.Color,core.Color,heading.TextColor3,progress.BackgroundColor3=color,color,color,color
	title.Text=string.upper(kind)
	index.Text=string.format("%02d   /   07      %s",i,string.upper(palette))
	core.Transparency=if kind=="Aura" or kind=="Transform" then 0 else 1
	fx:clear()
	local origin=pos(0,3.6,0)
	local target=nil
	if kind=="Beam" then
		origin=pos(-10,2,1)
		target=pos(10,5,-1)
	elseif kind=="Slash" then
		origin=CFrame.new(pos(0,4,2))*CFrame.Angles(1.05,0,.15)
	elseif kind=="Shockwave" then
		origin=pos(0,.45,0)
	elseif kind=="Aura" or kind=="Transform" then
		origin=core
	end
	local function burst()
		local duration=if kind=="Particles" or kind=="Slash" then 1.05 else 2.45
		assert(fx:play(kind,origin,target,palette,{size=scale,duration=duration,count=85}))
	end
	burst()
	if kind=="Particles" or kind=="Slash" then
		task.delay(1.24,function() if stage.Parent then burst() end end)
	end
	workspace:SetAttribute("GalleryScene",kind)
end
local last=0
-- Set the camera after Studio's spawn camera and before distance culling.
RunService:BindToRenderStep("AnimeFXGallery",Enum.RenderPriority.Camera.Value+1,function(dt)
	cam=workspace.CurrentCamera
	if not cam then return end
	cam.CameraType=Enum.CameraType.Scriptable
	cam.FieldOfView=43
	elapsed+=dt
	local i=math.floor(elapsed/seconds)%#scenes+1
	local t=elapsed%seconds/seconds
	local angle=.18*math.sin(elapsed*.5)
	local radius=if i==3 then 17 else 25
	local height=if i==6 then 17 else 9
	local distance=math.max(1,1.22*cam.ViewportSize.Y/math.max(1,cam.ViewportSize.X))
	cam.CFrame=CFrame.lookAt(pos(radius*math.sin(angle)*distance,height*distance,radius*math.cos(angle)*distance),pos(0,3,0))
	cam.Focus=CFrame.new(pos(0,3,0))
	if i~=last then
		last=i
		present(i)
	end
	progress.Size=UDim2.new(.906*t,0,0,3)
end)
script.Destroying:Connect(function()
	RunService:UnbindFromRenderStep("AnimeFXGallery")
	fx:destroy()
	stage:Destroy()
	gui:Destroy()
	cam.CameraType=Enum.CameraType.Custom
end)
