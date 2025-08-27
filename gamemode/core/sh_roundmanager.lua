-- Round Manager System
-- Combines round management and timer functionality

-- Define global round states
ROUND_WAITING_FOR_PLAYERS = 1
ROUND_STARTING = 2
ROUND_ACTIVE = 3
ROUND_ENDED = 4

ROUND_DATA = {
    [ROUND_WAITING_FOR_PLAYERS] = {
        name = "Waiting for Players",
        description = "The round is waiting for enough players to start."
    },
    [ROUND_STARTING] = {
        name = "Starting",
        description = "The round is starting, players should prepare."
    },
    [ROUND_ACTIVE] = {
        name = "Active",
        description = "The round is currently active, players can play."
    },
    [ROUND_ENDED] = {
        name = "Ended",
        description = "The round has ended, players can review results."
    }
}

-- Define additional round stages
STAGE_EARLY_GAME = 1
STAGE_MID_GAME = 2
STAGE_LATE_GAME = 3

STAGE_DATA = {
    [STAGE_EARLY_GAME] = {
        name = "Early Game",
        description = "The initial phase of the round, players are gearing up."
    },
    [STAGE_MID_GAME] = {
        name = "Mid Game",
        description = "The round is in full swing, players are actively engaging."
    },
    [STAGE_LATE_GAME] = {
        name = "Late Game",
        description = "The round is nearing its end, players are finalizing their strategies."
    }
}

RoundManager = {
    ReadyPlayers = {},
    MinPlayers = 1,
    Current = ROUND_WAITING_FOR_PLAYERS,
    Stage = {
        Current = STAGE_EARLY_GAME,
        LastIncrement = 0,
        IncrementInterval = 60, -- Time in seconds to increment stage
    },
    Timer = {
        Active = false,
        TimeLeft = 0,
        Duration = 60,
        OnComplete = nil
    }
}

-- Serverside logic
if ( SERVER ) then
    util.AddNetworkString("RoundEndedNotification")
    function RoundManager.Timer:Network()
        if ( !self.Active ) then return end

        self.Current = ROUND_STARTING
        self.TimeLeft = timer.RepsLeft("RoundTimer_Countdown")

        net.Start("RoundStartTimer")
            net.WriteInt(self.TimeLeft, 8)
        net.Broadcast()

        if ( self.TimeLeft <= 0 ) then
            self:Complete()
        elseif ( self.TimeLeft <= 5 ) then
            net.Start("RoundTimerCountdown")
                net.WriteBool(true) -- true for button17 sound
            net.Broadcast()
        elseif ( self.TimeLeft <= 10 ) then
            net.Start("RoundTimerCountdown")
                net.WriteBool(false) -- false for blip1 sound
            net.Broadcast()
        end
    end

    -- Timer Functions
    function RoundManager.Timer:Start(duration, onComplete)
        if ( self.Active ) then return false end

        self.Active = true
        self.Duration = duration or 60
        self.TimeLeft = self.Duration
        self.OnComplete = onComplete

        GAMEMODE:Print("RoundTimer: Starting " .. self.Duration .. " second countdown")

        timer.Create("RoundTimer_Countdown", 1, self.Duration, function()
            self:Network()
        end)

        return true
    end

    function RoundManager.Timer:Stop()
        if ( !self.Active ) then return false end

        self.Active = false
        timer.Remove("RoundTimer_Countdown")

        net.Start("RoundStartTimer")
            net.WriteInt(-1, 8)
        net.Broadcast()

        GAMEMODE:Print("RoundTimer: Timer stopped")
        return true
    end

    function RoundManager.Timer:Complete()
        if !self.Active then return false end

        self.Active = false
        timer.Remove("RoundTimer_Countdown")

        GAMEMODE:Print("RoundTimer: Timer completed")

        if self.OnComplete then
            self.OnComplete()
        end

        return true
    end

    function RoundManager.Timer:Reset()
        self.Active = false
        self.TimeLeft = 0
        self.Duration = 60
        self.OnComplete = nil

        GAMEMODE:Print("RoundTimer: Timer reset")
    end

    -- Round Manager Functions
    local function CheckAllPlayersReady()
        local players = player.GetAll()
        if #players == 0 then return false end
        if #players < RoundManager.MinPlayers then return false end

        for _, client in ipairs(players) do
            if !RoundManager.ReadyPlayers[client:SteamID64()] then
                return false
            end
        end

        return true
    end

    -- Update round state when starting a round
    local function StartRound()
        if RoundManager.Current == ROUND_ACTIVE then return end

        RoundManager.Current = ROUND_STARTING
        hook.Run("RoundStarting") -- Notify other systems that the round is starting
        GAMEMODE:Print("RoundManager: Starting round - all players ready")

        RoundManager.Timer:Start(60, function()
            RoundManager.Current = ROUND_ACTIVE
            RoundManager.Stage.LastIncrement = CurTime()
            RoundManager.Stage.Current = STAGE_EARLY_GAME -- Set initial stage to early game

            net.Start("RoundActive")
            net.Broadcast()

            hook.Run("RoundActive")

            GAMEMODE:Print("RoundManager: Round timer completed, starting gameplay")
        end)
    end

    local function IncrementStage()
        if RoundManager.Current != ROUND_ACTIVE then return end

        if RoundManager.Stage.Current < STAGE_LATE_GAME then
            RoundManager.Stage.Current = RoundManager.Stage.Current + 1

            net.Start("RoundStageIncrement")
                net.WriteInt(RoundManager.Stage.Current, 8)
            net.Broadcast()

            hook.Run("RoundStageIncremented", RoundManager.Stage.Current) -- Notify other systems that the stage has been incremented

            GAMEMODE:Print("RoundManager: Stage incremented to " .. RoundManager.Stage.Current)
        else
            GAMEMODE:Print("RoundManager: Stage increment ignored, exceeds STAGE_LATE_GAME")
        end
    end

    local function ResetRound()
        RoundManager.ReadyPlayers = {}
        RoundManager.Current = ROUND_WAITING_FOR_PLAYERS
        hook.Run("RoundReset") -- Notify other systems that the round has been reset
        GAMEMODE:Print("RoundManager: Round state reset")
    end

    local function EndRound(reason)
        -- Prevent multiple round endings
        if RoundManager.Current == ROUND_ENDED then return end
        
        RoundManager.Current = ROUND_ENDED
        RoundManager.ReadyPlayers = {}
        RoundManager.EndReason = reason or "Round Ended"
        hook.Run("RoundEnded") -- Notify other systems that the round has ended
        GAMEMODE:Print("RoundManager: Round has ended - " .. (reason or "Unknown"))

        -- Send round ended notification to all clients
        net.Start("RoundEndedNotification")
        net.WriteString(reason or "Round Ended")
        net.Broadcast()

        -- Play round end sound for all players
        for _, ply in ipairs(player.GetAll()) do
            ply:EmitSound("ordinance_escape/roundend.mp3")
        end

        -- Delay the reset by 36 seconds to match the audio length
        timer.Simple(36, function()
            ResetRound()
        end)
    end

    local nextThink = 0
    hook.Add("Think", "RoundManager_Think", function()
        if CurTime() < nextThink then return end
        nextThink = CurTime() + 1

        if RoundManager.Current == ROUND_WAITING_FOR_PLAYERS then
            for _, client in player.Iterator() do
                if !IsValid(client) or !client:Alive() or client:Team() != TEAM_UNASSIGNED then continue end

                local steamID64 = client:SteamID64()
                if !RoundManager.ReadyPlayers[steamID64] then
                    RoundManager.ReadyPlayers[steamID64] = true
                end
            end

            if CheckAllPlayersReady() then
                StartRound()
            end
        elseif RoundManager.Current == ROUND_STARTING then
            -- Check if we are below the minimum player count
            local players = player.GetAll()
            if #players < RoundManager.MinPlayers then
                RoundManager.Timer:Stop()
                ResetRound()
                hook.Run("RoundResetDueToPlayers") -- Notify other systems that the round was reset due to insufficient players
                GAMEMODE:Print("RoundManager: Not enough players, resetting round")
            end
        elseif RoundManager.Current == ROUND_ACTIVE then
            -- Check if enough time has passed to increment the stage
            if CurTime() - RoundManager.Stage.LastIncrement >= RoundManager.Stage.IncrementInterval then
                IncrementStage()
                RoundManager.Stage.LastIncrement = CurTime() -- Reset last increment time for next stage increment
            end

            -- Check win conditions
            local blackMesaCount = {}
            local hecuCount = {}
            
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) and ply:Alive() then
                    local team = ply:Team()
                    if team == TEAM_OFFICE or team == TEAM_MAINTENANCE or team == TEAM_SCIENTIST or team == TEAM_SECURITY then
                        blackMesaCount = blackMesaCount + 1
                    elseif team == TEAM_HECU then
                        hecuCount = hecuCount + 1
                    end
                end
            end
            
            -- Check win conditions
            if hecuCount == 0 and blackMesaCount > 0 then
                EndRound("Black Mesa Victory")
            elseif blackMesaCount == 0 and hecuCount > 0 then
                EndRound("HECU Victory")
            elseif hecuCount == 0 and blackMesaCount == 0 then
                EndRound("Stalemate")
            end
        elseif RoundManager.Current == ROUND_ENDED then
            -- Don't check player count when round is already ended
            -- Let the timer complete the full 34 seconds
        end
    end)

    hook.Add("PlayerDisconnected", "RoundManager_PlayerDisconnect", function(client)
        RoundManager.ReadyPlayers[client:SteamID64()] = nil

        if RoundManager.Current == ROUND_ACTIVE then
            local players = player.GetAll()
            if #players < RoundManager.MinPlayers then
                RoundManager.Timer:Stop()
                ResetRound()
                hook.Run("RoundResetDueToPlayers") -- Notify other systems that the round was reset due to insufficient players
                GAMEMODE:Print("RoundManager: Not enough players, resetting round")
            end
        elseif RoundManager.Current == ROUND_ENDED then
            -- Don't reset round when it's already ended
            -- Let the timer complete the full 34 seconds
        end
    end)

    -- Add a force start command for admins
    concommand.Add("roundmanager_forcestart", function(client, command, args)
        if !IsValid(client) or !client:IsAdmin() then
            client:ChatPrint("You do not have permission to use this command.")
            return
        end

        if RoundManager.Current != ROUND_WAITING_FOR_PLAYERS then
            client:ChatPrint("The round is already active.")
            return
        end

        if args[1] then
            timer.Remove("RoundTimer_Countdown")

            RoundManager.Current = ROUND_ACTIVE
            RoundManager.Stage.LastIncrement = CurTime()
            RoundManager.Stage.Current = STAGE_EARLY_GAME -- Set initial stage to early game

            net.Start("RoundActive")
            net.Broadcast()

            hook.Run("RoundActive")

            GAMEMODE:Print("RoundManager: Round timer completed, starting gameplay")
            return
        end

        GAMEMODE:Print("RoundManager: Admin " .. client:Nick() .. " force-started the round.")
        StartRound()
    end)

    concommand.Add("roundmanager_end", function(client)
        if !IsValid(client) or !client:IsAdmin() then
            client:ChatPrint("You do not have permission to use this command.")
            return
        end

        if RoundManager.Current == ROUND_ENDED then
            client:ChatPrint("The round is already ended.")
            return
        end

        GAMEMODE:Print("RoundManager: Admin " .. client:Nick() .. " ended the round.")
        EndRound("Admin Ended Round")
    end)

    if ( timer.Exists("RoundTimer_Countdown") ) then
        timer.Remove("RoundTimer_Countdown")
    end
end

-- Client-Side Logic
if ( CLIENT ) then
    net.Receive("RoundStartTimer", function()
        local timeLeft = net.ReadInt(8)
        if timeLeft == -1 then
            RoundManager.Current = ROUND_WAITING_FOR_PLAYERS
            RoundManager.Timer.Active = false
        else
            RoundManager.Current = ROUND_STARTING
            RoundManager.Timer.Active = true
            RoundManager.Timer.TimeLeft = timeLeft
        end
    end)

    net.Receive("RoundTimerCountdown", function()
        local useButton17 = net.ReadBool()
        if useButton17 then
            surface.PlaySound("buttons/blip1.wav")
            surface.PlaySound("buttons/button17.wav")
        else
            surface.PlaySound("buttons/blip1.wav")
        end
    end)

    net.Receive("RoundComplete", function()
        RoundManager.Current = ROUND_ENDED
        RoundManager.Timer.Active = false

        GAMEMODE:Print("RoundManager: Round completed")
    end)

    net.Receive("RoundActive", function()
        RoundManager.Current = ROUND_ACTIVE
        RoundManager.Stage.LastIncrement = CurTime()
        RoundManager.Stage.Current = STAGE_EARLY_GAME -- Set initial stage to early game
        RoundManager.Timer.Active = false
        RoundManager.Timer.TimeLeft = 0
    end)

    net.Receive("RoundStageIncrement", function()
        local newStage = net.ReadInt(8)
        if newStage <= STAGE_LATE_GAME then
            RoundManager.Stage.Current = newStage
            GAMEMODE:Print("RoundManager: Stage incremented to " .. RoundManager.Stage.Current)

            hook.Run("RoundStageIncremented", RoundManager.Stage.Current) -- Notify other systems that the stage has been incremented
        else
            GAMEMODE:Print("RoundManager: Stage increment ignored, exceeds STAGE_LATE_GAME")
        end
    end)

    local roundEndedStartTime = 0
    local roundEndReason = ""

    net.Receive("RoundEndedNotification", function()
        roundEndedStartTime = CurTime()
        roundEndReason = net.ReadString()
    end)

    local function DrawRoundTimer()
        if RoundManager.Current != ROUND_STARTING then return end

        -- Don't show timer if player is in main menu
        if LocalPlayer():GetNWBool("InMainMenu", false) then return end

        local centerX = ScrW() / 2
        local topY = ScreenScaleH(16)

        local minutes = math.floor(RoundManager.Timer.TimeLeft / 60)
        local seconds = RoundManager.Timer.TimeLeft % 60
        local timeText = string.format("%02d:%02d", minutes, seconds)

        draw.SimpleTextShadow(timeText, "RoundTimerRegular", centerX, topY, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        topY = topY + draw.GetFontHeight("RoundTimerRegular") - ScreenScaleH(4)

        local subtitleText = "ROUND STARTING"
        draw.SimpleTextShadow(subtitleText, "RoundTimerSmall", centerX, topY, Color(255, 255, 255, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- Use global round states in client-side logic
    local function DrawWaitingForPlayers()
        if RoundManager.Current != ROUND_WAITING_FOR_PLAYERS then return end

        -- Don't show waiting message if player is in main menu
        if LocalPlayer():GetNWBool("InMainMenu", false) then return end

        local centerX = ScrW() / 2
        local topY = ScreenScaleH(8)

        local waitingForPlayers = "WAITING FOR PLAYERS"
        local dotCount = math.floor(CurTime() % 4)
        local dots = string.rep(".", dotCount)
        waitingForPlayers = waitingForPlayers .. dots
        draw.SimpleTextShadow(waitingForPlayers, "RoundTimerSmall", centerX, topY, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        topY = topY + draw.GetFontHeight("RoundTimerSmall") - ScreenScaleH(2)

        local currentPlayers = #player.GetAll()
        local requiredPlayers = RoundManager.MinPlayers or 4
        local playersText = string.format("Current Players: %d / %d", currentPlayers, requiredPlayers)

        draw.SimpleTextShadow(playersText, "RoundTimerTiny", centerX, topY, Color(255, 255, 255, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
    end

    local function DrawRoundEnded()
        if ( roundEndedStartTime == 0 ) then return end

        local elapsed = CurTime() - roundEndedStartTime
        if ( elapsed > 36 ) then
            roundEndedStartTime = 0
            return
        end

        local scrW = ScrW()
        local scrH = ScrH()
        local centerX = scrW / 2
        local centerY = scrH / 2

        -- Draw victory message
        local victoryText = roundEndReason ~= "" and roundEndReason or "ROUND ENDED"
        local textColor = Color(255, 50, 50, 255)
        
        -- Set color based on victory type
        if roundEndReason == "Black Mesa Victory" then
            textColor = Color(0, 150, 255, 255)
        elseif roundEndReason == "HECU Victory" then
            textColor = Color(255, 100, 0, 255)
        elseif roundEndReason == "Stalemate" then
            textColor = Color(150, 150, 150, 255)
        end
        
        draw.SimpleTextShadow(victoryText, "RoundTimerLarge", centerX, centerY, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3)

        -- Draw countdown text below
        local timeLeft = math.floor(36 - elapsed)
        local countdownText = "Returning to Lobby in " .. timeLeft
        local textY = centerY + draw.GetFontHeight("RoundTimerLarge") + ScreenScaleH(16)
        draw.SimpleTextShadow(countdownText, "RoundTimerSmall", centerX, textY, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
    end

    local function DrawDeveloperInfo()
        -- Don't show developer info if player is in main menu
        if LocalPlayer():GetNWBool("InMainMenu", false) then return end

        local scrH = ScrH()
        local bottomY = scrH - ScreenScaleH(8)
        local leftX = ScreenScaleH(8)

        local roundState = RoundManager.Current or ROUND_WAITING_FOR_PLAYERS
        local roundStateText = "Round State: " .. (ROUND_DATA[roundState] and ROUND_DATA[roundState].name or "UNKNOWN")
        draw.SimpleTextOutlined(roundStateText, "DeveloperSmall", leftX, bottomY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)

        bottomY = bottomY - draw.GetFontHeight("DeveloperSmall")

        local stage = RoundManager.Stage.Current or STAGE_EARLY_GAME
        local stageText = "Stage: " .. (STAGE_DATA[stage] and STAGE_DATA[stage].name or "UNKNOWN")
        draw.SimpleTextOutlined(stageText, "DeveloperSmall", leftX, bottomY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)

        bottomY = bottomY - draw.GetFontHeight("DeveloperSmall")

        local timerActiveText = "Timer Active: " .. (RoundManager.Timer.Active and "YES" or "NO")
        draw.SimpleTextOutlined(timerActiveText, "DeveloperSmall", leftX, bottomY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)

        bottomY = bottomY - draw.GetFontHeight("DeveloperSmall")

        local timeLeftText = "Time Left: " .. (RoundManager.Timer.TimeLeft or 0) .. " seconds"
        draw.SimpleTextOutlined(timeLeftText, "DeveloperSmall", leftX, bottomY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)

        bottomY = bottomY - draw.GetFontHeight("DeveloperSmall")

        local minPlayersText = "Min Players: " .. (RoundManager.MinPlayers or 0)
        draw.SimpleTextOutlined(minPlayersText, "DeveloperSmall", leftX, bottomY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)

        bottomY = bottomY - draw.GetFontHeight("DeveloperSmall")

        local readyPlayersText = "Ready Players: " .. table.Count(RoundManager.ReadyPlayers or {})
        draw.SimpleTextOutlined(readyPlayersText, "DeveloperSmall", leftX, bottomY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)
    end

    hook.Add("HUDPaint", "RoundTimer_Draw", DrawRoundTimer)
    hook.Add("HUDPaint", "RoundWaitingForPlayers_Draw", DrawWaitingForPlayers)
    hook.Add("HUDPaint", "RoundEnded_Draw", DrawRoundEnded)
    hook.Add("HUDPaint", "RoundDeveloperInfo_Draw", DrawDeveloperInfo)
end
