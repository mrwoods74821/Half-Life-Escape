-- Ambient Music System
-- Handles background music and audio for the gamemode

local AmbientMusic = {
    Tracks = {
        "sound/music/BS_Half-Life12.mp3",
        "sound/music/BS_Half-Life14.mp3",
        "sound/music/BS_Prospero01.mp3",
        "sound/music/half-life04.mp3",
        "sound/music/half-life05.mp3",
        "sound/music/half-life07.mp3",
        "sound/music/half-life09.mp3",
        "sound/music/half-life10.mp3",
        "sound/music/half-life14.mp3",
        "sound/music/prospero01_0.mp3",
        "sound/music/prospero01_a.mp3",
        "sound/music/prospero01_b.mp3",
        "sound/music/prospero01_c.mp3",
        "sound/music/prospero01_d.mp3",
        "sound/music/prospero02.mp3",
        "sound/music/prospero03.mp3",
        "sound/music/prospero04.mp3",
        "sound/music/prospero05.mp3",
        "sound/music/Danger Rises.mp3",
        "sound/music/Fright.mp3",
        "sound/music/Lost in Thought.mp3",
        "sound/music/Name.mp3",
        "sound/music/Open the Valve.mp3",
        "sound/music/Orbit.mp3",
        "sound/music/Run.mp3",
        "sound/music/The Beginning.mp3",
        "sound/music/Trample.mp3"
    },
    ShuffledTracks = {},
    CurrentTrack = nil,
    CurrentChannel = nil,
    Volume = 0.5,
    IsPlaying = false,
    FadeTime = 2.0,
    CrossfadeTime = 1.0
}

-- Server-side logic
if ( SERVER ) then
    function AmbientMusic:Initialize()
        -- Create shuffled track list
        self.ShuffledTracks = table.Copy(self.Tracks)
        self:ShuffleTracks()
        
        print("AmbientMusic: Initialized with " .. #self.Tracks .. " tracks")
    end

    function AmbientMusic:ShuffleTracks()
        for i = #self.ShuffledTracks, 2, -1 do
            local j = math.random(i)
            self.ShuffledTracks[i], self.ShuffledTracks[j] = self.ShuffledTracks[j], self.ShuffledTracks[i]
        end
        print("AmbientMusic: Tracks shuffled")
    end

    function AmbientMusic:StartMusic()
        if self.IsPlaying then return end
        
        self.IsPlaying = true
        self.CurrentTrack = 1
        
        -- Check if any player is in main menu before playing track
        local shouldPlay = true
        for _, ply in ipairs(player.GetAll()) do
            if ( ply:GetNWBool("InMainMenu", false) ) then
                shouldPlay = false
                break
            end
        end
        
        if ( shouldPlay ) then
            net.Start("AmbientMusic")
                net.WriteString(self.ShuffledTracks[self.CurrentTrack])
                net.WriteFloat(self.Volume)
            net.Broadcast()
        end
        
        -- Set up timer for next track
        local trackDuration = SoundDuration(self.ShuffledTracks[self.CurrentTrack])
        timer.Create("AmbientMusic_NextTrack", trackDuration, 1, function()
            if AmbientMusic.IsPlaying then
                AmbientMusic:NextTrack()
            end
        end)
        
        print("AmbientMusic: Started playing track " .. self.CurrentTrack .. ": " .. self.ShuffledTracks[self.CurrentTrack])
    end

    function AmbientMusic:StopMusic()
        if not self.IsPlaying then return end
        
        self.IsPlaying = false
        self.CurrentTrack = nil
        
        -- Clean up timer
        timer.Remove("AmbientMusic_NextTrack")
        
        net.Start("AmbientMusicStop")
        net.Broadcast()
        
        print("AmbientMusic: Music stopped")
    end

    function AmbientMusic:NextTrack()
        if not self.IsPlaying then return end
        
        self.CurrentTrack = self.CurrentTrack + 1
        
        -- If we've played all tracks, reshuffle and start over
        if self.CurrentTrack > #self.ShuffledTracks then
            self:ShuffleTracks()
            self.CurrentTrack = 1
        end
        
        -- Check if any player is in main menu before playing track
        local shouldPlay = true
        for _, ply in ipairs(player.GetAll()) do
            if ( ply:GetNWBool("InMainMenu", false) ) then
                shouldPlay = false
                break
            end
        end
        
        if ( shouldPlay ) then
            net.Start("AmbientMusic")
                net.WriteString(self.ShuffledTracks[self.CurrentTrack])
                net.WriteFloat(self.Volume)
            net.Broadcast()
        end
        
        -- Set up timer for next track
        local trackDuration = SoundDuration(self.ShuffledTracks[self.CurrentTrack])
        timer.Create("AmbientMusic_NextTrack", trackDuration, 1, function()
            if AmbientMusic.IsPlaying then
                AmbientMusic:NextTrack()
            end
        end)
        
        print("AmbientMusic: Playing track " .. self.CurrentTrack .. ": " .. self.ShuffledTracks[self.CurrentTrack])
    end

    function AmbientMusic:SetVolume(volume)
        self.Volume = math.Clamp(volume, 0.0, 1.0)
        
        net.Start("AmbientMusicVolume")
            net.WriteFloat(self.Volume)
        net.Broadcast()
        
        print("AmbientMusic: Volume set to " .. self.Volume)
    end

    -- Function to start music after cascade finishes
    function AmbientMusic:StartAfterCascade()
        AmbientMusic:StartMusic()
    end

    -- Initialize on gamemode load
    AmbientMusic:Initialize()

    -- Hook for round start - wait for cascade to finish
    hook.Add("RoundActive", "AmbientMusic_RoundStart", function()
        -- Don't start immediately, wait for cascade to finish
        -- The resonance cascade will trigger ambient music when it's done
    end)

    hook.Add("RoundEnded", "AmbientMusic_RoundEnd", function()
        AmbientMusic:StopMusic()
    end)
    
    hook.Add("RoundResetDueToPlayers", "AmbientMusic_RoundReset", function()
        AmbientMusic:StopMusic()
    end)

    -- Admin commands
    concommand.Add("ambientmusic_start", function(client)
        if IsValid(client) and not client:IsAdmin() then
            client:ChatPrint("You do not have permission to use this command.")
            return
        end
        
        AmbientMusic:StartMusic()
    end)

    concommand.Add("ambientmusic_stop", function(client)
        if IsValid(client) and not client:IsAdmin() then
            client:ChatPrint("You do not have permission to use this command.")
            return
        end
        
        AmbientMusic:StopMusic()
    end)

    concommand.Add("ambientmusic_next", function(client)
        if IsValid(client) and not client:IsAdmin() then
            client:ChatPrint("You do not have permission to use this command.")
            return
        end
        
        AmbientMusic:NextTrack()
    end)

    concommand.Add("ambientmusic_volume", function(client, cmd, args)
        if IsValid(client) and not client:IsAdmin() then
            client:ChatPrint("You do not have permission to use this command.")
            return
        end
        
        local volume = tonumber(args[1])
        if volume then
            AmbientMusic:SetVolume(volume)
        else
            client:ChatPrint("Usage: ambientmusic_volume <0.0-1.0>")
        end
    end)
end

-- Client-side logic
if ( CLIENT ) then
    local currentChannel = nil
    local nextChannel = nil
    local fadeStartTime = 0
    local fadeDuration = 0
    local fadeType = "none" -- "in", "out", "crossfade"
    local nextTrack = nil
    local nextVolume = 0
    local currentTrackPath = nil

    function AmbientMusic:PlayTrack(trackPath, volume)
        currentTrackPath = trackPath
        
        if currentChannel and IsValid(currentChannel) then
            -- Start crossfade
            fadeType = "crossfade"
            fadeStartTime = SysTime()
            fadeDuration = self.CrossfadeTime
            nextTrack = trackPath
            nextVolume = volume
            
            -- Start new track at 0 volume
            sound.PlayFile(trackPath, "noblock", function(channel)
                if IsValid(channel) then
                    nextChannel = channel
                    channel:SetVolume(0)
                    channel:EnableLooping(false)
                end
            end)
        else
            -- Start fresh track with fade in
            sound.PlayFile(trackPath, "noblock", function(channel)
                if IsValid(channel) then
                    currentChannel = channel
                    channel:SetVolume(0)  -- Start at 0 volume
                    channel:EnableLooping(false)
                    
                    -- Start fade in
                    fadeType = "in"
                    fadeStartTime = SysTime()
                    fadeDuration = self.FadeTime
                    
                    -- Server handles track progression automatically
                end
            end)
        end
    end

    function AmbientMusic:StopTrack()
        if currentChannel and IsValid(currentChannel) then
            fadeType = "out"
            fadeStartTime = SysTime()
            fadeDuration = self.FadeTime
        end
    end

    function AmbientMusic:UpdateFade()
        if fadeType == "none" then return end
        
        local elapsed = SysTime() - fadeStartTime
        local progress = math.Clamp(elapsed / fadeDuration, 0, 1)
        
        if fadeType == "in" then
            if currentChannel and IsValid(currentChannel) then
                currentChannel:SetVolume(self.Volume * progress)
            end
            
            if progress >= 1.0 then
                fadeType = "none"
            end
        elseif fadeType == "out" then
            if currentChannel and IsValid(currentChannel) then
                currentChannel:SetVolume(self.Volume * (1 - progress))
            end
            
            if progress >= 1.0 then
                if currentChannel and IsValid(currentChannel) then
                    currentChannel:Stop()
                end
                currentChannel = nil
                fadeType = "none"
            end
        elseif fadeType == "crossfade" then
            if currentChannel and IsValid(currentChannel) then
                currentChannel:SetVolume(self.Volume * (1 - progress))
            end
            
            if nextChannel and IsValid(nextChannel) then
                nextChannel:SetVolume(self.Volume * progress)
            end
            
            if progress >= 1.0 then
                if currentChannel and IsValid(currentChannel) then
                    currentChannel:Stop()
                end
                currentChannel = nextChannel
                nextChannel = nil
                fadeType = "none"
                
                -- Server handles track progression automatically
            end
        end
    end

    -- Network receivers
    net.Receive("AmbientMusic", function()
        local trackPath = net.ReadString()
        local volume = net.ReadFloat()
        
        AmbientMusic.Volume = volume
        AmbientMusic:PlayTrack(trackPath, volume)
    end)

    net.Receive("AmbientMusicStop", function()
        AmbientMusic:StopTrack()
    end)

    net.Receive("AmbientMusicVolume", function()
        local volume = net.ReadFloat()
        AmbientMusic.Volume = volume
        
        if currentChannel and IsValid(currentChannel) then
            currentChannel:SetVolume(volume)
        end
    end)

    -- Think function for fade updates
    hook.Add("Think", "AmbientMusic_Think", function()
        AmbientMusic:UpdateFade()
    end)

    -- Cleanup on disconnect
    hook.Add("OnReloaded", "AmbientMusic_Cleanup", function()
        if currentChannel and IsValid(currentChannel) then
            currentChannel:Stop()
        end
        if nextChannel and IsValid(nextChannel) then
            nextChannel:Stop()
        end
    end)

    -- Cleanup on round end
    hook.Add("RoundEnded", "AmbientMusic_ClientRoundEnd", function()
        if currentChannel and IsValid(currentChannel) then
            currentChannel:Stop()
            currentChannel = nil
        end
        if nextChannel and IsValid(nextChannel) then
            nextChannel:Stop()
            nextChannel = nil
        end
        fadeType = "none"
    end)

    hook.Add("RoundResetDueToPlayers", "AmbientMusic_ClientRoundReset", function()
        if currentChannel and IsValid(currentChannel) then
            currentChannel:Stop()
            currentChannel = nil
        end
        if nextChannel and IsValid(nextChannel) then
            nextChannel:Stop()
            nextChannel = nil
        end
        fadeType = "none"
    end)
end

-- Make AmbientMusic globally accessible
_G.AmbientMusic = AmbientMusic