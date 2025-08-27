AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Spawnable = false

function ENT:Draw()
self.Entity:DrawModel()
end

function ENT:Initialize()
self.Entity:SetModel( "models/hlof/spore.mdl" )
self.Entity:SetMoveType( MOVETYPE_VPHYSICS )
self.Entity:SetSolid( SOLID_VPHYSICS )
self.Entity:PhysicsInit( SOLID_VPHYSICS )
self.Entity:SetCollisionGroup( COLLISION_GROUP_INTERACTIVE )
self.Entity:DrawShadow( false )
self.ExplodeTimer = CurTime() + 2
end

function ENT:Think()
EffectData():SetOrigin( self:GetPos() )
util.Effect( "effect_hlof_spore", EffectData() )
if SERVER and self.ExplodeTimer <= CurTime() then
self.Entity:Remove()
end
end

function ENT:PhysicsCollide( data )
if data.Speed > 150 then
self.Entity:EmitSound( "Weapon_HLOF_Spore_Launcher.Bounce" )
end
end

function ENT:Touch( entity )
if SERVER and ( entity:IsNPC() or entity:IsPlayer() ) then
self.Entity:Remove()
end
end

function ENT:OnRemove()
EffectData():SetOrigin( self:GetPos() )
util.Effect( "effect_hlof_spore_explode", EffectData() )
util.BlastDamage( self, self.Owner, self:GetPos(), 128, 90 )
self.Entity:EmitSound( "Weapon_HLOF_Spore_Launcher.Impact" )
end