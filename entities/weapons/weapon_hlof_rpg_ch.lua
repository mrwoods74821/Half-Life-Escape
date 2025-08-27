if CLIENT then
SWEP.WepSelectIcon = surface.GetTextureID( "hlof/sprites/rpg_selecticon" )
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
killicon.Add( "weapon_hlof_rpg", "hlof/sprites/rpg_selecticon", Color( 255, 255, 255, 255 ) )
killicon.Add( "ent_hlof_rpgrocket", "hlof/sprites/rpg_selecticon", Color( 255, 255, 255, 255 ) )
end

SWEP.PrintName = "RPG"
SWEP.Category = "Half-Life: Opposing Force"
SWEP.Spawnable= true
SWEP.AdminSpawnable= true
SWEP.AdminOnly = false

SWEP.ViewModelFOV = 85
SWEP.ViewModel = "models/c_hands/v_rpg.mdl"
SWEP.WorldModel = "models/hlof/w_rpg.mdl"
SWEP.ViewModelFlip = false
SWEP.BobScale = 1
SWEP.SwayScale = 0

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 6
SWEP.Slot = 4
SWEP.SlotPos = 0

SWEP.UseHands = true
SWEP.HoldType = "rpg"
SWEP.FiresUnderwater = true
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = true
SWEP.CSMuzzleFlashes = 1
SWEP.Base = "weapon_base"

SWEP.Launch = 0
SWEP.LaunchTimer = CurTime()
SWEP.Sight = 0
SWEP.Reloading = 0
SWEP.ReloadingTimer = CurTime()
SWEP.Idle = 0
SWEP.IdleTimer = CurTime()
SWEP.Recoil = 0
SWEP.RecoilTimer = CurTime()

SWEP.Primary.Sound = Sound( "Weapon_HLOF_RPG.Single" )
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.MaxAmmo = 9999
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "RPG_Round"
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.Delay = 1
SWEP.Primary.Force = 1500

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Delay = 0.5

function SWEP:Initialize()
self:SetWeaponHoldType( self.HoldType )
self.Sight = 0
self.Idle = 0
self.IdleTimer = CurTime() + 1
self.Weapon:SetNWString( "Sight", 0 )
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
surface.SetTexture( surface.GetTextureID( "hlof/sprites/laserdot" ) )
surface.SetDrawColor( 255, 255, 255, self.Weapon:GetNWString( "Sight", 0 ) )
surface.DrawTexturedRect( x - 8, y - 8, 16, 16 )
surface.SetTexture( surface.GetTextureID( "hlof/sprites/rpg_crosshair" ) )
surface.SetDrawColor( 255, 255, 255, 255 )
surface.DrawTexturedRect( x - 16, y - 16, 32, 32 )
end
end

function SWEP:Deploy()
self:SetWeaponHoldType( self.HoldType )
if self.Weapon:Clip1() > 0 then
self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
end
if self.Weapon:Clip1() <= 0 then
self.Weapon:SendWeaponAnim( ACT_RPG_DRAW_UNLOADED )
end
self:SetNextPrimaryFire( CurTime() + 0.5 )
self:SetNextSecondaryFire( CurTime() + 0.5 )
self.Launch = 0
self.LaunchTimer = CurTime()
self.Reloading = 0
self.ReloadingTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
self.Recoil = 0
self.RecoilTimer = CurTime()
self.Weapon:SetNWString( "Sight", 0 )
return true
end

function SWEP:Holster()
if self.Launch == 1 then return end
self.Reloading = 0
self.ReloadingTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime()
self.Recoil = 0
self.RecoilTimer = CurTime()
self.Weapon:SetNWString( "Sight", 0 )
return true
end

function SWEP:PrimaryAttack()
if self.Launch == 1 then return end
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
if SERVER then
local entity = ents.Create( "ent_hlof_rpgrocket" )
entity:SetOwner( self.Owner )
self.Missile = entity
if IsValid( entity ) then
local Forward = self.Owner:EyeAngles():Forward()
local Right = self.Owner:EyeAngles():Right()
entity:SetPos( self.Owner:GetShootPos() + Forward * 8 + Right * 4 )
entity:SetAngles( self.Owner:EyeAngles() )
entity:Spawn()
local phys = entity:GetPhysicsObject()
phys:SetVelocity( self.Owner:GetAimVector() * 100 + Vector( 0, 0, 100 ) )
end
end
self:EmitSound( self.Primary.Sound )
self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
self.Owner:SetAnimation( PLAYER_ATTACK1 )
self.Owner:MuzzleFlash()
self:TakePrimaryAmmo( self.Primary.TakeAmmo )
self:SetNextPrimaryFire( CurTime() + self.Primary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Primary.Delay )
self.Launch = 1
self.LaunchTimer = CurTime() + 0.25
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
if ( CLIENT or game.SinglePlayer() ) and IsFirstTimePredicted() then
self.Recoil = 1
self.RecoilTimer = CurTime() + 0.5
self.Owner:SetEyeAngles( self.Owner:EyeAngles() + Angle( -4, 0, 0 ) )
end
self.Weapon:SetNWString( "Sight", 0 )
end

function SWEP:SecondaryAttack()
if self.Launch == 1 then return end
if self.Sight == 0 then
self:SetNextSecondaryFire( CurTime() + self.Secondary.Delay )
if IsFirstTimePredicted() then
self.Sight = 1
end
self.Weapon:SetNWString( "Sight", 255 )
else
if self.Sight == 1 then
self:SetNextSecondaryFire( CurTime() + self.Secondary.Delay )
if IsFirstTimePredicted() then
self.Sight = 0
end
self.Weapon:SetNWString( "Sight", 0 )
end
end
end

function SWEP:Reload()
if self.Launch == 0 and self.Reloading == 0 and self.Weapon:Clip1() < self.Primary.ClipSize and self.Weapon:Ammo1() > 0 then
self.Weapon:SendWeaponAnim( ACT_VM_RELOAD )
self.Owner:SetAnimation( PLAYER_RELOAD )
self:SetNextPrimaryFire( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
self:SetNextSecondaryFire( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
self.Reloading = 1
self.ReloadingTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
self.Weapon:SetNWString( "Sight", 0 )
end
end

function SWEP:Think()
if IsValid( self.Missile ) and self.LaunchTimer <= CurTime() then
if self.Sight == 1 then
local tr = self.Owner:GetEyeTrace()
local pos1 = tr.HitPos
local pos2 = self.Missile:GetPos()
if !tr.Entity:IsValid() then
self.Missile:SetAngles( ( pos1 - pos2 ):Angle() )
end
end
local phys = self.Missile:GetPhysicsObject()
phys:SetVelocity( self.Missile:GetForward() * self.Primary.Force )
end
if !IsValid( self.Missile ) then
self.Launch = 0
end
if ( CLIENT or game.SinglePlayer() ) and IsFirstTimePredicted() then
if self.Recoil == 1 and self.RecoilTimer <= CurTime() then
self.Recoil = 0
end
if self.Recoil == 1 then
self.Owner:SetEyeAngles( self.Owner:EyeAngles() + Angle( 0.12, 0, 0 ) )
end
end
if self.Reloading == 1 and self.ReloadingTimer <= CurTime() then
if self.Weapon:Ammo1() > ( self.Primary.ClipSize - self.Weapon:Clip1() ) then
self.Owner:SetAmmo( self.Weapon:Ammo1() - self.Primary.ClipSize + self.Weapon:Clip1(), self.Primary.Ammo )
self.Weapon:SetClip1( self.Primary.ClipSize )
end
if ( self.Weapon:Ammo1() - self.Primary.ClipSize + self.Weapon:Clip1() ) + self.Weapon:Clip1() < self.Primary.ClipSize then
self.Weapon:SetClip1( self.Weapon:Clip1() + self.Weapon:Ammo1() )
self.Owner:SetAmmo( 0, self.Primary.Ammo )
end
self.Reloading = 0
end
if self.Idle == 0 and self.IdleTimer <= CurTime() then
if SERVER then
if self.Weapon:Clip1() > 0 then
self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
end
if self.Weapon:Clip1() <= 0 then
self.Weapon:SendWeaponAnim( ACT_RPG_IDLE_UNLOADED )
end
end
self.Idle = 1
if self.Sight == 1 then
self.Weapon:SetNWString( "Sight", 255 )
end
end
if self.Weapon:Ammo1() > self.Primary.MaxAmmo then
self.Owner:SetAmmo( self.Primary.MaxAmmo, self.Primary.Ammo )
end
end