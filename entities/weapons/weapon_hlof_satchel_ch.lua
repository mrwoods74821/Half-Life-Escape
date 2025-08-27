if CLIENT then
SWEP.WepSelectIcon = surface.GetTextureID( "hlof/sprites/satchel_selecticon" )
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
killicon.Add( "weapon_hlof_satchel", "hlof/sprites/satchel_selecticon", Color( 255, 255, 255, 255 ) )
killicon.Add( "ent_hlof_satchel", "hlof/sprites/satchel_selecticon", Color( 255, 255, 255, 255 ) )
end

SWEP.PrintName = "SATCHEL CHARGE"
SWEP.Category = "Half-Life: Opposing Force"
SWEP.Spawnable= true
SWEP.AdminSpawnable= true
SWEP.AdminOnly = false

SWEP.ViewModelFOV = 85
SWEP.ViewModel = "models/c_hands/v_satchel.mdl"
SWEP.WorldModel = "models/hlof/w_satchel.mdl"
SWEP.ViewModelFlip = false
SWEP.BobScale = 1
SWEP.SwayScale = 0

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 0
SWEP.Slot = 4
SWEP.SlotPos = 1

SWEP.UseHands = true
SWEP.HoldType = "slam"
SWEP.FiresUnderwater = true
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = true
SWEP.CSMuzzleFlashes = 1
SWEP.Base = "weapon_base"

SWEP.Throw = 0
SWEP.ThrowTimer = CurTime()
SWEP.Idle = 0
SWEP.IdleTimer = CurTime()

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.MaxAmmo = 9999
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "slam"
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.Delay = 0.5
SWEP.Primary.Force = 500

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
self:SetWeaponHoldType( self.HoldType )
self.Idle = 0
self.IdleTimer = CurTime() + 1
end

function SWEP:Deploy()
self:SetWeaponHoldType( self.HoldType )
self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
self:SetNextPrimaryFire( CurTime() + 0.5 )
self:SetNextSecondaryFire( CurTime() + 0.5 )
self.Throw = 0
self.ThrowTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
return true
end

function SWEP:Holster()
self.Throw = 0
self.ThrowTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime()
self.Owner:DrawViewModel( true )
return true
end

function SWEP:PrimaryAttack()
if self.Throw == 1 then return end
if self.Weapon:Ammo1() <= 0 then return end
if SERVER then
local entity = ents.Create( "ent_hlof_satchel_ch" )
entity:SetOwner( self.Owner )
if IsValid( entity ) then
local Forward = self.Owner:EyeAngles():Forward()
local Right = self.Owner:EyeAngles():Right()
entity:SetPos( self.Owner:GetShootPos() + Forward * 8 + Right * 4 )
entity:SetAngles( self.Owner:EyeAngles() )
entity:Spawn()
local phys = entity:GetPhysicsObject()
phys:SetVelocity( self.Owner:GetAimVector() * self.Primary.Force )
phys:AddAngleVelocity( Vector( math.Rand( -150, 150 ), math.Rand( -150, 150 ), math.Rand( -150, 150 ) ) )
end
end
self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
self.Owner:SetAnimation( PLAYER_ATTACK1 )
self:TakePrimaryAmmo( self.Primary.TakeAmmo )
self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Primary.Delay )
self.Throw = 1
self.ThrowTimer = CurTime() + self.Primary.Delay
self.Idle = 1
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
if self.Throw == 0 then
if self.Weapon:Ammo1() > 0 then
self.Owner:DrawViewModel( true )
end
if self.Weapon:Ammo1() <= 0 then
self.Owner:DrawViewModel( false )
end
end
if self.Throw == 1 and self.ThrowTimer <= CurTime() then
if self.Weapon:Ammo1() > 0 then
self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
self.Throw = 0
self.ThrowTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end
if self.Weapon:Ammo1() <= 0 then
self.Owner:DrawViewModel( false )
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