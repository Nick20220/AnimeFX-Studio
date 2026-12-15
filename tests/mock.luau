-- Deterministic doubles for lifecycle tests. Rotation and rendering are omitted.
local function typeof(x) return type(x)=="table" and x.tag or type(x) end
local vec = {}
local function V(x,y,z) return setmetatable({tag="Vector3",x=x,y=y,z=z},vec) end
function vec:Dot(v) return self.x*v.x+self.y*v.y+self.z*v.z end
function vec:__index(k)
	if k=="Magnitude" then return math.sqrt(self:Dot(self)) end
	if k=="Unit" then return self*(1/self.Magnitude) end
	return vec[k]
end
function vec.__mul(a,b) return V(a.x*b,a.y*b,a.z*b) end
function vec.__sub(a,b) return V(a.x-b.x,a.y-b.y,a.z-b.z) end
local Vector3 = {new=V,one=V(1,1,1),zero=V(0,0,0)}
local cf = {}
cf.__index = cf
function cf:PointToObjectSpace(p) return p-self.Position end
function cf.__mul(a,b) return a end
local function frame(x,y,z)
	return setmetatable({tag="CFrame",Position=type(x)=="table" and x or V(x or 0,y or 0,z or 0)},cf)
end
local CFrame = {new=frame,Angles=frame}
local function color() return {tag="Color3",Lerp=function(self) return self end} end
local Color3 = {new=color,fromRGB=color,fromHex=color}
local data = {new=function(...) return {...} end}
local Vector2, NumberSequence, NumberRange, ColorSequence = data,data,data,data
local Enum = {Material={Neon=1},PartType={Ball=1}}
local function signal()
	local callbacks = {}
	return {
		Connect=function(_,fn)
			local c = {Disconnect=function(self) callbacks[self]=nil end}
			callbacks[c]=fn
			return c
		end,
		fire=function(value) for _,fn in pairs(callbacks) do fn(value) end end,
		empty=function() return next(callbacks)==nil end,
	}
end
local heartbeat = signal()
local game = {GetService=function() return {Heartbeat=heartbeat} end}
local workspace = {CurrentCamera={CFrame=frame()}}
local objects = {}
local Instance = {new=function(class)
	local obj = {tag="Instance",class=class}
	function obj:IsA(name) return name=="BasePart" and class=="Part" end
	function obj:IsDescendantOf(ancestor)
		local p = self.Parent
		while p do
			if p == ancestor then return true end
			p = p.Parent
		end
		return false
	end
	function obj:Emit(count) self.emitted=count end
	function obj:Destroy() self.Parent=nil end
	table.insert(objects,obj)
	return obj
end}
