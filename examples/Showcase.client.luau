-- StarterPlayerScripts
local fx = require(game.ReplicatedStorage:WaitForChild("AnimeFX")).new()
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
for _, name in ipairs({"Aura","Transform","Slash","Beam","Particles","Shockwave","Explosion"}) do
	if not root.Parent then break end
	local aim = root.Position + root.CFrame.LookVector*14
	local at = if name=="Aura" or name=="Transform" then root
		elseif name=="Slash" or name=="Beam" then root.CFrame*CFrame.new(0,0,-2)
		else aim
	fx:play(name, at, aim, if name=="Explosion" then "Ember" else "Azure", {duration=1.1})
	task.wait(1.3)
end
fx:destroy()
