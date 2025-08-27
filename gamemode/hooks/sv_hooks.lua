DEFINE_BASECLASS("gamemode_base")

GM.ClientQueue = GM.ClientQueue or {}

function GM:PlayerInitialSpawn(client)
    BaseClass.PlayerInitialSpawn(self, client, transition)

    self.ClientQueue[client:SteamID64()] = true

    hook.Run("PlayerQueued", client)
end

function GM:StartCommand(client, userCmd)
    local steamID64 = client:SteamID64()
    if ( self.ClientQueue[steamID64] and not userCmd:IsForced() ) then
        self.ClientQueue[steamID64] = nil

        -- Check if should be assigned to spectator due to timing
        if ( RoundManager and RoundManager.Current == ROUND_ACTIVE and SpawnSystem and !SpawnSystem:IsFirstMinute() and !SpawnSystem:IsHECUWaveActive() ) then
            -- Force to spectator - round is active but first minute passed and no HECU wave
            player_manager.SetPlayerClass(client, "player_spectator")
            client:SetTeam(TEAM_SPECTATOR)
            SpawnSystem.AssignedRoles[client] = TEAM_SPECTATOR

            client:SetCustomCollisionCheck(true)
            client:CollisionRulesChanged()
            client:SetNWBool("InMapScene", false)
            client:SetNWBool("InMainMenu", false)
            client:Spawn()

            client:ChatPrint("You joined as a spectator. Wait for HECU deployment waves to get assigned to a role.")

            net.Start("ClientReady")
            net.Send(client)

            hook.Run("PlayerReady", client)
            return
        end

        -- Normal assignment for pre-round or valid timing
        player_manager.SetPlayerClass(client, "player_unassigned")

        client:SetCustomCollisionCheck(true)
        client:CollisionRulesChanged()
        client:SetNWBool("InMapScene", false)
        client:SetNWBool("InMainMenu", false)
        client:SetTeam(TEAM_UNASSIGNED)
        client:Spawn()

        net.Start("ClientReady")
        net.Send(client)

        hook.Run("PlayerReady", client)
    end
end

function GM:PlayerReady(client)
    MapScene:Start(client)
end

function GM:PlayerNoClip(client, desiredState)
    return client:IsAdmin() and client:Team() != TEAM_SPECTATOR
end

function GM:RoundReset()
    RunConsoleCommand("gmod_admin_cleanup") -- Better than game.CleanUpMap, and less buggy
end

function GM:PlayerSpawn(client, spawnTransition)
    BaseClass.PlayerSpawn(self, client, spawnTransition)
end

function GM:PlayerDeath(client, inflictor, attacker)
    BaseClass.PlayerDeath(self, client, inflictor, attacker)

    -- Convert dead player to spectator
    if ( IsValid(client) and client:Team() != TEAM_SPECTATOR ) then
        -- Store their previous team for statistics
        client:SetNWInt("PreviousTeam", client:Team())

        -- Send death notification to client
        net.Start("PlayerDeathNotification")
        net.Send(client)

        -- Assign spectator role through spawn system
        if ( SpawnSystem ) then
            -- Store death position for spectator spawn
            local deathPos = client:GetPos()
            local deathAng = client:EyeAngles()
            client:SetNWVector("DeathPosition", deathPos)
            client:SetNWAngle("DeathAngles", deathAng)

            SpawnSystem.AssignedRoles[client] = TEAM_SPECTATOR
            client:SetTeam(TEAM_SPECTATOR)
            player_manager.SetPlayerClass(client, "player_spectator")

            -- Respawn them as spectator after a short delay
            timer.Simple(2, function()
                if ( IsValid(client) ) then
                    SpawnSystem:SpawnPlayer(client)
                end
            end)

            -- Notify player
            client:ChatPrint("You have died and are now spectating. Wait for the next HECU wave to rejoin.")

            print("SpawnSystem: " .. client:Nick() .. " died and will be converted to spectator")
        end
    end
end

function GM:PlayerDeathThink(client)
    -- Don't allow spectators to auto-respawn
    if ( client:Team() == TEAM_SPECTATOR ) then
        return false
    end

    -- Use default behavior for other teams
    return BaseClass.PlayerDeathThink(self, client)
end

function GM:PlayerLoadout(client)
    BaseClass.PlayerLoadout(self, client)
end

function GM:PlayerSpawnObject(client)
    return client:IsAdmin()
end

function GM:CanPlayerUnfreeze(client, entity, physobject)
    return client:IsAdmin()
end

function GM:PlayerSpawnRagdoll(client, model)
    return client:IsAdmin()
end

function GM:PlayerSpawnProp(client, model)
    return client:IsAdmin()
end

function GM:PlayerSpawnEffect(client, model)
    return client:IsAdmin()
end

function GM:PlayerSpawnVehicle(client, model, vname, vtable)
    return client:IsAdmin()
end

function GM:PlayerSpawnSWEP(client, wname, wtable)
    return client:IsAdmin()
end

function GM:PlayerGiveSWEP(client, wname, wtable)
    return client:IsAdmin()
end

function GM:PlayerSpawnSENT(client, name)
    return client:IsAdmin()
end

function GM:PlayerSpawnNPC(client, npc_type, equipment)
    return client:IsAdmin()
end

function GM:PlayerSpawnedRagdoll(client, model, ent)
end

function GM:PlayerSpawnedProp(client, model, ent)
end

function GM:PlayerSpawnedEffect(client, model, ent)
end

function GM:PlayerSpawnedVehicle(client, ent)
end

function GM:PlayerSpawnedNPC(client, ent)
end

function GM:PlayerSpawnedSENT(client, ent)
end

function GM:PlayerSpawnedSWEP(client, ent)
end

-- Block console kill command
hook.Add("PlayerCommand", "BlockKillConsoleCommand", function(client, command)
    if IsValid(client) and string.lower(command) == "kill" then
        return true
    end
end)

-- Universal suicide prevention
hook.Add("CanPlayerSuicide", "BlockSuicide", function()
    return false
end)