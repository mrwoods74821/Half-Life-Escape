if CLIENT then
SWEP.WepSelectIcon = surface.GetTextureID( "hlof/sprites/displacer_selecticon" )
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
killicon.Add( "weapon_hlof_displacer", "hlof/sprites/displacer_selecticon", Color( 255, 255, 255, 255 ) )
killicon.Add( "ent_hlof_displacer_projectile", "hlof/sprites/exit1", Color( 255, 255, 255, 255 ) )
end

SWEP.PrintName = "DISPLACER CANNON"
SWEP.Category = "Half-Life: Opposing Force"
SWEP.Spawnable= true
SWEP.AdminSpawnable= true
SWEP.AdminOnly = false

SWEP.ViewModelFOV = 85
SWEP.ViewModel = "models/c_hands/v_displacer.mdl"
SWEP.WorldModel = "models/hlof/w_displacer.mdl"
SWEP.ViewModelFlip = false
SWEP.BobScale = 1
SWEP.SwayScale = 0

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 7
SWEP.Slot = 4
SWEP.SlotPos = 1

SWEP.UseHands = true
SWEP.HoldType = "ar2"
SWEP.FiresUnderwater = false
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = true
SWEP.CSMuzzleFlashes = 1
SWEP.Base = "weapon_base"

SWEP.Spin = 0
SWEP.SpinTimer = CurTime()
SWEP.Idle = 0
SWEP.IdleTimer = CurTime()
SWEP.Recoil = 0
SWEP.RecoilTimer = CurTime()

SWEP.Primary.Sound = Sound( "Weapon_HLOF_Displacer_Cannon.Single" )
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 60
SWEP.Primary.MaxAmmo = 9999
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "GaussEnergy"
SWEP.Primary.TakeAmmo = 20
SWEP.Primary.Delay = 2.5
SWEP.Primary.Force = 25

SWEP.Secondary.Sound = Sound( "Weapon_HLOF_Displacer_Cannon.Double" )
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.TakeAmmo = 60
SWEP.Secondary.Delay = 2

function SWEP:Initialize()
self:SetWeaponHoldType( self.HoldType )
self.Idle = 0
self.IdleTimer = CurTime() + 1
end

function SWEP:DrawHUD()
if CLIENT then
local x, y
if ( self.Owner == LocalPlayer() and self.Owner:ShouldDrawLocalPlayer() ) then
local tr = util.GetPlayerTrace( self.Owner )
local trace = util.TraceLine( tr )
local coords = trace.HitPos:ToScreen()
x, y = coords.x, coords.y
else
x, y = ScrW() / 2, ScrH() / 2
end
surface.SetTexture( surface.GetTextureID( "hlof/sprites/displacer_crosshair" ) )
surface.SetDrawColor( 255, 255, 255, 255 )
surface.DrawTexturedRect( x - 16, y - 16, 32, 32 )
end
end

function SWEP:Deploy()
self:SetWeaponHoldType( self.HoldType )
self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
self:SetNextPrimaryFire( CurTime() + 0.5 )
self:SetNextSecondaryFire( CurTime() + 0.5 )
self.Spin = 0
self.SpinTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
self.Recoil = 0
self.RecoilTimer = CurTime()
return true
end

function SWEP:Holster()
self.Spin = 0
self.SpinTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime()
self.Recoil = 0
self.RecoilTimer = CurTime()
return true
end

function SWEP:PrimaryAttack()
if self.Weapon:Ammo1() < 20 then
self.Weapon:EmitSound( "HLOF.DryFire" )
self:SetNextPrimaryFire( CurTime() + 0.2 )
self:SetNextSecondaryFire( CurTime() + 0.2 )
end
if self.FiresUnderwater == false and self.Owner:WaterLevel() == 3 then
self.Weapon:EmitSound( "HLOF.DryFire" )
self:SetNextPrimaryFire( CurTime() + 0.2 )
self:SetNextSecondaryFire( CurTime() + 0.2 )
end
if self.Weapon:Ammo1() < 20 then return end
if self.FiresUnderwater == false and self.Owner:WaterLevel() == 3 then return end
if SERVER then
self.Owner:EmitSound( "Weapon_HLOF_Displacer_Cannon.Spin" )
end
self.Weapon:SendWeaponAnim( ACT_GAUSS_SPINUP )
self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Primary.Delay )
self.Spin = 1
self.SpinTimer = CurTime() + 1
self.Idle = 1
end

function SWEP:SecondaryAttack()
if self.Weapon:Ammo1() < 60 then
self.Weapon:EmitSound( "HLOF.DryFire" )
self:SetNextPrimaryFire( CurTime() + 0.2 )
self:SetNextSecondaryFire( CurTime() + 0.2 )
end
if self.FiresUnderwater == false and self.Owner:WaterLevel() == 3 then
self.Weapon:EmitSound( "HLOF.DryFire" )
self:SetNextPrimaryFire( CurTime() + 0.2 )
self:SetNextSecondaryFire( CurTime() + 0.2 )
end
if self.Weapon:Ammo1() < 60 then return end
if self.FiresUnderwater == false and self.Owner:WaterLevel() == 3 then return end
if SERVER then
self.Owner:EmitSound( "Weapon_HLOF_Displacer_Cannon.Spin2" )
end
self.Weapon:SendWeaponAnim( ACT_GAUSS_SPINUP )
self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Primary.Delay )
self.Spin = 2
self.SpinTimer = CurTime() + 1
self.Idle = 1
end

function SWEP:Reload()
end

function SWEP:Think()
if self.Spin == 1 and self.SpinTimer <= CurTime() then
if SERVER then
local entity = ents.Create( "ent_hlof_displacer_projectile" )
entity:SetOwner( self.Owner )
if IsValid( entity ) then
local Forward = self.Owner:EyeAngles():Forward()
entity:SetPos( self.Owner:GetShootPos() + Forward * 8 )
entity:SetAngles( self.Owner:EyeAngles() )
entity:Spawn()
local phys = entity:GetPhysicsObject()
phys:SetMass( 1 )
phys:EnableGravity( false )
timer.Create( "Flight"..entity:EntIndex(), 0, 0, function()
if !IsValid( phys ) then
timer.Stop( "Flight" )
end
if IsValid( entity ) and IsValid( phys ) then
phys:ApplyForceCenter( entity:GetForward() * 25 )
end
end )
end
end
self:EmitSound( self.Primary.Sound )
self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
self.Owner:SetAnimation( PLAYER_ATTACK1 )
self.Owner:MuzzleFlash()
self:TakePrimaryAmmo( self.Primary.TakeAmmo )
self.Spin = 0
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
if ( CLIENT or game.SinglePlayer() ) and IsFirstTimePredicted() then
self.Recoil = 1
self.RecoilTimer = CurTime() + 0.2
self.Owner:SetEyeAngles( self.Owner:EyeAngles() + Angle( -3, 0, 0 ) )
end
end
if self.Spin == 2 and self.SpinTimer <= CurTime() then
self:EmitSound( self.Secondary.Sound )
self.Owner:MuzzleFlash()
self:TakePrimaryAmmo( self.Secondary.TakeAmmo )
self.Spin = 0
self.Idle = 0
self.Owner:SetPos( Vector( 0, 0, 0 ) )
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
end
if ( CLIENT or game.SinglePlayer() ) and IsFirstTimePredicted() then
if self.Recoil == 1 and self.RecoilTimer <= CurTime() then
self.Recoil = 0
end
if self.Recoil == 1 then
self.Owner:SetEyeAngles( self.Owner:EyeAngles() + Angle( 0.23, 0, 0 ) )
end
end
if self.Idle == 0 and self.IdleTimer <= CurTime() then
if SERVER then
self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
end
self.Idle = 1
end
if self.Weapon:Ammo1() > self.Primary.MaxAmmo then
self.Owner:SetAmmo( self.Primary.MaxAmmo, self.Primary.Ammo )
end
end