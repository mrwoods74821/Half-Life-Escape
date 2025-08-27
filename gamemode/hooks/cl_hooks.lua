DEFINE_BASECLASS("gamemode_base")

function GM:InitPostEntity()
    self.Client = LocalPlayer()
end

function GM:OnPauseMenuShow()
    -- If the main menu is already open, close it
    if ( self.MainMenu and self.MainMenu:IsVisible() ) then
        self.MainMenu:Remove()
    else
        self.MainMenu = vgui.Create("MainMenu")
        self.MainMenu:SkipIntro()
        return false
    end
end

function GM:PlayerReady(client)
    -- Hello, this is a placeholder for the PlayerReady hook.
end

local hide = {
    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
    ["CHudAmmo"] = true,
    ["CHudSecondaryAmmo"] = true,
    ["CHudDamageIndicator"] = true,
    ["CHudHintDisplay"] = true,
    ["CHudCrosshair"] = true
}

function GM:HUDShouldDraw(name)
    if ( hide[name] ) then
        return false
    end

    return BaseClass.HUDShouldDraw(self, name)
end