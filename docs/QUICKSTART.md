# Create your first energy beam

Install the runtime and optional designer using the [README](../README.md). In a blank place, create two anchored parts named BeamStart and BeamTarget, about 24 studs apart. Open Plugins → AnimeFX, select the start and then the target, choose Beam, Azure and PC, and enter `1.6 1.5 60`. Preview the selection. If the direction is reversed, swap the selection order. Copy the generated call into a LocalScript in StarterPlayerScripts after initializing the engine:

```lua
local FX = require(game.ReplicatedStorage:WaitForChild("AnimeFX"))
local fx = FX.new("PC")
fx:play("Beam", workspace.BeamStart.CFrame, workspace.BeamTarget.Position, "Azure", {size = 1.6, duration = 1.5, count = 60})
script.Destroying:Connect(function() fx:destroy() end)
```

Press Play and observe the beam. This example is visual only. For gameplay, validate hits and damage on the server. Clear previews before saving. See the README for other effects and API limits.
