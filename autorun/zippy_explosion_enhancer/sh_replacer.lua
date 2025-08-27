AddCSLuaFile()

local UtilEffectFunc = util.Effect
local effectOnRemove = {
    ["grenade_ar2"] = "always",
    ["crossbow_bolt_hl1"] = "always",
    ["rpg_rocket"] = "always",
    ["grenade_hand"] = "always",
    ["npc_grenade_frag"] = "healthzero",
    ["monster_tripmine"] = "healthzero",
    ["monster_satchel"] = "healthzero",
}

if SERVER then
    util.AddNetworkString("ZExplosionEnhancer_UtilEffectMPWorkaround")
end

---------------------------------------------------------------------------------------------------------------------------------=#
hook.Add("EntityRemoved", "EntityRemoved_ZExplosionEnhancer", function( ent )
    local class = ent:GetClass()
    local pos = ent:GetPos()

    -- Replacement for entites that don't use env_explosion
    if SERVER and effectOnRemove[class] == "always" then
        ZExplosionEnhancer_Explosion(pos)
        return
    end

    if effectOnRemove[class] == "healthzero" then
        -- Health can't be accurately tracked in multiplayer, and grenades work like shit unless it's on client
        if (game.SinglePlayer() and SERVER and ent:Health() <= 0) or (!game.SinglePlayer() and CLIENT) then
            ZExplosionEnhancer_Explosion(pos)
            return
        end
    end

    if SERVER then
        -- Helibomb workaround when destroyed
        if class == "grenade_helicopter" and ent:Health() < 0 then
            ZExplosionEnhancer_Explosion(pos)
            return
        end

        -- Combine ball explosion
        if class == "obj_vj_combineball" or class == "prop_combine_ball" then
            ZExplosionEnhancer_Explosion(pos, false, false, true)
        end
    end
end)
---------------------------------------------------------------------------------------------------------------------------------=#
if SERVER then
    -- Make default explosion invisible
    hook.Add("OnEntityCreated", "OnEntityCreated_ZExplosionEnhancer", function( ent )
        if !GetConVar("zexplosionenhancer_explosion"):GetBool() then return end

        if ent:GetClass() == "env_explosion" then
            local flags = ent:GetKeyValues()["spawnflags"]
            flags = bit.bor(flags, 4)
            flags = bit.bor(flags, 512)
            ent:SetKeyValue("spawnflags", flags)
        end
    end)

    hook.Add("AcceptInput", "AcceptInput_ZExplosionEnhancer", function( ent, input )
        -- Replacement for env_explosion
        if ent:GetClass() == "env_explosion" and input == "Explode" then
            ZExplosionEnhancer_Explosion(ent:GetPos())
        end
    end)
end
---------------------------------------------------------------------------------------------------------------------------------=#
if CLIENT then
    net.Receive("ZExplosionEnhancer_UtilEffectMPWorkaround", function()
        ZExplosionEnhancer_Explosion(net.ReadVector(), true, net.ReadBool())
    end)
end
---------------------------------------------------------------------------------------------------------------------------------=#
util.Effect = function( name, effectdata, ... )

    if !GetConVar("zexplosionenhancer_explosion"):GetBool() then
        UtilEffectFunc( name, effectdata, ... )
        return
    end

    -- Replace explosions created with util.Effect
    if name == "Explosion" then

        local flags = effectdata:GetFlags()
        local beSilent = bit.band(flags, 4) == 4
        if (SERVER and !game.SinglePlayer()) then
            -- Multiplayer workaround for dynamites (and maybe other stuff):
            net.Start("ZExplosionEnhancer_UtilEffectMPWorkaround")
            net.WriteVector(effectdata:GetOrigin())
            net.WriteBool(beSilent)
            net.Broadcast()
        else
            ZExplosionEnhancer_Explosion(effectdata:GetOrigin(), true, beSilent)
        end

    elseif name == "HelicopterMegaBomb" then
        ZExplosionEnhancer_Explosion(effectdata:GetOrigin(), false, true)
    else
        UtilEffectFunc( name, effectdata, ... ) -- Continue as usual
    end

end
---------------------------------------------------------------------------------------------------------------------------------=#