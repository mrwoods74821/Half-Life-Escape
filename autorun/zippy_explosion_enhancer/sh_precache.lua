AddCSLuaFile()

-------------------------------------------------------------------------------------------------------------------------=#
function ZExplosionEnhancer_Precache()
    for _, particles in ipairs({
        ZExplosionEnhancer_Particles_Ground,
        ZExplosionEnhancer_Particles_Air,
        ZExplosionEnhancer_Particles_Water,
        ZExplosionEnhancer_Particles_Comball,
    }) do
        for _, particle in ipairs(particles) do PrecacheParticleSystem(particle) end
    end
end
-------------------------------------------------------------------------------------------------------------------------=#
hook.Add("Initialize", "Initialize_ZExplosionEnhancer", ZExplosionEnhancer_Precache)
-------------------------------------------------------------------------------------------------------------------------=#