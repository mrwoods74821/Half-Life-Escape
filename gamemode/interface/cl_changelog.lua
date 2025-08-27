DEFINE_BASECLASS("EditablePanel")

local PANEL = {}

function PANEL:Init()
    if ( IsValid(GAMEMODE.ChangelogPanel) ) then
        GAMEMODE.ChangelogPanel:Remove()
    end

    GAMEMODE.ChangelogPanel = self

    local scrW, scrH = ScrW(), ScrH()
    local panelWidth = scrW * 0.4
    local panelHeight = scrH * 0.6

    self:SetPos(scrW, scrH - ScreenScaleH(50))  -- Start off-screen to the right
    self:SetSize(panelWidth, ScreenScaleH(50))  -- Start as rectangle with full width, short height
    self:MakePopup()

    -- Animation properties
    self.StartTime = SysTime()
    self.SlideDuration = 0.5
    self.ExtendDuration = 0.3
    self.ExtendDelay = 0.5
    self.IsClosing = false
    self.CloseStartTime = nil

    -- Final position and size
    self.FinalX = scrW - panelWidth - ScreenScale(20)
    self.FinalY = (scrH - panelHeight) / 2
    self.FinalWidth = panelWidth
    self.FinalHeight = panelHeight

    -- Content
    self:Populate()
end

function PANEL:Populate()
    -- Title with gradient background
    local titlePanel = self:Add("DPanel")
    titlePanel:SetSize(self.FinalWidth, ScreenScaleH(50))
    titlePanel:SetPos(0, 0)
    titlePanel.Paint = function(width, height)
        local w, h = tonumber(width) or 0, tonumber(height) or 0
        surface.SetDrawColor(158, 61, 27, 255)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(255, 255, 255, 30)
        surface.DrawOutlinedRect(0, 0, w, h)
    end

    local titleLabel = self:Add("DLabel")
    titleLabel:SetText("CHANGELOG")
    titleLabel:SetFont("DermaLarge")
    titleLabel:SetTextColor(Color(255, 220, 120, 255))
    titleLabel:SetContentAlignment(5)  -- Center
    titleLabel:SetSize(self.FinalWidth, ScreenScaleH(50))
    titleLabel:SetPos(0, 0)

    -- Close button with hover effect
    local closeButton = self:Add("DButton")
    closeButton:SetText("×")
    closeButton:SetFont("DermaLarge")
    closeButton:SetTextColor(Color(255, 255, 255, 255))
    closeButton:SetSize(ScreenScale(30), ScreenScaleH(30))
    closeButton:SetPos(self.FinalWidth - ScreenScale(35), ScreenScaleH(10))
    closeButton:SetVisible(false)  -- Start hidden
    closeButton.DoClick = function()
        if ( self.IsClosing ) then return end
        surface.PlaySound("ui/buttonclick.wav")
        self:StartCloseAnimation()
    end
    closeButton.Paint = function() end
    closeButton.OnCursorEntered = function()
        closeButton:SetTextColor(Color(220, 80, 80, 255))
        surface.PlaySound("ui/buttonrollover.wav")
    end
    closeButton.OnCursorExited = function()
        closeButton:SetTextColor(Color(255, 255, 255, 255))
    end

    self.closeButton = closeButton  -- Store reference for animation control

    -- Scrollable content with styled background
    local scrollPanel = self:Add("DScrollPanel")
    scrollPanel:SetSize(self.FinalWidth - ScreenScale(20), self.FinalHeight - ScreenScaleH(70))
    scrollPanel:SetPos(ScreenScale(10), ScreenScaleH(60))

    scrollPanel:GetVBar():SetWide(0)
    scrollPanel:GetVBar():SetVisible(false)

    local changelogContent = scrollPanel:Add("DPanel")
    changelogContent:SetSize(self.FinalWidth - ScreenScale(20), ScreenScaleH(400))
    changelogContent.Paint = function(width, height)
        local w, h = tonumber(width) or 0, tonumber(height) or 0
        surface.SetDrawColor(0, 0, 0, 50)
        surface.DrawRect(0, 0, w, h)
    end

    -- Changelog entries
    local entries = {
        {version = "v0.1.0.5", changes = {
            "• Improvements",
            "• Changelog panel",
            "• Gamemode version display",
            "• Main menu improvements",
            "• Main menu intro animation"
        }},
        {version = "v0.1.0.4", changes = {
            "• Button rollover sounds",
            "• Map scene system",
            "• Disconnect functionality",
            "• Main menu music",
            "• Content updates"
        }},
        {version = "v0.1.0.3", changes = {
            "• Admin team commands",
            "• Team-based spawn logic",
            "• Team models",
            "• Button improvements",
            "• Main menu icons"
        }},
        {version = "v0.1.0.2", changes = {
            "• Updated main menu UI",
            "• Renamed gamemode",
            "• Main menu integration",
            "• Custom button panel"
        }},
        {version = "v0.1.0.1", changes = {
            "• Main menu system",
            "• Client queue",
            "• Team set up"
        }},
        {version = "v0.1.0", changes = {
            "• Basic gamemode files",
            "• Project initialization"
        }}
    }

    local yOffset = ScreenScaleH(10)
    for _, entry in ipairs(entries) do
        -- Version header with background
        local versionPanel = changelogContent:Add("DPanel")
        versionPanel:SetSize(self.FinalWidth - ScreenScale(20), ScreenScaleH(35))
        versionPanel:SetPos(0, yOffset)
        versionPanel.Paint = function(width, height)
            local w, h = tonumber(width) or 0, tonumber(height) or 0
            surface.SetDrawColor(50, 50, 50, 200)
            surface.DrawRect(0, 0, w, h)
            surface.SetDrawColor(255, 255, 255, 30)
            surface.DrawOutlinedRect(0, 0, w, h)
        end

        local versionLabel = changelogContent:Add("DLabel")
        versionLabel:SetText(entry.version)
        versionLabel:SetFont("DermaLarge")
        versionLabel:SetTextColor(Color(255, 255, 255, 255))
        versionLabel:SetContentAlignment(4)  -- Left align
        versionLabel:SetSize(self.FinalWidth - ScreenScale(20), ScreenScaleH(35))
        versionLabel:SetPos(ScreenScale(10), yOffset)
        yOffset = yOffset + ScreenScaleH(40)

        -- Changes with icons
        for i, change in ipairs(entry.changes) do
            -- Change container with subtle background
            local changePanel = changelogContent:Add("DPanel")
            changePanel:SetSize(self.FinalWidth - ScreenScale(20), ScreenScaleH(25))
            changePanel:SetPos(0, yOffset)
            changePanel.Paint = function(width, height)
                local w, h = tonumber(width) or 0, tonumber(height) or 0
                if ( i % 2 == 0 ) then
                    surface.SetDrawColor(0, 0, 0, 50)
                    surface.DrawRect(0, 0, w, h)
                end
            end

            -- Icon (using a simple dot for now)
            local iconLabel = changelogContent:Add("DLabel")
            iconLabel:SetText("●")
            iconLabel:SetFont("DermaLarge")
            iconLabel:SetTextColor(Color(100, 200, 140, 255))
            iconLabel:SetSize(ScreenScale(25), ScreenScaleH(30))
            iconLabel:SetPos(ScreenScale(5), yOffset)

            local changeLabel = changelogContent:Add("DLabel")
            changeLabel:SetText(change:gsub("• ", ""))  -- Remove bullet point
            changeLabel:SetFont("DermaLarge")
            changeLabel:SetTextColor(Color(255, 255, 255, 255))
            changeLabel:SetContentAlignment(4)  -- Left align
            changeLabel:SetSize(self.FinalWidth - ScreenScale(45), ScreenScaleH(30))
            changeLabel:SetPos(ScreenScale(30), yOffset)
            yOffset = yOffset + ScreenScaleH(30)
        end

        yOffset = yOffset + ScreenScaleH(15)  -- Spacing between entries
    end

    changelogContent:SetTall(yOffset)
end

function PANEL:StartCloseAnimation()
    self.IsClosing = true
    self.CloseStartTime = SysTime()

    if ( self.closeButton ) then
        self.closeButton:SetVisible(false)
    end
end

function PANEL:Think()
    if ( self.IsClosing ) then
        self:ThinkClose()
    else
        self:ThinkOpen()
    end
end

function PANEL:ThinkOpen()
    local elapsed = SysTime() - self.StartTime

    if ( elapsed < self.SlideDuration ) then
        local slideProgress = math.Clamp(elapsed / self.SlideDuration, 0, 1)
        local easeProgress = 1 - math.pow(1 - slideProgress, 3)

        local currentX = ScrW() + (self.FinalX - ScrW()) * easeProgress
        self:SetPos(currentX, self:GetY())
    end

    if ( elapsed >= self.ExtendDelay and elapsed < self.ExtendDelay + self.ExtendDuration ) then
        local extendProgress = math.Clamp((elapsed - self.ExtendDelay) / self.ExtendDuration, 0, 1)
        local easeProgress = 1 - math.pow(1 - extendProgress, 2)

        local currentHeight = ScreenScaleH(50) + (self.FinalHeight - ScreenScaleH(50)) * easeProgress
        local currentY = ScrH() - ScreenScaleH(50) + (self.FinalY - (ScrH() - ScreenScaleH(50))) * easeProgress

        self:SetSize(self.FinalWidth, currentHeight)
        self:SetPos(self:GetX(), currentY)
    elseif ( elapsed >= self.ExtendDelay + self.ExtendDuration ) then
        self:SetPos(self.FinalX, self.FinalY)
        self:SetSize(self.FinalWidth, self.FinalHeight)

        if ( self.closeButton ) then
            self.closeButton:SetVisible(true)
        end
    end
end

function PANEL:ThinkClose()
    local elapsed = SysTime() - self.CloseStartTime

    if ( elapsed < self.ExtendDuration ) then
        local shrinkProgress = math.Clamp(elapsed / self.ExtendDuration, 0, 1)
        local easeProgress = 1 - math.pow(1 - shrinkProgress, 2)

        local currentHeight = self.FinalHeight - (self.FinalHeight - ScreenScaleH(50)) * easeProgress
        local currentY = self.FinalY + (ScrH() - ScreenScaleH(50) - self.FinalY) * easeProgress

        self:SetSize(self.FinalWidth, currentHeight)
        self:SetPos(self:GetX(), currentY)
    elseif ( elapsed < self.ExtendDuration + self.SlideDuration ) then
        local slideProgress = math.Clamp((elapsed - self.ExtendDuration) / self.SlideDuration, 0, 1)
        local easeProgress = 1 - math.pow(1 - slideProgress, 3)

        local currentX = self.FinalX + (ScrW() - self.FinalX) * easeProgress
        self:SetPos(currentX, self:GetY())
    else
        self:Remove()
    end
end

function PANEL:OnFocusChanged(gainedFocus)
    if ( !gainedFocus ) then
        self:StartCloseAnimation()
    end
end

function PANEL:Remove()
    GAMEMODE.ChangelogPanel = nil
    BaseClass.Remove(self)
end

function PANEL:Paint(width, height)
    local w, h = tonumber(width) or 0, tonumber(height) or 0
    surface.SetDrawColor(0, 0, 0, 200)
    surface.DrawRect(0, 0, w, h)
    surface.SetDrawColor(158, 61, 27, 50)
    surface.DrawRect(0, 0, w, h)
    surface.SetDrawColor(255, 220, 120, 255)
    surface.DrawOutlinedRect(0, 0, w, h, 2)
    surface.SetDrawColor(255, 255, 255, 30)
    surface.DrawOutlinedRect(2, 2, w - 4, h - 4)
end

vgui.Register("ChangelogPanel", PANEL, "EditablePanel")