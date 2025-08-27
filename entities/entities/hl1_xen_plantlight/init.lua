AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.GLOW_SPRITE	= "sprites/flare3.vmt"
ENT.HIDE_TIME	= 5
ENT.LightColor = "255 255 0"

function ENT:KeyValue(k, v)
	if k == "lightcolor" or k == "rendercolor" then
		self.LightColor = v
		
		local col = string.Explode(" ", v, false)
		self:SetLightColor(Vector(col[1], col[2], col[3]))
	end
end

function ENT:Initialize()
	self:SetModel("models/light.mdl")
	
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_BBOX)
	self:SetTrigger(true)
	
	self:SetCollisionBounds(Vector(-80, -80, 0), Vector(80, 80, 32))
	self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	self:ResetSequence(0)
	self:NextThink(CurTime() + 0.1)
	self:SetCycle(math.Rand(0, 1))
	
	self.m_pGlow = ents.Create("env_sprite")
	local sprite = self.m_pGlow
	local att = self:GetAttachment(1)
	sprite:SetPos(att.Pos - self:GetForward() * 2)
	sprite:SetKeyValue("model", self.GLOW_SPRITE)
	sprite:SetKeyValue("renderamt", "160")
	sprite:SetKeyValue("rendercolor", self.LightColor)
	sprite:SetKeyValue("GlowProxySize", "4")
	sprite:SetKeyValue("HDRColorScale", "1")
	sprite:SetKeyValue("renderfx", "15")
	sprite:SetKeyValue("rendermode", "3")
	sprite:SetKeyValue("scale", "1")
	sprite:SetParent(self, 1)
	sprite:Spawn()
	
	self.m_flDmgTime = 0
end

function ENT:IsSequenceFinished()
	local seqDur = self:SequenceDuration(self:GetSequence())
	return (self:GetCycle() * seqDur) + 0.1 >= seqDur
end

function ENT:SetActivity(anim)
	self:ResetSequence(self:SelectWeightedSequence(anim))
end

function ENT:Think()
	local activity = self:GetActivity()
	if activity == ACT_CROUCH then
		if self:IsSequenceFinished() then
			self:SetActivity(ACT_CROUCHIDLE)
			self:LightOff()
		end
	elseif activity == ACT_CROUCHIDLE then
		if CurTime() > self.m_flDmgTime then
			self:SetActivity(ACT_STAND)
			self:LightOn()
		end
	elseif activity == ACT_STAND then
		if self:IsSequenceFinished() then
			self:SetActivity(ACT_IDLE)
		end
	end

	self:NextThink(CurTime() + 0.1)
	return true
end

function ENT:Touch(pOther)
	if pOther:IsPlayer() then
		self.m_flDmgTime = CurTime() + self.HIDE_TIME
		if self:GetActivity() == ACT_IDLE or self:GetActivity() == ACT_STAND then
			self:SetActivity(ACT_CROUCH)
		end
	end
end

function ENT:LightOn()
	if IsValid(self.m_pGlow) then
		self.m_pGlow:SetNoDraw(false)
	end
end

function ENT:LightOff()
	if IsValid(self.m_pGlow) then
		self.m_pGlow:SetNoDraw(true)
	end
end