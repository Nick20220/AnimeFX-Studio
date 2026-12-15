-- Run alone in StarterPlayerScripts in a blank test place.
local FX = require(game.ReplicatedStorage:WaitForChild("AnimeFX"))
local heartbeat = game:GetService("RunService").Heartbeat
-- Wait for the camera and initial character load before sampling the scene.
if not game:IsLoaded() then game.Loaded:Wait() end
heartbeat:Wait()
local function check(profile, segments, rate, limit)
	local fx = FX.new(profile)
	local at = workspace.CurrentCamera.CFrame * CFrame.new(0,0,-16)
	for _,kind in ipairs({"Beam","Slash","Aura","Transform","Explosion","Shockwave","Particles"}) do
		assert(fx:play(kind,at,at.Position+Vector3.xAxis*8,nil,{duration=0.4}))
		local folder = assert(workspace:FindFirstChild("AnimeFX_"..kind))
		local beams, emitters, parts = 0,0,0
		for _,obj in folder:GetDescendants() do
			if obj:IsA("BasePart") then
				parts += 1
				assert(obj.Anchored and not obj.CanCollide and not obj.CanTouch and not obj.CanQuery)
			elseif obj:IsA("Beam") then
				beams += 1
				assert(obj.Attachment0 and obj.Attachment1 and obj.Segments==segments)
			elseif obj:IsA("ParticleEmitter") then
				emitters += 1
				assert(obj.Texture~="" and obj.Rate==rate)
			end
		end
		assert(beams == (if kind=="Beam" or kind=="Slash" then 3 else 0))
		assert(emitters == (if kind=="Shockwave" or kind=="Slash" then 0 else 1))
		local flash = kind=="Explosion" or kind=="Transform"
		assert(parts == (if flash then segments+2 elseif kind=="Shockwave" then segments+1 else 1))
		-- A startup stall can resume task.wait before the effect's first update.
		local elapsed = 0
		repeat elapsed += heartbeat:Wait() until elapsed >= 0.5
		heartbeat:Wait()
		assert(fx:count()==0 and not folder.Parent,kind)
		print("AnimeFX PASS",profile,kind)
	end
	local model = Instance.new("Model")
	local anchor = Instance.new("Part")
	anchor.Anchored, anchor.CFrame, anchor.Parent = true,at,model
	model.Parent = workspace
	for _,kind in ipairs({"Aura","Transform"}) do
		assert(fx:play(kind,anchor,nil,nil,{duration=5}))
		anchor.CFrame *= CFrame.new(1,0,0)
		heartbeat:Wait()
		heartbeat:Wait()
		local emitter = workspace["AnimeFX_"..kind]:FindFirstChildWhichIsA("ParticleEmitter",true)
		assert(emitter.Parent.Position:FuzzyEq(anchor.Position))
		model.Parent = nil
		heartbeat:Wait()
		heartbeat:Wait()
		assert(fx:count()==0,"Detached character retained its effect")
		model.Parent = workspace
	end
	model:Destroy()
	for _=1,limit do assert(fx:play("Particles",at,nil,nil,{duration=5})) end
	local _,reason = fx:play("Slash",at)
	assert(reason=="budget")
	fx:clear()
	local _,culled = fx:play("Slash",at.Position+Vector3.yAxis*1000)
	assert(culled=="distance")
	fx:destroy()
	assert(fx:count()==0)
	print("AnimeFX PASS",profile,"tracking, removal, budget and culling")
end
check("PC",36,36,32)
check("Mobile",16,14,10)
print("AnimeFX Studio smoke tests passed")
