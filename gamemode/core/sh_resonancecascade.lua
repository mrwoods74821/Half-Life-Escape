-- Resonance Cascade Ambient Events
-- Dynamic events that occur throughout an active round

ResonanceCascade = ResonanceCascade or {}

-- Configuration
ResonanceCascade.AmbientMaxDelay = 300
ResonanceCascade.AmbientMinDelay = 120
ResonanceCascade.CascadeDelay = 5
ResonanceCascade.CascadeDuration = 30
ResonanceCascade.ScreenShakeDuration = 2.5
ResonanceCascade.ScreenShakeIntensity = 0.3
ResonanceCascade.ScreenShakeInterval = 2.0

ResonanceCascade.AmbientTracks = {
    "ordinance_escape/libraries/avox/ambient/activity_reactor.wav",
    "ordinance_escape/libraries/avox/ambient/aliens_coolant.wav",
    "ordinance_escape/libraries/avox/ambient/aliens_coolant2.wav",
    "ordinance_escape/libraries/avox/ambient/aliens_dimensionalfield.wav",
    "ordinance_escape/libraries/avox/ambient/aliens_sectore.wav",
    "ordinance_escape/libraries/avox/ambient/aliens_sectorc.wav",
    "ordinance_escape/libraries/avox/ambient/aliens_tracks.wav",
    "ordinance_escape/libraries/avox/ambient/aliens_topside.wav",
    "ordinance_escape/libraries/avox/ambient/aliens_vents.wav",
    "ordinance_escape/libraries/avox/ambient/antenna_failure.wav",
    "ordinance_escape/libraries/avox/ambient/armory_bypass.wav",
    "ordinance_escape/libraries/avox/ambient/biohazard_warning.wav",
    "ordinance_escape/libraries/avox/ambient/cleanup_team.wav",
    "ordinance_escape/libraries/avox/ambient/containment_activated.wav",
    "ordinance_escape/libraries/avox/ambient/containment_breach.wav",
    "ordinance_escape/libraries/avox/ambient/containment_failure.wav",
    "ordinance_escape/libraries/avox/ambient/crew_sectore.wav",
    "ordinance_escape/libraries/avox/ambient/damage_control.wav",
    "ordinance_escape/libraries/avox/ambient/dimensional_containment.wav",
    "ordinance_escape/libraries/avox/ambient/dimensional_contamination.wav",
    "ordinance_escape/libraries/avox/ambient/dimensional_field.wav",
    "ordinance_escape/libraries/avox/ambient/elevator_failure.wav",
    "ordinance_escape/libraries/avox/ambient/energy_detonation.wav",
    "ordinance_escape/libraries/avox/ambient/energy_exchange.wav",
    "ordinance_escape/libraries/avox/ambient/energy_field.wav",
    "ordinance_escape/libraries/avox/ambient/evacuate_lambda.wav",
    "ordinance_escape/libraries/avox/ambient/evacuate_sectord.wav",
    "ordinance_escape/libraries/avox/ambient/evacuate_sectorc.wav",
    "ordinance_escape/libraries/avox/ambient/fire_team.wav",
    "ordinance_escape/libraries/avox/ambient/laser_green.wav",
    "ordinance_escape/libraries/avox/ambient/radiation_leak.wav",
    "ordinance_escape/libraries/avox/ambient/report_status.wav",
    "ordinance_escape/libraries/avox/ambient/rocket_disengaged.wav",
    "ordinance_escape/libraries/avox/ambient/security_sectord.wav",
    "ordinance_escape/libraries/avox/ambient/security_sectorc.wav",
    "ordinance_escape/libraries/avox/ambient/storage_evacuate.wav",
    "ordinance_escape/libraries/avox/ambient/topside_questioning.wav",
    "ordinance_escape/libraries/avox/ambient/turrets_activated.wav",
    "ordinance_escape/libraries/avox/ambient/uteam_sectord.wav"
}

-- Network string definition
if ( SERVER ) then
    util.AddNetworkString("ResonanceCascade_Trigger")
end

-- Client-side effects
if ( CLIENT ) then
    local cascadeStartTime = 0
    local currentShake = {
        startTime = 0,
        duration = 0,
        intensity = 0,
        active = false
    }

    -- Cascade shake sequence timing
    local SHAKE_SEQUENCE = {
        {delay = 0.5, duration = 2.0, intensity = 0.3},      -- 1. 0.3 intensity for 2 seconds
        {delay = 5.5, duration = 2.5, intensity = 0.2},    -- 2. 2 second pause, then 0.2 for 2s
        {delay = 9, duration = 2.0, intensity = 0.2},    -- 3. 2 second pause, then 0.2 for 2s
        {delay = 12.5, duration = 2.0, intensity = 0.2},   -- 4. 1.5 second pause, then 0.2 for 2s
        {delay = 27.5, duration = 2.0, intensity = 0.3}  -- 5. 14 second delay, then 0.15 for 2s
    }

    hook.Add("CalcView", "Escape_ResonanceCascade_Shake", function(ply, pos, angles, fov)
        if ( cascadeStartTime > 0 and currentShake.active ) then
            local elapsed = SysTime() - currentShake.startTime
            if ( elapsed < currentShake.duration ) then
                local progress = elapsed / currentShake.duration
                local intensity = currentShake.intensity * (1 - progress)

                -- Apply shake with proper intensity scaling
                local shakeX = math.random(-intensity, intensity)
                local shakeY = math.random(-intensity, intensity)
                local shakeZ = math.random(-intensity, intensity)

                pos = pos + Vector(shakeX, shakeY, shakeZ)
                angles = angles + Angle(shakeX * 0.5, shakeY * 0.5, shakeZ * 0.5)
            else
                currentShake.active = false
            end
        end

        return {
            origin = pos,
            angles = angles,
            fov = fov
        }
    end)

    function ResonanceCascade:StartCascadeSequence()
        cascadeStartTime = SysTime()
        currentShake.active = false

        for i, shake in ipairs(SHAKE_SEQUENCE) do
            timer.Simple(shake.delay, function()
                if ( cascadeStartTime > 0 ) then
                    currentShake.startTime = SysTime()
                    currentShake.duration = shake.duration
                    currentShake.intensity = shake.intensity
                    currentShake.active = true
                end
            end)
        end
    end

    function ResonanceCascade:StopCascadeSequence()
        cascadeStartTime = 0
        currentShake.active = false
    end

    function ResonanceCascade:PlayCascadeSound()
        surface.PlaySound("ordinance_escape/libraries/cascade.mp3")
    end

    function ResonanceCascade:PlayEnergyDetonation()
        surface.PlaySound("ordinance_escape/libraries/avox/ambient/energy_detonation.wav")
    end

    function ResonanceCascade:PlayAmbientTrack(trackPath)
        if ( trackPath ) then
            surface.PlaySound(trackPath)
        end
    end

    net.Receive("ResonanceCascade_Trigger", function()
        local eventType = net.ReadString()

        if ( eventType == "cascade_sequence" ) then
            ResonanceCascade:StartCascadeSequence()
            ResonanceCascade:PlayCascadeSound()
        elseif ( eventType == "cascade_stop" ) then
            ResonanceCascade:StopCascadeSequence()
        elseif ( eventType == "energy_detonation" ) then
            ResonanceCascade:PlayEnergyDetonation()
        elseif ( eventType == "ambient_track" ) then
            local trackPath = net.ReadString()
            ResonanceCascade:PlayAmbientTrack(trackPath)
        end
    end)

    -- Cleanup on round end
    hook.Add("RoundEnded", "ResonanceCascade_ClientRoundEnd", function()
        ResonanceCascade:StopCascadeSequence()
    end)

    hook.Add("RoundResetDueToPlayers", "ResonanceCascade_ClientRoundReset", function()
        ResonanceCascade:StopCascadeSequence()
    end)
end

-- Server-side event management
if ( SERVER ) then
    local cascadeTriggered = false
    local cascadeActive = false
    local ambientTracks = {}
    local ambientTimer = nil
    local cascadeTimer = nil
    local energyDetonationTriggered = false

    local function startCascadeEndTimer()
        if ( cascadeTimer ) then
            return
        end

        cascadeTimer = timer.Simple(ResonanceCascade.CascadeDuration, function()
            cascadeActive = false

            if ( not energyDetonationTriggered ) then
                energyDetonationTriggered = true
                net.Start("ResonanceCascade_Trigger")
                net.WriteString("energy_detonation")
                net.Broadcast()
            end

            ResonanceCascade:InitializeAmbientTracks()

            if ( AmbientMusic and AmbientMusic.StartAfterCascade ) then
                AmbientMusic:StartAfterCascade()
            end
        end)
    end

    hook.Add("RoundActive", "Escape_ResonanceCascade_RoundStart", function()
        cascadeTriggered = false
        cascadeActive = false
        energyDetonationTriggered = false

        timer.Simple(ResonanceCascade.CascadeDelay, function()
            if ( not cascadeTriggered ) then
                ResonanceCascade:TriggerCascadeEvent()
                cascadeTriggered = true
            end
        end)
    end)

    local function StopCascadeEffects(reason)
        cascadeTriggered = false
        cascadeActive = false
        energyDetonationTriggered = false

        -- Clean up cascade timers
        timer.Remove("ResonanceCascade_Shakes")
        if ( cascadeTimer ) then
            timer.Remove("ResonanceCascade_EndTimer")
            cascadeTimer = nil
        end

        -- Clean up ambient track timers
        if ( ambientTimer ) then
            timer.Remove("ResonanceCascade_AmbientTimer")
            ambientTimer = nil
        end

        -- Stop ambient music if it's playing
        if ( AmbientMusic and AmbientMusic.StopMusic ) then
            AmbientMusic:StopMusic()
        end

        ambientTracks = {}

        net.Start("ResonanceCascade_Trigger")
        net.WriteString("cascade_stop")
        net.Broadcast()

        GAMEMODE:Print("ResonanceCascade: " .. reason)
    end

    hook.Add("RoundEnded", "Escape_ResonanceCascade_RoundEnd", function()
        StopCascadeEffects("Round ended, stopped all effects")
    end)

    hook.Add("RoundResetDueToPlayers", "Escape_ResonanceCascade_RoundReset", function()
        StopCascadeEffects("Round reset due to insufficient players, stopped all effects")
    end)

    function ResonanceCascade:TriggerCascadeEvent()
        cascadeActive = true

        net.Start("ResonanceCascade_Trigger")
        net.WriteString("cascade_sequence")
        net.Broadcast()

        startCascadeEndTimer()
    end

    function ResonanceCascade:InitializeAmbientTracks()
        ambientTracks = table.Copy(self.AmbientTracks)

        for i = #ambientTracks, 2, -1 do
            local j = math.random(i)
            ambientTracks[i], ambientTracks[j] = ambientTracks[j], ambientTracks[i]
        end

        local firstDelay = math.random(self.AmbientMinDelay, self.AmbientMaxDelay)
        ambientTimer = timer.Create("ResonanceCascade_AmbientTimer", firstDelay, 1, function()
            ResonanceCascade:PlayNextAmbientTrack()
        end)
    end

    function ResonanceCascade:PlayNextAmbientTrack()
        if ( #ambientTracks > 0 ) then
            local trackPath = table.remove(ambientTracks, 1)

            -- Check if any player is in main menu before playing track
            local shouldPlay = true
            for _, ply in ipairs(player.GetAll()) do
                if ( ply:GetNWBool("InMainMenu", false) ) then
                    shouldPlay = false
                    break
                end
            end

            if ( shouldPlay ) then
                net.Start("ResonanceCascade_Trigger")
                net.WriteString("ambient_track")
                net.WriteString(trackPath)
                net.Broadcast()
            end

            if ( #ambientTracks > 0 ) then
                -- Get the duration of the current track
                local trackDuration = SoundDuration(trackPath) or 5.0 -- Default to 5 seconds if duration unknown
                local randomDelay = math.random(self.AmbientMinDelay, self.AmbientMaxDelay)
                local totalDelay = trackDuration + randomDelay

                ambientTimer = timer.Create("ResonanceCascade_AmbientTimer", totalDelay, 1, function()
                    ResonanceCascade:PlayNextAmbientTrack()
                end)
            else
                ambientTimer = nil
            end
        end
    end
end