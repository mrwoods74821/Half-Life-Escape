if CLIENT then
SWEP.WepSelectIcon = surface.GetTextureID( "hlof/sprites/sniperrifle_selecticon" )
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
killicon.Add( "weapon_hlof_sniperrifle", "hlof/sprites/sniperrifle_selecticon", Color( 255, 255, 255, 255 ) )
end

SWEP.PrintName = "SNIPER RIFLE"
SWEP.Category = "Half-Life: Opposing Force"
SWEP.Spawnable= true
SWEP.AdminSpawnable= true
SWEP.AdminOnly = false

SWEP.ViewModelFOV = 85
SWEP.ViewModel = "models/c_hands/v_m40a1.mdl"
SWEP.WorldModel = "models/hlof/w_m40a1.mdl"
SWEP.ViewModelFlip = false
SWEP.BobScale = 1
SWEP.SwayScale = 0

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 4
SWEP.Slot = 3
SWEP.SlotPos = 2

SWEP.UseHands = true
SWEP.HoldType = "ar2"
SWEP.FiresUnderwater = false
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = true
SWEP.CSMuzzleFlashes = 1
SWEP.Base = "weapon_base"

SWEP.Scope = 0
SWEP.Reloading = 0
SWEP.ReloadingTimer = CurTime()
SWEP.Idle = 0
SWEP.IdleTimer = CurTime()
SWEP.Recoil = 0
SWEP.RecoilTimer = CurTime()

SWEP.Primary.Sound = Sound( "Weapon_HLOF_Sniper_Rifle.Single" )
SWEP.Primary.ClipSize = 5
SWEP.Primary.DefaultClip = 5
SWEP.Primary.MaxAmmo = 9999
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "SniperRound"
SWEP.Primary.Damage = 100
SWEP.Primary.Spread = 0
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.NumberofShots = 1
SWEP.Primary.Delay = 2
SWEP.Primary.Force = 1

SWEP.Secondary.Sound = Sound( "Weapon_HLOF_Sniper_Rifle.Zoom" )
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Delay = 0.5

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
surface.SetTexture( surface.GetTextureID( "hlof/sprites/sniperrifle_crosshair" ) )
surface.SetDrawColor( 255, 255, 255, self.Weapon:GetNWString( "Crosshair", 255 ) )
surface.DrawTexturedRect( x - 16, y - 16, 32, 32 )
surface.SetTexture( surface.GetTextureID( "hlof/sprites/sniperrifle_zoom" ) )
surface.SetDrawColor( 255, 255, 255, self.Weapon:GetNWString( "Scope", 0 ) )
surface.DrawTexturedRect( x - 128, y - 128, 256, 256 )
end
end

function SWEP:AdjustMouseSensitivity()
return self.Weapon:GetNWString( "MouseSensitivity", 1 )
end

function SWEP:Deploy()
self:SetWeaponHoldType( self.HoldType )
self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
self:SetNextPrimaryFire( CurTime() + 0.5 )
self:SetNextSecondaryFire( CurTime() + 0.5 )
self.Scope = 0
self.Reloading = 0
self.ReloadingTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
self.Recoil = 0
self.RecoilTimer = CurTime()
self.Owner:SetFOV( 0, 0 )
self.Weapon:SetNWString( "Crosshair", 255 )
self.Weapon:SetNWString( "Scope", 0 )
self.Weapon:SetNWString( "MouseSensitivity", 1 )
return true
end

function SWEP:Holster()
self.Scope = 0
self.Reloading = 0
self.ReloadingTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime()
self.Recoil = 0
self.RecoilTimer = CurTime()
self.Owner:SetFOV( 0, 0 )
self.Weapon:SetNWString( "Crosshair", 255 )
self.Weapon:SetNWString( "Scope", 0 )
self.Weapon:SetNWString( "MouseSensitivity", 1 )
return true
end

function SWEP:PrimaryAttack()
if self.Weapon:Clip1() <= 0 and self.Weapon:Ammo1() <= 0 then
self.Weapon:EmitSound( "HLOF.DryFire" )
self:SetNextPrimaryFire( CurTime() + 0.2 )
self:SetNextSecondaryFire( CurTime() + 0.2 )
end
if self.FiresUnderwater == false and self.Owner:WaterLevel() == 3 then
self.Weapon:EmitSound( "HLOF.DryFire" )
self:SetNextPrimaryFire( CurTime() + 0.2 )
self:SetNextSecondaryFire( CurTime() + 0.2 )
end
if self.Weapon:Clip1() <= 0 then
self:Reload()
end
if self.Weapon:Clip1() <= 0 then return end
if self.FiresUnderwater == false and self.Owner:WaterLevel() == 3 then return end
local bullet = {}
bullet.Num = self.Primary.NumberofShots
bullet.Src = self.Owner:GetShootPos()
bullet.Dir = self.Owner:GetAimVector()
bullet.Spread = Vector( 1 * self.Primary.Spread, 1 * self.Primary.Spread, 0 )
bullet.Tracer = 0
bullet.Force = self.Primary.Force
bullet.Damage = self.Primary.Damage
bullet.AmmoType = self.Primary.Ammo
self.Owner:FireBullets( bullet )
self:EmitSound( self.Primary.Sound )
if self.Weapon:Clip1() > 1 then
self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end
if self.Weapon:Clip1() <= 1 then
self.Weapon:SendWeaponAnim( ACT_GLOCK_SHOOTEMPTY )
end
self.Owner:SetAnimation( PLAYER_ATTACK1 )
self.Owner:MuzzleFlash()
self:TakePrimaryAmmo( self.Primary.TakeAmmo )
self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Primary.Delay )
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
if ( CLIENT or game.SinglePlayer() ) and IsFirstTimePredicted() then
self.Recoil = 1
self.RecoilTimer = CurTime() + 0.2
self.Owner:SetEyeAngles( self.Owner:EyeAngles() + Angle( -3, 0, 0 ) )
end
end

function SWEP:SecondaryAttack()
if self.Scope == 0 then
self:EmitSound( self.Secondary.Sound )
self:SetNextSecondaryFire( CurTime() + self.Secondary.Delay )
if IsFirstTimePredicted() then
self.Scope = 1
end
self.Owner:SetFOV( 10, 0 )
self.Weapon:SetNWString( "Crosshair", 0 )
self.Weapon:SetNWString( "Scope", 255 )
self.Weapon:SetNWString( "MouseSensitivity", 0.1 )
else
if self.Scope == 1 then
self:EmitSound( self.Secondary.Sound )
self:SetNextSecondaryFire( CurTime() + self.Secondary.Delay )
if IsFirstTimePredicted() then
self.Scope = 0
end
self.Owner:SetFOV( 0, 0 )
self.Weapon:SetNWString( "Crosshair", 255 )
self.Weapon:SetNWString( "Scope", 0 )
self.Weapon:SetNWString( "MouseSensitivity", 1 )
end
end
end

function SWEP:Reload()
if self.Reloading == 0 and self.Weapon:Clip1() < self.Primary.ClipSize and self.Weapon:Ammo1() > 0 then
if self.Weapon:Clip1() > 0 then
self.Weapon:SendWeaponAnim( ACT_VM_RELOAD )
self.Reloading = 1
end
if self.Weapon:Clip1() <= 0 then
self.Weapon:SendWeaponAnim( ACT_GLOCK_SHOOT_RELOAD )
self.Reloading = 2
end
self.Owner:SetAnimation( PLAYER_RELOAD )
self:SetNextPrimaryFire( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
self:SetNextSecondaryFire( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
self.Scope = 0
self.ReloadingTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
self.Owner:SetFOV( 0, 0 )
self.Weapon:SetNWString( "Crosshair", 255 )
self.Weapon:SetNWString( "Scope", 0 )
self.Weapon:SetNWString( "MouseSensitivity", 1 )
end
end

function SWEP:Think()
if ( CLIENT or game.SinglePlayer() ) and IsFirstTimePredicted() then
if self.Recoil == 1 and self.RecoilTimer <= CurTime() then
self.Recoil = 0
end
if self.Recoil == 1 then
self.Owner:SetEyeAngles( self.Owner:EyeAngles() + Angle( 0.23, 0, 0 ) )
end
end
if ( self.Reloading == 1 or self.Reloading == 2 ) and self.ReloadingTimer <= CurTime() then
if self.Weapon:Ammo1() > ( self.Primary.ClipSize - self.Weapon:Clip1() ) then
self.Owner:SetAmmo( self.Weapon:Ammo1() - self.Primary.ClipSize + self.Weapon:Clip1(), self.Primary.Ammo )
self.Weapon:SetClip1( self.Primary.ClipSize )
end
if ( self.Weapon:Ammo1() - self.Primary.ClipSize + self.Weapon:Clip1() ) + self.Weapon:Clip1() < self.Primary.ClipSize then
self.Weapon:SetClip1( self.Weapon:Clip1() + self.Weapon:Ammo1() )
self.Owner:SetAmmo( 0, self.Primary.Ammo )
end
if self.Reloading == 2 then
self.Weapon:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end
self.Reloading = 0
end
if self.Idle == 0 and self.IdleTimer <= CurTime() then
if SERVER then
if self.Weapon:Clip1() > 0 then
self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
end
if self.Weapon:Clip1() <= 0 then
self.Weapon:SendWeaponAnim( ACT_VM_IDLE_EMPTY )
end
end
self.Idle = 1
end
if self.Weapon:Ammo1() > self.Primary.MaxAmmo then
self.Owner:SetAmmo( self.Primary.MaxAmmo, self.Primary.Ammo )
end
end