if CLIENT then
SWEP.WepSelectIcon = surface.GetTextureID( "hlof/sprites/pipewrench_selecticon" )
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
killicon.Add( "weapon_hlof_pipewrench", "hlof/sprites/pipewrench_selecticon", Color( 255, 255, 255, 255 ) )
end

SWEP.PrintName = "PIPE WRENCH"
SWEP.Category = "Half-Life: Opposing Force"
SWEP.Spawnable= true
SWEP.AdminSpawnable= true
SWEP.AdminOnly = false

SWEP.ViewModelFOV = 85
SWEP.ViewModel = "models/c_hands/v_pipe_wrench.mdl"
SWEP.WorldModel = "models/hlof/w_pipe_wrench.mdl"
SWEP.ViewModelFlip = false
SWEP.BobScale = 1
SWEP.SwayScale = 0

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Weight = 0
SWEP.Slot = 0
SWEP.SlotPos = 0

SWEP.UseHands = true
SWEP.HoldType = "melee"
SWEP.FiresUnderwater = true
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = true
SWEP.CSMuzzleFlashes = 1
SWEP.Base = "weapon_base"

SWEP.Attack = 0
SWEP.AttackTimer = CurTime()
SWEP.Idle = 0
SWEP.IdleTimer = CurTime()

SWEP.Primary.Sound = Sound( "Weapon_HLOF_Pipe_Wrench.Single" )
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Primary.Damage = 10
SWEP.Primary.DelayMiss = 0.75
SWEP.Primary.DelayHit = 0.5
SWEP.Primary.Force = 1000

SWEP.Secondary.Sound = Sound( "Weapon_HLOF_Pipe_Wrench.Double" )
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Damage = 45
SWEP.Secondary.Delay = 1
SWEP.Secondary.Force = 3000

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
self.Attack = 0
self.AttackTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
return true
end

function SWEP:Holster()
self.Attack = 0
self.AttackTimer = CurTime()
self.Idle = 0
self.IdleTimer = CurTime()
return true
end

function SWEP:PrimaryAttack()
if !( self.Attack == 0 ) then return end
local tr = util.TraceLine( {
start = self.Owner:GetShootPos(),
endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 72,
filter = self.Owner,
mask = MASK_SHOT_HULL,
} )
if !IsValid( tr.Entity ) then
tr = util.TraceHull( {
start = self.Owner:GetShootPos(),
endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 72,
filter = self.Owner,
mins = Vector( -16, -16, 0 ),
maxs = Vector( 16, 16, 0 ),
mask = MASK_SHOT_HULL,
} )
end
if SERVER and IsValid( tr.Entity ) then
local dmginfo = DamageInfo()
local attacker = self.Owner
if !IsValid( attacker ) then
attacker = self
end
dmginfo:SetAttacker( attacker )
dmginfo:SetInflictor( self )
dmginfo:SetDamage( self.Primary.Damage )
dmginfo:SetDamageForce( self.Owner:GetForward() * self.Primary.Force )
tr.Entity:TakeDamageInfo( dmginfo )
end
if !tr.Hit then
self:EmitSound( self.Primary.Sound )
self.Weapon:SendWeaponAnim( ACT_VM_MISSCENTER )
self:SetNextPrimaryFire( CurTime() + self.Primary.DelayMiss )
self:SetNextSecondaryFire( CurTime() + self.Primary.DelayMiss )
end
if tr.Hit then
if SERVER then
if tr.Entity:IsPlayer() or tr.Entity:IsNPC() then
self.Owner:EmitSound( "Weapon_HLOF_Pipe_Wrench.Hit_Body" )
end
if !(tr.Entity:IsPlayer() or tr.Entity:IsNPC() ) then
self.Owner:EmitSound( "Weapon_HLOF_Pipe_Wrench.Hit" )
end
end
self.Weapon:SendWeaponAnim( ACT_VM_HITCENTER )
self:SetNextPrimaryFire( CurTime() + self.Primary.DelayHit )
self:SetNextSecondaryFire( CurTime() + self.Primary.DelayHit )
end
self.Owner:SetAnimation( PLAYER_ATTACK1 )
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end

function SWEP:SecondaryAttack()
if !( self.Attack == 0 ) then return end
self.Weapon:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
self:SetNextPrimaryFire( CurTime() + self.Secondary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Secondary.Delay )
self.Attack = 1
self.AttackTimer = CurTime() + self.Secondary.Delay
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end

function SWEP:Reload()
end

function SWEP:Think()
if self.Attack == 1 and self.AttackTimer <= CurTime() then
self.Attack = 2
self.AttackTimer = CurTime() + 3
end
if self.Attack == 2 and !self.Owner:KeyDown( IN_ATTACK2 ) then
local tr = util.TraceLine( {
start = self.Owner:GetShootPos(),
endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 72,
filter = self.Owner,
mask = MASK_SHOT_HULL,
} )
if !IsValid( tr.Entity ) then
tr = util.TraceHull( {
start = self.Owner:GetShootPos(),
endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 72,
filter = self.Owner,
mins = Vector( -16, -16, 0 ),
maxs = Vector( 16, 16, 0 ),
mask = MASK_SHOT_HULL,
} )
end
if SERVER and IsValid( tr.Entity ) then
local dmginfo = DamageInfo()
local attacker = self.Owner
if !IsValid( attacker ) then
attacker = self
end
dmginfo:SetAttacker( attacker )
dmginfo:SetInflictor( self )
if self.AttackTimer >= CurTime() + 2.75 then
dmginfo:SetDamage( self.Secondary.Damage )
end
if self.AttackTimer < CurTime() + 2.75 and self.AttackTimer >= CurTime() + 2.25 then
dmginfo:SetDamage( 75 )
end
if self.AttackTimer < CurTime() + 2.25 and self.AttackTimer >= CurTime() + 1.75 then
dmginfo:SetDamage( 100 )
end
if self.AttackTimer < CurTime() + 1.75 and self.AttackTimer >= CurTime() + 1.25 then
dmginfo:SetDamage( 150 )
end
if self.AttackTimer < CurTime() + 1.25 then
dmginfo:SetDamage( 200 )
end
dmginfo:SetDamageForce( self.Owner:GetForward() * self.Secondary.Force )
tr.Entity:TakeDamageInfo( dmginfo )
end
if !tr.Hit then
self:EmitSound( self.Secondary.Sound )
self.Weapon:SendWeaponAnim( ACT_VM_SWINGHARD )
end
if tr.Hit then
if SERVER then
if tr.Entity:IsPlayer() or tr.Entity:IsNPC() then
self.Owner:EmitSound( "Weapon_HLOF_Pipe_Wrench.Big_Hit_Body" )
end
if !(tr.Entity:IsPlayer() or tr.Entity:IsNPC() ) then
self.Owner:EmitSound( "Weapon_HLOF_Pipe_Wrench.Big_Hit" )
end
end
self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
end
self.Owner:SetAnimation( PLAYER_ATTACK1 )
self:SetNextPrimaryFire( CurTime() + self.Secondary.Delay )
self:SetNextSecondaryFire( CurTime() + self.Secondary.Delay )
self.Attack = 0
self.Idle = 0
self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end
if self.Idle == 0 and self.IdleTimer <= CurTime() then
if SERVER then
if self.Attack == 0 then
self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
end
if !( self.Attack == 0 ) then
self.Weapon:SendWeaponAnim( ACT_GLOCK_SHOOTEMPTY )
end
end
self.Idle = 1
end
end