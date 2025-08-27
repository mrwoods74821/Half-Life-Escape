AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Spawnable = false

function ENT:Draw()
self.Entity:DrawModel()
end

function ENT:Initialize()
self.Entity:SetModel( "models/hlof/rpgrocket.mdl" )
self.Entity:SetMoveType( MOVETYPE_VPHYSICS )
self.Entity:SetSolid( SOLID_VPHYSICS )
self.Entity:PhysicsInit( SOLID_VPHYSICS )
self.Entity:SetCollisionGroup( COLLISION_GROUP_INTERACTIVE )
self.Entity:DrawShadow( false )
self.FlightTimer = CurTime() + 0.25
end

function ENT:Think()
if self.FlightTimer <= CurTime() then
self.Entity:EmitSound( "Weapon_HLOF_RPG.Rocket" )
if SERVER then
util.SpriteTrail( self, 0, Color( 245, 245, 245 ), false, 15, 0, 2.5, 0.04, "trails/smoke.vmt" )
end
end
if SERVER and self.Entity:WaterLevel() > 0 then
self.Entity:Remove()
end
end

function ENT:PhysicsCollide()
if SERVER then
self.Entity:Remove()
end
end

function ENT:OnRemove()
if SERVER then
local explode = ents.Create( "env_explosion" )
explode:SetOwner( self.Owner )
explode:SetPos( self:GetPos() )
explode:Spawn()
explode:Fire( "Explode", 0, 0 )
end
util.BlastDamage( self, self.Owner, self:GetPos(), 256, 100 )
self.Entity:EmitSound( "HLOF.Explode" )
self.Entity:EmitSound( "HLOF.Debris" )
end