local fx = FX.new("Mobile")
local origin = Vector3.zero
FX.define("Custom",{duration=1,count=50})
for _,kind in ipairs({"Beam","Slash","Explosion","Transform","Shockwave","Aura","Particles"}) do
	table.clear(objects)
	local handle = assert(fx:play(kind,origin,V(0,0,15),"Custom"))
	assert(fx:count()==1 and objects[1].Parent==workspace)
	heartbeat.fire(0.5)
	assert(fx:count()==1)
	if kind=="Particles" then assert(objects[#objects].emitted==20) end
	if kind=="Shockwave" then assert(#objects==18) end
	if kind=="Slash" then assert(objects[#objects].Width0>0) end
	heartbeat.fire(0.51)
	assert(fx:count()==0 and heartbeat.empty() and objects[1].Parent==nil)
	handle:stop()
	print("PASS",kind)
end
local _, reason = fx:play("Aura",V(151,0,0))
assert(reason=="distance")
assert(fx:play("Beam",V(-200,0,0),V(200,0,0)))
fx:clear()
for i=1,10 do assert(fx:play("Slash",origin)) end
local _, full = fx:play("Slash",origin)
assert(full=="budget")
fx:clear()
local root = Instance.new("Part")
root.CFrame, root.Parent = frame(),workspace
assert(fx:play("Aura",root))
root:Destroy()
heartbeat.fire(0.01)
assert(fx:count()==0)
local model = Instance.new("Model")
model.Parent = workspace
local limb = Instance.new("Part")
limb.CFrame, limb.Parent = frame(), model
assert(fx:play("Transform",limb))
model.Parent = nil
heartbeat.fire(0.01)
assert(fx:count()==0 and heartbeat.empty())
assert(not pcall(fx.play,fx,"Beam",origin,origin))
assert(not pcall(fx.play,fx,"Aura",origin,nil,"Azure",{size=-1}))
assert(not pcall(FX.define,"Custom",{}))
local marker = signal()
local hits = 0
local track = {GetMarkerReachedSignal=function(_,key) assert(key=="Strike") return marker end}
local function hit() hits += 1 end
local unbind = fx:bind(track,"Strike",hit)
marker.fire()
unbind()
marker.fire()
assert(hits==1)
fx:bind(track,"Strike",hit)
fx:destroy()
assert(marker.empty() and heartbeat.empty() and not pcall(fx.play,fx,"Slash",origin))
local pc = FX.new("PC")
assert(pc:play("Particles",V(200,0,0)))
assert(objects[#objects].emitted==36)
pc:destroy()
print("PASS budgets, culling, anchor removal, validation, markers and shutdown")
