if CLIENT then
	game.AddParticles("particles/blood_impact.pcf")
	game.AddParticles("particles/antlion_blood.pcf")
   -- game.AddParticles("particles/water_impact.pcf")

	PrecacheParticleSystem("blood_impact")
	PrecacheParticleSystem("antlion_blood")
	print("Half-Life/Goldsrc Blood Particles Version 2.0 loaded!")
end

