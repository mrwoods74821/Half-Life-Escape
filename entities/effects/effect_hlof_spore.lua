function EFFECT:Init( data )
self.Emitter = ParticleEmitter( data:GetOrigin() )
for i = 0, 3 do
local particle = self.Emitter:Add( "hlof/sprites/tinyspit", data:GetOrigin() )
particle:SetDieTime( 0.2 )
particle:SetStartAlpha( 255 )
particle:SetEndAlpha( 0 )
particle:SetStartSize( 4 )
particle:SetEndSize( 2 )
particle:SetVelocity( Vector( math.Rand( -10, 10 ), math.Rand( -10, 10 ), -20 ) )
particle:SetRoll( math.Rand( 0, 360 ) )
particle:SetColor( 255, 255, 255 )
particle:SetCollide( true )
particle:SetBounce( 1 )
end
end

function EFFECT:Render()
end