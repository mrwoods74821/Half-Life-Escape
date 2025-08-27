if SERVER then
	AddCSLuaFile()

	SWEP.AutoSwitchTo		= true
	SWEP.AutoSwitchFrom		= true
else
	SWEP.DrawAmmo			= true
	SWEP.PrintName			= "Vortigaunt Beam POV"
	SWEP.Author				= "Jvs"
	SWEP.DrawCrosshair		= true
	SWEP.ViewModelFOV		= 95

	SWEP.Contact		= "jvs_34@yahoo.it"
	SWEP.Purpose		= "Zap everything! Vortigaunt Style"
	SWEP.Instructions	= "Primary: Vortigaunt zap.\nSecondary: Melee."

	killicon.Add( "monster_alien_slave",	"effects/killicons/monster_alien_slave", Color( 255, 80, 0, 255 ))
	killicon.Add( "weapon_alienslave2",	"effects/killicons/monster_alien_slave", Color( 255, 80, 0, 255 ))

	local function VortBeamHitFlash()
		local alpha = 255
		hook.Add("HUDPaint", "RP_VortBeamHitFlash", function()
			alpha = Lerp(0.10, alpha, 0)
			surface.SetDrawColor(255,255,255,alpha)
			surface.DrawRect(0,0,ScrW(), ScrH())

			if math.Round(alpha) == 0 then
				hook.Remove("HUDPaint", "RP_VortBeamHitFlash")
			end
		end)
	end
	usermessage.Hook("VortBeamHitFlash", VortBeamHitFlash)
end

CreateConVar("vorthands_beamdamage", 25, bit.bor(FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE))
CreateConVar("vorthands_beamrange", 32768, bit.bor(FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE))
CreateConVar("vorthands_beamchargetime", 1.25, bit.bor(FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE))

SWEP.Category				= "Half-Life"
SWEP.UseHands				= false
SWEP.Slot					= 3
SWEP.SlotPos				= 5
SWEP.Weight					= 5
SWEP.Spawnable     			= true
SWEP.AdminSpawnable  		= true

SWEP.ViewModel 				= "models/weapons/v_xenhands.mdl"
SWEP.WorldModel 			= ""

SWEP.Range					= 2*100*12
SWEP.DamageForce			= 28000

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Ammo 			= "none"
SWEP.Primary.Automatic		= false

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Ammo 		= "none"
SWEP.Secondary.Automatic 	= true

function SWEP:Initialize()
	PrecacheParticleSystem( "vortigaunt_beam" );
	PrecacheParticleSystem( "vortigaunt_beam_charge" );
	PrecacheParticleSystem( "vortigaunt_charge_token_b" );
	PrecacheParticleSystem( "vortigaunt_charge_token_c" );
	PrecacheParticleSystem( "vortigaunt_charge_token" );

	self.Charging = false
	self.ChargeTime = CurTime()

	self:SetWeaponHoldType("fist")
	self:SetHoldType("fist")

	self.Idle = 0
	self.IdleTimer = CurTime() + 1

	if CLIENT then return end
	self:CreateSounds()
end

function SWEP:CreateSounds()
	if !self.ChargeSound then
		self.ChargeSound = CreateSound( self, "debris/zap4.wav" );
	end
end

function SWEP:DispatchEffect(EFFECTSTR)
	local pPlayer=self.Owner
	if !pPlayer then return end

	local vm = pPlayer:GetViewModel()
	local view

	if CLIENT then
		view = GetViewEntity()
		pPlayer = LocalPlayer()
	else
		view = pPlayer:GetViewEntity()
	end

	if !pPlayer:IsNPC() and view:IsPlayer() and view == pPlayer and CLIENT then
		ParticleEffectAttach( EFFECTSTR, PATTACH_POINT_FOLLOW, vm, 1 );
		ParticleEffectAttach( EFFECTSTR, PATTACH_POINT_FOLLOW, vm, 2 );
	else
		if pPlayer:LookupAttachment( "anim_attachment_rh") != 0 then
			ParticleEffectAttach( EFFECTSTR, PATTACH_POINT_FOLLOW, pPlayer, pPlayer:LookupAttachment( "anim_attachment_rh" ) );
		end
		if pPlayer:LookupAttachment( "anim_attachment_lh") != 0 then
			ParticleEffectAttach( EFFECTSTR, PATTACH_POINT_FOLLOW, pPlayer, pPlayer:LookupAttachment( "anim_attachment_lh" ) );
		end
	end
end

function SWEP:ShootEffect(EFFECTSTR,startpos,endpos)
	local pPlayer=self.Owner
	if !pPlayer then return end

	local vm = pPlayer:GetViewModel()
	local view

	if CLIENT then
		view = GetViewEntity()
		pPlayer = LocalPlayer()
	else
		view = pPlayer:GetViewEntity()
	end

	if !pPlayer:IsNPC() and view:IsPlayer() and view == pPlayer and CLIENT then
		--util.ParticleTracerEx( EFFECTSTR, self:GetAttachment( self:LookupAttachment( "Bip01_R_Forearm" ) ).Pos,endpos, true, pPlayer:GetViewModel():EntIndex(), pPlayer:GetViewModel():LookupAttachment( "muzzle" ) );
		util.ParticleTracerEx( EFFECTSTR, pPlayer:GetShootPos() + Vector(0,0,-60),endpos, true, vm:EntIndex(), 1 );
		util.ParticleTracerEx( EFFECTSTR, pPlayer:GetShootPos() + Vector(0,0,-60),endpos, true, vm:EntIndex(), 2 );
	else
		if pPlayer:LookupAttachment( "anim_attachment_rh") != 0 then
			util.ParticleTracerEx( EFFECTSTR, pPlayer:GetAttachment( pPlayer:LookupAttachment( "anim_attachment_rh" ) ).Pos,endpos, true,pPlayer:EntIndex(), pPlayer:LookupAttachment( "anim_attachment_rh" ) );
		else
			util.ParticleTracerEx( EFFECTSTR, pPlayer:GetShootPos(),endpos, true,pPlayer:EntIndex(), 0 );
		end

		if pPlayer:LookupAttachment( "anim_attachment_lh") != 0 then
			util.ParticleTracerEx( EFFECTSTR, pPlayer:GetAttachment( pPlayer:LookupAttachment( "anim_attachment_lh" ) ).Pos,endpos, true,pPlayer:EntIndex(), pPlayer:LookupAttachment( "anim_attachment_lh" ) );
		end
	end
end

function SWEP:ImpactEffect( traceHit )
	local data = EffectData();
	data:SetOrigin(traceHit.HitPos)
	data:SetNormal(traceHit.HitNormal)
	data:SetScale(20)
	util.Effect( "StunstickImpact", data );
	util.Decal("FadingScorch",traceHit.HitPos,traceHit.HitPos + traceHit.HitNormal*-3)

	if SERVER and traceHit.Entity and IsValid(traceHit.Entity) and string.find(traceHit.Entity:GetClass(),"ragdoll") then
		traceHit.Entity:Fire("StartRagdollBoogie");
		--[[
		local boog=ents.Create("env_ragdoll_boogie")
		boog:SetPos(traceHit.Entity:GetPos())
		boog:SetParent(traceHit.Entity)
		boog:Spawn()
		boog:SetParent(traceHit.Entity)
		]]
	end
end

function SWEP:Shoot(dmg,effect)
	local pPlayer=self.Owner
	if !pPlayer then return end
	pPlayer:ViewPunch(Angle(5,0,0))

	local trace = {}
		trace.start = self.Owner:GetShootPos()
		trace.endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * GetConVar("vorthands_beamrange"):GetFloat()
		trace.filter = self.Owner
		trace.mask = MASK_SHOT
	local traceres = util.TraceLine(trace)

	if !IsValid(traceres.Entity) then
		local trace2 = {}
			trace2.start = self.Owner:GetShootPos()
			trace2.endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * GetConVar("vorthands_beamrange"):GetFloat()
			trace2.filter = self.Owner
			trace2.mask = MASK_SHOT
			trace2.mins = Vector(-2,-2,-2)
			trace2.maxs = Vector(2,2,2)
		traceres = util.TraceHull(trace2)
	end

	self:ShootEffect(effect or "vortigaunt_beam",pPlayer:EyePos(),traceres.HitPos)

	if SERVER then
		if IsValid(traceres.Entity) then
			local heal = self.Owner:Health() + traceres.Entity:Health()/(traceres.HitGroup == HITGROUP_HEAD and 2 or 5)
			if traceres.Entity:IsPlayer() then
				self.Owner:SetHealth(heal)
				traceres.Entity:ViewPunch(Angle(-5,-5,-5))
				umsg.Start("VortBeamHitFlash", traceres.Entity)
				umsg.End()
			elseif traceres.Entity:IsNPC() then
				self.Owner:SetHealth(heal)
			end

			local DMG = DamageInfo()
			DMG:SetDamage(GetConVar("vorthands_beamdamage"):GetInt() + traceres.Entity:Health()/(traceres.HitGroup == HITGROUP_HEAD and 2 or 10))
			DMG:SetDamageType(DMG_SHOCK)
			DMG:SetAttacker(self.Owner)
			DMG:SetInflictor(self)
			DMG:SetDamagePosition(traceres.HitPos)
			DMG:SetDamageForce(pPlayer:GetAimVector()*self.DamageForce)

			SuppressHostEvents( NULL )
			traceres.Entity:TakeDamageInfo(DMG)
			SuppressHostEvents( self.Owner )
		end

		local rand = math.random(1,3)
		local rand2 = math.random(130,160)
		self.Owner:EmitSound("hassault/hw_shoot"..rand..".wav",75,rand2, 0.5)
		sound.Play("hassault/hw_shoot"..rand..".wav", traceres.HitPos, 75, rand2, 0.5)
	end
	self:ImpactEffect( traceres )
end

function SWEP:Holster()
	self:StopEveryThing()
	self.Idle = 0
	self.IdleTimer = CurTime()
	return true
end

function SWEP:OnDrop()
	self:Holster()
end

function SWEP:OnRemove()
	self:Holster()
end

function SWEP:StopEveryThing()
	self.Charging = false;

	if SERVER and self.ChargeSound then
		self.ChargeSound:Stop();
	end

	local pPlayer = self.LastOwner;

	if !IsValid(pPlayer) then return end
	if !IsValid(pPlayer:GetViewModel()) then return end

	if CLIENT then if pPlayer == LocalPlayer() then pPlayer:GetViewModel():StopParticles() end end
	pPlayer:StopParticles()

	self:SetNWBool("DoGlow",false)
end

function SWEP:Deploy()
	self:SendWeaponAnim( ACT_VM_DRAW )
	self:SetDeploySpeed( 1 )
	self.Idle = 0
	self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
	return true
end

function SWEP:Think()
	if self.Owner and IsValid(self.Owner) then self.LastOwner=self.Owner end
	if self.Charging and self.ChargeTime-0.25 < CurTime() and !self.attack then
		--self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)

		self:DispatchEffect("vortigaunt_charge_token")
		self.Owner:SetAnimation(PLAYER_ATTACK1)
		--[[timer.Simple(0.35,function() if !IsValid(self.Owner) or self.Owner:GetActiveWeapon()!=self or !IsValid(self) then return end
			self:SendWeaponAnim(ACT_VM_IDLE)
		end)]]
		self.attack=true;
	end

	if self.Charging and self.ChargeTime < CurTime() then
		if IsValid(self.Owner:GetViewModel()) then self.Owner:GetViewModel():StopParticles() end
		self.Owner:StopParticles()
		self:Shoot()
		self.Charging=false;

		local vm = self.Owner:GetViewModel()
		vm:SendViewModelMatchingSequence( vm:LookupSequence( "shoot" ) )

		self.Owner:SetAnimation( PLAYER_ATTACK1 )

		self.Idle = 0
		self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()

		self.attack = false
		self:SetWeaponHoldType("fist")
		self:SetHoldType("fist")
		if SERVER and self.ChargeSound then self.ChargeSound:Stop() end

		self:SetNextPrimaryFire(CurTime()+1)
		self:SetNextSecondaryFire(CurTime()+0.75)

		self:SetNWBool("DoGlow",false)
	end

	if self.Idle == 0 and self.IdleTimer <= CurTime() then
		if SERVER then
			local rand = math.Rand(0.4,1)
			local vm = self.Owner:GetViewModel()
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "idle"..math.random(1,3) ) )
			vm:SetPlaybackRate(rand)

			timer.Create( "idletmr"..self:EntIndex(), self.Owner:GetViewModel():SequenceDuration()/rand - 0.1, 1, function()
				if !IsValid(self) then return end
				if !IsValid(self.Owner) then return end
				if !IsValid(self.Owner:GetActiveWeapon()) then return end
				if self.Owner:GetActiveWeapon() != self then return end
				if self.Charging then return end
				if self.attack then return end
				if self.Owner:KeyDown(IN_ATTACK) then return end
				if self.Owner:KeyDown(IN_ATTACK2) then return end

				self.Idle = 0
				self.IdleTimer = CurTime()
			end)
		end
		self.Idle = 1
	end
end

function SWEP:PrimaryAttack()
	if self.Charging then return end
	self:SetNWBool("DoGlow",true)

	self:DispatchEffect("vortigaunt_charge_token_b")
	--self:DispatchEffect("vortigaunt_charge_token_c")
	self.ChargeTime = CurTime()+GetConVar("vorthands_beamchargetime"):GetFloat() or 1.25;
	self.attack = false;
	self.Charging = true
	self:SendWeaponAnim(ACT_VM_RELOAD)

	self:SetWeaponHoldType("magic")
	self:SetHoldType("magic")

	if SERVER then
		for i = 1, 20 do
			local entBeam = ents.Create("obj_aslavebeam")
			entBeam:SetPos(self.Owner:GetShootPos())
			entBeam:SetParent(self.Owner)
			entBeam:Spawn()
			entBeam:Activate()
			entBeam:SetAmplitude(5)
			entBeam:SetWidth(5)
			entBeam:SetUpdateRate(0.02)
			entBeam:SetTexture("sprites/portal_greenbeam")
			entBeam:SetBeamColor(math.random(150,250),255,math.random(50,150),100)
			entBeam:SetStart(self)
			entBeam:SetEnd(self.Owner:GetShootPos() +VectorRand() *100)
			entBeam:SetRandom(true)
			entBeam:SetDistance(150)
			entBeam:SetDelay(GetConVar("vorthands_beamchargetime"):GetFloat())
			entBeam:TurnOn()
			entBeam:Fire("kill","",GetConVar("vorthands_beamchargetime"):GetFloat())
			self:DeleteOnRemove(entBeam)
		end
	end

	--[[
	self:ShootEffect("vortigaunt_beam_charge",self.Owner:EyePos(),self.Owner:GetPos()+Vector(0,32,0))
	self:ShootEffect("vortigaunt_beam_charge",self.Owner:EyePos(),self.Owner:GetPos()+Vector(0,-32,0))
	self:ShootEffect("vortigaunt_beam_charge",self.Owner:EyePos(),self.Owner:GetPos()+Vector(32,0,0))
	self:ShootEffect("vortigaunt_beam_charge",self.Owner:EyePos(),self.Owner:GetPos()+Vector(-32,0,0))
	]]
	if SERVER and self.ChargeSound then
		self.ChargeSound:PlayEx( 100, 100 );
	end

	self:SetNextPrimaryFire(CurTime()+3)
	self:SetNextSecondaryFire(CurTime()+3)
end

function SWEP:SecondaryAttack()
	if self.Charging then return end

	local tr2 = util.TraceLine( {
	start = self.Owner:GetShootPos(),
	endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 82,
	filter = self.Owner,
	mask = MASK_SHOT_HULL,
	} )

	if !IsValid( tr2.Entity ) then
		tr2 = util.TraceHull( {
		start = self.Owner:GetShootPos(),
		endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 76,
		filter = self.Owner,
		mins = Vector( -8, -8, 0 ),
		maxs = Vector( 8, 8, 0 ),
		mask = MASK_SHOT_HULL,
		} )
	end

	if SERVER and IsValid( tr2.Entity ) then
		local dmginfo = DamageInfo()
		dmginfo:SetAttacker(self.Owner)
		dmginfo:SetInflictor(self)
		dmginfo:SetDamageType(DMG_SLASH)
		dmginfo:SetDamage(21)
		dmginfo:SetDamagePosition(self.Owner:GetShootPos())
		dmginfo:SetDamageForce( self.Owner:GetAimVector() * 10000 )

		SuppressHostEvents( NULL )
		tr2.Entity:TakeDamageInfo( dmginfo )
		SuppressHostEvents( self.Owner )
	end

	local vm = self.Owner:GetViewModel()

	if tr2.Hit then
		--[[if tr2.Entity:IsPlayer() or tr2.Entity:IsNPC() or tr2.Entity.Type == "nextbot" or tr2.Entity:GetClass() == "prop_ragdoll" then
			if SERVER then
				self.Owner:EmitSound( "zombie/claw_strike"..math.random(1,3)..".wav")
			end
		else]]
		if SERVER then
			self.Owner:EmitSound( "zombie/claw_strike"..math.random(1,3)..".wav")
		end

		if math.random() < 0.33 then
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "attack1" ) )
		elseif math.random() > 0.33 then
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "attack2" ) )
		else
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "attack3" ) )
		end
	else
		if SERVER then
			self.Owner:EmitSound("zombie/claw_miss"..math.random(1,2)..".wav")
		end

		if math.random() < 0.33 then
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "attack1miss" ) )
		elseif math.random() > 0.33 then
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "attack2miss" ) )
		else
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "attack3miss" ) )
		end
	end

	--self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
	if SERVER then
		self.Owner:EmitSound("zombie/claw_miss"..math.random(1,2)..".wav")
	end

	--self:SetWeaponHoldType("fist")
	--self:SetHoldType("fist")

	self:SetNextPrimaryFire(CurTime()+0.5)
	self:SetNextSecondaryFire(CurTime()+0.5)
	self.Owner:SetAnimation( PLAYER_ATTACK1 )
	self.Idle = 0
	self.IdleTimer = CurTime() + self.Owner:GetViewModel():SequenceDuration()
end

function SWEP:Reload()
	if timer.TimeLeft( "maxusedelay"..self:EntIndex() ) == nil then
		if SERVER then
			self.Owner:EmitSound("aslave/slv_word"..math.random(1,8)..".wav")
		end
		timer.Create( "maxusedelay"..self:EntIndex(), 1, 1, function() end )
	end
end

function SWEP:OnDrop()
	self:Remove()
end