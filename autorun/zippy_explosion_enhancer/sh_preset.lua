AddCSLuaFile()

game.AddParticles("particles/grenade_fx_02.pcf")
game.AddParticles("particles/weapon_fx.pcf")

-------------------------------------------------------------------------------------------------------------------------=#
if !ZExplosionEnhancer_Particles_Ground then ZExplosionEnhancer_Particles_Ground = {"grenade_explosion_02"} end
if !ZExplosionEnhancer_Particles_Air then ZExplosionEnhancer_Particles_Air = {"grenade_explosion_02_air"} end
if !ZExplosionEnhancer_Particles_Water then ZExplosionEnhancer_Particles_Water = {"grenade_explosion_02_air"} end
if !ZExplosionEnhancer_Particles_Comball then ZExplosionEnhancer_Particles_Comball = {"Weapon_Combine_Ion_Cannon_Explosion"} end
-------------------------------------------------------------------------------------------------------------------------=#
if !ZExplosionEnhancer_Sounds then ZExplosionEnhancer_Sounds = {"ambient/explosions/explode_8.wav", "ambient/explosions/explode_9.wav"} end
if !ZExplosionEnhancer_Sounds_Water then ZExplosionEnhancer_Sounds_Water = {"ambient/explosions/explode_8.wav", "ambient/explosions/explode_9.wav"} end
if !ZExplosionEnhancer_Sounds_Comball then
    ZExplosionEnhancer_Sounds_Comball = {
    "^zexplosionenhancer/ion_cannon_shot1.wav",
    "^zexplosionenhancer/ion_cannon_shot2.wav",
    "^zexplosionenhancer/ion_cannon_shot3.wav",}
end
-------------------------------------------------------------------------------------------------------------------------=#

--                --------- TEMPLATE ---------
--         --Your preset file should be in "lua/autorun/" and look something like this:

--     --Add your particle files:
-- game.AddParticles("particles/my_particle_file1.pcf")
-- game.AddParticles("particles/my_particle_file2.pcf")

--     --Particles, put as many as you want in the tables:
-- ZExplosionEnhancer_Particles_Ground = {"my_ground_explosion_particle1", "my_ground_explosion_particle2"}
-- ZExplosionEnhancer_Particles_Air = {"my_air_explosion_particle"}
-- ZExplosionEnhancer_Particles_Water = {"my_water_explosion_particle"}
-- ZExplosionEnhancer_Particles_Comball = {"my_combine_ball_explosion_particle"}
-- --If you need to precache them manually while editing your file (if the particles don't show up, or turn into red crosses that is), you can call "ZExplosionEnhancer_Precache()" right here on this line!
-- --Either way they will be precached automatically when you start a new map.

--     --Sounds, put as many as you want in the tables:
-- ZExplosionEnhancer_Sounds = {"sound/my_explosion_sound.wav"}
-- ZExplosionEnhancer_Sounds_Water = {"sound/my_underwater_explosion_sound.wav"}
-- ZExplosionEnhancer_Sounds_Comball = {"sound/my_combineball_explosion_sound.wav"}

--     -- Play extra custom sounds if you want to:
-- -- if CLIENT then
-- --     function ZExplosionEnhancer_Explosion_CustomSound( pos )
-- --        sound.Play("*some custom sound*", pos, 100, math.random(95, 105), 1)
-- --     end
-- -- end