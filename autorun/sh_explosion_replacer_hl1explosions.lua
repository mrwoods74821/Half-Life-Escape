               --------- TEMPLATE ---------
        --Your preset file should be in "lua/autorun/" and look something like this:

    --Add your particle files:
--game.AddParticles("particles/hl2mmod_combineenergystuff.pcf")
game.AddParticles("particles/hl1explosions_ground.pcf")
game.AddParticles("particles/hl1explosions_air.pcf")
game.AddParticles("particles/hl1explosions_water_new.pcf")

    --Particles, put as many as you want in the tables:
ZExplosionEnhancer_Particles_Ground = {"astw2_goldsrc_explosion_generic", "astw2_goldsrc_explosion_generic_fire", "astw2_goldsrc_gun_explosion_grenade", "astw2_goldsrc_gun_explosion_grenade_cloud","astw2_goldsrc_hldm_explosion"}
ZExplosionEnhancer_Particles_Air = {"astw2_goldsrc_explosion_generic", "astw2_goldsrc_explosion_generic_fire", "astw2_goldsrc_gun_explosion_grenade", "astw2_goldsrc_gun_explosion_grenade_cloud","astw2_goldsrc_hldm_explosion"}
ZExplosionEnhancer_Particles_Water = {"astw2_goldsrc_tfc_explosion_concussion"}
--ZExplosionEnhancer_Particles_Comball = {"hl2mmod_prop_combineballexplosion"}
--If you need to precache them manually while editing your file (if the particles don't show up, or turn into red crosses that is), you can call "ZExplosionEnhancer_Precache()" right here on this line!
--Either way they will be precached automatically when you start a new map.

    --Sounds, put as many as you want in the tables:
    --These sounds don't replace the default sounds, they are played on top of them.
ZExplosionEnhancer_Sounds = {
    "zippyhl1explosions/explode1.wav",
    "zippyhl1explosions/explode2.wav",
    "zippyhl1explosions/explode3.wav",

}
ZExplosionEnhancer_Sounds_Water = {
    "zippyhl1explosions/water_explode1.wav",
    "zippyhl1explosions/water_explode2.wav",
    "zippyhl1explosions/water_explode3.wav",
    "zippyhl1explosions/water_explode4.wav",
}
--ZExplosionEnhancer_Sounds_Comball = {}

local ZExplosionEnhancer_Sounds_Bass = {
    "zippyhl1explosions/distantmortar1.wav",
    "zippyhl1explosions/distantmortar2.wav",
    "zippyhl1explosions/distantmortar3.wav",

}

if CLIENT then
    function ZExplosionEnhancer_Explosion_CustomSound( pos )
        local sndVol = GetConVar("zexplosionenhancer_customsound_volume"):GetFloat()
        if sndVol > 0 then sound.Play(table.Random(ZExplosionEnhancer_Sounds_Bass), pos, 150, math.random(95, 105), sndVol) end
    end
end