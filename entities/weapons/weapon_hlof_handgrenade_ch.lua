if CLIENT then
SWEP.WepSelectIcon = surface.GetTextureID( "hlof/sprites/handgrenade_selecticon" )
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
killicon.Add( "weapon_hlof_handgrenade", "hlof/sprites/handgrenade_selecticon", Color( 255, 255, 255, 255 ) )
killicon.Add( "ent_hlof_handgrenade", "hlof/sprites/handgrenade_selecticon", Color( 255, 255, 255, 255 ) )
end

SWEP.PrintName = "HAND GRENADE"
SWEP.Category = "Half-Life: Opposing Force"
SWEP.Spawnable= true
SWEP.AdminSpawnable= true
SWEP.AdminOnly = false

SWEP.ViewModelFOV = 85
SWEP.ViewModel = "models/c_hands/v_grenade.mdl"
SWEP.WorldModel = "models/hlof/w_grenade.mdl"
SWEP.ViewModelFlip = false
SWEP.BobScale = 1
SWEP.SwayScale = 0

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 0
SWEP.Slot = 4
SWEP.SlotPos = 0

SWEP.UseHands = true
SWEP.HoldType = "grenade"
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
SWEP.Primary.Ammo = "Grenade"
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.Delay = 0.5
SWEP.Primary.Force = 750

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
self.Idle = 0
self.IdleTimer = CurTime()
if self.Weapon:Ammo1() <= 0 then
if SERVER then
self.Owner:DropWeapon( self.Weapon )
end
self.Weapon:Remove()
end
return true
end

function SWEP:PrimaryAttack()
if !( self.Throw == 0 ) then return end
if self.Weapon:Ammo1() <= 0 then return end
self.Weapon:SendWeaponAnim( ACT_VM_PULLPIN )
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
if self.Throw == 1 and self.ThrowTimer <= CurTime() and !self.Owner:KeyDown( IN_ATTACK ) then
if SERVER then
local entity = ents.Create( "ent_hlof_handgrenade" )
entity:SetOwner( self.Owner )
if IsValid( entity ) then
local Forward = self.Owner:EyeAngles():Forward()
local Right = self.Owner:EyeAngles():Right()
entity:SetPos( self.Owner:GetShootPos() + Forward * 8 + Right * 4 )
entity:SetAngles( self.Owner:EyeAngles() )
entity:Spawn()
local phys = entity:GetPhysicsObject()
phys:SetVelocity( self.Owner:GetAimVector() * self.Primary.Force )
phys:AddAngleVelocity( Vector( math.Rand( -500, 500 ), math.Rand( -500, 500 ), math.Rand( -500, 500 ) ) )
end
end
self.Weapon:SendWeaponAnim( ACT_VM_THROW )
self.Owner:SetAnimation( PLAYER_ATTACK1 )
self:TakePrimaryAmmo( self.Primary.TakeAmmo )
self.Throw = 2
self.ThrowTimer = CurTime() + self.Primary.Delay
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
if self.Throw == 2 and self.ThrowTimer <= CurTime() then
if self.Weapon:Ammo1() > 0 then
self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
self.Throw = 0
self.ThrowTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end
if self.Weapon:Ammo1() <= 0 then
if SERVER then
self.Owner:DropWeapon( self.Weapon )
end
self.Weapon:Remove()
end
end
end