util.AddNetworkString("ZExplosionToggle")

----------------------------------------------------------------------------------------------------------------=#
local function ZExplosionEnhancer_RemoveDefaultSound()
    sound.Add({
        name = "BaseExplosionEffect.Sound",
    })
end
----------------------------------------------------------------------------------------------------------------=#
local function ZExplosionEnhancer_AddDefaultSound()
    sound.Add({
        name = "BaseExplosionEffect.Sound",
        channel = CHAN_STATIC,
        volume = 1.0,
        level = 140,
        pitch = {95, 105},
        sound = {"^weapons/explode3.wav", "^weapons/explode4.wav", "^weapons/explode5.wav"}
    })
end
----------------------------------------------------------------------------------------------------------------=#
net.Receive("ZExplosionToggle", function()
    if net.ReadBool() then
        ZExplosionEnhancer_RemoveDefaultSound()
    else
        ZExplosionEnhancer_AddDefaultSound()
    end
end)
----------------------------------------------------------------------------------------------------------------=#

if GetConVar("zexplosionenhancer_explosion"):GetBool() then
    ZExplosionEnhancer_RemoveDefaultSound()
end