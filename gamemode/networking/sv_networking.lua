util.AddNetworkString("AmbientMusic")
util.AddNetworkString("AmbientMusicNext")
util.AddNetworkString("AmbientMusicStop")
util.AddNetworkString("AmbientMusicVolume")
util.AddNetworkString("ClientReady")
util.AddNetworkString("MainMenuClosed")
util.AddNetworkString("MainMenuOpened")
util.AddNetworkString("MapSceneStart")
util.AddNetworkString("MapSceneStop")
util.AddNetworkString("PlayerReady")
util.AddNetworkString("RoleAssignment")
util.AddNetworkString("RoundActive")
util.AddNetworkString("RoundStageIncrement")
util.AddNetworkString("RoundStartTimer")
util.AddNetworkString("RoundTimerCountdown")
util.AddNetworkString("StartRound")

net.Receive("MainMenuOpened", function(len, client)
    if ( !IsValid(client) ) then return end

    if ( client:GetNWBool("InMainMenu", false) == true ) then
        print("MainMenu: Player is already in the main menu")
        return
    end

    client:SetNWBool("InMainMenu", true)

    MapScene:Start(client)

    hook.Run("PlayerOpenedMainMenu", client)
end)

net.Receive("MainMenuClosed", function(len, client)
    if ( !IsValid(client) ) then return end

    if ( client:GetNWBool("InMainMenu", false) == false ) then
        print("MainMenu: Player is not in the main menu")
        return
    end

    client:SetNWBool("InMainMenu", false)

    MapScene:Stop(client)

    hook.Run("PlayerClosedMainMenu", client)
end)

net.Receive("AmbientMusicNext", function(len, client)
    if ( !IsValid(client) ) then return end

    -- Only allow server to request next track
    if ( client:IsListenServerHost() ) then
        AmbientMusic:NextTrack()
    end
end)