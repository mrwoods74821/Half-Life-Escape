-- Spawn System
-- Handles role-specific spawn points and automatic role assignment

SpawnSystem = {
    SpawnPoints = {},
    Roles = {},
    AssignedRoles = {}
}

-- Define spawn points for each role
SpawnSystem.SpawnPoints = {
    -- Testing spawn points (one for each role)
    [TEAM_OFFICE] = {
        Vector(-477.203552, 4195.484375, 792.031250)
    },
    [TEAM_MAINTENANCE] = {
        Vector(-477.203552, 4195.484375, 792.031250)
    },
    [TEAM_SCIENTIST] = {
        Vector(-477.203552, 4195.484375, 792.031250)
    },
    [TEAM_SECURITY] = {
        Vector(-477.203552, 4195.484375, 792.031250)
    },
    [TEAM_HECU] = {
        Vector(-477.203552, 4195.484375, 792.031250)
    },
    [TEAM_SPECTATOR] = {
        Vector(-477.203552, 4195.484375, 792.031250)
    }
}

-- Define available roles
SpawnSystem.Roles = {
    TEAM_OFFICE,
    TEAM_MAINTENANCE,
    TEAM_SCIENTIST,
    TEAM_SECURITY
}

-- Regular roles that can spawn in early game (first minute)
SpawnSystem.EarlyGameRoles = {
    TEAM_OFFICE,
    TEAM_MAINTENANCE,
    TEAM_SCIENTIST,
    TEAM_SECURITY
}

-- HECU roles that can only spawn in late game
SpawnSystem.LateGameRoles = {
    TEAM_HECU
}

-- Maximum players per role (0 = unlimited, <1 with decimals = percentage of max players)
SpawnSystem.RoleLimits = {
    [TEAM_OFFICE] = 0.25,        -- Max 25% of players as office workers
    [TEAM_MAINTENANCE] = 0.25,   -- Max 25% of players as maintenance workers
    [TEAM_SCIENTIST] = 0.35,     -- Max 35% of players as scientists
    [TEAM_SECURITY] = 0.25,      -- Max 25% of players as security guards
    [TEAM_HECU] = 0,             -- Unlimited HECU soldiers
    [TEAM_SPECTATOR] = 0         -- Unlimited spectators
}

-- Server-side spawn logic
if ( SERVER ) then
    -- Track when round started for first minute logic
    SpawnSystem.RoundStartTime = 0
    SpawnSystem.FirstMinuteDuration = 60 -- 60 seconds = 1 minute

    -- HECU wave system
    SpawnSystem.HECUWaveInterval = 600 -- 10 minutes = 600 seconds
    SpawnSystem.LastHECUWave = 0
    SpawnSystem.HECUWaveActive = false
    SpawnSystem.HECUWaveDuration = 30 -- 30 seconds window to spawn as HECU

    function SpawnSystem:IsFirstMinute()
        if ( !RoundManager or RoundManager.Current != ROUND_ACTIVE ) then
            return false
        end

        local timeSinceStart = CurTime() - self.RoundStartTime
        return timeSinceStart <= self.FirstMinuteDuration
    end

    function SpawnSystem:CanAssignRegularRole(client)
        -- Allow regular roles during first minute or if round isn't active yet
        if ( !RoundManager or RoundManager.Current != ROUND_ACTIVE ) then
            return true
        end

        return self:IsFirstMinute()
    end

    function SpawnSystem:IsHECUWaveActive()
        -- Check if this is a forced wave
        if ( self.HECUWaveActive and self.ForcedWaveStartTime ) then
            local forcedWaveElapsed = CurTime() - self.ForcedWaveStartTime
            return forcedWaveElapsed <= self.HECUWaveDuration
        end

        -- Check manual flag first
        if ( self.HECUWaveActive ) then
            return true
        end

        if ( !RoundManager or RoundManager.Current != ROUND_ACTIVE ) then
            return false
        end

        local timeSinceStart = CurTime() - self.RoundStartTime
        local timeSinceLastWave = timeSinceStart % self.HECUWaveInterval

        -- Check if we're in the first 10 minutes (no HECU wave yet)
        if ( timeSinceStart < self.HECUWaveInterval ) then
            return false
        end

        -- Check if we're within the HECU wave window (30 seconds after each 10-minute mark)
        return timeSinceLastWave <= self.HECUWaveDuration
    end

    function SpawnSystem:GetNextHECUWaveTime()
        if ( !RoundManager or RoundManager.Current != ROUND_ACTIVE ) then
            return 0
        end

        local timeSinceStart = CurTime() - self.RoundStartTime
        local nextWaveTime = math.ceil(timeSinceStart / self.HECUWaveInterval) * self.HECUWaveInterval

        -- If we haven't reached the first wave yet
        if ( timeSinceStart < self.HECUWaveInterval ) then
            nextWaveTime = self.HECUWaveInterval
        end

        return self.RoundStartTime + nextWaveTime
    end

    --- Assigns a role to a player based on game state and availability.
    -- @realm server
    -- @param client Player The player to assign a role to
    -- @param role number The team/role ID to assign (TEAM_OFFICE, TEAM_HECU, etc.)
    -- @return boolean True if role assignment succeeded, false otherwise
    -- @usage SpawnSystem:AssignRole(player, TEAM_SCIENTIST)
    function SpawnSystem:AssignRole(client, role)
        if ( !IsValid(client) or !role ) then return false end

        -- Check if the role is valid (either regular role, HECU, or spectator)
        local allValidRoles = {}
        for _, r in ipairs(self.EarlyGameRoles) do
            table.insert(allValidRoles, r)
        end

        for _, r in ipairs(self.LateGameRoles) do
            table.insert(allValidRoles, r)
        end

        -- Add spectator as a valid role
        table.insert(allValidRoles, TEAM_SPECTATOR)

        if ( !table.HasValue(allValidRoles, role) ) then
            print("SpawnSystem: Invalid role specified: " .. tostring(role))
            return false
        end

        -- Check if role can be assigned based on game stage
        if ( role == TEAM_HECU ) then
            if ( !self:IsHECUWaveActive() ) then
                print("SpawnSystem: Cannot assign HECU role - no active HECU wave")
                return false
            end
        elseif table.HasValue(self.EarlyGameRoles, role) then
            if ( !self:CanAssignRegularRole(client) ) then
                print("SpawnSystem: Cannot assign regular role - first minute has passed")
                return false
            end
        end
        -- TEAM_SPECTATOR can always be assigned (no restrictions)

        -- Assign the role
        self.AssignedRoles[client] = role

        -- Set player properties
        client:SetTeam(role)
        client:SetNWInt("PreviousTeam", role) -- Store previous team for statistics

        -- Set player class
        if ( role == TEAM_SPECTATOR ) then
            player_manager.SetPlayerClass(client, "player_spectator")
        else
            player_manager.SetPlayerClass(client, "player_escape")
        end

        -- Send role assignment to client
        net.Start("RoleAssignment")
            net.WriteInt(role, 8)
        net.Send(client)

        print("SpawnSystem: " .. client:Nick() .. " assigned role: " .. team.GetName(role))
        print("SpawnSystem: Role count for " .. team.GetName(role) .. ": " .. self:GetRolePlayerCount(role) .. "/" .. self:GetRoleLimit(role))

        return true
    end

    -- Add a developer command to assign a specific role to a player
    concommand.Add("spawnsystem_assign_role", function(client, cmd, args)
        if ( !IsValid(client) or !client:IsAdmin() ) then return end

        local targetName = args[1]
        local role = tonumber(args[2])

        if ( !targetName or !role ) then
            print("Usage: spawnsystem_assign_role <player_name> <role_id>")
            return
        end

        local targetPlayer = nil
        for _, v in ipairs(player.GetAll()) do
            if ( string.find(string.lower(v:Nick()), string.lower(targetName), 1, true) ) then
                targetPlayer = v
                break
            end
        end

        if ( !IsValid(targetPlayer) ) then
            print("SpawnSystem: Player not found with name: " .. targetName)
            return
        end

        if ( !SpawnSystem:AssignRole(targetPlayer, role) ) then
            print("SpawnSystem: Failed to assign role to " .. targetPlayer:Nick())
            return
        end

        SpawnSystem:SpawnPlayer(targetPlayer)
        print("SpawnSystem: Assigned role " .. team.GetName(role) .. " to " .. targetPlayer:Nick())
    end)

    function SpawnSystem:AssignRandomRole(client)
        if ( !IsValid(client) ) then return false end

        -- Check if player should be forced to spectator
        if ( RoundManager and RoundManager.Current == ROUND_ACTIVE and !self:IsFirstMinute() and !self:IsHECUWaveActive() ) then
            -- Force to spectator if joining after first minute and no HECU wave
            return self:AssignRole(client, TEAM_SPECTATOR)
        end

        -- Get available roles based on current game stage
        local availableRoles = {}

        if ( self:CanAssignRegularRole(client) ) then
            for _, role in ipairs(self.EarlyGameRoles) do
                if ( self:CanAssignRole(role) ) then
                    table.insert(availableRoles, role)
                end
            end
        end

        if ( self:IsHECUWaveActive() ) then
            for _, role in ipairs(self.LateGameRoles) do
                if ( self:CanAssignRole(role) ) then
                    table.insert(availableRoles, role)
                end
            end
        end

        -- If no roles available, assign spectator or office worker as fallback
        if ( #availableRoles == 0 ) then
            if ( RoundManager and RoundManager.Current == ROUND_ACTIVE ) then
                -- Round is active but no roles available - make spectator
                return self:AssignRole(client, TEAM_SPECTATOR)
            else
                -- Round not active - assign office worker as default
                availableRoles = {TEAM_OFFICE}
            end
        end

        -- Assign random role
        local randomRole = availableRoles[math.random(#availableRoles)]
        return self:AssignRole(client, randomRole)
    end

    function SpawnSystem:IsRoleTaken(role)
        -- Check if role has reached its maximum player limit
        return self:GetRolePlayerCount(role) >= self:GetRoleLimit(role)
    end

    function SpawnSystem:GetRolePlayerCount(role)
        local count = 0
        for client, assignedRole in pairs(self.AssignedRoles) do
            if ( IsValid(client) and assignedRole == role ) then
                count = count + 1
            end
        end

        return count
    end

    function SpawnSystem:GetRoleLimit(role)
        local limit = self.RoleLimits[role] or 1 -- Default to 1 if not specified
        if ( limit == 0 ) then
            return 999 -- Treat 0 as unlimited (very high number)
        end

        -- Check if limit is percentage-based (decimal between 0 and 1)
        if ( limit < 1 and limit > 0 ) then
            local maxPlayers = game.MaxPlayers()
            local calculatedLimit = math.max(1, math.floor(maxPlayers * limit)) -- At least 1 player
            return calculatedLimit
        end

        return limit
    end

    function SpawnSystem:CanAssignRole(role)
        local currentCount = self:GetRolePlayerCount(role)
        local maxCount = self:GetRoleLimit(role)
        return currentCount < maxCount
    end

    function SpawnSystem:GetRandomSpawnPoint(role)
        if ( !self.SpawnPoints[role] ) then
            print("SpawnSystem: No spawn points for role: " .. role)
            return Vector(0, 0, 0)
        end

        local spawnPoints = self.SpawnPoints[role]
        return spawnPoints[math.random(#spawnPoints)]
    end

    --- Spawns a player at their assigned role's spawn point.
    -- @realm server
    -- @param client Player The player to spawn
    -- @return boolean True if spawn succeeded, false otherwise
    -- @usage SpawnSystem:SpawnPlayer(player)
    function SpawnSystem:SpawnPlayer(client)
        if ( !IsValid(client) ) then return false end

        -- Assign role if not already assigned
        if ( !self.AssignedRoles[client] ) then
            self:AssignRandomRole(client)
        end

        local role = self.AssignedRoles[client]
        local spawnPos = self:GetRandomSpawnPoint(role)

        -- Spawn player
        client:KillSilent()
        client:Spawn()

        -- Handle spectator differently
        if ( role == TEAM_SPECTATOR ) then
            -- Check if this spectator died and has a death position
            local deathPos = client:GetNWVector("DeathPosition", nil)
            local deathAng = client:GetNWAngle("DeathAngles", nil)

            if ( deathPos and deathPos != Vector(0, 0, 0) ) then
                -- Spawn at death location
                client:SetPos(deathPos + Vector(0, 0, 50)) -- Slightly above death position
                client:SetEyeAngles(deathAng)
                print("SpawnSystem: Spawning spectator " .. client:Nick() .. " at death position: " .. tostring(deathPos))
            else
                -- Default spectator spawn (for manual spectators)
                client:SetPos(spawnPos + Vector(0, 0, 200))
                client:SetEyeAngles(Angle(-30, math.Rand(0, 360), 0))
                print("SpawnSystem: Spawning spectator " .. client:Nick() .. " at default position: " .. tostring(spawnPos))
            end
        else
            client:SetPos(spawnPos)
            client:SetEyeAngles(Angle(0, math.Rand(0, 360), 0))
        end

        print("SpawnSystem: Spawned " .. client:Nick() .. " as " .. team.GetName(role) .. " at " .. tostring(spawnPos))
        return true
    end

    function SpawnSystem:ResetRoles()
        self.AssignedRoles = {}
        print("SpawnSystem: All roles reset")
    end

    function SpawnSystem:CleanupDisconnectedPlayers()
        -- Remove disconnected players from assigned roles
        for client, role in pairs(self.AssignedRoles) do
            if ( !IsValid(client) ) then
                self.AssignedRoles[client] = nil
                print("SpawnSystem: Cleaned up disconnected player from role: " .. tostring(role))
            end
        end
    end

    -- Hook for round start
    hook.Add("RoundActive", "SpawnSystem_RoundStart", function()
        SpawnSystem:ResetRoles()

        -- Track when round started for first minute logic
        SpawnSystem.RoundStartTime = CurTime()
        SpawnSystem.LastHECUWave = 0

        -- Start HECU wave timer
        timer.Create("SpawnSystem_HECUWaveTimer", 1, 0, function()
            SpawnSystem:CheckHECUWave()
        end)

        -- Assign roles to all players
        for _, client in player.Iterator() do
            SpawnSystem:AssignRandomRole(client)
            SpawnSystem:SpawnPlayer(client)
        end
    end)

    function SpawnSystem:CheckHECUWave()
        if ( !RoundManager or RoundManager.Current != ROUND_ACTIVE ) then
            return
        end

        local timeSinceStart = CurTime() - self.RoundStartTime
        local currentWave = math.floor(timeSinceStart / self.HECUWaveInterval)

        -- Check if a new HECU wave should start
        if ( currentWave > self.LastHECUWave and timeSinceStart >= self.HECUWaveInterval ) then
            self.LastHECUWave = currentWave
            self:StartHECUWave()
        end
    end

    function SpawnSystem:StartHECUWave(forced)
        -- Set wave as active
        self.HECUWaveActive = true

        -- If this is a forced wave, set up temporary timing
        if forced then
            self.ForcedWaveStartTime = CurTime()
            print("SpawnSystem: Starting forced HECU wave")
        end

        -- Start wave duration timer
        timer.Create("SpawnSystem_HECUWaveEnd", self.HECUWaveDuration, 1, function()
            self.HECUWaveActive = false
            self.ForcedWaveStartTime = nil
            print("SpawnSystem: HECU wave ended")
        end)

        -- Send network message to all clients for UI notifications
        net.Start("HECUWaveStarted")
            net.WriteFloat(self:GetNextHECUWaveTime()) -- Send next wave time
        net.Broadcast()

        -- Auto-assign spectators to HECU if available
        timer.Simple(1, function()
            self:AssignSpectatorsToHECU()
        end)

        print("SpawnSystem: HECU Wave " .. self.LastHECUWave .. " started")
    end

    function SpawnSystem:AssignSpectatorsToHECU()
        print("SpawnSystem: Starting HECU assignment check...")

        local availablePlayers = {}
        for _, client in player.Iterator() do
            if ( IsValid(client) ) then
                local clientTeam = client:Team()
                local teamName = team.GetName(clientTeam) or "Unknown"
                print("SpawnSystem: Player " .. client:Nick() .. " has team " .. tostring(clientTeam) .. " (" .. teamName .. ")")

                if ( clientTeam == TEAM_SPECTATOR or clientTeam == TEAM_UNASSIGNED ) then
                    table.insert(availablePlayers, client)
                    print("SpawnSystem: Found available player " .. client:Nick() .. " with team " .. tostring(clientTeam))
                end
            end
        end

        print("SpawnSystem: Found " .. #availablePlayers .. " available players for HECU assignment")
        print("SpawnSystem: TEAM_SPECTATOR value: " .. tostring(TEAM_SPECTATOR))

        -- Assign available players to HECU if slots are available
        for _, client in ipairs(availablePlayers) do
            print("SpawnSystem: Attempting to assign " .. client:Nick() .. " to HECU")
            print("SpawnSystem: IsHECUWaveActive: " .. tostring(self:IsHECUWaveActive()))

            if ( self:IsHECUWaveActive() and self:AssignRole(client, TEAM_HECU) ) then
                -- Clear death position since they're becoming HECU
                client:SetNWVector("DeathPosition", Vector(0, 0, 0))
                client:SetNWAngle("DeathAngles", Angle(0, 0, 0))

                self:SpawnPlayer(client)
                client:ChatPrint("You have been assigned to HECU forces!")
                print("SpawnSystem: Successfully assigned " .. client:Nick() .. " to HECU")
            else
                print("SpawnSystem: Failed to assign " .. client:Nick() .. " to HECU")

                -- Debug why assignment failed
                if ( !self:IsHECUWaveActive() ) then
                    print("SpawnSystem: Assignment failed - HECU wave not active")
                else
                    print("SpawnSystem: Assignment failed - AssignRole returned false")
                end
            end
        end
    end

    -- Hook for round reset
    hook.Add("RoundReset", "SpawnSystem_RoundReset", function()
        SpawnSystem:ResetRoles()

        -- Clean up timers
        timer.Remove("SpawnSystem_HECUWaveTimer")
        SpawnSystem.LastHECUWave = 0

        -- Reassign roles to all players
        for _, client in player.Iterator() do
            player_manager.SetPlayerClass(client, "player_unassigned")
            client:KillSilent()
            client:Spawn()
        end

        print("SpawnSystem: Round reset, all roles cleared")
    end)

    -- Add a developer command to reassign roles
    concommand.Add("spawnsystem_reassign_roles", function(client)
        if ( !IsValid(client) or !client:IsAdmin() ) then
            if ( IsValid(client) ) then
                client:ChatPrint("You do not have permission to use this command.")
            end

            return
        end

        SpawnSystem:ResetRoles()

        for _, v in player.Iterator() do
            SpawnSystem:AssignRandomRole(v)
            SpawnSystem:SpawnPlayer(v)
        end

        print("SpawnSystem: Reassigned roles to all players")
    end)

    -- Admin command to force HECU wave for testing
    concommand.Add("spawnsystem_force_hecu_wave", function(client)
        if ( !IsValid(client) or !client:IsAdmin() ) then
            if ( IsValid(client) ) then
                client:ChatPrint("You do not have permission to use this command.")
            end

            return
        end

        if ( RoundManager and RoundManager.Current == ROUND_ACTIVE ) then
            SpawnSystem:StartHECUWave(true)
            client:ChatPrint("Forced HECU wave.")

            -- Auto-assign spectators to HECU (including admin if they are spectator)
            timer.Simple(0.5, function()
                if ( IsValid(client) and SpawnSystem:IsHECUWaveActive() ) then
                    local currentTeam = client:Team()
                    print("SpawnSystem: Admin " .. client:Nick() .. " current team: " .. tostring(currentTeam))

                    -- Only assign admin to HECU if they are a spectator
                    if ( currentTeam == TEAM_SPECTATOR or currentTeam == TEAM_UNASSIGNED ) then
                        if SpawnSystem:AssignRole(client, TEAM_HECU) then
                            SpawnSystem:SpawnPlayer(client)
                            client:ChatPrint("You have been assigned to HECU forces!")
                            print("SpawnSystem: Admin " .. client:Nick() .. " assigned to HECU via force command (was spectator)")
                        else
                            print("SpawnSystem: Failed to assign admin " .. client:Nick() .. " to HECU")
                        end
                    else
                        print("SpawnSystem: Admin " .. client:Nick() .. " not assigned to HECU - not a spectator (team: " .. tostring(currentTeam) .. ")")
                    end
                end
            end)
        else
            client:ChatPrint("Round must be active to force HECU wave.")
        end
    end)

    -- Admin command to directly assign yourself to HECU for testing
    concommand.Add("spawnsystem_admin_hecu", function(client)
        if ( !IsValid(client) or !client:IsAdmin() ) then
            if ( IsValid(client) ) then
                client:ChatPrint("You do not have permission to use this command.")
            end

            return
        end

        -- Temporarily force HECU wave status to allow assignment
        local originalWaveActive = SpawnSystem.HECUWaveActive
        SpawnSystem.HECUWaveActive = true

        if ( SpawnSystem:AssignRole(client, TEAM_HECU) ) then
            SpawnSystem:SpawnPlayer(client)
            client:ChatPrint("You have been assigned to HECU forces! (Admin Override)")
            print("SpawnSystem: Admin " .. client:Nick() .. " assigned to HECU via admin command")
        else
            client:ChatPrint("Failed to assign HECU role.")
            print("SpawnSystem: Failed to assign admin " .. client:Nick() .. " to HECU")
        end

        -- Restore original wave status
        SpawnSystem.HECUWaveActive = originalWaveActive
    end)

    -- Admin command to view role limits and current counts
    concommand.Add("spawnsystem_role_status", function(client)
        if ( !IsValid(client) or !client:IsAdmin() ) then
            if ( IsValid(client) ) then
                client:ChatPrint("You do not have permission to use this command.")
            end

            return
        end

        client:ChatPrint("=== ROLE STATUS ===")

        local roleNames = {
            [TEAM_OFFICE] = "Office Workers",
            [TEAM_MAINTENANCE] = "Maintenance",
            [TEAM_SCIENTIST] = "Scientists",
            [TEAM_SECURITY] = "Security",
            [TEAM_HECU] = "HECU",
            [TEAM_SPECTATOR] = "Spectators"
        }

        for role, name in pairs(roleNames) do
            local current = SpawnSystem:GetRolePlayerCount(role)
            local max = SpawnSystem:GetRoleLimit(role)
            local configuredLimit = SpawnSystem.RoleLimits[role] or 1

            local maxText
            if ( max >= 999 ) then
                maxText = "∞"
            elseif ( configuredLimit < 1 and configuredLimit > 0 ) then
                maxText = string.format("%d (%.0f%%)", max, configuredLimit * 100)
            else
                maxText = tostring(max)
            end

            client:ChatPrint(string.format("%s: %d/%s", name, current, maxText))
        end
    end)

    -- Admin command to set role limits
    concommand.Add("spawnsystem_set_role_limit", function(client, cmd, args)
        if ( !IsValid(client) or !client:IsAdmin() ) then
            if ( IsValid(client) ) then
                client:ChatPrint("You do not have permission to use this command.")
            end

            return
        end

        local roleId = tonumber(args[1])
        local newLimit = tonumber(args[2])
        if ( !roleId or !newLimit ) then
            client:ChatPrint("Usage: spawnsystem_set_role_limit <role_id> <limit>")
            client:ChatPrint("Role IDs: 1=Office, 2=Maintenance, 3=Scientist, 4=Security, 5=HECU, 6=Spectator")
            client:ChatPrint("Set limit to 0 for unlimited, or decimal (0.25 = 25% of max players)")
            return
        end

        if ( !SpawnSystem.RoleLimits[roleId] ) then
            client:ChatPrint("Invalid role ID. Use spawnsystem_role_status to see current roles.")
            return
        end

        SpawnSystem.RoleLimits[roleId] = newLimit

        local roleName = team.GetName(roleId) or "Unknown"

        local limitText
        if ( newLimit == 0 ) then
            limitText = "unlimited"
        elseif ( newLimit < 1 and newLimit > 0 ) then
            limitText = string.format("%.0f%% of max players", newLimit * 100)
        else
            limitText = tostring(newLimit)
        end

        client:ChatPrint(string.format("Set %s limit to %s", roleName, limitText))
        print("SpawnSystem: " .. client:Nick() .. " set role " .. roleId .. " limit to " .. newLimit)
    end)

    -- Admin command to manually trigger HECU spectator assignment for debugging
    concommand.Add("spawnsystem_debug_hecu_assign", function(client)
        if ( !IsValid(client) or !client:IsAdmin() ) then
            if ( IsValid(client) ) then
                client:ChatPrint("You do not have permission to use this command.")
            end

            return
        end

        client:ChatPrint("Manually triggering HECU spectator assignment...")
        SpawnSystem:AssignSpectatorsToHECU()
    end)

    -- Command to check HECU wave status
    concommand.Add("spawnsystem_wave_status", function(client)
        if ( !IsValid(client) ) then return end

        if ( !RoundManager or RoundManager.Current != ROUND_ACTIVE ) then
            client:ChatPrint("Round is not active.")
            return
        end

        local timeSinceStart = CurTime() - SpawnSystem.RoundStartTime
        local nextWaveIn = SpawnSystem.HECUWaveInterval - (timeSinceStart % SpawnSystem.HECUWaveInterval)
        local currentWave = math.floor(timeSinceStart / SpawnSystem.HECUWaveInterval) + 1

        if ( SpawnSystem:IsHECUWaveActive() ) then
            local waveTimeLeft = SpawnSystem.HECUWaveDuration - ((CurTime() - SpawnSystem.RoundStartTime) % SpawnSystem.HECUWaveInterval)
            client:ChatPrint(string.format("HECU Wave %d is ACTIVE! %d seconds remaining.", currentWave, math.max(0, math.floor(waveTimeLeft))))
        else
            local minutes = math.floor(nextWaveIn / 60)
            local seconds = math.floor(nextWaveIn % 60)
            client:ChatPrint(string.format("Next HECU Wave %d in: %d:%02d", currentWave, minutes, seconds))
        end
    end)

    -- Hook for player spawn
    hook.Add("PlayerLoadout", "SpawnSystem_PlayerSpawn", function(client)
        if ( !IsValid(client) ) then return end

        -- Only spawn if round is active
        if ( RoundTimer and RoundTimer.Active ) then
            SpawnSystem:SpawnPlayer(client)
        end
    end)

    -- Hook for player disconnect to clean up roles
    hook.Add("PlayerDisconnected", "SpawnSystem_PlayerDisconnect", function(client)
        if ( SpawnSystem.AssignedRoles[client] ) then
            local role = SpawnSystem.AssignedRoles[client]
            SpawnSystem.AssignedRoles[client] = nil
            print("SpawnSystem: Removed " .. client:Nick() .. " from role: " .. team.GetName(role))
        end
    end)

    -- Periodic cleanup timer to ensure role counts stay accurate
    timer.Create("SpawnSystem_Cleanup", 30, 0, function()
        SpawnSystem:CleanupDisconnectedPlayers()
    end)
end

-- Client-side spawn logic
if ( CLIENT ) then
    -- Role image materials
    local roleImages = {
        [TEAM_HECU] = Material("materials/creekmando/ordinance_escape/role_hecu.png", "smooth mips noclamp"),
        [TEAM_MAINTENANCE] = Material("materials/creekmando/ordinance_escape/role_maintenance.png", "smooth mips noclamp"),
        [TEAM_OFFICE] = Material("materials/creekmando/ordinance_escape/role_office.png", "smooth mips noclamp"),
        [TEAM_SCIENTIST] = Material("materials/creekmando/ordinance_escape/role_scientist.png", "smooth mips noclamp"),
        [TEAM_SECURITY] = Material("materials/creekmando/ordinance_escape/role_security.png", "smooth mips noclamp")
    }

    local roleDisplay = {
        Active = false,
        StartTime = 0,
        Duration = 15,
        FadeTime = 0.5,
        Role = nil,
        Title = nil,
        Description = nil,
        Image = nil
    }

    -- Track HECU wave notifications
    local hecuWaveNotification = {
        Active = false,
        StartTime = 0,
        Duration = 10,
        FadeTime = 1
    }

    -- Track death notification
    local deathNotification = {
        Active = false,
        StartTime = 0,
        Duration = 8,
        FadeTime = 1
    }

    -- Client-side wave tracking
    local nextHECUWaveTime = 0

    function SpawnSystem:GetPlayerRole(client)
        if ( !IsValid(client) ) then return "unknown" end

        return client:GetNWString("PlayerRole", "unknown")
    end

    function SpawnSystem:GetLocalPlayerRole()
        return SpawnSystem:GetPlayerRole(LocalPlayer())
    end

    function SpawnSystem:ShowRoleAssignment(role)
        roleDisplay.Active = true
        roleDisplay.StartTime = CurTime()
        roleDisplay.Role = role

        -- Set title and description based on role using TEAM_DATA
        local roleData = TEAM_DATA[role] or TEAM_DATA.Default
        roleDisplay.Title = roleData.Title
        roleDisplay.Description = roleData.Description
        
        -- Set role image
        roleDisplay.Image = roleImages[role]
    end

    function SpawnSystem:ShowHECUWaveNotification()
        hecuWaveNotification.Active = true
        hecuWaveNotification.StartTime = CurTime()

        -- Update next wave time (10 minutes from now)
        nextHECUWaveTime = CurTime() + 600

        -- Play warning sound
        surface.PlaySound("ordinance_escape/libraries/avox/hecu_wave.wav")

        -- Show notification in chat
        chat.AddText(Color(255, 100, 100), "[MILITARY] ", Color(255, 255, 255), "HECU reinforcements incoming!")
    end

    function SpawnSystem:ShowDeathNotification()
        deathNotification.Active = true
        deathNotification.StartTime = CurTime()

        -- Play death sound
        surface.PlaySound("HL1/fvox/you_are_dead.wav")

        -- Show notification in chat
        chat.AddText(Color(255, 50, 50), "[DEATH] ", Color(255, 255, 255), "You have died and are now spectating. Wait for the next HECU wave to rejoin.")
    end

    function SpawnSystem:GetNextHECUWaveTime()
        return nextHECUWaveTime
    end

    -- Network receiver for role assignment
    net.Receive("RoleAssignment", function()
        local role = net.ReadInt(8)
        SpawnSystem:ShowRoleAssignment(role)
    end)

    -- Network receiver for HECU wave started
    net.Receive("HECUWaveStarted", function()
        nextHECUWaveTime = net.ReadFloat()
        SpawnSystem:ShowHECUWaveNotification()
    end)

    -- Network receiver for death notification
    net.Receive("PlayerDeathNotification", function()
        SpawnSystem:ShowDeathNotification()
    end)

    -- Function to draw spectator instructions
    local function DrawSpectatorInstructions()
        local client = LocalPlayer()
        if ( !IsValid(client) or client:Team() != TEAM_SPECTATOR ) then return end

        local scrW = ScrW()
        local scrH = ScrH()
        local centerX = scrW / 2
        local bottomY = scrH - ScreenScaleH(80)

        -- Draw spectator instructions
        local instructionText = "SPECTATOR MODE"
        local previousTeam = client:GetNWInt("PreviousTeam", 0)
        if ( previousTeam and previousTeam != 0 ) then
            instructionText = "SPECTATOR MODE - ELIMINATED"
        end

        draw.SimpleTextShadow(instructionText, "RoleRegular", centerX, bottomY, Color(255, 255, 255, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2)

        bottomY = bottomY + draw.GetFontHeight("RoleRegular") + ScreenScaleH(4)

        -- Show next HECU wave countdown if possible
        if ( RoundManager and RoundManager.Current == ROUND_ACTIVE ) then
            local nextWaveTime = SpawnSystem:GetNextHECUWaveTime()
            if ( nextWaveTime and nextWaveTime > CurTime() ) then
                local timeToWave = math.ceil(nextWaveTime - CurTime())
                local minutes = math.floor(timeToWave / 60)
                local seconds = timeToWave % 60
                local timeText = string.format("Next HECU wave in: %d:%02d", minutes, seconds)
                draw.SimpleTextShadow(timeText, "RoleSmall", centerX, bottomY, Color(255, 200, 100, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2)
            else
                local waitText = "HECU wave active - automatic assignment in progress"
                draw.SimpleTextShadow(waitText, "RoleSmall", centerX, bottomY, Color(100, 255, 100, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2)
            end
        else
            local waitText = "Waiting for round to start..."
            draw.SimpleTextShadow(waitText, "RoleSmall", centerX, bottomY, Color(150, 150, 150, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2)
        end
    end

    -- Function to draw HECU wave notification
    local function DrawHECUWaveNotification()
        if ( !hecuWaveNotification.Active ) then return end

        local currentTime = CurTime()
        local elapsed = currentTime - hecuWaveNotification.StartTime

        -- Calculate alpha based on fade in/out
        local alpha = 255
        if ( elapsed < hecuWaveNotification.FadeTime ) then
            -- Fade in
            alpha = (elapsed / hecuWaveNotification.FadeTime) * 255
        elseif ( elapsed > (hecuWaveNotification.Duration - hecuWaveNotification.FadeTime) ) then
            -- Fade out
            local fadeOutElapsed = elapsed - (hecuWaveNotification.Duration - hecuWaveNotification.FadeTime)
            alpha = 255 - (fadeOutElapsed / hecuWaveNotification.FadeTime) * 255
        end

        if ( alpha <= 0 ) then
            hecuWaveNotification.Active = false
            return
        end

        local scrW = ScrW()
        local centerX = scrW / 2
        local topY = ScreenScaleH(100)

        -- Draw HECU wave notification
        local warningText = "⚠ HECU REINFORCEMENTS INCOMING ⚠"
        draw.SimpleTextShadow(warningText, "RoleLarge", centerX, topY, Color(255, 100, 100, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3)

        topY = topY + draw.GetFontHeight("RoleLarge") + ScreenScaleH(4)

        local subText = "Military forces are deploying..."
        draw.SimpleTextShadow(subText, "RoleRegular", centerX, topY, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
    end

    -- Function to draw death notification
    local function DrawDeathNotification()
        if ( !deathNotification.Active ) then return end

        local currentTime = CurTime()
        local elapsed = currentTime - deathNotification.StartTime

        -- Calculate alpha based on fade in/out
        local alpha = 255
        if ( elapsed < deathNotification.FadeTime ) then
            -- Fade in
            alpha = (elapsed / deathNotification.FadeTime) * 255
        elseif ( elapsed > (deathNotification.Duration - deathNotification.FadeTime) ) then
            -- Fade out
            local fadeOutElapsed = elapsed - (deathNotification.Duration - deathNotification.FadeTime)
            alpha = 255 - (fadeOutElapsed / deathNotification.FadeTime) * 255
        end

        if ( alpha <= 0 ) then
            deathNotification.Active = false
            return
        end

        local scrW = ScrW()
        local centerX = scrW / 2
        local centerY = ScrH() / 2

        -- Draw death notification
        local deathText = "☠ YOU HAVE DIED ☠"
        draw.SimpleTextShadow(deathText, "RoleLarge", centerX, centerY - ScreenScaleH(20), Color(255, 50, 50, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3)

        local subText = "You are now spectating - wait for HECU wave"
        draw.SimpleTextShadow(subText, "RoleRegular", centerX, centerY + ScreenScaleH(20), Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
    end

    -- Function to draw role assignment display
    local function DrawRoleAssignment()
        if ( !roleDisplay.Active ) then return end

        local currentTime = CurTime()
        local elapsed = currentTime - roleDisplay.StartTime

        -- Calculate alpha based on fade in/out
        local alpha = 255
        if ( elapsed < roleDisplay.FadeTime ) then
            -- Fade in
            alpha = (elapsed / roleDisplay.FadeTime) * 255
        elseif ( elapsed > (roleDisplay.Duration - roleDisplay.FadeTime) ) then
            -- Fade out
            local fadeOutElapsed = elapsed - (roleDisplay.Duration - roleDisplay.FadeTime)
            alpha = 255 - (fadeOutElapsed / roleDisplay.FadeTime) * 255
        end

        if ( alpha <= 0 ) then
            roleDisplay.Active = false
            return
        end

        local scrW = ScrW()
        local centerX = scrW / 2
        local topY = ScreenScaleH(8)

        -- Get role color
        local roleColor = Color(255, 255, 255, alpha)
        roleColor = team.GetColor(roleDisplay.Role) or roleColor
        roleColor = ColorAlpha(roleColor, alpha)

        -- Draw role image above text
        if ( roleDisplay.Image and not roleDisplay.Image:IsError() ) then
            local imageSize = ScreenScaleH(128)
            local imageX = centerX - (imageSize / 2)
            
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(roleDisplay.Image)
            surface.DrawTexturedRect(imageX, topY, imageSize, imageSize)
            
            topY = topY + imageSize + ScreenScaleH(16)
        end

        -- Draw "YOU ARE" text
        local youAre = "YOU ARE"
        -- Check if the first letter of the role is a vowel
        if ( roleDisplay.Role and roleDisplay.Title:sub(1, 1):lower():match("[aeiou]") ) then
            youAre = "YOU ARE AN"
        else
            youAre = "YOU ARE A"
        end

        draw.SimpleTextShadow(youAre, "RoleRegular", centerX, topY, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)

        topY = topY + draw.GetFontHeight("RoleRegular") - ScreenScaleH(2)

        -- Draw title
        draw.SimpleTextShadow(roleDisplay.Title, "RoleLarge", centerX, topY, roleColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)

        topY = topY + draw.GetFontHeight("RoleLarge") - ScreenScaleH(2)

        -- Draw description
        draw.SimpleTextShadow(roleDisplay.Description, "RoleSmall", centerX, topY, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
    end

    hook.Add("HUDPaint", "RoleAssignment_Draw", DrawRoleAssignment)
    hook.Add("HUDPaint", "SpectatorInstructions_Draw", DrawSpectatorInstructions)
    hook.Add("HUDPaint", "HECUWaveNotification_Draw", DrawHECUWaveNotification)
    hook.Add("HUDPaint", "DeathNotification_Draw", DrawDeathNotification)
end

-- Server-side networking setup
if ( SERVER ) then
    util.AddNetworkString("RoleAssignment")
    util.AddNetworkString("HECUWaveStarted")
    util.AddNetworkString("PlayerDeathNotification")
end
