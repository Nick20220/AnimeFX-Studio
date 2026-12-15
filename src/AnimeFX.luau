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

local function render(root, kind, frame, target, p, quality)
	local size, tint = p.size, p.color
	local updates = {}
	local function animate(fn)
		fn(0)
		table.insert(updates, fn)
	end
	local origin = part(root, frame, tint, 1)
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
	if kind ~= "Shockwave" and kind ~= "Slash" then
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
			if kind=="Beam" then
				assert(typeof(target)=="Vector3", "Beam needs endpoint")
				local line = target-frame.Position
				if line.Magnitude > 0 then
					offset -= line.Unit*math.clamp(offset:Dot(line.Unit),0,line.Magnitude)
				end
			end
			distance = offset.Magnitude
		end
		if kind=="Beam" then
			assert(typeof(target)=="Vector3" and (target-frame.Position).Magnitude > 0.01, "Invalid beam")
		end
		if live >= quality.limit then return nil, "budget" end
		if distance > quality.distance then return nil, "distance" end
		local root = make("Folder", workspace, {Name="AnimeFX_"..kind, Archivable=false})
		local ok, step = pcall(render,root,kind,frame,target,p,quality)
		if not ok then root:Destroy() error(step,2) end
		local handle, connection, elapsed = {}, nil, 0
		active[handle] = true
		live += 1
		function handle:stop()
			if not active[self] then return end
			active[self] = nil
			live -= 1
			if connection then connection:Disconnect() end
			root:Destroy()
		end
		local follow = (kind=="Aura" or kind=="Transform") and anchor
		connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed >= p.duration or not root.Parent or (follow and not follow:IsDescendantOf(workspace)) then
				handle:stop()
			else
				step(elapsed/p.duration,follow)
			end
		end)
		return handle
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
