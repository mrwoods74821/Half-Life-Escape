if CLIENT then

ENT.nextUpdate = 0
ENT.nextRandom = 0
ENT.RenderGroup = RENDERGROUP_BOTH
function ENT:Initialize()
end

function ENT:GetStartPos()
	local posStart
	local entStart = self:GetNWEntity("entStart")
	if entStart != NULL then
		local iAtt = self:GetNWInt("attachmentStart")
		if iAtt > 0 then posStart = entStart:GetAttachment(iAtt).Pos
		else posStart = entStart:GetPos() end
	else posStart = self:GetNWVector("vecStart") end
	return posStart
end

function ENT:GetEndPos()
	local posDest
	if self:GetNWBool("random") then
		if CurTime() >= self.nextRandom then
			self.posRandom = self:GetRandomPos()
			self.nextRandom = CurTime() +self:GetNWFloat("delay")
		end
		if !self.posRandom then return end
		posDest = self.posRandom
	else
		local entEnd = self:GetNWEntity("entEnd")
		if entEnd:IsValid() then
			local iAtt = self:GetNWInt("attachmentEnd")
			if iAtt > 0 then posDest = entEnd:GetAttachment(iAtt).Pos
			else posDest = entEnd:GetPos() end
		else posDest = self:GetNWVector("vecEnd") end
	end
	return posDest
end

function ENT:Think()
	local posDest = self:GetEndPos()
	if !posDest then return end
	self:SetRenderBoundsWS(posDest, self:GetStartPos(), Vector() *8)
end

function ENT:Draw()
	if !self:GetNWBool("active") then return end
	local mat = self:GetNWString("texture")
	if mat != self.sMaterial then
		self.sMaterial = mat
		self.texture = Material(mat)
	end
	if(!self.texture) then return end
	local color = self:GetNWString("color")
	color = string.Explode(",", color)
	color = Color(color[1],color[2],color[3],color[4])
	local width = self:GetNWFloat("width")
	local updateRate = self:GetNWFloat("update")
	local posStart = self:GetStartPos()
	local posDest = self:GetEndPos()
	if !posDest then return end

	local normal = (posDest -posStart):GetNormal()
	local ang = normal:Angle()
	local pos = posStart
	local amplitude = self:GetNWFloat("amplitude")
	if amplitude != 0 and CurTime() >= self.nextUpdate then self:RefreshBeam(ang, pos, posDest); self.nextUpdate = CurTime() +updateRate end
	cam.Start3D(EyePos(), EyeAngles())
		render.SetMaterial(self.texture)
		if amplitude == 0 then
			render.DrawBeam(posStart, posDest, width, 1, 1, color)
		else
			render.StartBeam(table.Count(self.positions))
			for k, v in pairs(self.positions) do
				render.AddBeam(v,width,CurTime(),color)
			end
			render.EndBeam()
		end
	cam.End3D()
end

function ENT:GetRandomPos()
	local iDist = self:GetNWInt("distance")
	local pos = self:GetPos()
	local posDest
	for i = 0, 10 do
		posDest = pos +VectorRand() *iDist
		local tracedata = {}
		tracedata.start = pos
		tracedata.endpos = posDest
		if self:GetNWBool("mask", false) == true then
			tracedata.filter = self:GetNWEntity("entStart", nil)
		end
		tracedata.mask = MASK_OPAQUE --MASK_SOLID_BRUSHONLY
		local tr = util.TraceLine(tracedata)
		if tr.Hit then return tr.HitPos end
	end
	return
end

function ENT:RefreshBeam(ang,pos,posDest)
	local amplitude = self:GetNWFloat("amplitude")
	local fDist = pos:Distance(posDest)
	local iSegments = math.Clamp(math.Round(fDist *0.05), 0, 100)
	local fDistEach = math.Round(fDist /iSegments)
	self.positions = {}
	table.insert(self.positions, pos)
	local _pos = pos
	for i = 1, iSegments -1 do
		if i < iSegments -1 then
			pos = _pos +ang:Forward() *fDistEach *i +ang:Up() *math.Rand(-amplitude, amplitude) +ang:Right() *math.Rand(-amplitude, amplitude)
		else pos = posDest end
		table.insert(self.positions, pos)
	end
end

end

ENT.Type 			= "anim"
ENT.Base 			= "base_gmodentity"
ENT.PrintName		= "Beam"
ENT.Author			= ""

ENT.Spawnable			= false
ENT.AdminSpawnable		= false

AddCSLuaFile( "shared.lua" )

function ENT:Initialize()
	self:SetModel("models/props_junk/watermelon01_chunk02c.mdl")
	self:SetMoveType( MOVETYPE_NONE )
	self:SetSolid( SOLID_NONE )
	if self:GetWidth() == 0 then self:SetWidth(20) end
	if string.len(self:GetNWString("color")) == 0 then self:SetBeamColor(255,255,255,255) end
end

function ENT:SetWidth(flWidth)
	self:SetNWFloat("width", flWidth)
end

function ENT:GetWidth()
	return self:GetNWFloat("width")
end

function ENT:SetStart(tStart, iAtt)
	if type(tStart) == "Vector" then
		self:SetNWEntity("entStart", NULL)
		self:SetNWVector("vecStart", tStart)
	else
		self:SetNWEntity("entStart", tStart)
		if iAtt then self:SetNWInt("attachmentStart", iAtt) end
		self:SetNWVector("vecStart", Vector(0,0,0))
	end
end

function ENT:GetStart()
	local ent = self:GetNWEntity("start")
	if ent != NULL then return ent, self:GetNWInt("attachmentStart") end
	return self:GetNWVector("start")
end

function ENT:SetEnd(tEnd, iAtt)
	if type(tEnd) == "Vector" then
		self:SetNWEntity("entEnd", NULL)
		self:SetNWVector("vecEnd", tEnd)
	else
		self:SetNWEntity("entEnd", tEnd)
		if iAtt then self:SetNWInt("attachmentEnd", iAtt) end
		self:SetNWVector("vecEnd", Vector(0,0,0))
	end
end

function ENT:GetEnd()
	local ent = self:GetNWEntity("end")
	if ent != NULL then return ent, self:GetNWInt("attachmentEnd") end
	return self:GetNWVector("end")
end

function ENT:SetTexture(sText)
	self:SetNWString("texture", sText)
end

function ENT:GetTexture()
	return self:GetNWString("texture")
end

function ENT:SetAmplitude(flAmp)
	self:SetNWFloat("amplitude", math.Clamp(flAmp,0,25))
end

function ENT:SetSelfMask(val)
	self:SetNWBool("mask", val)
end

function ENT:GetAmplitude()
	return self:GetNWFloat("amplitude")
end

function ENT:SetUpdateRate(flRate)
	self:SetNWFloat("update", flRate)
end

function ENT:GetUpdateRate()
	return self:GetNWFloat("update")
end

function ENT:SetRandom(bRandom)
	self:SetNWBool("random", bRandom)
end

function ENT:GetRandom()
	return self:GetNWBool("random")
end

function ENT:SetDistance(iDist)
	self:SetNWInt("distance", iDist)
end

function ENT:GetDistance()
	return self:GetNWInt("distance")
end

function ENT:SetDelay(flDelay)
	self:SetNWFloat("delay", flDelay)
end

function ENT:GetDelay()
	return self:GetNWFloat("delay")
end

function ENT:SetBeamColor(r,g,b,a)
	local color = r .. "," .. g .. "," .. b
	if a then color = color .. "," .. a end
	self:SetNWString("color", color)
end

function ENT:GetBeamColor()
	local _color = self:GetNWString("color")
	_color = string.Explode(",", _color)
	local color = Color(_color[1],_color[2],_color[3],_color[4])
	return color
end

function ENT:SetLifeTime(flTime)
	self.flLifeTime = CurTime() +flTime
end

function ENT:GetLifeTime()
	return self.flLifeTime or -1
end

function ENT:OnRemove()
end

function ENT:Think()
	local flLife = self:GetLifeTime()
	if flLife == -1 or CurTime() < flLife then return end
	self:Remove()
end

function ENT:TurnOn()
	self:SetNWBool("active", true)
end

function ENT:TurnOff()
	self:SetNWBool("active", false)
end
