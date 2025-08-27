DEFINE_BASECLASS("DButton")

local PANEL = {}

function PANEL:Init()
    self:SetFont("ButtonRegular")
    self:SetTextColor(Color(255, 255, 255))
    self:SetContentAlignment(4)
    self:SetTextInset(ScreenScale(2), 0)
end

function PANEL:SetIcon(icon)
    if ( self.icon ) then
        self.icon:Remove()
    end

    if ( icon ) then
        self.icon = self:Add("DImage")
        self.icon:SetImage(icon)
        self.icon:SetImageColor(self:GetTextColor())
        self.icon:SetSize(self:GetTall(), self:GetTall())
        self.icon:SetKeepAspect(true)
        self.icon:SetPos(0, 0)

        self:SizeToContents()
    end
end

function PANEL:SetText(text)
    BaseClass.SetText(self, text)

    self:SizeToContents()
end

function PANEL:SetTextColorInternal(color)
    BaseClass.SetTextColor(self, color)

    if ( self.icon ) then
        self.icon:SetImageColor(color)
    end
end

function PANEL:SetTextColor(color)
    self:SetTextColorInternal(color)
    self.textColor = color
end

function PANEL:SizeToContents()
    BaseClass.SizeToContents(self)

    local width, height = self:GetSize()
    if ( self.icon ) then
        width = width + self.icon:GetWide() + 10
    end

    self:SetSize(width, height)

    if ( self.icon ) then
        self.icon:SetSize(self:GetTall(), self:GetTall())
        self.icon:SetPos(0, 0)
        self:SetTextInset(self.icon:GetWide() + ScreenScale(2), 0)
    end
end

function PANEL:OnMousePressed(mouseCode)
    BaseClass.OnMousePressed(self, mouseCode)

    if ( mouseCode == MOUSE_LEFT ) then
        self:DoClick()
    elseif ( mouseCode == MOUSE_RIGHT ) then
        self:DoRightClick()
    end

    self:SetTextColorInternal(ColorDim(self.textColor or color_white, 0.75))
    surface.PlaySound("ui/buttonclick.wav")
end

function PANEL:OnMouseReleased(mouseCode)
    BaseClass.OnMouseReleased(self, mouseCode)

    self:SetTextColorInternal(self.textColor or color_white)
end

function PANEL:OnCursorEntered()
    surface.PlaySound("ui/buttonrollover.wav")
    self:SetTextColorInternal(Color(180, 180, 180, 255))
end

function PANEL:OnCursorExited()
    self:SetTextColorInternal(self.textColor or color_white)
end

function PANEL:Paint(width, height)
    -- No background
end

vgui.Register("Button", PANEL, "DButton")