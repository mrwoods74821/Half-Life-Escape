DEFINE_BASECLASS("player_default")

local PLAYER = {}

--
-- See gamemodes/base/player_class/player_default.lua for all overridable variables
--

PLAYER.DisplayName			= "Spectator"

PLAYER.WalkSpeed 			= 400
PLAYER.RunSpeed				= 600
PLAYER.CrouchedWalkSpeed 	= 0.3
PLAYER.DuckSpeed			= 0.3
PLAYER.UnDuckSpeed			= 0.3
PLAYER.JumpPower			= 200
PLAYER.CanUseFlashlight     = true
PLAYER.MaxHealth			= 1
PLAYER.StartHealth			= 1
PLAYER.StartArmor			= 0
PLAYER.RespawnTime 			= 0
PLAYER.DropWeaponOnDie		= false
PLAYER.TeammateNoCollide	= true
PLAYER.AvoidPlayers			= false -- Spectators shouldn't push other players around
PLAYER.UseVMHands			= false

function PLAYER:Spawn()
	BaseClass.Spawn(self)

	-- Make spectator noclip and invisible
	self.Player:SetMoveType(MOVETYPE_NOCLIP)
	self.Player:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	self.Player:SetNoTarget(true)
	self.Player:SetNotSolid(true)
	self.Player:DrawShadow(false)

	-- Remove all weapons
	self.Player:StripWeapons()

	-- Set health to 1 so they don't die from damage
	self.Player:SetHealth(1)
	self.Player:SetMaxHealth(1)

	-- Make them invisible (client-side effect)
	if SERVER then
		self.Player:SetNoDraw(true)
		self.Player:SetColor(Color(255, 255, 255, 0))
	end
end

function PLAYER:SetupDataTables()
	BaseClass.SetupDataTables(self)
end

function PLAYER:Loadout()
	-- Spectators get no weapons
end

function PLAYER:OnDeath()
	-- Override to prevent normal death behavior
end

function PLAYER:OnKeyPress(client, key)
	if (key == IN_JUMP) then
		-- Allow spectators to use jump for flying up while noclipping
		return
	end
end

function PLAYER:ShouldDrawLocalPlayer(client)
	-- Don't draw spectator model in first person
	return false
end

function PLAYER:CalcView(client, origin, angles, fov, znear, zfar)
	-- Use default spectator-style view
	return BaseClass.CalcView(self, client, origin, angles, fov, znear, zfar)
end

player_manager.RegisterClass("player_spectator", PLAYER, "player_default")
