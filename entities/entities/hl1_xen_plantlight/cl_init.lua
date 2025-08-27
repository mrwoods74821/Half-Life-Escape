include("shared.lua")

function ENT:Draw()
	self:DrawModel()
	if self:GetActivity() == ACT_STAND or self:GetActivity() == ACT_IDLE then
		local col = !self:GetLightColor():IsZero() and self:GetLightColor() or Vector(255, 150, 0)
		local att = self:GetAttachment(1)
		local dynlight = DynamicLight(self:EntIndex())
		dynlight.Pos = att.Pos - EyeVector() * 6
		dynlight.Size = 100
		dynlight.Decay = 200
		dynlight.R = col[1]
		dynlight.G = col[2]
		dynlight.B = col[3]
		dynlight.Brightness = 8
		dynlight.DieTime = CurTime() + .5
		
		self:SetRenderBounds(Vector(-64, -64, 0), Vector(64, 64, 128))
	end
end