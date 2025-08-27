DEFINE_BASECLASS("gamemode_base")

GM.Name = "Ordinance Escape"
GM.Email = "riggs9162@gmx.de"
GM.Website = "https://project-ordinance.com"
GM.Version = "1.0"

-- Version display configuration
GAMEMODE_VERSION = "v0.1.0.5"

COLOR_BACKGROUND = Color(158, 61, 27, 255)

COLOR_SOFT_WHITE = Color(235, 230, 225, 255)
COLOR_SOFT_YELLOW = Color(255, 220, 120, 255)
COLOR_SOFT_BLUE = Color(100, 170, 220, 255)
COLOR_SOFT_GREEN = Color(100, 200, 140, 255)
COLOR_SOFT_PINK = Color(255, 140, 160, 255)
COLOR_SOFT_PURPLE = Color(170, 120, 255, 255)
COLOR_SOFT_ORANGE = Color(255, 170, 80, 255)
COLOR_SOFT_GREY = Color(180, 180, 180, 255)
COLOR_SOFT_RED = Color(220, 80, 80, 255)

TEAM_OFFICE = 1
TEAM_MAINTENANCE = 2
TEAM_SCIENTIST = 3
TEAM_SECURITY = 4
TEAM_HECU = 5

MUSIC_VOLUME_MENU = 1.5
MUSIC_PATH_MENU = "sound/ordinance_escape/menu.mp3"

MAPSCENE_POS = Vector(1631.1700439453, 394.57299804688, -304)
MAPSCENE_ANG = Angle(-30.223388671875, -17.517700195313, 0)
MAPSCENE_FOV = 75

TEAM_MODELS = {
    [TEAM_OFFICE] = {
        "models/player/hlew/workers/edwart_worker_extended.mdl",
        "models/player/hlew/workers/gus_worker_extended.mdl",
        "models/player/hlew/workers/paul_worker_extended.mdl",
        "models/player/hlew/workers/robin_worker_extended.mdl",
        "models/player/hlew/workers/wallace_worker_extended.mdl",
        "models/player/hlew/workers/wexler_worker_extended.mdl"
    },
    [TEAM_MAINTENANCE] = {
        "models/player/hlew/workers/edwart_worker_extended.mdl",
        "models/player/hlew/workers/gus_worker_extended.mdl",
        "models/player/hlew/workers/paul_worker_extended.mdl",
        "models/player/hlew/workers/robin_worker_extended.mdl",
        "models/player/hlew/workers/wallace_worker_extended.mdl",
        "models/player/hlew/workers/wexler_worker_extended.mdl"
    },
    [TEAM_SCIENTIST] = {
        "models/player/hlew/scientists/alfred_scientist_extended.mdl",
        "models/player/hlew/scientists/alphafemales/scientist_esther_extended.mdl",
        "models/player/hlew/scientists/alphafemales/scientist_gwen_extended.mdl",
        "models/player/hlew/scientists/alphafemales/scientist_ptheresa_extended.mdl",
        "models/player/hlew/scientists/alphafemales/scientist_scarlet_extended.mdl",
        "models/player/hlew/scientists/boris_scientist_extended.mdl",
        "models/player/hlew/scientists/colette_scientist_extended.mdl",
        "models/player/hlew/scientists/edwart_scientist_extended.mdl",
        "models/player/hlew/scientists/einstein_scientist_extended.mdl",
        "models/player/hlew/scientists/eli_scientist_extended.mdl",
        "models/player/hlew/scientists/fatsci/curtis_scientist_extended.mdl",
        "models/player/hlew/scientists/fatsci/dario_scientist_extended.mdl",
        "models/player/hlew/scientists/fatsci/franklin_scientist_extended.mdl",
        "models/player/hlew/scientists/fatsci/harvey_scientist_extended.mdl",
        "models/player/hlew/scientists/fatsci/lenny_scientist_extended.mdl",
        "models/player/hlew/scientists/fatsci/murr_scientist_extended.mdl",
        "models/player/hlew/scientists/gina_scientist_extended.mdl",
        "models/player/hlew/scientists/gordon_scientist_extended.mdl",
        "models/player/hlew/scientists/gus_scientist_extended.mdl",
        "models/player/hlew/scientists/gustavo_scientist_extended.mdl",
        "models/player/hlew/scientists/hev/hev_scientist_extended.mdl",
        "models/player/hlew/scientists/jay_scientist_extended.mdl",
        "models/player/hlew/scientists/jonny_scientist_extended.mdl",
        "models/player/hlew/scientists/kleiner_scientist_extended.mdl",
        "models/player/hlew/scientists/kyle_scientist_extended.mdl",
        "models/player/hlew/scientists/leonel_scientist_extended.mdl",
        "models/player/hlew/scientists/lorena_scientist_extended.mdl",
        "models/player/hlew/scientists/luther_scientist_extended.mdl",
        "models/player/hlew/scientists/magnusson_scientist_extended.mdl",
        "models/player/hlew/scientists/manuel_scientist_extended.mdl",
        "models/player/hlew/scientists/marissa_scientist_extended.mdl",
        "models/player/hlew/scientists/marley_scientist_extended.mdl",
        "models/player/hlew/scientists/marvin_scientist_extended.mdl",
        "models/player/hlew/scientists/michael_scientist_extended.mdl",
        "models/player/hlew/scientists/poly_scientist_extended.mdl",
        "models/player/hlew/scientists/rosenberg_scientist_extended.mdl",
        "models/player/hlew/scientists/slick_scientist_extended.mdl",
        "models/player/hlew/scientists/tim_scientist_extended.mdl",
        "models/player/hlew/scientists/walter_scientist_extended.mdl",
        "models/player/hlew/scientists/yelene_scientist_extended.mdl"
    },
    [TEAM_SECURITY] = {
        "models/player/hlew/security/barney_security_extended.mdl",
        "models/player/hlew/security/barniel_security_extended.mdl",
        "models/player/hlew/security/bill_security_extended.mdl",
        "models/player/hlew/security/calhoun_security_extended.mdl",
        "models/player/hlew/security/clint_security_extended.mdl",
        "models/player/hlew/security/leonel_security_extended.mdl",
        "models/player/hlew/security/marley_security_extended.mdl",
        "models/player/hlew/security/otis_security_extended.mdl",
        "models/player/hlew/security/ted_security_extended.mdl",
        "models/player/hlew/security/tommy_security_extended.mdl"
    },

    [TEAM_HECU] = {
        "models/bruss/playermodels/hecu_alpha.mdl",
        "models/bruss/playermodels/hecu_alpha_blk.mdl",
        "models/bruss/playermodels/hecu_beret.mdl",
        "models/bruss/playermodels/hecu_classic_black.mdl",
        "models/bruss/playermodels/hecu_classic_white.mdl",
        "models/bruss/playermodels/hecu_demo.mdl",
        "models/bruss/playermodels/hecu_gasmask.mdl",
        "models/bruss/playermodels/hecu_gasmask_blk.mdl",
        "models/bruss/playermodels/hecu_helmet.mdl",
        "models/bruss/playermodels/hecu_helmet_blk.mdl",
        "models/bruss/playermodels/hecu_shotgun.mdl",
        "models/bruss/playermodels/hecu_shotgun_blk.mdl"
    }
}

TEAM_HANDS = {
    [TEAM_OFFICE] = "models/weapons/goldsrc_arms/half_life_blue_shift/juonovom/c_arms_goldsrc_bmsg.mdl",
    [TEAM_MAINTENANCE] = "models/weapons/goldsrc_arms/half_life_blue_shift/juonovom/c_arms_goldsrc_bmsg.mdl",
    [TEAM_SCIENTIST] = "models/weapons/goldsrc_arms/half_life_echoes/juonovom/c_arms_goldsrc_bmst.mdl",
    [TEAM_SECURITY] = "models/weapons/goldsrc_arms/half_life_blue_shift/juonovom/c_arms_goldsrc_bmsg.mdl",
    [TEAM_HECU] = "models/weapons/goldsrc_arms/half_life_opposing_force/juonovom/c_arms_goldsrc_hgrunt.mdl"
}

-- Define role titles and descriptions
TEAM_DATA = {
    [TEAM_OFFICE] = {
        Title = "OFFICE WORKER",
        Description = "As an office worker, your goal is to escape the facility while avoiding danger. Use your knowledge of the layout to find a safe path."
    },
    [TEAM_MAINTENANCE] = {
        Title = "MAINTENANCE WORKER",
        Description = "As a maintenance worker, you have access to restricted areas. Use your tools and expertise to aid in your escape."
    },
    [TEAM_SCIENTIST] = {
        Title = "SCIENTIST",
        Description = "As a scientist, you must escape the facility with your research. Avoid the HECU and use your intellect to survive."
    },
    [TEAM_SECURITY] = {
        Title = "SECURITY GUARD",
        Description = "As a security guard, your duty is to protect personnel and assist in their escape. Beware of the HECU forces."
    },
    [TEAM_HECU] = {
        Title = "HECU SOLDIER",
        Description = "As a member of the HECU, your mission is to eliminate all witnesses and secure the facility. Hunt down escaping personnel."
    },
    [TEAM_SPECTATOR] = {
        Title = "SPECTATOR",
        Description = "You are observing the round. You can join as HECU when late game begins."
    },
    Default = {
        Title = "UNKNOWN",
        Description = "Your role is unclear. Survive and adapt to the situation."
    }
}

concommand.Add("oe_findmodels", function(client, cmd, args)
    if ( IsValid(client) and !client:IsAdmin() ) then
        client:PrintMessage(HUD_PRINTCONSOLE, "You must be admin to use this command.\n")
        return
    end

    local identifier = args[1]
    local searchPath = args[2] or "models/"
    if ( !identifier or identifier == "" ) then
        print("Usage: oe_findmodels <identifier> [searchPath]")
        return
    end

    local function FindModelsRecursive(path, id, found)
        found = found or {}

        local files, dirs = file.Find(path .. "*", "GAME")
        for _, f in ipairs(files) do
            if ( f:EndsWith(".mdl") and string.find(string.lower(f), string.lower(id), 1, true) ) then
                table.insert(found, path .. f)
            end
        end

        for _, d in ipairs(dirs) do
            FindModelsRecursive(path .. d .. "/", id, found)
        end

        return found
    end

    local results = FindModelsRecursive(searchPath, identifier)
    if ( #results == 0 ) then
        local msg = "No models found for identifier: " .. identifier
        print(msg)
    else
        local msg = "Found models for identifier '" .. identifier .. "':"
        print(msg)

        for _, mdl in ipairs(results) do
            print(mdl)
        end
    end
end)

concommand.Add("oe_printteams", function(client, cmd, args)
    if ( IsValid(client) and !client:IsAdmin() ) then
        client:PrintMessage(HUD_PRINTCONSOLE, "You must be admin to use this command.\n")
        return
    end

    local teams = team.GetAllTeams()
    for _, t in ipairs(teams) do
        print("Team ID: " .. t.TeamID .. ", Name: " .. t.Name .. ", Color: " .. tostring(t.Color))
    end
end)

concommand.Add("oe_set_team", function(client, cmd, args)
    if ( !IsValid(client) or !client:IsAdmin() ) then
        client:PrintMessage(HUD_PRINTCONSOLE, "You must be admin to use this command.\n")
        return
    end

    local teamID = tonumber(args[1])
    if ( !teamID or teamID < 1 or teamID > #team.GetAllTeams() ) then
        client:PrintMessage(HUD_PRINTCONSOLE, "Invalid team ID. Use oe_printteams to see available teams.\n")
        return
    end

    client:SetTeam(teamID)
    client:PrintMessage(HUD_PRINTCONSOLE, "You have been set to team: " .. team.GetName(teamID) .. "\n")
end)

function GM:Print(...)
    MsgC("[Ordinance Escape] ")
    MsgC(...)
    MsgC("\n")
end

REALM_CLIENT = 1
REALM_SERVER = 2
REALM_SHARED = 3

function GM:DefineRealm(identifier)
    local prefix = string.lower(string.Left(identifier, 3))
    if ( prefix == "cl_" ) then
        return REALM_CLIENT
    elseif ( prefix == "sv_" ) then
        return REALM_SERVER
    elseif ( prefix == "sh_" ) then
        return REALM_SHARED
    end

    self:Print("Invalid file prefix for " .. identifier .. ". Must start with 'cl_', 'sv_', or 'sh_'.")

    return nil
end

function GM:Include(File, Directory, Realm)
    local realm = Realm or self:DefineRealm(File)
    if ( !realm ) then
        self:Print("Invalid file prefix for " .. File .. ". Must start with 'cl_', 'sv_', or 'sh_'.")
        return
    end

    if ( SERVER and realm == REALM_SERVER ) then
        include(Directory .. File)
        self:Print("Included server-side file: " .. File)
    elseif ( realm == REALM_SHARED ) then
        if ( SERVER ) then
            AddCSLuaFile(Directory .. File)
            self:Print("Included shared file: " .. File)
        end

        include(Directory .. File)
        self:Print("Included shared file: " .. File)
    elseif ( realm == REALM_CLIENT ) then
        if ( SERVER ) then
            AddCSLuaFile(Directory .. File)
            self:Print("Included client-side file: " .. File)
        elseif ( CLIENT ) then
            include(Directory .. File)
            self:Print("Included client-side file: " .. File)
        end
    end
end

function GM:IncludeDirectory(Directory, FromLua)
    if ( !string.EndsWith(Directory, "/") ) then
        Directory = Directory .. "/"
    end

    local basePath = engine.ActiveGamemode() .. "/gamemode/"
    if ( FromLua ) then
        basePath = ""
    end

    local searchPath = basePath .. Directory
    local files, directories = file.Find(searchPath .. "*", "LUA")

    for _, v in ipairs(files) do
        if ( string.EndsWith(v, ".lua") ) then
            self:Include(v, Directory)
        end
    end

    for _, v in ipairs(directories) do
        self:Print("Included directory: " .. Directory .. v)
        self:IncludeDirectory(Directory .. v, FromLua)
    end
end

GM:IncludeDirectory(engine.ActiveGamemode() .. "/autorun", true)

GM:Include("player_escape.lua", "player_class/", REALM_SHARED)
GM:Include("player_unassigned.lua", "player_class/", REALM_SHARED)
GM:Include("player_spectator.lua", "player_class/", REALM_SHARED)
GM:IncludeDirectory("core")
GM:IncludeDirectory("meta")
GM:IncludeDirectory("interface")
GM:IncludeDirectory("networking")
GM:IncludeDirectory("hooks")

GM:Print("Escape gamemode initialized successfully.")