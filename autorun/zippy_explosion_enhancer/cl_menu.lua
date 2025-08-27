---------------------------------------------------------------------------------------------------------------------------------=#
hook.Add("PopulateToolMenu", "PopulateToolMenu_ZExplosion", function() spawnmenu.AddToolMenuOption("Utilities", "Effects", "Explosion Replacer", "Explosion Replacer", "", "", function(panel)

    panel:Help("-- SERVER --")
    local checkbox = panel:CheckBox("Explosions", "zexplosionenhancer_explosion")
    function checkbox:OnChange( val )
        net.Start("ZExplosionToggle")
        net.WriteBool(val)
        net.SendToServer()
    end
    panel:CheckBox("Combine Ball Explosions", "zexplosionenhancer_comball_explosion")

    panel:Help("\n-- CLIENT --")
    panel:CheckBox("Delay Sound", "zexplosionenhancer_sound_delay")
    panel:NumSlider("Sound Volume", "zexplosionenhancer_customsound_volume", 0, 1, 2)
    panel:NumSlider("Extra Shake Amplidude", "zexplosionenhancer_customshake_amplitude", 0, 16, 0)

end) end)
---------------------------------------------------------------------------------------------------------------------------------=#