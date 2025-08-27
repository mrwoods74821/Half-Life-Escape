local gradientLeft = Material("vgui/gradient-l")
local gradientDown = Material("vgui/gradient-d")
local logo = Material("materials/dayflare/ordinance_escape/ordinance_escape.png", "smooth mips noclamp")
local logoSize = math.min(ScreenScale(196), ScreenScaleH(196))

DEFINE_BASECLASS("EditablePanel")

local PANEL = {}

function PANEL:Init()
    if ( IsValid(GAMEMODE.MainMenu) ) then
        GAMEMODE.MainMenu:Remove()
    end

    GAMEMODE.MainMenu = self

    net.Start("MainMenuOpened")
    net.SendToServer()

    local scrW, scrH = ScrW(), ScrH()

    self:SetPos(0, 0)
    self:SetSize(scrW, scrH)
    self:MakePopup()

    self.buttons = self:Add("EditablePanel")
    self.buttons:SetWide(scrW / 4)
    self.buttons:Dock(LEFT)
    self.buttons:DockMargin(ScreenScale(32), ScreenScaleH(16) + logoSize, ScreenScale(16), ScreenScaleH(32))

    self:Populate()

    hook.Add("HUDShouldDraw", "MainMenu_HideChat", function(name)
        if ( name == "CHudChat" ) then
            return false
        end
    end)

    -- Start menu music after logo animation completes
    self.musicStartTime = SysTime() + 6.0  -- Logo animation duration (increased for delay)
end

function PANEL:Populate()
    local scrW, scrH = ScrW(), ScrH()

    local logoPanel = self:Add("DPanel")
    -- Animation properties
    logoPanel.StartTime = SysTime() + 1.0  -- 1 second delay
    logoPanel.AnimationDuration = 5.0  -- Increased for delay
    logoPanel.FadeInDuration = 0.5
    logoPanel.HoldDuration = 2.0
    logoPanel.MoveDuration = 1.5

    -- True dead center position for all resolutions
    local centerX = scrW / 2 - (logoSize * 1.5) / 2
    local centerY = scrH / 2 - (logoSize * 1.5) / 2

    -- Final position (original)
    logoPanel.FinalX = ScreenScale(16)
    logoPanel.FinalY = 0
    logoPanel.FinalSize = logoSize

    -- Start position (center, larger)
    logoPanel:SetSize(logoSize * 1.5, logoSize * 1.5)
    logoPanel:SetPos(centerX, centerY)
    logoPanel:SetAlpha(0)

    -- Drag properties
    logoPanel.DragOffset = Vector(0, 0)
    logoPanel.DragStrength = 0.05

    logoPanel.Paint = function(this, width, height)
        surface.SetDrawColor(0, 0, 0, this:GetAlpha() / 1.5)
        surface.SetMaterial(logo)
        surface.DrawTexturedRect(0, 0, width - 8, height - 8)

        surface.SetDrawColor(255, 255, 255, this:GetAlpha())
        surface.SetMaterial(logo)
        surface.DrawTexturedRect(8, 8, width - 8, height - 8)
    end

    logoPanel.Think = function()
        local elapsed = SysTime() - logoPanel.StartTime

        -- Fade in effect
        if ( elapsed < logoPanel.FadeInDuration ) then
            logoPanel:SetAlpha(math.Clamp(elapsed / logoPanel.FadeInDuration, 0, 1) * 255)
        else
            logoPanel:SetAlpha(255)
        end

        -- Hold in center position
        if ( elapsed >= logoPanel.FadeInDuration and elapsed < logoPanel.FadeInDuration + logoPanel.HoldDuration ) then
            logoPanel:SetPos(centerX, centerY)
            logoPanel:SetSize(logoSize * 1.5, logoSize * 1.5)
        end

        -- Move and scale animation
        if ( elapsed >= logoPanel.FadeInDuration + logoPanel.HoldDuration ) then
            local moveProgress = math.Clamp((elapsed - logoPanel.FadeInDuration - logoPanel.HoldDuration) / logoPanel.MoveDuration, 0, 1)
            local easeProgress = 1 - math.pow(1 - moveProgress, 3)

            local targetX = centerX + (logoPanel.FinalX - centerX) * easeProgress
            local targetY = centerY + (logoPanel.FinalY - centerY) * easeProgress

            -- Apclient drag effect if in final position
            if ( moveProgress >= 1.0 ) then
                local mouseX, mouseY = gui.MousePos()
                local logoCenterX = targetX + logoPanel.FinalSize / 2
                local logoCenterY = targetY + logoPanel.FinalSize / 2

                -- Check if mouse is over logo
                if ( mouseX >= targetX and mouseX <= targetX + logoPanel.FinalSize and
                     mouseY >= targetY and mouseY <= targetY + logoPanel.FinalSize ) then
                    local targetOffsetX = (mouseX - logoCenterX) * logoPanel.DragStrength
                    local targetOffsetY = (mouseY - logoCenterY) * logoPanel.DragStrength

                    logoPanel.DragOffset.x = logoPanel.DragOffset.x + (targetOffsetX - logoPanel.DragOffset.x) * 0.01
                    logoPanel.DragOffset.y = logoPanel.DragOffset.y + (targetOffsetY - logoPanel.DragOffset.y) * 0.01
                else
                    logoPanel.DragOffset.x = logoPanel.DragOffset.x * 0.95
                    logoPanel.DragOffset.y = logoPanel.DragOffset.y * 0.95
                end

                targetX = targetX + logoPanel.DragOffset.x
                targetY = targetY + logoPanel.DragOffset.y
            end

            logoPanel:SetPos(targetX, targetY)
            logoPanel:SetSize(logoSize * 1.5 + (logoPanel.FinalSize - logoSize * 1.5) * easeProgress, logoSize * 1.5 + (logoPanel.FinalSize - logoSize * 1.5) * easeProgress)
        end
    end

    self.logoPanel = logoPanel

    -- Store button creation for delayed appearance
    self.buttonsToCreate = {
        {text = "Disconnect", color = COLOR_SOFT_RED, icon = "materials/riggs9162/ordinance_escape/door_open.png", margin = 0, click = function()
            self:Remove()
            Derma_Query("Are you sure you want to disconnect?", "Disconnect",
                "Yes", function()
                    RunConsoleCommand("disconnect")
                end,
                "No", function()
                    vgui.Create("MainMenu")
                end)
        end},
        {text = "Settings", color = nil, icon = "materials/riggs9162/ordinance_escape/cog.png", margin = ScreenScaleH(64), click = function()
        end},
        {text = "Customize", color = nil, icon = "materials/riggs9162/ordinance_escape/shirt.png", margin = 0, click = function()
        end},
        {text = GAMEMODE.Client:Team() == TEAM_UNASSIGNED and "Play" or "Continue", font = "ButtonLarge", color = COLOR_SOFT_GREEN, icon = "materials/riggs9162/ordinance_escape/arrow_right.png", margin = 0, click = function()
            self:Remove()
        end}
    }

    -- Add version to bottom right
    local versionLabel = self:Add("Button")
    versionLabel:SetFont("ButtonSmall")
    versionLabel:SetText(GAMEMODE_VERSION or "v0.1")
    versionLabel:SetTextColor(Color(255, 255, 255, 0))
    versionLabel:SetPos(scrW - versionLabel:GetWide() - ScreenScale(16), scrH - versionLabel:GetTall() - ScreenScaleH(16))

    versionLabel.StartTime = SysTime() + 6.0
    versionLabel.FadeDuration = 1.0
    versionLabel.FinalAlpha = 77

    versionLabel.Think = function()
        if not versionLabel.StartTime then return end

        local elapsed = SysTime() - versionLabel.StartTime
        if ( elapsed >= 0 ) then
            local fadeProgress = math.Clamp(elapsed / versionLabel.FadeDuration, 0, 1)
            versionLabel:SetTextColor(Color(255, 255, 255, fadeProgress * versionLabel.FinalAlpha))

            -- Enable mouse input when fade is complete
            if ( fadeProgress >= 1.0 ) then
                versionLabel:SetMouseInputEnabled(true)
            end
        end
    end

    versionLabel.OnCursorEntered = function()
        surface.PlaySound("ui/buttonrollover.wav")
    end

    versionLabel.DoClick = function()
        if ( IsValid(GAMEMODE.ChangelogPanel) and GAMEMODE.ChangelogPanel.StartTime ) then
            local elapsed = SysTime() - GAMEMODE.ChangelogPanel.StartTime
            local animationComplete = GAMEMODE.ChangelogPanel.ExtendDelay + GAMEMODE.ChangelogPanel.ExtendDuration

            if ( GAMEMODE.ChangelogPanel.IsClosing or elapsed < animationComplete ) then
                return
            end
        end

        surface.PlaySound("ui/buttonclick.wav")
        if ( IsValid(GAMEMODE.ChangelogPanel) ) then
            GAMEMODE.ChangelogPanel:StartCloseAnimation()
        else
            GAMEMODE.ChangelogPanel = vgui.Create("ChangelogPanel")
        end
    end

    self.versionLabel = versionLabel

    -- Start button creation timer (when music starts)
    self.buttonStartTime = SysTime() + 5.0  -- Logo animation duration
    self.buttonFadeDuration = 1.0
    self.buttonStaggerDelay = 0.4
end

-- Add Think function to handle delayed button creation and music
function PANEL:Think()
    -- Start music when logo animation completes
    if ( self.musicStartTime and SysTime() >= self.musicStartTime ) then
        if ( MUSIC_PATH_MENU ) then
            sound.PlayFile(MUSIC_PATH_MENU, "noblock", function(channel)
                if ( IsValid(channel) ) then
                    self.musicChannel = channel
                    channel:SetVolume(MUSIC_VOLUME_MENU)
                    channel:EnableLooping(true)
                end
            end)
        end
        self.musicStartTime = nil
    end

    if ( self.buttonsToCreate and SysTime() >= self.buttonStartTime ) then
        -- Create buttons with fade-in effect
        for i, buttonData in ipairs(self.buttonsToCreate) do
            local button = self.buttons:Add("Button")
            button:SetText(buttonData.text)
            if ( buttonData.color ) then
                button:SetTextColor(buttonData.color)
            end
            button:SetFont(buttonData.font or "ButtonRegular")
            button:SetIcon(buttonData.icon)
            button:Dock(BOTTOM)
            if ( buttonData.margin > 0 ) then
                button:DockMargin(0, 0, 0, buttonData.margin)
            end
            button.DoClick = buttonData.click

            -- Fade-in animation for each button
            button:SetAlpha(0)
            button.StartTime = SysTime() + (i - 1) * self.buttonStaggerDelay
            button.FadeDuration = self.buttonFadeDuration

            button.Think = function()
                local elapsed = SysTime() - button.StartTime
                button:SetAlpha(math.Clamp(elapsed / button.FadeDuration, 0, 1) * 255)
            end
        end

        -- Calculate total width after all buttons are created
        local totalWidth = 0
        for _, button in ipairs(self.buttons:GetChildren()) do
            totalWidth = math.max(totalWidth, button:GetWide())
        end
        self.buttons:SetWide(totalWidth)

        -- Clear button creation data
        self.buttonsToCreate = nil
    end
end

function PANEL:SkipIntro()
    self.logoPanel.StartTime = SysTime()
    self.logoPanel.AnimationDuration = 5.0
    self.logoPanel.FadeInDuration = 0.5
    self.logoPanel.HoldDuration = 0.5
    self.logoPanel.MoveDuration = 1.0

    self.versionLabel.StartTime = SysTime() + 2.0
    self.musicStartTime = SysTime() + 1.5
    self.buttonStartTime = SysTime() + 1.5
end

function PANEL:Remove()
    BaseClass.Remove(self)

    hook.Remove("HUDShouldDraw", "MainMenu_HideChat")

    -- Stop music
    if ( IsValid(self.musicChannel) ) then
        self.musicChannel:Stop()
        self.musicChannel = nil
    end

    net.Start("MainMenuClosed")
    net.SendToServer()

    if ( IsValid(GAMEMODE.ChangelogPanel) ) then
        GAMEMODE.ChangelogPanel:Remove()
    end
end

function PANEL:Paint(width, height)
    surface.SetDrawColor(0, 0, 0, 25)
    surface.DrawRect(0, 0, width, height)

    surface.SetDrawColor(ColorAlpha(COLOR_BACKGROUND, 255))
    surface.SetMaterial(gradientLeft)
    surface.DrawTexturedRect(0, 0, width / 3, height)

    surface.SetDrawColor(ColorAlpha(color_black, 255))
    surface.SetMaterial(gradientDown)
    surface.DrawTexturedRect(0, height / 1.5, width, height / 3)
end

vgui.Register("MainMenu", PANEL, "EditablePanel")

concommand.Add("mainmenu", function()
    if ( GAMEMODE and IsValid(GAMEMODE.MainMenu) ) then
        GAMEMODE.MainMenu:Remove()
    end

    if ( GAMEMODE ) then
        GAMEMODE.MainMenu = vgui.Create("MainMenu")
    end
end)

if ( GAMEMODE and IsValid(GAMEMODE.MainMenu) ) then
    GAMEMODE.MainMenu:Remove()

    if ( GAMEMODE ) then
        GAMEMODE.MainMenu = vgui.Create("MainMenu")
        GAMEMODE.MainMenu:SkipIntro()
    end
end