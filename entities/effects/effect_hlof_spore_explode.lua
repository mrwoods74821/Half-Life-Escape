function EFFECT:Init( data )
self.Emitter = ParticleEmitter( data:GetOrigin() )
local particle = self.Emitter:Add( "hlof/sprites/spore_exp_01", data:GetOrigin() )
particle:SetDieTime( 0.2 )
particle:SetStartAlpha( 255 )
particle:SetEndAlpha( 0 )
particle:SetStartSize( 16 )
particle:SetEndSize( 32 )
particle:SetColor( 255, 255, 255 )
particle:SetCollide( true )
particle:SetBounce( 1 )
end

function EFFECT:Render()
end