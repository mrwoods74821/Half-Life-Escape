AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Spawnable = false

function ENT:Draw()
render.SetMaterial( Material( "hlof/sprites/muzzle_shock" ) )
render.DrawSprite( self:GetPos(), 8, 8, Color( 255, 255, 255 ) )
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
light.r = 100
light.g = 100
light.b = 255
light.Brightness = 1
light.Size = 128
light.Decay = 250
light.DieTime = CurTime() + 0.2
end
if SERVER and self.Entity:WaterLevel() > 0 then
self.Entity:Remove()
end
end

function ENT:PhysicsCollide( data )
local dmg = DamageInfo()
local owner = self:GetOwner()
if !IsValid( self ) then
owner = self
end
dmg:SetAttacker( owner )
dmg:SetInflictor( self )
dmg:SetDamage( 10 )
dmg:SetDamageType( DMG_SHOCK )
data.HitEntity:TakeDamageInfo( dmg )
if SERVER then
self.Entity:Remove()
end
end

function ENT:OnRemove()
if CLIENT then
local light = DynamicLight( self:EntIndex() )
light.Pos = self:GetPos()
light.r = 100
light.g = 100
light.b = 255
light.Brightness = 2
light.Size = 128
light.Decay = 250
light.DieTime = CurTime() + 0.5
end
self.Entity:EmitSound( "Weapon_HLOF_Shock_Roach.Impact" )
end