AddCSLuaFile()

ENT.Base = 'base_nextbot'
ENT.Spawnable = false
ENT.PrintName = Penguin
ENT.SnarkSounds = {
    ['Deploy'] = 'hlof/weapons/sqk_deploy1.wav',
    ['Hunt1'] = 'hlof/weapons/sqk_hunt1.wav',
    ['Hunt2'] = 'hlof/weapons/sqk_hunt2.wav',
    ['Hunt3'] = 'hlof/weapons/sqk_hunt3.wav',
    ['Die'] = 'hlof/weapons/sqk_blast1.wav',
}

if SERVER then
    local ai_disabled = GetConVar('ai_disabled')
    local ai_ignoreplayers = GetConVar('ai_ignoreplayers')

    local x = Vector(10, 10, 10)

    function ENT:Initialize()
        self:SetModel('models/hlof/w_penguin.mdl')
        self:SetPos(self:GetPos() + vector_up * 20)
        self:SetCollisionBounds(-x, x)
        self:AddFlags(67108864)
        self:SetHealth(1)

        self.JumpDelay = CurTime()
        self.FidgetTime = CurTime() + math.random(6, 12)

        timer.Simple(10, function()
            if IsValid(self) then
                local explosion = ents.Create("env_explosion")
                explosion:SetPos(self:GetPos())
                explosion:SetOwner(self)
                explosion:SetKeyValue("iMagnitude", "100")
                explosion:SetKeyValue("iRadiusOverride", "50")
                explosion:Spawn()
                self:OnKilled()
            end
        end)
    end


    function ENT:GetRelationship(ent)
        if ent:GetClass() == self:GetClass() then
            return 3
        else
            return 1
        end
    end

    function ENT:SetEnemy(ent)
        self.Enemy = ent
    end

    function ENT:GetEnemy()
        return self.Enemy
    end

    function ENT:OnLeaveGround()
        self:RunSequence(3)
    end

    function ENT:OnLandOnGround()
        self:EmitSound(self.SnarkSounds['Hunt' .. math.random(1, 3)], 80)
        self:RunSequence(self.IsMoving and 3 or 0)
        self.Jumping = false
    end

    function ENT:RunSequence(id)
        if self.Die then id = 2 end

        self:SetSequence(id)
        self:ResetSequenceInfo()
    end

    function ENT:HandleStuck()
        for i = 1, 1000 do
            local newPos = self:GetPos() + Vector(math.Rand(-5, 5), math.Rand(-5, 5), math.Rand(-5, 5))

            if util.IsInWorld(newPos) then
                self:SetPos(newPos)
            end
        end

        self.loco:ClearStuck()
    end
    function ENT:OnRemove()
        if SERVER then
            local explode = ents.Create( "env_explosion" )
            explode:SetOwner( self.Owner )
            explode:SetPos( self:GetPos() )
            explode:Spawn()
            explode:Fire( "Explode", 0, 0 )
        end
        util.BlastDamage( self, self, self:GetPos(), 256, 100 )
        self.Entity:EmitSound( "HLOF.Explode" )
        self.Entity:EmitSound( "HLOF.Debris" )
    end
    function ENT:HasEnemy()
        if ai_disabled:GetBool() then return false end

        local enemy = self:GetEnemy()

        if IsValid(enemy) then
            if (self:GetRangeTo(enemy:GetPos()) > 2000) or (enemy:IsPlayer() and not enemy:Alive()) then
                return false
            end

            return true
        else
            return false
        end
    end

    function ENT:OnContact(ent)
        if self:GetEnemy() == ent and not self:IsOnGround() then
            if self.Jumping then
                local ef = EffectData()

                ef:SetOrigin(self:GetPos() + self:GetForward() * 20)
                ent:TakeDamage(math.random(1, 10), self, self)

                self:EmitSound(self.SnarkSounds.Deploy, nil, math.random(75, 150))
                self:SetPos(self:GetPos() - self:GetForward() * 10)
                self.Jumping = false

                util.Effect('BloodImpact', ef)

                if ent:IsNPC() then
                    ent:AddEntityRelationship(self, 1, 99)
                end
            end
        end
    end

    function ENT:OnKilled(dmginfo)
        local ef = EffectData()

        ef:SetOrigin(self:WorldSpaceCenter())

        ef:SetFlags(3)
        ef:SetColor(0)
        ef:SetScale(6)

        util.Effect('bloodspray', ef)
        util.Effect('BloodImpact', ef)

        self:EmitSound(self.SnarkSounds.Die)
        self:EmitSound('hlof/weapons/sqk_deploy1.wav')

        self:Remove()

        if dmginfo then
            GAMEMODE:OnNPCKilled(self, dmginfo:GetAttacker(), dmginfo:GetInflictor())
        end
    end

    function ENT:FindEnemy()
        if ai_disabled:GetBool() then return false end

        local entsList = ents.FindInSphere(self:WorldSpaceCenter(), 1000)

        for i = #entsList, 1, -1 do
            local ent = entsList[i]

            if ent:GetClass() != self:GetClass() and (ent:IsNPC() or ent:IsNextBot() or ent:IsPlayer()) then
                if ent:IsPlayer() and (not ent:Alive() or ai_ignoreplayers:GetBool()) then continue end

                self:SetEnemy(ent)

                return self:BehaveStart()
            end
        end

        self:SetEnemy(nil)
    end

    function ENT:Think()
        local ent = self:GetEnemy()

        if self.loco:IsStuck() then
            self:HandleStuck()
        end

        if ai_disabled:GetBool() then
            self.BehaveThread = nil

            self.loco:SetVelocity(vector_origin)
            self:RunSequence(0)

            return self:SetEnemy(nil)
        else
            self:FindEnemy()
        end

        if CurTime() > self.FidgetTime then
            if not self.IsMoving then
                self:RunSequence(1)
            end

            self.FidgetTime = CurTime() + math.random(6, 12)
        end

        if IsValid(ent) then
            if ai_ignoreplayers:GetBool() and ent:IsPlayer() then
                self.BehaveThread = nil
                return self:SetEnemy(nil)
            end

            local dist = self:GetPos():DistToSqr(ent:GetPos()) / 1000

            if self:IsOnGround() then
                if dist <= 20 and (CurTime() >= self.JumpDelay) then
                    self.loco:JumpAcrossGap(ent:WorldSpaceCenter() + vector_up * 5, self:GetForward())
                    self.JumpDelay = CurTime() + 0.5
                    self.Jumping = true
                end
            end
        end
    end

    function ENT:BehaveUpdate()
        if not self.BehaveThread then
            return self:BehaveStart()
        end

        if coroutine.status(self.BehaveThread) == 'dead' then
            self.BehaveThread = nil
            return self:BehaveStart()
        end

        local pass = coroutine.resume(self.BehaveThread)

        if not pass then
            self.BehaveThread = nil
            return self:BehaveStart()
        end
    end

    function ENT:RunBehaviour()
        --while true do
            if self:HasEnemy() then
                self.IsMoving = true

                self.loco:FaceTowards(self:GetEnemy():GetPos())
                self:RunSequence(3)
                self.loco:SetDesiredSpeed(400)
                self.loco:SetAcceleration(800)
                self:ChaseEnemy()
                self.loco:SetAcceleration(400)
                self.loco:SetDesiredSpeed(100)
                self:RunSequence(0)

                self.IsMoving = false
            else
                local targetPos = self:GetPos() + Vector(math.Rand(-1, 1), math.Rand(-1, 1), 0) * 400

                self:RunSequence(3)
                self.loco:SetDesiredSpeed(100)

                self.IsMoving = true

                self:MoveToPos(targetPos)
                self:RunSequence(0)

                self.IsMoving = false

                coroutine.wait(2)
            end
        --end
    end

    function ENT:ChaseEnemy()
        local path = Path('Follow')

        path:SetMinLookAheadDistance(300)
        path:SetGoalTolerance(20)
        path:Compute(self, self:GetEnemy():GetPos())

        if not IsValid(path) then
            return 'failed'
        end

        while IsValid(path) and self:HasEnemy() do
            if path:GetAge() > 0.1 then
                path:Compute(self, self:GetEnemy():GetPos())
            end

            path:Update(self)

            if self.loco:IsStuck() then
                self:HandleStuck()
                return 'stuck'
            end

            coroutine.yield()
        end

        return 'ok'
    end
end