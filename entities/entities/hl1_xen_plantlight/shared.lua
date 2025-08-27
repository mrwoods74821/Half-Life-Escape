ENT.Type		= "anim"
ENT.Base		= "base_anim"
ENT.Category	= "Half-Life"
ENT.PrintName	= "Xen Light"
ENT.Author		= "Upset"
ENT.Spawnable	= false
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "LightColor")
end

function ENT:GetActivity()
	return self:GetSequenceActivity(self:GetSequence())
end