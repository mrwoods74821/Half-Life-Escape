local gibsEnable = CreateConVar("HL1Gibs_Enable", 1, bit.bor(FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE))
local gibsThreshold = CreateConVar("HL1Gibs_DMG_Threshold", 50, bit.bor(FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE))

local dmgcap = 10000 -- stop crashing mah game ffs >:[

hook.Add( "DoPlayerDeath", "SpawnHLGibs", function( victim, attacker, dmginfo )
	if !gibsEnable:GetBool() then return end

	if (dmginfo:GetDamage() > gibsThreshold:GetInt() or dmginfo:IsDamageType(DMG_ENERGYBEAM) or dmginfo:IsDamageType(DMG_ALWAYSGIB) or dmginfo:IsDamageType(DMG_DISSOLVE) or dmginfo:IsDamageType(DMG_AIRBOAT) or dmginfo:IsDamageType(DMG_CRUSH) or (dmginfo:IsDamageType(DMG_BLAST) and dmginfo:GetDamage() > 10)) and not dmginfo:IsDamageType(DMG_NEVERGIB) and IsValid(dmginfo:GetAttacker()) then
		local ent = ents.Create("prop_dynamic")
		ent:SetModel("models/player.mdl")
		ent:SetPos(victim:GetPos())
		ent:Spawn()
		ent:Fire("kill","",16.5)

		local dis = dmginfo:IsDamageType(DMG_ENERGYBEAM) or dmginfo:IsDamageType(DMG_DISSOLVE)

		timer.Simple(0.1, function()
			if !IsValid(ent) then return false end
			ent:SetModelScale(0.01, 0)
			if victim:GetRagdollEntity():IsValid() then
				victim:GetRagdollEntity():Remove()
			end
		end)

		ent:SetColor(Color(0, 0, 0, 0))
		ent:SetRenderMode(RENDERMODE_TRANSALPHA)
		ent:PhysicsInit(SOLID_NONE)
		ent:SetMoveType(MOVETYPE_VPHYSICS)
		ent:SetSolid(SOLID_NONE)
		ent:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
		ent:DrawShadow(false)

		sound.Play("common/bodysplat.wav",ent:WorldSpaceCenter(),math.random(75,80))
		sound.Play("common/bodysplat.wav",ent:WorldSpaceCenter(),math.random(75,80))
		sound.Play("common/bodysplat.wav",ent:WorldSpaceCenter(),math.random(75,80))

		local src = dmginfo:GetAttacker():WorldSpaceCenter()
		if IsValid(dmginfo:GetInflictor()) then
			src = dmginfo:GetInflictor():WorldSpaceCenter()
		end

		local ed = EffectData()
		ed:SetOrigin( ent:WorldSpaceCenter()+Vector(math.random(-8,8),math.random(-8,8),1))
		ed:SetEntity( ent )
		ed:SetMagnitude(dis and 1 or 0)
		ed:SetNormal((dmginfo:GetDamagePosition() - ent:WorldSpaceCenter()):GetNormalized()*-1)
		if dmginfo:IsDamageType(DMG_BLAST) then
			ed:SetScale( math.Clamp(dmginfo:GetDamage()*10,1,dmgcap) )
		else
			ed:SetScale( math.Clamp(dmginfo:GetDamage()*math.Rand(1,1.5),1,dmgcap) )
		end
		util.Effect( "bloodstream", ed, true, true )
		util.Effect( "hl1gibs", ed, true, true )
		util.Effect( "hl1gibs", ed, true, true )
		util.Effect( "hl1gibs", ed, true, true )
		util.Effect( "hl1gibs", ed, true, true )

		local ed1 = EffectData()
		ed1:SetOrigin( ent:WorldSpaceCenter()+Vector(math.random(-8,8),math.random(-8,8),1))
		ed1:SetEntity( ent )
		ed1:SetMagnitude(dis and 1 or 0)
		ed1:SetNormal((dmginfo:GetDamagePosition() - ent:WorldSpaceCenter()):GetNormalized()*-1)
		if dmginfo:IsDamageType(DMG_BLAST) then
			ed1:SetScale( math.Clamp(dmginfo:GetDamage()*10,1,dmgcap) )
		else
			ed1:SetScale( math.Clamp(dmginfo:GetDamage()*math.Rand(1,1.5),1,dmgcap) )
		end
		util.Effect( "hl1gibs2", ed1, true, true )
		util.Effect( "hl1gibs2", ed1, true, true )
		util.Effect( "hl1gib_head", ed1, true, true )
		util.Effect( "hl1gib_heart", ed1, true, true )
		util.Effect( "hl1gib_lung", ed1, true, true )
		util.Effect( "hl1gib_lung", ed1, true, true )
		util.Effect( "hl1gib_legbone", ed1, true, true )
		util.Effect( "hl1gib_legbone", ed1, true, true )
		util.Effect( "hl1gib_gut", ed1, true, true )

		local ed2 = EffectData()
		ed2:SetOrigin( ent:WorldSpaceCenter()+Vector(math.random(-8,8),math.random(-8,8),1))
		ed2:SetEntity( ent )
		ed2:SetMagnitude(dis and 1 or 0)
		ed2:SetNormal((dmginfo:GetDamagePosition() - ent:WorldSpaceCenter()):GetNormalized()*-1)
		if dmginfo:IsDamageType(DMG_BLAST) then
			ed2:SetScale( math.Clamp(dmginfo:GetDamage()*10,1,dmgcap) )
		else
			ed2:SetScale( math.Clamp(dmginfo:GetDamage()*math.Rand(1,1.5),1,dmgcap) )
		end
		util.Effect( "hl1gibs3", ed2, true, true )
		util.Effect( "hl1gibs3", ed2, true, true )
		util.Effect( "hl1gibs3", ed2, true, true )
		util.Effect( "hl1gibs3", ed2, true, true )
	end
end )

hook.Add( "EntityTakeDamage", "SpawnHLNPCGibs", function( victim, dmginfo )
	if !gibsEnable:GetBool() or !victim:IsNPC() then
		return
	end

	local class = victim:GetClass()
	if (class:find("zombi") or class:find("human") or
	class:find("scientist") or class:find("rebel") or
	class:find("citizen") or class:find("combine_s") or
	class:find("alyx") or class:find("barney") or
	class:find("mossman") or class:find("kleiner") or
	class:find("eli") or class:find("metropolice") or
	class:find("stalker") or class:find("odessa") or
	class:find("gman") or class:find("breen") or
	class:find("magnusson") or class:find("human_grunt") or
	class:find("hgrunt") or
	class:find("human_assassin") or class:find("conquestgear")) and victim:Health() < dmginfo:GetDamage() and !class:find("heli") then
		if (dmginfo:GetDamage() > gibsThreshold:GetInt() or dmginfo:IsDamageType(DMG_ENERGYBEAM) or dmginfo:IsDamageType(DMG_ALWAYSGIB) or dmginfo:IsDamageType(DMG_DISSOLVE) or dmginfo:IsDamageType(DMG_AIRBOAT) or dmginfo:IsDamageType(DMG_CRUSH) or (dmginfo:IsDamageType(DMG_BLAST) and dmginfo:GetDamage() > 10)) and !dmginfo:IsDamageType(DMG_NEVERGIB) and IsValid(dmginfo:GetAttacker()) then
			local minBounds, maxBounds = game.GetWorld():GetModelBounds()
			local ent = ents.Create("prop_dynamic")
			ent:SetModel("models/player.mdl")
			ent:SetPos(victim:GetPos())
			ent:Spawn()
			ent:Fire("kill","",16.5)
			victim:SetPos(Vector(0,0,maxBounds.z))

			local dis = dmginfo:IsDamageType(DMG_ENERGYBEAM) or dmginfo:IsDamageType(DMG_DISSOLVE)

			for k,ent in ipairs(ents.FindInSphere(Vector(0,0,maxBounds.z),256)) do
				if ent:GetClass():find("prop_ragdoll") or ((ent:GetClass():find("weapon") or ent:GetClass():find("health") or ent:GetClass():find("item")) and ent:GetMoveType() == 6) then
					SafeRemoveEntity(ent)
				end
			end

			victim.HasDeathRagdoll = false
			victim:SetHealth(0)
			SafeRemoveEntity(victim)

			timer.Simple(0.1, function()
				if !IsValid(ent) then return false end
				ent:SetModelScale(0.01, 0)
			end)

			ent:SetColor(Color(0, 0, 0, 0))
			ent:SetRenderMode(RENDERMODE_TRANSALPHA)
			ent:PhysicsInit(SOLID_NONE)
			ent:SetMoveType(MOVETYPE_VPHYSICS)
			ent:SetSolid(SOLID_NONE)
			ent:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			ent:DrawShadow(false)

			sound.Play("common/bodysplat.wav",ent:WorldSpaceCenter(),math.random(75,80))
			sound.Play("common/bodysplat.wav",ent:WorldSpaceCenter(),math.random(75,80))
			sound.Play("common/bodysplat.wav",ent:WorldSpaceCenter(),math.random(75,80))

			local src = dmginfo:GetAttacker():WorldSpaceCenter()
			if IsValid(dmginfo:GetInflictor()) then
				src = dmginfo:GetInflictor():WorldSpaceCenter()
			end

			local ed = EffectData()
			ed:SetOrigin( ent:WorldSpaceCenter()+Vector(math.random(-8,8),math.random(-8,8),1))
			ed:SetEntity( ent )
			ed:SetMagnitude(dis and 1 or 0)
			ed:SetNormal((dmginfo:GetDamagePosition() - ent:WorldSpaceCenter()):GetNormalized()*-1)
			if dmginfo:IsDamageType(DMG_BLAST) then
				ed:SetScale( math.Clamp(dmginfo:GetDamage()*10,1,dmgcap) )
			else
				ed:SetScale( math.Clamp(dmginfo:GetDamage()*math.Rand(1,1.5),1,dmgcap) )
			end
			util.Effect( "bloodstream", ed, true, true )
			util.Effect( "hl1gibs", ed, true, true )
			util.Effect( "hl1gibs", ed, true, true )
			util.Effect( "hl1gibs", ed, true, true )
			util.Effect( "hl1gibs", ed, true, true )

			local ed1 = EffectData()
			ed1:SetOrigin( ent:WorldSpaceCenter()+Vector(math.random(-8,8),math.random(-8,8),1))
			ed1:SetEntity( ent )
			ed1:SetMagnitude(dis and 1 or 0)
			ed1:SetNormal((src - ent:WorldSpaceCenter()):GetNormalized()*-1)
			if dmginfo:IsDamageType(DMG_BLAST) then
				ed1:SetScale( math.Clamp(dmginfo:GetDamage()*10,1,dmgcap) )
			else
				ed1:SetScale( math.Clamp(dmginfo:GetDamage()*math.Rand(1,1.5),1,dmgcap) )
			end
			util.Effect( "hl1gibs2", ed1, true, true )
			util.Effect( "hl1gibs2", ed1, true, true )
			util.Effect( "hl1gib_head", ed1, true, true )
			util.Effect( "hl1gib_heart", ed1, true, true )
			util.Effect( "hl1gib_lung", ed1, true, true )
			util.Effect( "hl1gib_lung", ed1, true, true )
			util.Effect( "hl1gib_legbone", ed1, true, true )
			util.Effect( "hl1gib_legbone", ed1, true, true )
			util.Effect( "hl1gib_gut", ed1, true, true )

			local ed2 = EffectData()
			ed2:SetOrigin( ent:WorldSpaceCenter()+Vector(math.random(-8,8),math.random(-8,8),1))
			ed2:SetEntity( ent )
			ed2:SetMagnitude(dis and 1 or 0)
			ed2:SetNormal((dmginfo:GetDamagePosition() - ent:WorldSpaceCenter()):GetNormalized()*-1)
			if dmginfo:IsDamageType(DMG_BLAST) then
				ed2:SetScale( math.Clamp(dmginfo:GetDamage()*10,1,dmgcap) )
			else
				ed2:SetScale( math.Clamp(dmginfo:GetDamage()*math.Rand(1,1.5),1,dmgcap) )
			end
			util.Effect( "hl1gibs3", ed2, true, true )
			util.Effect( "hl1gibs3", ed2, true, true )
			util.Effect( "hl1gibs3", ed2, true, true )
			util.Effect( "hl1gibs3", ed2, true, true )
		end
	elseif (class:find("crab") or class:find("alien") or
	class:find("hound") or class:find("shock") or
	class:find("voltigore") or class:find("stukabat") or
	class:find("antlion") or class:find("bull")) and victim:Health() < dmginfo:GetDamage() and not class:find("heli") then
		if (dmginfo:GetDamage() > GetConVar("HL1Gibs_DMG_Threshold"):GetInt() or dmginfo:IsDamageType(DMG_ENERGYBEAM) or dmginfo:IsDamageType(DMG_ALWAYSGIB) or dmginfo:IsDamageType(DMG_DISSOLVE) or dmginfo:IsDamageType(DMG_AIRBOAT) or dmginfo:IsDamageType(DMG_CRUSH) or (dmginfo:IsDamageType(DMG_BLAST) and dmginfo:GetDamage() > 10)) and not dmginfo:IsDamageType(DMG_NEVERGIB) and IsValid(dmginfo:GetAttacker()) then
			local minBounds, maxBounds = game.GetWorld():GetModelBounds()
			if victim:GetModel() == nil then return end

			local ent = ents.Create("prop_dynamic")
			ent:SetModel(victim:GetModel())
			ent:SetPos(victim:GetPos())
			ent:Spawn()
			ent:Fire("kill","",16.5)
			victim:SetPos(Vector(0,0,maxBounds.z))

			for k,ent in ipairs(ents.FindInSphere(Vector(0,0,maxBounds.z),256)) do
				if ent:GetClass():find("prop_ragdoll") or ((ent:GetClass():find("weapon") or ent:GetClass():find("health") or ent:GetClass():find("item")) and ent:GetMoveType() == 6) then
					SafeRemoveEntity(ent)
				end
			end

			victim.HasDeathRagdoll = false
			victim:SetHealth(0)
			SafeRemoveEntity(victim)

			timer.Simple(0.1, function()
				if !IsValid(ent) then return false end
				ent:SetModelScale(0.01, 0)
			end)

			ent:SetColor(Color(0, 0, 0, 0))
			ent:SetRenderMode(RENDERMODE_TRANSALPHA)
			ent:PhysicsInit(SOLID_NONE)
			ent:SetMoveType(MOVETYPE_VPHYSICS)
			ent:SetSolid(SOLID_NONE)
			ent:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			ent:DrawShadow(false)

			sound.Play("common/bodysplat.wav",ent:WorldSpaceCenter(),math.random(75,80))
			sound.Play("common/bodysplat.wav",ent:WorldSpaceCenter(),math.random(75,80))

			local src = dmginfo:GetAttacker():WorldSpaceCenter()
			if IsValid(dmginfo:GetInflictor()) then
				src = dmginfo:GetInflictor():WorldSpaceCenter()
			end

			local ed = EffectData()
			ed:SetOrigin( ent:WorldSpaceCenter()+Vector(math.random(-8,8),math.random(-8,8),1))
			ed:SetEntity( ent )
			ed:SetMagnitude(dmginfo:IsDamageType(DMG_DISSOLVE) and 1 or 0)
			ed:SetNormal((src - ent:WorldSpaceCenter()):GetNormalized()*-1)
			if dmginfo:IsDamageType(DMG_BLAST) then
				ed:SetScale( math.Clamp(dmginfo:GetDamage()*10,1,dmgcap) )
			else
				ed:SetScale( math.Clamp(dmginfo:GetDamage()*math.Rand(1,1.5),1,dmgcap) )
			end
			util.Effect( "abloodstream", ed, true, true )
			util.Effect( "hl1agibs1", ed, true, true )
			util.Effect( "hl1agibs2", ed, true, true )
			util.Effect( "hl1agibs3", ed, true, true )
			util.Effect( "hl1agibs4", ed, true, true )
		end
	end
end )

local function CreateGibs(client)
	sound.Play("common/bodysplat.wav",client:GetPos(),75)
	sound.Play("common/bodysplat.wav",client:GetPos(),75)
	sound.Play("common/bodysplat.wav",client:GetPos(),75)

	local ed = EffectData()
	ed:SetOrigin( client:GetPos()+Vector(math.random(-8,8),math.random(-8,8),1))
	ed:SetEntity( client )
	ed:SetNormal( client:GetPos() )
	ed:SetScale( math.random(7,20) )
	ed:SetMagnitude(0)
	util.Effect( "bloodstream", ed, true, true )
	util.Effect( "hl1gibs", ed, true, true )
	util.Effect( "hl1gibs", ed, true, true )
	util.Effect( "hl1gibs", ed, true, true )
	util.Effect( "hl1gibs", ed, true, true )

	local ed1 = EffectData()
	ed1:SetOrigin( client:GetPos()+Vector(math.random(-8,8),math.random(-8,8),1))
	ed1:SetEntity( client )
	ed1:SetNormal( client:GetPos() )
	ed1:SetScale( math.random(7,20) )
	ed1:SetMagnitude(0)
	util.Effect( "hl1gibs2", ed1, true, true )

	local ed2 = EffectData()
	ed2:SetOrigin( client:GetPos()+Vector(math.random(-8,8),math.random(-8,8),1))
	ed2:SetEntity( client )
	ed2:SetNormal( client:GetPos() )
	ed2:SetScale( math.random(7,20) )
	ed2:SetMagnitude(0)
	util.Effect( "hl1gibs3", ed2, true, true )
	util.Effect( "hl1gibs3", ed2, true, true )
	util.Effect( "hl1gibs3", ed2, true, true )
	util.Effect( "hl1gibs3", ed2, true, true )
end

if SERVER then
	util.AddNetworkString("SpawnGibs")
	net.Receive("SpawnGibs", function(len, client) -- could this be abused?
		if !client:IsAdmin() and !client:IsSuperAdmin() then return end

		CreateGibs(client)
	end)
end

concommand.Add( "gib", function(client)
	if !client:IsAdmin() and !client:IsSuperAdmin() then return end

	CreateGibs(client)

	if CLIENT then
		net.Start("SpawnGibs")
		net.SendToServer()
	end
end )