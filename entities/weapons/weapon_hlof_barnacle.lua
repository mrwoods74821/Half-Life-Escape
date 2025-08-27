AddCSLuaFile()

CreateConVar("nn_barnacle_distance", -1, bit.bor(FCVAR_GAMEDLL, FCVAR_NOTIFY, FCVAR_SERVER_CAN_EXECUTE),"max distance which its allowed to fire")
CreateConVar("nn_barnacle_latch_speed", 5000, bit.bor(FCVAR_GAMEDLL, FCVAR_NOTIFY, FCVAR_SERVER_CAN_EXECUTE),"speed at which the tongue flies to its target")
CreateConVar("nn_barnacle_speed", 1000, bit.bor(FCVAR_GAMEDLL, FCVAR_NOTIFY, FCVAR_SERVER_CAN_EXECUTE),"speed at which the player gets pulled to the destination")
CreateConVar("nn_barnacle_damage_min", 15, bit.bor(FCVAR_GAMEDLL, FCVAR_NOTIFY, FCVAR_SERVER_CAN_EXECUTE),"how much damage should it do minimal to latched objects")
CreateConVar("nn_barnacle_damage_max", 25, bit.bor(FCVAR_GAMEDLL, FCVAR_NOTIFY, FCVAR_SERVER_CAN_EXECUTE),"how much damage should it do maximal to latched objects")
CreateConVar("nn_barnacle_damage_enable", 1, bit.bor(FCVAR_GAMEDLL, FCVAR_NOTIFY, FCVAR_SERVER_CAN_EXECUTE),"should latched objects take damage?")
CreateConVar("nn_barnacle_play_sounds", 1, bit.bor(FCVAR_GAMEDLL, FCVAR_NOTIFY, FCVAR_SERVER_CAN_EXECUTE),"should latched objects and the weapon make sounds?")
CreateConVar("nn_barnacle_ignore_sky", 1, bit.bor(FCVAR_GAMEDLL, FCVAR_NOTIFY, FCVAR_SERVER_CAN_EXECUTE),"can the barnacle latch onto the sky?")

if CLIENT then
	CreateClientConVar("nn_barnacle_play_invalid_sound", 0, true, false,"should an invalid sound play when grappling fails? you can turn off for more immersion.")
	CreateClientConVar("nn_barnacle_play_invalid_sound_dist", 1, true, false,"should an invalid sound play when destination is out of range? (requires nn_barnacle_play_invalid_sound 1)")
	CreateClientConVar("nn_barnacle_play_invalid_sound_sky", 1, true, false,"should an invalid sound play when trying to latch onto sky with nn_barnacle_ignore_sky enabled? (requires nn_barnacle_play_invalid_sound 1)")

	SWEP.WepSelectIcon = surface.GetTextureID( "hlof/sprites/barnacle_selecticon" )
	killicon.Add( "weapon_hl1s_barnacle", "hlof/sprites/barnacle_killicon", Color( 255, 255, 255, 255 ) )
	SWEP.BounceWeaponIcon = false
end

SWEP.Category			= "Half-Life: Opposing Force"
SWEP.PrintName			= "BARNACLE"
SWEP.Slot				= 3
SWEP.SlotPos			= 2
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false
SWEP.ViewModelFlip = false
SWEP.UseHands = true
SWEP.ViewModel = "models/hlof/v_bgrap.mdl"
SWEP.WorldModel = "models/hlof/w_bgrap.mdl"
SWEP.ViewModelFOV = 85
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true

SWEP.HoldType			= "pistol"

SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true
SWEP.AdminOnly          = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

local sndGrappleHit		= Sound("weapons/bgrapple_impact.wav")
local sndGrappleHitFlesh= Sound("barnacle/bcl_bite3.wav")
local sndGrappleShoot	= Sound("weapons/bgrapple_fire.wav")
local sndGrappleReel	= Sound("weapons/bgrapple_pull.wav")
local sndGrappleAbort	= Sound("weapons/bgrapple_release.wav")
local sndGrappleInvalid	= Sound("common/wpn_denyselect.wav")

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
surface.SetTexture( surface.GetTextureID( "hlof/sprites/shotgun_crosshair" ) )
surface.SetDrawColor( 255, 255, 255, 255 )
surface.DrawTexturedRect( x - 16, y - 16, 32, 32 )
end
end

function SWEP:Initialize()
	nextshottime = CurTime()
	self:SetHoldType(self.HoldType)
	self:SetWeaponHoldType(self.HoldType)
	self.zoomed = false
	self.initialhit = false
	self.Tr = nil

	self.Idle = 0
	self.IdleTimer = CurTime() + 1

	if CLIENT then

		-- Create a new table for every weapon instance
        self:SetWeaponHoldType( self.HoldType )

	end

end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)

	self.Idle = 0
	self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
	return true
end

function SWEP:Think()
	if (!self.Owner or self.Owner == NULL) then return end

	if ( self.Owner:KeyPressed( IN_ATTACK ) ) then
		self:StartAttack()
	elseif ( self.Owner:KeyDown( IN_ATTACK ) and inRange ) then
		self:UpdateAttack()
	elseif ( self.Owner:KeyReleased( IN_ATTACK ) and inRange ) then
		self:EndAttack( true, true )
	end

	if self.IdleTimer <= CurTime() then
		if SERVER then
			self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
		end
		self.Idle = 1
		self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
	end
end

function SWEP:DoTrace( endpos )
	local trace = {}
	trace.start = self.Owner:GetShootPos()
	trace.endpos = trace.start + (self.Owner:GetAimVector() * 32768) --14096 is length modifier.
	trace.mins = Vector(-2,-2,-2)
	trace.maxs = Vector(2,2,2)
	if(endpos) then trace.endpos = (endpos - self.Tr.HitNormal * 7) end
	trace.filter = { self.Owner, self.Weapon }

	self.Tr = nil
	self.Tr = util.TraceHull( trace )
end

function SWEP:StartAttack()
	-- Get begining and end poins of trace.
	local gunPos = self.Owner:GetShootPos() -- Start of distance trace.
	local disTrace = self.Owner:GetEyeTrace() -- Store all results of a trace in disTrace.
	local hitPos = disTrace.HitPos -- Stores Hit Position of disTrace.

	-- Calculate Distance
	-- Thanks to rgovostes for this code.
	local x = (gunPos.x - hitPos.x)^2;
	local y = (gunPos.y - hitPos.y)^2;
	local z = (gunPos.z - hitPos.z)^2;
	local distance = math.sqrt(x + y + z);

	-- Only latches if distance is less than distance CVAR, or CVAR negative
	local distanceCvar = GetConVarNumber("nn_barnacle_distance")
	inRange = false
	if distanceCvar < 0 or distance <= distanceCvar then
		inRange = true
	end

	if inRange then
		if (SERVER) then
			if (!self.Beam) then -- If the beam does not exist, draw the beam.
				-- grapple_beam
				self.Beam = ents.Create( "b_trace2" )
					self.Beam:SetPos( self.Owner:GetShootPos() )
				self.Beam:Spawn()
			end
			self.Beam:SetParent( self.Owner )
			self.Beam:SetOwner( self.Owner )
		end

		self:DoTrace()
		self.speed = GetConVarNumber("nn_barnacle_latch_speed") -- Rope latch speed. Was 3000.
		self.startTime = CurTime()
		self.endTime = CurTime() + self.speed
		self.dt = -1

		if (SERVER and self.Beam) then
			self.Beam:GetTable():SetEndPos( self.Tr.HitPos )
		end

		self:UpdateAttack()

		--[[if GetConVarNumber("nn_barnacle_ignore_sky") == 1 then
			if self.Tr != nil and self.Tr.HitSky then
				if GetConVarNumber("nn_barnacle_play_sounds") == 1 then
					self.Weapon:EmitSound( sndGrappleInvalid,70 )
				end
			else
				if GetConVarNumber("nn_barnacle_play_sounds") == 1 then
					self.Weapon:EmitSound( sndGrappleShoot,75 )
				end
			end
		else
			if GetConVarNumber("nn_barnacle_play_sounds") == 1 then
				self.Weapon:EmitSound( sndGrappleShoot,75 )
			end
		end]]

		if GetConVarNumber("nn_barnacle_ignore_sky") != 1 or !(self.Tr != nil and self.Tr.HitSky) then
			if GetConVarNumber("nn_barnacle_play_sounds") == 1 then
				self.Weapon:EmitSound( sndGrappleShoot,75 )
			end
		else
			if CLIENT then
				if GetConVarNumber("nn_barnacle_play_invalid_sound") == 1 and GetConVarNumber("nn_barnacle_play_invalid_sound_sky") == 1 then
					self.Weapon:EmitSound( sndGrappleInvalid,70 )
				end
			end
		end
	else
		--[[if GetConVarNumber("nn_barnacle_play_sounds") == 1 then
			self.Weapon:EmitSound( sndGrappleAbort,70 )
		end]]

		if CLIENT then
			if GetConVarNumber("nn_barnacle_play_invalid_sound") == 1 and GetConVarNumber("nn_barnacle_play_invalid_sound_dist") == 1 then
				self.Weapon:EmitSound( sndGrappleInvalid,70 )
			end
		end
	end
end

function SWEP:UpdateAttack()
	if self.Tr == nil then return false end
	if !endpos then endpos = self.Tr.HitPos end

	if GetConVarNumber("nn_barnacle_ignore_sky") == 1 then
		if self.Tr.HitSky then self:EndAttack( false, true ) return false end
	end

	if (SERVER and self.Beam) then
		self.Beam:GetTable():SetEndPos( endpos )
	end

	lastpos = endpos

	if IsValid(self.Tr.Entity) then
		endpos = self.Tr.Entity:NearestPoint(self.Tr.HitPos)
		if SERVER then
			self.Beam:GetTable():SetEndPos( endpos )
			if GetConVarNumber("nn_barnacle_damage_enable") == 1 then
				if self.dt == 0 then
					if timer.TimeLeft( "hurtent" .. self:EntIndex() ) == nil then
						if self.Tr.Entity:IsPlayer() then
							if !self.Tr.Entity:Alive() then
								self:DoTrace()
							end
						end

						if self.Tr.Entity:IsNPC() then
							if self.Tr.Entity:Health() < 0 then
								self:DoTrace()
							end
						end

						local dmgInfo = DamageInfo()
						dmgInfo:SetAttacker(self.Owner)
						dmgInfo:SetInflictor(self)
						dmgInfo:SetDamageType(DMG_SLASH)
						dmgInfo:SetDamage(math.random(GetConVarNumber("nn_barnacle_damage_min"),GetConVarNumber("nn_barnacle_damage_max")))
						dmgInfo:SetDamagePosition(self.Tr.HitPos)
						dmgInfo:SetDamageForce(self.Owner:GetAimVector()*-5000)
						self.Tr.Entity:TakeDamageInfo(dmgInfo)
						if GetConVarNumber("nn_barnacle_play_sounds") == 1 then
							if self.Tr.Entity:IsPlayer() or self.Tr.Entity:IsNPC() or self.Tr.Entity.Type == "nextbot" then
								self.Tr.Entity:EmitSound( sndGrappleHitFlesh,75 ,math.random(95,105) ,1 )
							end
						end
						if self.Tr.Entity:GetPhysicsObject() then
							local hitphys = self.Tr.Entity:GetPhysicsObject()
							if IsValid(hitphys) then

								if self.initialhit == false then
									hitphys:AddVelocity(self.Owner:GetAimVector()*50000/hitphys:GetMass())
								else
									hitphys:AddVelocity(self.Owner:GetAimVector()*-50000/hitphys:GetMass())
								end
								self.initialhit = true
							end
						end
						timer.Create( "hurtent" .. self:EntIndex(), 0.5, 1, function() end )
					end
				end
			end
		end
	end

	local vVel = (endpos - self.Owner:GetShootPos())
	local Distance = endpos:Distance(self.Owner:GetShootPos())
	local et = (self.startTime + (Distance/self.speed))

	if self.dt != 0 then
		self.dt = (et - CurTime()) / (et - self.startTime)
	end
	if self.dt < 0 then
		if GetConVarNumber("nn_barnacle_play_sounds") == 1 then
			--self.Weapon:EmitSound( sndGrappleHit )
			sound.Play(sndGrappleHit, self.Tr.HitPos)

			self.ReelIn = CreateSound(self.Owner, "weapons/bgrapple_pull.wav")
			self.ReelIn:Play()
		end

		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_DEPLOYED_1)

		self.Idle = 0
		self.IdleTimer = CurTime() + 9999

		self.dt = 0
	end

	if self.dt == 0 then
		zVel = self.Owner:GetVelocity().z
		vVel = vVel:GetNormalized()*(math.Clamp(Distance,0,GetConVarNumber("nn_barnacle_speed")))
		if SERVER then
			local gravity = GetConVarNumber("sv_Gravity")
			vVel:Add(Vector(0,0,(gravity/100)*1.5)) -- Player speed. DO NOT MESS WITH THIS VALUE!
			if zVel < 0 then
				vVel:Sub(Vector(0,0,zVel/10))
			end

			self.Owner:SetLocalVelocity(vVel)
		end
	end
	endpos = nil
end

function SWEP:EndAttack( shutdownsound, reload )
	if ( shutdownsound ) then
		if GetConVarNumber("nn_barnacle_play_sounds") == 1 then
			self.Weapon:EmitSound( sndGrappleAbort,70 )
		end
	end

	if self.ReelIn then
		self.ReelIn:Stop()
	end

	self.initialhit = false

	if ( reload ) then
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_DEPLOYED_2)

		self.Idle = 0
		self.IdleTimer = CurTime() + (self.Owner:GetViewModel():SequenceDuration() - 0.3)
	end

	if ( CLIENT ) then return end
	if ( !self.Beam ) then return end

	self.Beam:Remove()
	self.Beam = nil
end

function SWEP:Holster()
	self:EndAttack( false, false )
	return true
end

function SWEP:OnRemove()
	self:EndAttack( false, false )
	return true
end

function SWEP:OnDrop()
	self:Holster()
end

function SWEP:PrimaryAttack()
	if inRange then
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self.Owner:SetAnimation(PLAYER_ATTACK1)

		self.Idle = 0
		self.IdleTimer = CurTime() + 9999
	end
end

function SWEP:SecondaryAttack()
end