EFFECT.LifeTime = 15
EFFECT.FadeTime = 0.5


function EFFECT:Init(data)
	self.TargetEntity = data:GetEntity()
	self.TargetDir = data:GetNormal()
	self.TargetScale = data:GetScale()
	self.dissolved = math.Round(data:GetMagnitude())
	if ( !IsValid( self.TargetEntity ) ) then return end

	local vOffset = self.TargetEntity:GetPos()
	local Low, High = self.TargetEntity:WorldSpaceAABB()
	
	self.LifeTime = math.random(7,16)
	self.StartTime = CurTime()
	self.Emitter = ParticleEmitter(self:GetPos())
	
	if self.LifeTime <= 0 or not IsValid(self.TargetEntity) then
		self.StartTime = -1000

		return
	end

	local vPos = Vector( math.Rand( Low.x, High.x ), math.Rand( Low.y, High.y ), math.Rand( Low.z, High.z ) )
		
	self:SetModel("models/gibs/hghl1.mdl")
	self:SetModelScale(0.8, 0)
	self:SetBodygroup(0,math.random(7,10))
	self:SetPos(vPos)
	local mdlang = self:GetAngles() * 1
	mdlang:RotateAroundAxis(mdlang:Up(), 90)

	self:SetAngles(Angle(math.random(-180,180),math.random(-180,180),math.random(-180,180)))
	self:SetRenderMode(RENDERMODE_TRANSALPHA)
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	self:SetCollisionBounds(self:OBBMins(), self:OBBMaxs())
	self:PhysicsInitBox(self:OBBMins(), self:OBBMaxs())
	local velocity = ( vPos - vOffset ) + self.TargetDir * self.TargetScale

	if IsValid(self.TargetEntity) then
		velocity = velocity + self.TargetEntity:GetVelocity()
	end
	
	if self.dissolved == 1 then
		for i = 0, 100 do
			timer.Simple(i/40,function()
				if !IsValid(self) then return end
				local a = 255-i*2.55
				
				local emitter = ParticleEmitter(self:WorldSpaceCenter())
				local offset = VectorRand()*8
				local particle = emitter:Add( "effects/spark", self:WorldSpaceCenter() + offset)
				if particle and math.random() < 0.2 then
					particle:SetVelocity( VectorRand()*50 )
					particle:SetLifeTime( 0 )
					particle:SetDieTime( math.Rand( 0.5, 1.0 ) )
					particle:SetStartAlpha( math.Rand( 200, 255 ) )
					particle:SetEndAlpha( 0 )
					particle:SetStartSize( math.Rand( 2, 6 ) )
					particle:SetEndSize( 0 )
					particle:SetRoll( math.Rand( 0, 360 ) )
					particle:SetRollDelta( math.Rand( -5.5, 5.5 ) )
						
					--particle:SetColor( 255, 255, math.random(100,255) )

					particle:SetAirResistance( 1 )
					particle:SetGravity( vector_up*600 )
					particle:SetCollide( true )
					particle:SetBounce( 0.01 )
				end
				emitter:Finish()
				
				self:SetColor(Color(a,a,a,255))
				if i == 100 then self:Remove() end
			end)
		end
		velocity = velocity / 2
		
	end

	local physObj = self:GetPhysicsObject()
	if physObj:IsValid() then
		physObj:SetDamping(0.7, 1)
		physObj:SetMass(30)
		physObj:SetMaterial("gmod_silent")
		physObj:SetVelocity(velocity + Vector(math.random(-4,4),math.random(-4,4),math.random(-4,4))*50)
		local localVel = velocity:Length() * self.TargetEntity:WorldToLocalAngles(velocity:Angle()):Up()
		physObj:AddAngleVelocity(localVel.y * Vector(1,1,10))
		physObj:AddAngleVelocity(VectorRand() * velocity:Length() * Vector(10,10,5) * 0.5)
	
		if self.dissolved == 1 then
			physObj:EnableGravity(false)
			physObj:SetDragCoefficient(5)
		end
	end

	self.setup = true
end

function EFFECT:BounceSound(data)
	sound.Play("debris/flesh" .. math.random(1,7) .. ".wav", self:GetPos(), math.Rand(45, 75), math.Rand(80, 120), math.Rand(0.85, 0.95))
end

function EFFECT:PhysicsCollide(data)
	if ( !IsValid( self.TargetEntity ) ) then return end
	if self:WaterLevel() > 0 then return end
	
	if data.Speed > 1 then
		self:BounceSound()
		local impulse = (data.OurOldVelocity - 5 * (data.OurOldVelocity:Dot(data.HitNormal) * data.HitNormal) + Vector(data.OurOldVelocity.x,data.OurOldVelocity.y,0)*1.5) * 2
		local phys = self:GetPhysicsObject()
		--TFA bullet bounce code above, bouncy ball code below
		local LastSpeed = math.max( data.OurOldVelocity:Length(), data.Speed )
		local NewVelocity = phys:GetVelocity()
		NewVelocity:Normalize()
		LastSpeed = math.max( NewVelocity:Length(), LastSpeed )
		local TargetVelocity = NewVelocity * LastSpeed * 2

		if phys:IsValid() then
			phys:ApplyForceCenter(impulse)
			phys:SetVelocity( TargetVelocity )
		end
		
		local velocity2 = self:GetPhysicsObject():GetVelocity()
		velocity2:Normalize()
		local tr = util.TraceLine{
		start = self:GetPos(),
		endpos = self:GetPos() + (velocity2 * 100),
		filter = self
		}
		
		if tr.Hit then
			util.Decal( "Blood", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal)
		end
	end
end

function EFFECT:Think()
	if ( !IsValid( self.TargetEntity ) ) then return end
	if self:WaterLevel() > 0 and not self.WaterSplashed then
		self.WaterSplashed = true
		local ef = EffectData()
		ef:SetOrigin(self:GetPos())
		ef:SetScale(1)
		util.Effect("watersplash", ef)
	end

	if CurTime() > self.StartTime + self.LifeTime then
		if self.Emitter then
			self.Emitter:Finish()
		end

		return false
	else
		return true
	end
end

function EFFECT:Render()
	if !IsValid( self.TargetEntity ) then return end
	if !self.setup then return end
	if self.dissolved == 1 then self:SetupBones() self:DrawModel() return end
	self:SetColor(ColorAlpha(color_white, (1 - math.Clamp(CurTime() - (self.StartTime + self.LifeTime - self.FadeTime), 0, self.FadeTime) / self.FadeTime) * 255))
	self:SetupBones()
	self:DrawModel()
end