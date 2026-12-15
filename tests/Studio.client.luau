-- Run alone in StarterPlayerScripts in a blank test place.
local fx = require(game.ReplicatedStorage:WaitForChild("AnimeFX")).new("PC")
local camera = workspace.CurrentCamera
local at = camera.CFrame * CFrame.new(0,0,-16)
for _,kind in ipairs({"Beam","Slash","Aura","Transform","Explosion","Shockwave","Particles"}) do
	assert(fx:play(kind,at,at.Position+Vector3.xAxis*8,nil,{duration=0.4}))
	local folder = assert(workspace:FindFirstChild("AnimeFX_"..kind))
	for _,obj in folder:GetDescendants() do
		if obj:IsA("BasePart") then
			assert(obj.Anchored and not obj.CanCollide and not obj.CanTouch and not obj.CanQuery)
		elseif obj:IsA("Beam") then
			assert(obj.Attachment0 and obj.Attachment1)
		end
	end
	task.wait(0.7)
	assert(fx:count()==0 and not folder.Parent,kind)
end
fx:destroy()
print("AnimeFX Studio smoke tests passed")
