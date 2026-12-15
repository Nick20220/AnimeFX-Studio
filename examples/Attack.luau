-- ModuleScript. Call the returned function before playing your own animation.
local FX = require(game.ReplicatedStorage:WaitForChild("AnimeFX"))
return function(track, root)
	local fx = FX.new()
	fx:bind(track, "Strike", function()
		if root.Parent then
			fx:play("Slash",root.CFrame*CFrame.new(0,0,-2),nil,"Orchid")
		end
	end)
	track.Ended:Once(function() fx:destroy() end)
	return fx
end
