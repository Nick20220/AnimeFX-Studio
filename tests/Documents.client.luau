local FX=require(game.ReplicatedStorage:WaitForChild("AnimeFX"))
if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(1)
local fx=FX.new("PC")
local camera=workspace.CurrentCamera
local from=camera.CFrame*CFrame.new(-4,0,-14)
local to=(from*CFrame.new(10,0,0)).Position
for _,raw in {
	[[{"version":1,"name":"Ion Cascade","layers":[{"kind":"Charge","at":0,"duration":0.85,"curve":"In","color":"4AE9FF"},{"kind":"NovaBeam","at":0.7,"duration":1.2,"size":1.3,"priority":3},{"kind":"Lightning","at":0.77,"preset":"Orchid","duration":0.72},{"kind":"Supernova","at":0.91,"anchor":"target","preset":"Ember","duration":1.45,"priority":2},{"kind":"Sound","at":0.91,"anchor":"target","duration":1.7,"volume":0.28},{"kind":"Shake","at":0.91,"anchor":"target","duration":0.32,"size":0.65}]}]],
	[[{"version":1,"name":"Violet Arc","layers":[{"kind":"Trail","at":0,"preset":"Orchid","duration":0.7},{"kind":"Slash","at":0.07,"preset":"Orchid","curve":"Smooth","duration":0.48,"priority":2},{"kind":"Particles","at":0.28,"count":48,"size":0.56,"color":"FF78AA"},{"kind":"Shockwave","at":0.34,"size":0.42,"duration":0.65,"preset":"Orchid"}]}]],
} do
	local doc=FX.decode(raw)
	local restored=FX.decode(FX.encode(doc))
	local track=fx:attack(restored,from,to)
	task.wait(track.duration+.3)
	assert(track.finished and track.played==#doc.layers and track.skipped==0)
	print("AnimeFX JSON PASS",doc.name,track.played)
	fx:clear()
end
for _,raw in {
	'{"version":1,"name":"bad","layers":[null]}',
	'{"version":1,"name":"bad","layers":[{"at":0,"kind":"Beam","size":null}]}',
	'{"version":1,"name":"bad","layers":[{"at":0,"kind":"Sound","asset":"https://example.org"}]}',
	'{"version":1,"name":"bad","layers":[{"at":0,"kind":"Beam","size":100}]}',
	'{"version":1,"name":"bad","layers":[{"at":0,"kind":"Beam","source":"code"}]}',
	string.rep(" ",32769),
} do assert(not pcall(FX.decode,raw)) end
local pending=fx:attack({name="Cancel",version=1,layers={{kind="Aura",at=.3}}},from)
pending:stop()
task.wait(.4)
assert(pending.played==0 and fx:count()==0)
fx:destroy()
print("AnimeFX invalid document and cancellation PASS")
