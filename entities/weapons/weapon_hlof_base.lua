--this is the hl1_base i change the name for conpatibility

function SWEP:IsBSPModel(ent)
	return ent:GetSolid() == SOLID_BSP or ent:GetMoveType() == MOVETYPE_PUSH --or walk?
end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "iPlayEmptySound")
	self:NetworkVar("Bool", 1, "InZoom")
	self:NetworkVar("Bool", 2, "BlockAutoReload")
	self:NetworkVar("Float", 0, "WeaponIdleTime")
	self:NetworkVar("Float", 1, "ReloadTime")
	self:NetworkVar("Float", 10, "UnloadTime")
	self:NetworkVar("Int", 0, "InAttack")
	self:SpecialDT()
end

function SWEP:SpecialDT()
end

function SWEP:CreatePhysics()
	local mins, maxs = self:GetModelBounds()
	self:PhysicsInitBox(mins - Vector(0,0,1), maxs)
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetMaterial("weapon")
		phys:SetMass(20)
		phys:Wake()
	end

	--[[self:SetMoveType(MOVETYPE_FLYGRAVITY)
	self:SetSolid(SOLID_NONE)
	self:SetTrigger(true)
	self:UseTriggerBounds(true, 24)]]--
end

function SWEP:ItemShouldRespawn()
	return self:CreatedByMap() and (self:IsMultiplayerRules() or (!game.SinglePlayer() and GAMEMODE.Cooperative)) or self.rRespawnable
end

function SWEP:CreatedFromBreakable()
	local owner = self:GetOwner()
	return IsValid(owner) and (owner:GetClass() == "func_breakable" or owner:GetClass() == "func_pushable" or owner:GetClass() == "func_physbox")
end

function SWEP:CreatedFromHL1NPC()
	local owner = self:GetOwner()
	return IsValid(owner) and owner:IsNPC() and !IsValid(owner:GetActiveWeapon())
end

function SWEP:Initialize()
	-- do you know how it feels when people complain that your addon doesn't work and you have no fucking idea why?
	-- then ACCIDENTALLY you find out that the reason is some very popular addon
	-- its shitty code completely breaks these and even official HLS weapons and items, so i have to do this
	-- and i don't give a fuck if it breaks something else, i had enough unsubs and dislikes from ppl who thought my addon was always broken
	hook.Remove("PlayerCanPickupWeapon", "VManip_PickupPCPW")
	hook.Remove("PlayerCanPickupItem", "VManip_PickupPCPI")

	local owner = self:GetOwner()
	if !owner or !IsValid(owner) or self:CreatedFromBreakable() then
		if self.EntModel then
			self.WorldModel = self.EntModel
			self:SetModel(self.WorldModel)
		end
		if SERVER then
			self:PhysicsDestroy()
			self:SetMoveType(MOVETYPE_FLYGRAVITY)
			self:SetMoveCollide(MOVECOLLIDE_FLY_BOUNCE)
			self:SetTrigger(true)
			--self:SetCollisionBounds(Vector(-16, -16, 0), Vector(16, 16, 16))
			self:SetCollisionBounds(Vector(-2, -2, 0), Vector(2, 2, 16))
			self:UseTriggerBounds(true, 24)
			local tr = util.QuickTrace(self:GetPos(), Vector(0,0,1), self)
			self:SetPos(tr.HitPos)
			if self:ItemShouldRespawn() then
				self:SetSolid(SOLID_BSP)
				self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
				self.rClassName = self:GetClass()
				self.rSpawnPos = self:GetPos()
				self.rSpawnAng = self:GetAngles()
				self.rRespawnable = true
			end
		end
	end

	if self:CreatedFromHL1NPC() then
		self:SetModelScale(1.25)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:AddVelocity(owner:GetForward() * math.Rand(10, 100) + owner:GetUp() * math.Rand(20, 150))
			--phys:SetVelocity(Vector(math.Rand(-100, 100), math.Rand(-100, 100), math.Rand(200, 300)))
			--phys:AddAngleVelocity(Vector(0, math.Rand(200, 400), 0))
		end
	end

	self:SetHoldType(self.HoldType)
	self:SpecialInit()
	self:ApplyViewModel()
end

function SWEP:ApplyViewModel()
	if GetGlobalBool("hl1_sv_cmodels", true) then
		if self.CModel and self.ViewModel != self.CModel then
			self.ViewModel = self.CModel
		end
		if self.CModelSatchel and self.CModelRadio then
			self.ModelSatchelView = self.CModelSatchel
			self.ModelRadioView = self.CModelRadio
			if self.ViewModel == self.VModelSatchel then
				self.ViewModel = self.CModelSatchel
			end
			if self.ViewModel == self.VModelRadio then
				self.ViewModel = self.CModelRadio
			end
		end
		self.UseHands = true
	else
		if self.VModel and self.ViewModel != self.VModel then
			self.ViewModel = self.VModel
		end
		if self.VModelSatchel and self.VModelRadio then
			self.ModelSatchelView = self.VModelSatchel
			self.ModelRadioView = self.VModelRadio
			if self.ViewModel == self.CModelSatchel then
				self.ViewModel = self.VModelSatchel
			end
			if self.ViewModel == self.CModelRadio then
				self.ViewModel = self.VModelRadio
			end
		end
		self.UseHands = false
	end
end

function SWEP:SetPlayerWorldModel()
	if self.PlayerModel and self.WorldModel != self.PlayerModel then
		self.WorldModel = self.PlayerModel
	end
end

function SWEP:EquipSpecial(client)
end

function SWEP:Equip(client)
	if IsValid(self.Owner) and self.Owner:IsPlayer() then
		self:CallOnClient("SetPlayerWorldModel")
	end

	self:EquipSpecial(client)

	local ammotypeP = self:GetPrimaryAmmoType()
	local ammotypeS = self:GetSecondaryAmmoType()
	if IsValid(client) and client:IsPlayer() then
		if self.DroppedAmmo then
			client:SetAmmo(client:GetAmmoCount(ammotypeP) - self.Primary.DefaultClip + self.DroppedAmmo, ammotypeP)
		end
	end

	if CLIENT or !self.rClassName or !self.rRespawnable or !self.rSpawnPos then return end
	self.rRespawnable = false
	local class = self.rClassName
	local pos = self.rSpawnPos
	local ang = self.rSpawnAng
	local respTime = self.RespawnTime or GAMEMODE.WeaponRespawnTime or cvars.Number("hl1_sv_itemrespawntime", 23)
	timer.Simple(respTime, function()
		if !class then return end
		local resp = ents.Create(class)
		if IsValid(resp) then
			resp:SetPos(pos)
			resp:SetAngles(ang)
			resp.rRespawnable = true
			resp:Spawn()
			sound.Play("items/suitchargeok1.wav", pos, 80, 150)
		end
	end)
end

function SWEP:EquipAmmo(client)
	self:Equip(client)
	client:EmitSound(self.AmmoPickupSound, 75, 100, 1, CHAN_ITEM)
end

function SWEP:SpecialInit()
end

function SWEP:Deploy()
	--self:ApplyViewModel()
	if IsValid(self.Owner) and self.Owner:IsPlayer() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			if vm:GetModel() != self.ViewModel then
				vm:SetModel(self.ViewModel)
			end
		end
	end

	self:SendWeaponAnim(ACT_VM_DRAW)
	if self:GetNextPrimaryFire() - CurTime() < 0.5 then
		self:SetNextAttack(CurTime() + 0.5)
	end
	self:SetWeaponIdleTime(CurTime() + 1)
	self:SpecialDeploy()
	self:SetPlayerWorldModel()
	if CLIENT and self.MagBone and self:GetBlockAutoReload() then
		self:HideMagBone(true)
	end
	return true
end

function SWEP:SpecialDeploy()
end

function SWEP:Holster(wep)
	if CLIENT and IsValid(self.Owner) and self.Owner != LocalPlayer() then return end

	if self == wep or !self:CanHolster() then
		return
	end
	self:SetReloadTime(0)
	self:SpecialHolster()
	if !self.NoOnRemoveCall then self:OnRemove() end
	return true
end

function SWEP:OnRemove()
	if CLIENT and self.MagBone then
		self:ResetBones()
	end
end

function SWEP:SpecialHolster()
end

function SWEP:ResetBones()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsPlayer() then
		local vm = owner:GetViewModel()
		if IsValid(vm) then
			for b = 0, vm:GetBoneCount() do
				vm:ManipulateBoneScale(b, Vector(1, 1, 1))
			end
		end
	end
end

function SWEP:SetNextAttack(t)
	self:SetNextPrimaryFire(t)
	self:SetNextSecondaryFire(t)
end

function SWEP:IsMultiplayerRules()
	return (!game.SinglePlayer() or cvars.Bool("hl1_sv_mprules")) and !(GAMEMODE.Cooperative and !cvars.Bool("hl1_sv_mprules"))
end

function SWEP:PlayEmptySound()
	if self:GetiPlayEmptySound() then
		self:EmitSound(self.DrySound, 75, 100)
		self:SetiPlayEmptySound(false)
	end
end

function SWEP:ResetEmptySound()
	if self:GetiPlayEmptySound() or self.Owner:KeyDown(IN_ATTACK) or self.Owner:KeyDown(IN_ATTACK2) then return end
	self:SetiPlayEmptySound(true)
end

function SWEP:rgAmmo()
	if !IsValid(self.Owner) then return -1 end
	if self.Owner:IsNPC() then
		return 99
	else
		return self:Ammo1()
	end
end

function SWEP:HEV_NoAmmo()
	gamemode.Call("HEV_NoAmmo", self, self.Owner)
end

function SWEP:TakeClipPrimary(num)
	num = num or 1

	if self.Owner:IsNPC() then
		if self.Primary.ClipSize > -1 then
			self:TakePrimaryAmmo(num)
		end
		return
	end

	if self.Primary.ClipSize > -1 then
			self:TakePrimaryAmmo(num)
	else
			self:TakePrimaryAmmo(num)
	end
end

function SWEP:TakeClipSecondary(num)
	num = num or 1
	self:TakeSecondaryAmmo(num)
end

function SWEP:CanDeploy()
	return true
end

function SWEP:CanHolster()
	return true
end

function SWEP:GetNextBestWeapon(pPlayer, pCurrentWeapon)
	if SERVER and !game.SinglePlayer() then return end

	local iBestWeight = -1
	local pBest = NULL

	if !pCurrentWeapon:CanHolster() then
		// can't put this gun away right now, so can't switch.
		return false
	end

	for _, pCheck in ipairs(pPlayer:GetWeapons()) do
		if IsValid(pCheck) and pCheck:IsScripted() and pCheck.IsHL1Base then
			if pCheck.Weight > -1 and pCheck.Weight == pCurrentWeapon.Weight and pCheck != pCurrentWeapon then
				// this weapon is from the same category.
				if pCheck:CanDeploy() then
					if self:SwitchWeapon(pCheck, pPlayer) then
						return true
					end
				end
			elseif pCheck.Weight > iBestWeight and pCheck != pCurrentWeapon then // don't reselect the weapon we're trying to get rid of
				if pCheck:CanDeploy() then
					// if this weapon is useable, flag it as the best
					iBestWeight = pCheck.Weight
					pBest = pCheck
				end
			end
		end
	end

	if !IsValid(pBest) then
		return false
	end

	self:SwitchWeapon(pBest, pPlayer)

	return true
end

function SWEP:SwitchWeapon(wep, client)
	client = client or self.Owner
	if game.SinglePlayer() then
		client:SelectWeapon(wep:GetClass())
	elseif CLIENT and IsFirstTimePredicted() then
		input.SelectWeapon(wep)
	end
end

function SWEP:RetireWeapon()
	if self:IsMultiplayerRules() then
		self:GetNextBestWeapon(self.Owner, self)
	end
end

function SWEP:SetPlayerAnimation(anim)
	if self.Owner:IsNPC() then return end
	if SERVER then
		net.Start("HL1tpAnim")
		net.WriteEntity(self.Owner)
		net.WriteInt(anim, 12)
		net.Broadcast()
	end
end

function SWEP:FireAnimationEvent(pos, ang, event, options)
	if event == 5001 then return true end
end

function SWEP:TraceFilter() -- used for crowbar, gauss, egon, snark traces
	return hl1_coop_sv_friendlyfire and !hl1_coop_sv_friendlyfire:GetBool() and player.GetAll() or self.Owner
end

function SWEP:CanPrimaryAttack()
	if self.Owner:IsNPC() and self:GetNextPrimaryFire() > CurTime() then return false end
	if self:GetReloadTime() >= CurTime() then return false end
	return true
end

function SWEP:PrimaryAttack()
	if !self:CanPrimaryAttack() then return end

	if self.Owner:IsNPC() then
		self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
		self:WeaponSound()
		self:HL1MuzzleFlash()
		self:ShootBullet(self.Primary.Damage, self.Primary.NumShots, self.Primary.Cone)
		self:TakePrimaryAmmo(1)
		return
	end

	if self.Owner:WaterLevel() == 3 then
		self:PlayEmptySound()
		self:SetNextPrimaryFire(CurTime() + 0.15)
		return
	end

	if self:Clip1() <= 0 then
		self:EmitSound(self.DrySound, 75)
		self:SetNextPrimaryFire(CurTime() + 0.15)
		return
	end

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:ShootBullet(cvars.Number(self.Primary.DamageCVar, self.Primary.Damage), self.Primary.NumShots, self.Primary.Cone)
	self:WeaponSound()
	self:TakeClipPrimary()
	self:HL1MuzzleFlash()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:SendRecoil()
	if self:Clip1() <= 0 and self:rgAmmo() <= 0 then
		self:HEV_NoAmmo()
	end
	self:SetWeaponIdleTime(CurTime() + math.Rand(10, 15))
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
	if self:rgAmmo() <= 0 then
		return
	end
	self:DefReload()
end

function SWEP:DefReload(anim, fDelay)
	anim = anim or ACT_VM_RELOAD
	fDelay = fDelay or self.ReloadTime
	if self.Owner:IsNPC() then
		self:DefaultReload(ACT_VM_RELOAD)
		self:SetClip1(self:Clip1() + self.Primary.ClipSize)
		return
	end
	if self:GetReloadTime() >= CurTime() or self:rgAmmo() <= 0 or self:Clip1() >= self.Primary.ClipSize then return end
	if self.Owner.HL1ReloadSpeed then fDelay = fDelay / self.Owner.HL1ReloadSpeed end
	self:SetReloadTime(CurTime() + fDelay)
	self:SendWeaponAnim(anim)
	if self.Owner.HL1ReloadSpeed then self.Owner:GetViewModel():SetPlaybackRate(1 * self.Owner.HL1ReloadSpeed) end
	if self.TPReloadAnim then
		self:SetPlayerAnimation(self.TPReloadAnim)
	else
		self.Owner:SetAnimation(PLAYER_RELOAD)
	end
	self:EmitSound(self.ReloadSound)
	self:SetWeaponIdleTime(CurTime() + 3)
	self:SetBlockAutoReload(false)
	return true
end

function SWEP:ReloadPreEnd()
end

function SWEP:ReloadEnd()
end

function SWEP:Unload()
	if self.UnloadTime and self:Clip1() > 0 then
		self:SetBlockAutoReload(true)
		self:SetWeaponIdleTime(0)
		self:SendWeaponAnim(ACT_VM_RELOAD)
		self.Owner:GetViewModel():SetPlaybackRate(self.UnloadAnimSpeed)
		self:SetNextAttack(CurTime() + self.UnloadTime)
		self:SetUnloadTime(CurTime() + self.UnloadTime)
	end
end

function SWEP:WeaponSound(snd, lvl, pitch)
	snd = snd or self.Primary.Sound or self.PrimarySounds[math.random(1, #self.PrimarySounds)]
	lvl = lvl or 100
	pitch = pitch or 100
	self:EmitSound(snd, lvl, pitch, 1)
	if lvl >= 100 and IsValid(self.Owner) and self.Owner:IsPlayer() then
		self:InsertSound(1, self.Owner:GetShootPos(), 600, 3)
	end
end

function SWEP:DoRicochetSound(pos)
	if (!game.SinglePlayer() and CLIENT and IsFirstTimePredicted()) or game.SinglePlayer() then
		sound.Play(self.RicochetSounds[math.random(1, 5)], pos, 80)
	end
end

function SWEP:ShootBullet(damage, num_bullets, aimcone)
	aimcone = isvector(aimcone) and aimcone or Vector(aimcone, aimcone, 0)
	local punchangle = self.Owner.punchangle or Angle()
	local ang = self.Owner:EyeAngles() + punchangle
	local dir = self.Owner:IsPlayer() and ang:Forward() or self.Owner:GetAimVector()
	if self.CrouchAccuracyMul and self.Owner:OnGround() and self.Owner:Crouching() then
		aimcone = aimcone * self.CrouchAccuracyMul
	end

	local bullet = {}
	bullet.Num 		= num_bullets
	bullet.Src 		= self.Owner:GetShootPos()
	bullet.Dir 		= dir
	bullet.Spread 	= aimcone
	bullet.Tracer	= 3
	bullet.Force	= 4
	bullet.Damage	= damage
	bullet.AmmoType = "Pistol"
	-- bullet.Callback = self.BulletCallback

	self.Owner:FireBullets(bullet)
end

function SWEP:BulletCallback(tr, dmginfo)
end

function SWEP:SendRecoil(angle)
	if !self.GoldSrcRecoil or self.Owner:IsNPC() then return end
	local recoilRand = util.SharedRandom("HL1RecoilRand", self.Primary.RecoilRandom[1], self.Primary.RecoilRandom[2])
	if angle == 1 then
		recoilRand = util.SharedRandom("HL1RecoilRand", self.Secondary.RecoilRandom[1], self.Secondary.RecoilRandom[2])
		angle = Angle(self.Secondary.Recoil + recoilRand, 0, 0)
	end
	angle = angle or Angle(self.Primary.Recoil + recoilRand, 0, 0)
	if self.CrouchAccuracyMul and self.Owner:OnGround() and self.Owner:Crouching() then
		angle = angle * self.CrouchAccuracyMul
	end
	if game.SinglePlayer() and SERVER then
		net.Start("HL1punchangle")
		net.WriteEntity(self.Owner)
		net.WriteAngle(angle)
		net.Send(self.Owner)
	end
	if CLIENT then
		if IsFirstTimePredicted() then
			self.Owner.punchangle = angle
		end
	else
		self.Owner.punchangle = angle
	end
end

local shellType = {
	[1] = "ShotgunShellEject",
	[2] = "RifleShellEject",
	[3] = "HL1ShellEject"
}
function SWEP:EjectShell(ent, iType, flip, pos)
	iType = shellType[iType] or "ShellEject"

	if !IsFirstTimePredicted() then return end

	local angShellAngles = ent:EyeAngles()
	if SERVER or CLIENT and ent:ShouldDrawLocalPlayer() then
		angShellAngles = self:GetAngles()
	end

	local vecForward, vecRight, vecUp = angShellAngles:Forward(), angShellAngles:Right(), angShellAngles:Up()
	if flip then angShellAngles:RotateAroundAxis(vecRight, 180) end
	angShellAngles:RotateAroundAxis(vecUp, -60)

	local vecShellPosition = ent:GetShootPos()

	if pos then
		vecShellPosition = vecShellPosition + vecForward * pos[1]
		vecShellPosition = vecShellPosition + vecRight * pos[2]
		vecShellPosition = vecShellPosition + vecUp * pos[3]
	else
		if iType == "ShellEject" then
			vecShellPosition = vecShellPosition + vecRight * 4
			vecShellPosition = vecShellPosition + vecUp * -12
			vecShellPosition = vecShellPosition + vecForward * 20
		else
			vecShellPosition = vecShellPosition + vecRight * 6
			vecShellPosition = vecShellPosition + vecUp * -12
			vecShellPosition = vecShellPosition + vecForward * 32
		end
	end

	local tr = util.TraceHull({
		start = ent:GetShootPos(),
		endpos = vecShellPosition,
		filter = ent,
		mins = Vector(-1, -1, -1),
		maxs = Vector(1, 1, 1),
	})

	local vecShellVelocity = ent:GetAbsVelocity()
	vecShellVelocity = vecShellVelocity + vecRight * math.Rand( 50, 70 );
	vecShellVelocity = vecShellVelocity + vecUp * math.Rand( 100, 150 );
	vecShellVelocity = vecShellVelocity + vecForward * 25;

	angShellAngles.x = 0;
	angShellAngles.z = 0;

	local data = EffectData()
	data:SetStart(vecShellVelocity)
	data:SetOrigin(tr.HitPos)
	data:SetAngles(angShellAngles)
	util.Effect(iType, data)
end

function SWEP:HL1MuzzleFlash(att, scale)
	att = att or 1
	scale = scale or self.MuzzleScale

	self.Owner:MuzzleFlash()
	if !IsFirstTimePredicted() or !IsValid(self.Owner) or self.Owner:WaterLevel() >= 3 then return end
	local fx = EffectData()
	fx:SetEntity(self)
	fx:SetOrigin(self.Owner:GetShootPos())
	fx:SetNormal(self.Owner:GetAimVector())
	fx:SetStart(self.MuzzlePos)
	fx:SetAttachment(att)
	fx:SetScale(scale)
	util.Effect(self.MuzzleEffect, fx)
	if self.MuzzleSmoke then
		util.Effect("hl1_mflash_smoke", fx)
	end
end

function SWEP:Think()
	if game.SinglePlayer() and CLIENT then return end

	if SERVER then
		local PMpunchangle = self.Owner.punchangle
		if PMpunchangle and PMpunchangle != Angle() then
			HL1_DropPunchAngle(FrameTime(), PMpunchangle)
		end
	end

	self:SpecialThink()

	local reload = self:GetReloadTime()
	if reload > 0 then
		if CLIENT and self.MagTime and reload - CurTime() < self.MagTime then
			self:HideMagBone(false)
		end
		if reload <= CurTime() then
			self:SetReloadTime(0)
			self:ReloadPreEnd()
			local clip = self:Clip1()
			self:SetClip1(math.min((self:Ammo1() + clip), self.Primary.ClipSize))
			self.Owner:RemoveAmmo(self.Primary.ClipSize - clip, self.Primary.Ammo)

			self:ReloadEnd()
		else
			return
		end
	end

	if self.AutoReload and !self:GetBlockAutoReload() and IsValid(self.Owner) and self.Owner:Alive() and self:Clip1() <= 0 and self:rgAmmo() > 0 and self:GetNextPrimaryFire() <= CurTime() and self.Primary.ClipSize > 0 then
		self:Reload()
	end

	local unload = self:GetUnloadTime()
	if unload > 0 and unload <= CurTime() then
		self:SetBlockAutoReload(true)
		local clip = self:Clip1()
		self:SetClip1(0)
		if SERVER then self.Owner:GiveAmmo(clip, self.Primary.Ammo, true) end
		self:SetUnloadTime(0)
		self:WeaponIdle(true)
		if CLIENT then
			self:HideMagBone(true)
		end
	end

	local idle = self:GetWeaponIdleTime()
	if idle > 0 and idle <= CurTime() then
		self:WeaponIdle()
	end
end

function SWEP:SpecialThink()
end

function SWEP:WeaponIdle()
end

function SWEP:InsertSound(sndtype, pos, volume, duration)
	if CLIENT then return end
	sndtype = sndtype or 1
	pos = pos or self.Owner:GetShootPos()
	volume = volume or 600
	duration = duration or 3

	if !IsValid(self.aiSoundEnt) then
		self.aiSoundEnt = ents.Create("ai_sound")
		local ent = self.aiSoundEnt
		ent:SetPos(pos)
		ent:Spawn()
		ent:SetKeyValue("soundtype", sndtype)
		ent:SetKeyValue("volume", volume)
		ent:SetKeyValue("duration", duration)
		ent:Activate()
		SafeRemoveEntityDelayed(ent, duration)
	end
	if IsValid(self.aiSoundEnt) then
		self.aiSoundEnt:SetPos(pos)
		self.aiSoundEnt:Fire("EmitAISound")
	end
end

if CLIENT then

local cvar_chair = CreateClientConVar("hl1_cl_crosshair", 1, true, false, "Draw crosshair")
local cvar_chair_scale = CreateClientConVar("hl1_cl_crosshair_scale", 1, true, false, "Crosshair scale")
local cvar_chair_col
if GSRCHUD then
	cvar_chair_col = CreateClientConVar("hl1_cl_crosshair_gsrchud", 1, true, false, "Use GSRCHUD theme color for crosshair")
end
local cvar_fixchrome = CreateClientConVar("hl1_cl_fixchrome", 1, true, false, "Fix chrome envmap lighting")
local cvar_hl2bob = 0
local cvar_vmfov = CreateClientConVar("hl1_cl_viewmodelfov", 90, true, false, "Viewmodel FOV for HL weapons")

function SWEP:AdjustMouseSensitivity()
	if self:GetInZoom() then
		return self.Owner:GetFOV() / 80
	end
end

function SWEP:DrawEntityModel()
	self:DrawModel()
	if self.WorldModelSequence and self.WorldModelSequence > 0 then
		self:FrameAdvance()
		self:ResetSequence(self.WorldModelSequence)
	end
end

function SWEP:DrawPlayerModel()
	self:DrawModel()
end

function SWEP:DrawWorldModel()
	if !IsValid(self.Owner) or self:CreatedFromBreakable() then
		if self.EntModel then
			self:SetModel(self.WorldModel)
		end
		self:DrawEntityModel()
		return
	elseif self.PlayerModel and self.WorldModel != self.PlayerModel then
		self.WorldModel = self.PlayerModel
	end
	self:DrawPlayerModel()
end

local cvar_bob = CreateClientConVar("hl1_cl_bob", 0.01, true, false)
local cvar_bobcycle = CreateClientConVar("hl1_cl_bobcycle", 0.8, true, false)
local cvar_bobup = CreateClientConVar("hl1_cl_bobup", 0.5, true, false)
local cvar_rollangle = CreateClientConVar("hl1_cl_rollangle", 2, true, false)
local cvar_rollspeed = CreateClientConVar("hl1_cl_rollspeed", 200, true, false)
local cvar_viewbob = CreateClientConVar("hl1_cl_viewbob", 1, true, false)
local cvar_bob_won = CreateClientConVar("hl1_cl_bob_won", 0, true, false)

function SWEP:CalcBob()
	local cl_bob = cvar_bob:GetFloat()
	local cl_bobcycle = math.max(cvar_bobcycle:GetFloat(), 0.1)
	local cl_bobup = cvar_bobup:GetFloat()

	local client = LocalPlayer()

	if client:ShouldDrawLocalPlayer() or client:GetMoveType() == MOVETYPE_NOCLIP then return 0 end

	local cltime = CurTime()
	local cycle = cltime - math.floor(cltime/cl_bobcycle)*cl_bobcycle
	cycle = cycle / cl_bobcycle
	if (cycle < cl_bobup) then
		cycle = math.pi * cycle / cl_bobup
	else
		cycle = math.pi + math.pi*(cycle-cl_bobup)/(1.0 - cl_bobup)
	end

	local velocity = client:GetVelocity()

	local bob = math.sqrt(velocity[1]*velocity[1] + velocity[2]*velocity[2]) * cl_bob
	bob = bob*0.3 + bob*0.7*math.sin(cycle)
	if (bob > 4) then
		bob = 4
	elseif (bob < -7) then
		bob = -7
	end

	return bob
end

local bob = 0
local lasttime = CurTime()
local bobtime = 0

function SWEP:CalcBobWON()
	local cl_bob = cvar_bob:GetFloat()
	local cl_bobcycle = math.max(cvar_bobcycle:GetFloat(), 0.1)
	local cl_bobup = cvar_bobup:GetFloat()

	if (!LocalPlayer():OnGround() or CurTime() == lasttime) then
		return bob
	end

	lasttime = CurTime()

	local FT = FrameTime()
	if !game.SinglePlayer() then
		if IsFirstTimePredicted() then
			bobtime = bobtime + FT
		end
	else
		bobtime = bobtime + FT
	end
	local cycle = bobtime - math.floor(bobtime / cl_bobcycle) * cl_bobcycle
	cycle = cycle / cl_bobcycle

	if (cycle < cl_bobup) then
		cycle = math.pi * cycle / cl_bobup
	else
		cycle = math.pi + math.pi*(cycle-cl_bobup)/(1.0 - cl_bobup)
	end

	local vel = LocalPlayer():GetVelocity()
	bob = math.sqrt(vel[1]*vel[1] + vel[2]*vel[2]) * cl_bob
	bob = bob*0.3 + bob*0.7*math.sin(cycle)
	bob = math.Clamp(bob, -7, 4)

	return bob
end

function SWEP:CalcRoll(client)
	if client:GetMoveType() == MOVETYPE_NOCLIP then return 0 end

	local sign

	local cl_rollangle = cvar_rollangle:GetFloat()
	local cl_rollspeed = cvar_rollspeed:GetFloat()

	local side = client:GetVelocity():Dot(client:EyeAngles():Right())
	if side < 0 then
		sign = -1
	else
		sign = 1
	end
	side = math.abs(side)

	local value = cl_rollangle

	if (side < cl_rollspeed) then
		side = side * value / cl_rollspeed
	else
		side = value
	end

	return side * sign
end

function SWEP:CalcView(client, pos, ang, fov)
	local punchangle = client.punchangle
	if punchangle then
		HL1_VectorAdd(ang, punchangle, ang)
		HL1_DropPunchAngle(FrameTime(), punchangle)
	end

	if cvar_hl2bob and client:IsValid() and client:Alive() and !client:InVehicle() and !client:ShouldDrawLocalPlayer() then
	end

	return pos, ang
end

function SWEP:CalcViewModelView(vm, oldPos, oldAng, pos, ang)
	if cvar_hl2bob then
		if self.HideWhenEmpty and self:rgAmmo() <= 0 then
			pos = self:ViewModelHide(pos, ang, vm)
		end
		return pos, ang
	end

	local bob = self:CalcBob()
	--[[if cvar_bob_won:GetBool() then
		bob = self:CalcBobWON()
	else
		bob = self:CalcBob()
	end]]

	if self.ViewModelOffset then
		oldPos = oldPos + oldAng:Forward() * self.ViewModelOffset.PosForward + oldAng:Right() * self.ViewModelOffset.PosRight + oldAng:Up() * self.ViewModelOffset.PosUp
		oldAng:RotateAroundAxis(oldAng:Forward(), self.ViewModelOffset.AngForward)
		oldAng:RotateAroundAxis(oldAng:Right(), self.ViewModelOffset.AngRight)
		oldAng:RotateAroundAxis(oldAng:Up(), self.ViewModelOffset.AngUp)
	end

	oldPos = oldPos + oldAng:Forward() * bob * .4 - Vector(0, 0, 1)
	if cvar_viewbob:GetBool() then
		oldPos[3] = oldPos[3] + bob
	end

	if cvar_bob_won:GetBool() then
		oldAng.y = oldAng.y - bob * 0.5
		oldAng.r = oldAng.r - bob * 1
		oldAng.p = oldAng.p + bob * 0.3
	end

	if self.HideWhenEmpty and self:rgAmmo() <= 0 then -- hide when no ammo left
		oldPos = self:ViewModelHide(oldPos, oldAng, vm)
	end

	self:SetViewModelFOV(cvar_vmfov:GetInt())

	return self:GetViewModelPosition(oldPos, oldAng)
end

function SWEP:GetViewModelPosition(pos, ang)
	return pos, ang
end

function SWEP:ViewModelHide(pos, ang)
	return pos - ang:Forward() * 40
end

function SWEP:SetViewModelFOV(fov)
	fov = fov or cvar_vmfov:GetInt() or 90
	if self.ViewModelFOVSpecial then
		local fov_new = 90 - self.ViewModelFOVSpecial
		self.ViewModelFOV = fov - fov_new
	else
		self.ViewModelFOV = fov
	end
end

function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
	surface.SetDrawColor(255, 240, 0, alpha)
	surface.SetTexture(self.WepSelectIcon)

	tall = tall * .75
	y = y + ScrH() / 55

	surface.DrawTexturedRect(x, y, wide, tall)
end

local crosshairs = surface.GetTextureID("hl1/sprites/crosshairs")
--[[function SWEP:DrawHUD()
	if self:GetPrimaryAmmoType() == -1 or !cvars.Bool("hl1_cl_crosshair") or !self.CrosshairXY then return end
	surface.SetDrawColor(255, 180, 0, 255)
	surface.SetTexture(crosshairs)

	local scale = cvars.Number("hl1_cl_crosshair_scale", 1)

	local w, h = self.CrosshairWH[1] * scale, self.CrosshairWH[2] * scale
	local tx, ty = self.CrosshairXY[1], self.CrosshairXY[2]
	local txsizew, txsizeh = surface.GetTextureSize(crosshairs)

	local x, y = (ScrW() - w + scale) / 2, (ScrH() - h + scale) / 2 + 1

	local tr = self.Owner:GetEyeTraceNoCursor()
	if (self.Owner == LocalPlayer() and self.Owner:ShouldDrawLocalPlayer()) then
		local coords = tr.HitPos:ToScreen()
		x, y = coords.x, coords.y
	end

	surface.DrawTexturedRectUV(x, y, w, h, tx / txsizew, ty / txsizeh, (tx+self.CrosshairWH[1]) / txsizew, (ty+self.CrosshairWH[2]) / txsizeh)
end]]--

function SWEP:DoDrawCrosshair(x, y)
	if self:GetPrimaryAmmoType() == -1 or !cvar_chair:GetBool() or !self.CrosshairXY then return true end

	local chColor = self.CrosshairColor

	if GSRCHUD and GSRCHUD.isEnabled() and cvar_chair_col:GetBool() then
		chColor = GSRCHUD.getCurrentColour()
	end

	surface.SetDrawColor(chColor)
	surface.SetTexture(crosshairs)

	local scale = cvar_chair_scale:GetFloat()

	local w, h = self.CrosshairWH[1] * scale, self.CrosshairWH[2] * scale
	local tx, ty = self.CrosshairXY[1], self.CrosshairXY[2]
	local txsizew, txsizeh = surface.GetTextureSize(crosshairs)

	x, y = x - w / 2 + scale / 2, y - h / 2 + scale / 2 + 1

	if self.Owner == LocalPlayer() and self.Owner:ShouldDrawLocalPlayer() then
		local tr = self.Owner:GetEyeTraceNoCursor()
		local coords = tr.HitPos:ToScreen()
		x, y = coords.x - 10, coords.y - 10
	end

	surface.DrawTexturedRectUV(x, y, w, h, tx / txsizew, ty / txsizeh, (tx+self.CrosshairWH[1]) / txsizew, (ty+self.CrosshairWH[2]) / txsizeh)
	return true
end

function SWEP:HideMagBone(b)
	if self.MagBone then
		local owner = self:GetOwner()
		if IsValid(owner) and owner:IsPlayer() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				local magBone = vm:LookupBone(self.MagBone)
				if magBone then
					if b == true then
						vm:ManipulateBoneScale(magBone, Vector())
					else
						vm:ManipulateBoneScale(magBone, Vector(1, 1, 1))
					end
				end
			end
		end
	end
end

if game.SinglePlayer() then
	net.Receive("HL1punchangle", function()
		local client = net.ReadEntity()
		client.punchangle = net.ReadAngle()
	end)
end
net.Receive("HL1tpAnim", function()
	local client = net.ReadEntity()
	local anim = net.ReadInt(12)
	if IsValid(client) and client:IsPlayer() then
		client:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, anim, true)
	end
end)

end

function HL1_DropPunchAngle(frametime, punchangle)
	local len = HL1_VectorNormalize(punchangle)
	len = len - (10 + len * 0.5) * frametime
	len = math.max( len, 0 )
	HL1_VectorScale(punchangle, len, punchangle)
end

function HL1_VectorNormalize(v)
	local length
	local ilength

	length = v[1]*v[1] + v[2]*v[2] + v[3]*v[3]
	length = math.sqrt(length)

	if length != 0 then
		ilength = 1/length
		v[1] = v[1] * ilength
		v[2] = v[2] * ilength
		v[3] = v[3] * ilength
	end

	return length
end

function HL1_VectorScale(ina, scale, out)
	out[1] = ina[1]*scale
	out[2] = ina[2]*scale
	out[3] = ina[3]*scale
end

function HL1_VectorAdd(a, b, c)
	c[1] = a[1] + b[1]
	c[2] = a[2] + b[2]
	c[3] = a[3] + b[3]
end