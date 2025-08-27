AddCSLuaFile()

ENT.Base = "hl1_item_pickup_base"
ENT.Type = "anim"
ENT.PrintName = "Suit Battery"
ENT.Category = "Half-Life"
ENT.Author = "Upset"
ENT.Spawnable = true

ENT.Model = "models/w_battery.mdl"
ENT.PickupSound = "items/gunpickup2.wav"
ENT.PickupMsgClass = "item_battery"

function ENT:HEV_ArmorPickup(client, maxarmor)
end

function ENT:Pickup(client)
	if !client:IsSuitEquipped() then return end
	local armor = client:Armor()
	local maxarmor = client:GetMaxArmor()
	if armor >= maxarmor then return end
	client:SetArmor(math.min(armor + GetConVarNumber("sk_battery"), maxarmor))
	client:EmitSound(self.PickupSound, 85)
	if self:ItemShouldRespawn() then
		self:RespawnItem()
	else
		self:Remove()
	end
	self.Pickable = false
	self:PickupMessage(client, self.PickupMsgClass)
	self:HEV_ArmorPickup(client, maxarmor)
	self:TriggerOutput("OnPlayerTouch", client)
end