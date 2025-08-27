AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Spawnable = false

function ENT:Draw()
render.SetMaterial( Material( "hlof/sprites/exit1" ) )
render.DrawSprite( self:GetPos(), 64, 64, Color( 255, 255, 255 ) )
end

function ENT:Initialize()
self.Entity:SetModel( "models/hunter/misc/sphere025x025.mdl" )
self.Entity:SetMoveType( MOVETYPE_VPHYSICS )
self.Entity:SetSolid( SOLID_VPHYSICS )
self.Entity:PhysicsInit( SOLID_VPHYSICS )
self.Entity:SetCollisionGroup( COLLISION_GROUP_INTERACTIVE )
self.Entity:DrawShadow( false )
end

function ENT:Think()
if CLIENT then
local light = DynamicLight( self:EntIndex() )
light.Pos = self:GetPos()
light.r = 255
light.g = 255
light.b = 100
light.Brightness = 1
light.Size = 256
light.Decay = 250
light.DieTime = CurTime() + 0.2
end
if SERVER and self.Entity:WaterLevel() > 0 then
self.Entity:Remove()
end
end

function ENT:PhysicsCollide( data )
if data.HitEntity:IsNPC() or data.HitEntity:IsPlayer() then
self.TeleportedEntity = data.HitEntity
end
if SERVER then
self.Entity:Remove()
end
end

function ENT:OnRemove()
if CLIENT then
local light = DynamicLight( self:EntIndex() )
light.Pos = self:GetPos()
light.r = 255
light.g = 255
light.b = 100
light.Brightness = 2
light.Size = 256
light.Decay = 250
light.DieTime = CurTime() + 0.5
end
util.BlastDamage( self, self.Owner, self:GetPos(), 256, 250 )
self.Entity:EmitSound( "Weapon_HLOF_Displacer_Cannon.Impact" )
if SERVER and IsValid( self.TeleportedEntity ) then
self.TeleportedEntity:EmitSound( "Weapon_HLOF_Displacer_Cannon.Teleport" )
self.TeleportedEntity:SetPos( Vector( 0, 0, 0 ) )
end
end