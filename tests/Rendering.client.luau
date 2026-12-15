-- Run alone on a Baseplate in StarterPlayerScripts.
local FX = require(game.ReplicatedStorage:WaitForChild("AnimeFX"))
if not game:IsLoaded() then game.Loaded:Wait() end
local player=game.Players.LocalPlayer
local character=player.Character or player.CharacterAdded:Wait()
character:WaitForChild("HumanoidRootPart")
task.wait(1)
local cam = workspace.CurrentCamera
local old = cam.CameraType
cam.CameraType=Enum.CameraType.Scriptable
local frame=CFrame.new(0,5,-20)
cam.CFrame=CFrame.lookAt(Vector3.new(0,10,4),frame.Position)
local function inspect(name,root)
	local function has(class) return assert(root:FindFirstChildWhichIsA(class,true),class) end
	if name=="Sound" then
		local audio=has("Sound")
		assert(audio.IsPlaying and audio.IsLoaded and audio.TimePosition>0,"sound playback")
	elseif name=="Impact" then assert(cam:FindFirstChild("AnimeFXImpact"))
	elseif name=="Shake" then assert(cam.CFrame.Position~=Vector3.new(0,10,4))
	elseif name=="Trail" then assert(has("Trail").Attachment1)
	elseif name=="Mesh" then assert(has("SpecialMesh").MeshType==Enum.MeshType.FileMesh)
	elseif name=="Flipbook" then assert(has("ParticleEmitter").FlipbookLayout==Enum.ParticleFlipbookLayout.Grid4x4)
	elseif name=="Charge" or name=="Debris" or name=="Supernova" then assert(#root:GetChildren()>6)
	else
		local n=0
		for _,v in root:GetDescendants() do if v:IsA("Beam") then n+=1 end end
		assert(n>=16)
	end
end
for _,profile in {"PC","Mobile"} do
	local fx=FX.new(profile)
	for _,kind in {"NovaBeam","Lightning","Mesh","Flipbook","Trail","Charge","Debris","Supernova","Impact","Shake","Sound"} do
		local h=assert(fx:play(kind,frame,Vector3.new(10,8,-22),"Azure",{duration=3}))
		task.wait(.24)
		local root=assert(workspace:FindFirstChild("AnimeFX_"..kind))
		inspect(kind,root)
		h:stop()
		assert(fx:count()==0 and not root.Parent and not cam:FindFirstChild("AnimeFXImpact"))
		print("AnimeFX render PASS",profile,kind)
	end
	fx:destroy()
end
cam.CameraType=old
print("AnimeFX render suite complete")
