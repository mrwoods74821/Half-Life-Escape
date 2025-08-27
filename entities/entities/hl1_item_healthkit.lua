AddCSLuaFile()

ENT.Base = "hl1_item_pickup_base"
ENT.Type = "anim"
ENT.PrintName = "Medkit"
ENT.Category = "Half-Life"
ENT.Author = "Upset"
ENT.Spawnable = true

ENT.Model = "models/w_medkit.mdl"
ENT.PickupSound = "items/smallmedkit1.wav"
ENT.PickupMsgClass = "item_healthkit"

function ENT:Pickup(client)
	local hp = client:Health()
	local maxhp = client:GetMaxHealth()
	if hp >= maxhp then return end
	client:SetHealth(math.min(hp + GetConVarNumber("sk_healthkit"), maxhp))
	client:EmitSound(self.PickupSound, 85)
	if self:ItemShouldRespawn() then
		self:RespawnItem()
	else
		self:Remove()
	end
	self.Pickable = false
	self:PickupMessage(client, self.PickupMsgClass)
	self:TriggerOutput("OnPlayerTouch", client)
end