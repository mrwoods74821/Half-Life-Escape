net.Receive("ClientReady", function(len)
    GAMEMODE.Client:SetCustomCollisionCheck(true)
    GAMEMODE.Client:CollisionRulesChanged()
    GAMEMODE.MainMenu = vgui.Create("MainMenu")
end)

net.Receive("MapSceneStart", function(len)
    MapScene:Start(GAMEMODE.Client)
end)

net.Receive("MapSceneStop", function(len)
    MapScene:Stop(GAMEMODE.Client)
end)