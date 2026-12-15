-- Visual effects only. All positions are in world space.
local FX = {}
local V, CF = Vector3.new, CFrame.new
local white = Color3.new(1, 1, 1)
local profiles = {
	Mobile = {limit = 10, distance = 150, density = 0.4, sides = 16},
	PC = {limit = 32, distance = 350, density = 1, sides = 36},
}
local presets = {
	Azure = {color = Color3.fromRGB(36, 178, 255), size = 1, duration = 0.55, count = 36},
	Ember = {color = Color3.fromRGB(255, 85, 26), size = 1.3, duration = 0.7, count = 48},
	Orchid = {color = Color3.fromRGB(190, 77, 255), size = 0.85, duration = 0.42, count = 28},
}
local kinds = {Beam=true, Slash=true, Aura=true, Transform=true, Explosion=true, Shockwave=true, Particles=true}

local lines={Beam=true,NovaBeam=true,Lightning=true}
for _,name in ipairs({"NovaBeam","Lightning","Mesh","Flipbook","Trail","Debris","Impact","Charge","Supernova","Shake","Sound"}) do
	kinds[name]=true
end
for _,p in pairs(presets) do
	p.asset,p.grid,p.volume,p.curve,p.priority="",4,.35,"Linear",1
end
local curves={
	Linear=function(t) return t end,
	In=function(t) return t*t end,
	Out=function(t) return t*(2-t) end,
	Smooth=function(t) return t*t*(3-2*t) end,
}
local function configure(base, options)
	local p = table.clone(base)
	for key, value in pairs(options or {}) do
		assert(p[key] ~= nil, "Unknown option " .. tostring(key))
		p[key] = value
	end
	assert(typeof(p.color) == "Color3", "Expected Color3")
	assert(p.size >= 0.1 and p.size <= 8, "Size outside 0.1..8")
	assert(p.duration >= 0.1 and p.duration <= 30, "Duration outside 0.1..30")
	assert(p.count >= 1 and p.count <= 120 and p.count % 1 == 0, "Count must be 1..120")
	assert(type(p.asset)=="string" and (p.asset=="" or p.asset:match("^rbxassetid://[1-9]%d*$")), "Use an asset ID")
	assert(p.grid==2 or p.grid==4 or p.grid==8,"Grid must be 2, 4 or 8")
	assert(p.volume>=0 and p.volume<=1,"Volume outside 0..1")
	assert(curves[p.curve],"Invalid curve")
	assert(p.priority%1==0 and p.priority>=0 and p.priority<=3,"Priority must be 0..3")
	return p
end

function FX.define(name, options)
	assert(type(name) == "string" and #name > 0 and not presets[name], "Choose a new preset name")
	presets[name] = configure(presets.Azure, options)
end

local function make(class, parent, props)
	local obj = Instance.new(class)
	for k, v in pairs(props) do obj[k] = v end
	obj.Parent = parent
	return obj
end

local function part(parent, frame, color, alpha)
	return make("Part", parent, {
		Anchored=true, CanCollide=false, CanTouch=false, CanQuery=false, CastShadow=false,
		Size=V(0.05,0.05,0.05), CFrame=frame, Material=Enum.Material.Neon,
		Color=color, Transparency=alpha,
	})
end

-- Components are built under a private root. External state is explicitly released.
local function advanced(root,origin,kind,frame,target,p,q,animate,cleanup)
	local tint,size,seconds=p.color,p.size,p.duration
	local function glow(cf,diameter,color)
		local ball=part(root,cf,color,0)
		ball.Shape=Enum.PartType.Ball
		ball.Size=Vector3.one*diameter
		return ball
	end
	if kind=="Lightning" or kind=="NovaBeam" then
		local delta=target-frame.Position
		local look=CFrame.lookAt(frame.Position,target,if math.abs(delta.Unit.Y)>.98 then Vector3.zAxis else Vector3.yAxis)
		local n=if q.sides>=24 then 14 else 8
		local nodes={}
		for i=0,n do
			local a=make("Attachment",origin,{Position=frame:PointToObjectSpace(frame.Position+delta*(i/n))})
			nodes[i]=a
			if i>0 then
				for j=1,2 do
					local width=(if j==1 then .26 else .075)*size
					local bolt=make("Beam",origin,{Attachment0=nodes[i-1],Attachment1=a,Segments=1,FaceCamera=true,
						LightEmission=1,Color=ColorSequence.new(if j==1 then tint else white),
						Transparency=NumberSequence.new(if j==1 then .35 else 0)})
					animate(function(t)
						local pulse=width*(1-t*t)*(.85+.15*math.cos(t*48))
						bolt.Width0,bolt.Width1=pulse,pulse
					end)
				end
			end
		end
		local bucket=-1
		animate(function(t)
			local tick=math.floor(t*seconds*22)
			if bucket==tick then return end
			bucket=tick
			local rng=Random.new(379+tick)
			for i=1,n-1 do
				local u=i/n
				local radius=math.min(delta.Magnitude*.12,size*2)*math.sin(math.pi*u)
				local angle=if kind=="NovaBeam" then u*math.pi*6+tick*.45 else rng:NextNumber(0,math.pi*2)
				local offset=V(math.cos(angle),math.sin(angle),0)*radius*rng:NextNumber(.5,1)
				nodes[i].Position=frame:PointToObjectSpace(frame.Position+delta*u+look:VectorToWorldSpace(offset))
			end
		end)
	elseif kind=="Mesh" then
		local mesh=make("SpecialMesh",origin,{})
		if p.asset~="" then
			mesh.MeshType=Enum.MeshType.FileMesh
			mesh.MeshId=p.asset
		else
			mesh.MeshType=Enum.MeshType.FileMesh
			mesh.MeshId="rbxasset://models/MaterialManager/smooth_sphere.mesh"
		end
		origin.Size=Vector3.one
		animate(function(t)
			mesh.Scale=V(5,.35,5)*size*(.2+t*2)
			origin.CFrame=frame*CF(0,3*t*size,0)*CFrame.Angles(0,5*t,0)
			origin.Transparency=t*t
		end)
	elseif kind=="Trail" then
		local a=make("Attachment",origin,{Position=V(0,-.3*size,0)})
		local b=make("Attachment",origin,{Position=V(0,3*size,0)})
		make("Trail",origin,{Attachment0=a,Attachment1=b,Color=ColorSequence.new(white,tint),
			WidthScale=NumberSequence.new(1,0),Transparency=NumberSequence.new(.05,1),LightEmission=1,
			MinLength=.02,Lifetime=math.min(seconds*.45,.4),FaceCamera=true})
		animate(function(t)
			local angle=math.min(1,t/.65)*4-2
			origin.CFrame=frame*CFrame.Angles(.55,0,angle)*CF(0,2*size,0)
		end)
	elseif kind=="Charge" then
		local core=glow(frame,.1,white)
		local shell=glow(frame,.1,tint)
		shell.Transparency=.53
		animate(function(t)
			local r=size*(.12+2*t)*(.95+.05*math.sin(t*42))
			core.Size=Vector3.one*r
			shell.Size=Vector3.one*r*1.42
			core.CFrame=origin.CFrame
			shell.CFrame=origin.CFrame
		end)
		for i=1,math.min(q.sides,16) do
			local mote=glow(frame,.17*size,tint)
			animate(function(t)
				local u=(t*2+i*.618)%1
				local a=i*2.4+t*5
				mote.CFrame=origin.CFrame*CF(V(math.cos(a),math.sin(a*2),math.sin(a))*size*(1-u)*5)
				mote.Transparency=math.abs(2*u-1)
			end)
		end
	elseif kind=="Debris" or kind=="Supernova" then
		local hit=workspace:Raycast(frame.Position+Vector3.yAxis*2,-Vector3.yAxis*32)
		local center=if hit then hit.Position else frame.Position
		local rockColor=if hit and hit.Instance:IsA("BasePart") then hit.Instance.Color else Color3.fromRGB(64,59,74)
		local n=if q.sides>=24 then 16 else 8
		local rng=Random.new(601)
		for i=1,n do
			local a=2*math.pi*i/n
			local axis=CF(center)*CFrame.Angles(0,a,0)
			local h=rng:NextNumber(3,8)
			local r=rng:NextNumber(3,6)
			local rock=part(root,axis,rockColor,0)
			rock.Material=Enum.Material.Slate
			local crack=part(root,axis,tint,0)
			animate(function(t)
				local k=math.max(.02,1-t^4)*size
				rock.Size=V(.75,.55,1.15)*k
				rock.CFrame=axis*CF(0,size*(.2+4*t*(1-t)*h),-r*size*(.5+t))*CFrame.Angles(t*8,a,4*t)
				crack.Size=V(.075,.04,r)*k
				crack.CFrame=axis*CF(0,.04,-r*k*.55)
				crack.Transparency=t
			end)
		end
	elseif kind=="Impact" then
		local flash=make("ColorCorrectionEffect",workspace.CurrentCamera,{Name="AnimeFXImpact",TintColor=white:Lerp(tint,.28)})
		table.insert(cleanup,function() flash:Destroy() end)
		animate(function(t)
			local u=math.max(0,1-t*seconds/.16)
			flash.Contrast=u*.65
			flash.Brightness=u*.18
			flash.Saturation=-u
		end)
	elseif kind=="Shake" then
		local cam=workspace.CurrentCamera
		local last,base
		local function restore()
			if last and cam.CFrame==last then cam.CFrame=base end
		end
		table.insert(cleanup,restore)
		animate(function(t)
			restore()
			base=cam.CFrame
			local amp=math.min(.28,.085*size)*(1-t)^2
			cam.CFrame=base*CF(math.sin(73*t)*amp,math.sin(97*t)*amp,0)
			last=cam.CFrame
		end)
	elseif kind=="Sound" then
		local sound=make("Sound",origin,{Volume=p.volume,RollOffMaxDistance=160,
			SoundId=if p.asset=="" then "rbxasset://sounds/impact_explosion_03.mp3" else p.asset})
		sound:Play()
	end
end

local function render(root, kind, frame, target, p, quality, cleanup)
	local original=kind
	kind=if kind=="NovaBeam" then "Beam" elseif kind=="Supernova" then "Explosion" else kind
	local size, tint = p.size, p.color
	local updates = {}
	local function animate(fn)
		fn(0)
		table.insert(updates, fn)
	end
	local origin = part(root, frame, tint, 1)
	advanced(root,origin,original,frame,target,p,quality,animate,cleanup)
	local function ribbon(a, b, width, tip, color, alpha, curve)
		local beam = make("Beam", origin, {
			Attachment0=a, Attachment1=b, FaceCamera=true, Segments=quality.sides,
			LightEmission=1, LightInfluence=0, Color=ColorSequence.new(color),
			Transparency=NumberSequence.new(alpha), CurveSize0=curve, CurveSize1=curve,
		})
		animate(function(t)
			local w = size * (1-t*t) * math.min(1, 0.25 + t*9)
			beam.Width0, beam.Width1 = width*w, tip*w
		end)
	end
	if kind == "Beam" or kind == "Slash" then
		local slash = kind == "Slash"
		local a = make("Attachment", origin, {CFrame=if slash then CF(-4*size,0,0)*CFrame.Angles(0,math.pi/2,0) else CF()})
		local b = make("Attachment", origin, {CFrame=if slash then CF(4*size,0,0)*CFrame.Angles(0,-math.pi/2,0) else CF(frame:PointToObjectSpace(target))})
		local bend = if slash then 5*size else 0
		ribbon(a,b,1.8,slash and 0 or 1.4,tint,0.56,bend)
		ribbon(a,b,0.86,slash and 0 or 0.68,tint,0.08,bend)
		ribbon(a,b,0.32,slash and 0 or 0.35,white,0,bend)
		if slash then
			animate(function(t)
				origin.CFrame = frame * CF(0,0,-2*t*size) * CFrame.Angles(0,0,-0.65+1.3*t)
			end)
		end
	end
	if kind == "Shockwave" or kind == "Explosion" or kind == "Transform" then
		local n = quality.sides
		for i=1,n do
			local axis = frame * CFrame.Angles(0,i*2*math.pi/n,0)
			local segment = part(root, axis, tint, 0)
			animate(function(t)
				local radius = size*(0.4+9*t*(2-t))
				segment.CFrame = axis * CF(0,0,-radius)
				segment.Size = V(2.06*radius*math.tan(math.pi/n),size*(0.05+0.3*(1-t)),size*(0.08+0.5*(1-t)))
				segment.Transparency = t*t
			end)
		end
	end
	if kind == "Explosion" or kind == "Transform" then
		local flash = part(root, frame, white, 0)
		flash.Shape = Enum.PartType.Ball
		animate(function(t)
			local u = math.min(t*1.8,1)
			flash.Size = Vector3.one*size*(0.2+8*u*(2-u))
			flash.Color = white:Lerp(tint, math.min(u*3,1))
			flash.Transparency = u
		end)
	end
	if kind=="Particles" or kind=="Flipbook" or kind=="Aura" or kind=="Beam" or kind=="Explosion" or kind=="Transform" then
		local aura = kind == "Aura" or kind == "Transform"
		local count = math.max(1,math.floor(p.count*quality.density))
		local life = math.min(p.duration*0.55,0.8)
		local anchor = make("Attachment", origin, {Position=if kind=="Beam" then frame:PointToObjectSpace(target) else Vector3.zero})
		if aura then
			origin.Size = V(4,4,3)*size
			anchor = origin
		end
		local emitter = make("ParticleEmitter", anchor, {
			Enabled=false, Rate=count, LockedToPart=aura, LightEmission=1, LightInfluence=0,
			Color=ColorSequence.new(white,tint), Size=NumberSequence.new((aura and 1.2 or 0.55)*size,0),
			SpreadAngle=if aura then Vector2.new(15,15) else Vector2.new(180,180),
			Speed=NumberRange.new(5*size,(aura and 10 or 26)*size),
			Lifetime=NumberRange.new(life*0.5,life), Drag=2,
			Rotation=NumberRange.new(-180,180), RotSpeed=NumberRange.new(-140,140),
		})
		if kind=="Flipbook" then
			emitter.Texture=if p.asset=="" then "rbxasset://textures/particles/sparkles_main.dds" else p.asset
			emitter.FlipbookLayout=Enum.ParticleFlipbookLayout["Grid"..p.grid.."x"..p.grid]
			emitter.FlipbookMode=Enum.ParticleFlipbookMode.OneShot
		end
		emitter:Emit(count)
		if aura then
			animate(function(t) emitter.Enabled = t*p.duration < p.duration-life end)
		end
	end
	return function(t, follow)
		if follow then origin.CFrame = follow.CFrame end
		for _, update in ipairs(updates) do update(t) end
	end
end

-- Versioned attack documents contain data only. No script evaluation or module IDs.
local fields={kind=true,at=true,anchor=true,preset=true,size=true,count=true,duration=true,
	color=true,curve=true,asset=true,volume=true,grid=true,priority=true}
local function layerOptions(layer)
	local options={}
	for key,value in pairs(layer) do
		assert(fields[key],"Unknown layer field "..tostring(key))
		if key~="kind" and key~="at" and key~="anchor" and key~="preset" then options[key]=value end
	end
	if layer.asset~=nil then
		assert(type(layer.asset)=="string" and #layer.asset<=33 and layer.asset:match("^rbxassetid://[1-9]%d*$"),"Invalid asset ID")
	end
	assert(layer.preset==nil or layer.preset=="Azure" or layer.preset=="Orchid" or layer.preset=="Ember","Use a portable preset")
	if options.color~=nil then
		assert(type(options.color)=="string" and options.color:match("^%x%x%x%x%x%x$"),"Expected RRGGBB")
		options.color=Color3.fromHex(options.color)
	end
	return configure(assert(presets[layer.preset or "Azure"],"Unknown preset"),options)
end
local function compile(doc)
	assert(type(doc)=="table" and doc.version==1,"Expected version 1")
	for k in pairs(doc) do assert(k=="version" or k=="name" or k=="layers","Unknown document field "..tostring(k)) end
	assert(type(doc.name)=="string" and #doc.name>0 and #doc.name<=60,"Name must have 1–60 bytes")
	assert(type(doc.layers)=="table" and #doc.layers>=1 and #doc.layers<=32,"Use 1–32 layers")
	for i in pairs(doc.layers) do assert(type(i)=="number" and i%1==0 and i>=1 and i<=#doc.layers,"Use an array") end
	local events={}
	local length=0
	for i=1,#doc.layers do
		local l=doc.layers[i]
		local ok,result=pcall(function()
			assert(type(l)=="table" and kinds[l.kind],"Unknown effect")
			assert(type(l.at)=="number" and l.at>=0 and l.at<=30,"Start outside 0..30")
			assert(l.anchor==nil or l.anchor=="source" or l.anchor=="target","Invalid anchor")
			assert(not lines[l.kind] or l.anchor~="target","Lines start at source")
			assert(l.preset==nil or type(l.preset)=="string","Invalid preset")
			return layerOptions(l)
		end)
		if not ok then error("Layer "..i.." / "..tostring(result):gsub("^.-:%d+: ",""),0) end
		events[i]={at=l.at,kind=l.kind,anchor=l.anchor,options=result,index=i}
		length=math.max(length,l.at+result.duration)
	end
	table.sort(events,function(a,b)
		if a.at==b.at then return a.index<b.index end
		return a.at<b.at
	end)
	return events,length
end
function FX.validate(doc)
	local ok,value=pcall(compile,doc)
	if not ok then return false,tostring(value) end
	return true
end
function FX.decode(raw)
	assert(type(raw)=="string" and #raw<=32768,"JSON limit is 32 KiB")
	-- JSONDecode drops null members, so reject null outside quoted strings first.
	local tokens=raw:gsub("\\\\",""):gsub('\\"',""):gsub('"[^"]*"',"")
	assert(not tokens:find("null",1,true),"Omit optional keys instead of using null")
	local doc=game:GetService("HttpService"):JSONDecode(raw)
	compile(doc)
	return doc
end
function FX.encode(doc)
	compile(doc)
	return game:GetService("HttpService"):JSONEncode(doc)
end

function FX.new(profile)
	if not profile then
		local input = game:GetService("UserInputService")
		profile = if input.TouchEnabled and not input.KeyboardEnabled then "Mobile" else "PC"
	end
	local quality = assert(profiles[profile], "Expected Mobile or PC")
	local active, bindings = {}, {}
	local engine = {}
	local live, closed = 0, false

	function engine:count() return live end

	function engine:play(kind, at, target, preset, options)
		assert(not closed and kinds[kind], "Closed engine or unknown effect")
		local p = configure(assert(presets[preset or "Azure"], "Unknown preset"), options)
		local anchor = typeof(at) == "Instance" and at:IsA("BasePart") and at
		local frame = if anchor then anchor.CFrame elseif typeof(at)=="Vector3" then CF(at) else at
		assert(typeof(frame)=="CFrame", "Expected BasePart, Vector3 or CFrame")
		local camera = workspace.CurrentCamera
		local distance = 0
		if camera then
			local offset = camera.CFrame.Position-frame.Position
			if lines[kind] then
				assert(typeof(target)=="Vector3", "Beam needs endpoint")
				local line = target-frame.Position
				if line.Magnitude > 0 then
					offset -= line.Unit*math.clamp(offset:Dot(line.Unit),0,line.Magnitude)
				end
			end
			distance = offset.Magnitude
		end
		if lines[kind] then
			assert(typeof(target)=="Vector3" and (target-frame.Position).Magnitude > 0.01, "Invalid beam")
		end
		if live >= quality.limit then return nil, "budget" end
		if distance > quality.distance then return nil, "distance" end
		local root = make("Folder", workspace, {Name="AnimeFX_"..kind, Archivable=false})
		local cleanup={}
		local function release()
			for _,fn in ipairs(cleanup) do fn() end
			root:Destroy()
		end
		local ok, step = pcall(render,root,kind,frame,target,p,quality,cleanup)
		if not ok then release() error(step,2) end
		local handle, connection, elapsed = {}, nil, 0
		active[handle] = true
		live += 1
		function handle:stop()
			if not active[self] then return end
			active[self] = nil
			live -= 1
			if connection then connection:Disconnect() end
			release()
		end
		local follow = (kind=="Charge" or kind=="Aura" or kind=="Transform") and anchor
		connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed >= p.duration or not root.Parent or (follow and not follow:IsDescendantOf(workspace)) then
				handle:stop()
			else
				step(curves[p.curve](elapsed/p.duration),follow)
			end
		end)
		return handle
	end

	local sequences={}
	function engine:attack(doc,source,target)
		assert(not closed,"Closed engine")
		local events,length=compile(doc)
		local isPart=typeof(source)=="Instance" and source:IsA("BasePart")
		assert(isPart or typeof(source)=="Vector3" or typeof(source)=="CFrame","Invalid source")
		local pos=if typeof(source)=="Vector3" then source else source.Position
		for _,event in ipairs(events) do
			if event.anchor=="target" or lines[event.kind] then
				assert(typeof(target)=="Vector3","Attack needs a target")
				if lines[event.kind] then assert((target-pos).Magnitude>.01,"Endpoints overlap") end
			end
		end
		local track={duration=length,elapsed=0,skipped=0,played=0,finished=false}
		local handles={}
		local cursor=1
		local connection
		local function finish()
			sequences[track]=nil
			if connection then connection:Disconnect() end
			track.finished=true
		end
		function track:stop()
			finish()
			for _,h in ipairs(handles) do h:stop() end
		end
		local function advance(dt)
			if isPart and not source:IsDescendantOf(workspace) then track:stop() return end
			track.elapsed+=dt
			while events[cursor] and events[cursor].at<=track.elapsed do
				local e=events[cursor]
				cursor+=1
				local at=if e.anchor=="target" then target else source
				local h=engine:play(e.kind,at,target,"Azure",e.options)
				if h then
					table.insert(handles,h)
					track.played+=1
				else
					track.skipped+=1
				end
			end
			if track.elapsed>=length then finish() end
		end
		sequences[track]=true
		local function update(dt)
			local ok,err=pcall(advance,dt)
			if not ok then track:stop() error(err,0) end
		end
		update(0)
		if not track.finished then connection=game:GetService("RunService").Heartbeat:Connect(update) end
		return track
	end

	function engine:bind(track, marker, callback)
		assert(not closed and type(callback)=="function")
		local connection = track:GetMarkerReachedSignal(marker):Connect(callback)
		bindings[connection] = true
		return function()
			connection:Disconnect()
			bindings[connection] = nil
		end
	end

	function engine:clear()
		for track in pairs(sequences) do track:stop() end
		for h in pairs(active) do h:stop() end
	end

	function engine:destroy()
		closed = true
		self:clear()
		for connection in pairs(bindings) do connection:Disconnect() end
		table.clear(bindings)
	end
	return engine
end
return FX
