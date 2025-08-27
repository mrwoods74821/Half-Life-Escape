AddCSLuaFile()

if CLIENT then
    CreateConVar("zexplosionenhancer_customsound_volume", "1", FCVAR_ARCHIVE)
    CreateConVar("zexplosionenhancer_customshake_amplitude", "12", FCVAR_ARCHIVE)
    CreateConVar("zexplosionenhancer_sound_delay", "1", FCVAR_ARCHIVE)
end

CreateConVar("zexplosionenhancer_explosion", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED))
CreateConVar("zexplosionenhancer_comball_explosion", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED))

if SERVER then util.AddNetworkString("ZExplosionEnhancer_CustomSoundAndShake") end

---------------------------------------------------------------------------------------------------------------------------------=#
if CLIENT then
    function ZExplosionEnhancer_Explosion_SoundAndShake( snd, pos )
        local sndVol = GetConVar("zexplosionenhancer_customsound_volume"):GetFloat()
        local shakeAmp = GetConVar("zexplosionenhancer_customshake_amplitude"):GetFloat()
        if sndVol > 0 then sound.Play(snd, pos, 150, math.random(95, 105), sndVol) end
        if shakeAmp > 0 then util.ScreenShake(pos, shakeAmp, 200, 0.35, 5000) end
        if ZExplosionEnhancer_Explosion_CustomSound then ZExplosionEnhancer_Explosion_CustomSound(pos) end
    end

    function ZExplosionEnhancer_Explosion_SoundAndShake_Delay( snd, pos )
        if GetConVar("zexplosionenhancer_sound_delay"):GetBool() then
            timer.Simple(LocalPlayer():WorldSpaceCenter():Distance(pos)*0.00015, function()
                ZExplosionEnhancer_Explosion_SoundAndShake(snd, pos)
            end)
        else
            ZExplosionEnhancer_Explosion_SoundAndShake( snd, pos )
        end
    end

    net.Receive("ZExplosionEnhancer_CustomSoundAndShake", function()
        ZExplosionEnhancer_Explosion_SoundAndShake_Delay( net.ReadString(), net.ReadVector() )
    end)
end
---------------------------------------------------------------------------------------------------------------------------------=#
local function ExplosionPos( pos )
    -- Decide if the position is in air, on ground, or in water
    local tr = util.TraceLine({
        start = pos,
        endpos = pos - Vector(0, 0, 15),
        mask = MASK_NPCWORLDSTATIC,
    })
    if tr.Hit then
        if bit.band( util.PointContents(tr.HitPos+tr.HitNormal*8), CONTENTS_WATER ) == CONTENTS_WATER then
            return "water"
        else
            return "ground"
        end
    else
        return "air"
    end
end
---------------------------------------------------------------------------------------------------------------------------------=#
function ZExplosionEnhancer_Explosion( pos, SimulateDefaultSound, silent, comball )
    if comball and !GetConVar("zexplosionenhancer_comball_explosion"):GetBool() then return end
    if !comball and !GetConVar("zexplosionenhancer_explosion"):GetBool() then return end

    local snd
    local particle
    local customSnd

    -- Decide effect and sound
    if comball then
        customSnd = table.Random(ZExplosionEnhancer_Sounds_Comball)
        particle = table.Random(ZExplosionEnhancer_Particles_Comball)
    else
        local expMode = ExplosionPos(pos)
        if expMode == "water" then -- water explosion
            snd = "WaterExplosionEffect.Sound"
            customSnd = table.Random(ZExplosionEnhancer_Sounds_Water)
            particle = table.Random(ZExplosionEnhancer_Particles_Water)
        elseif expMode == "air" then -- Air explosion
            snd = "BaseExplosionEffect.Sound"
            customSnd = table.Random(ZExplosionEnhancer_Sounds)
            particle = table.Random(ZExplosionEnhancer_Particles_Air)
        else -- Ground explosion
            snd = "BaseExplosionEffect.Sound"
            customSnd = table.Random(ZExplosionEnhancer_Sounds)
            particle = table.Random(ZExplosionEnhancer_Particles_Ground)
        end
    end

    -- Do particle
    ParticleEffect(particle, pos, Angle(0, math.random(1, 360), 0))

    -- Do sound
    if !silent then
        -- Simulate default sound and shake
        if SimulateDefaultSound then
            sound.Play(snd, pos)
            util.ScreenShake(pos, 8, 200, 1, 850)
        end

        -- Custom sound and screen shake
        if CLIENT then
            ZExplosionEnhancer_Explosion_SoundAndShake_Delay( customSnd, pos )
        else
            net.Start("ZExplosionEnhancer_CustomSoundAndShake")
            net.WriteString(customSnd)
            net.WriteVector(pos)
            net.Broadcast()
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------=#