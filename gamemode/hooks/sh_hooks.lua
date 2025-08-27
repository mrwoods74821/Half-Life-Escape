DEFINE_BASECLASS("gamemode_base")

function GM:CreateTeams()
    team.SetUp(TEAM_OFFICE, "Office Worker", Color(153, 153, 153), false)
    team.SetUp(TEAM_MAINTENANCE, "Maintenance Worker", Color(185, 111, 111), false)
    team.SetUp(TEAM_SCIENTIST, "Scientist", Color(235, 224, 181), false)
    team.SetUp(TEAM_SECURITY, "Security Guard", Color(40, 156, 212), false)
    team.SetUp(TEAM_HECU, "HECU", Color(32, 156, 12), false)
end

-- Table to store velocity values for interpolation
local playerVelocities = {}

-- Push teammates away from each other slightly using velocity
function GM:Think()
    for _, client in player.Iterator() do
        if ( !IsValid(client) or !client:Alive() ) then continue end

        -- Initialize velocity entry if !present
        if ( !playerVelocities[client] ) then
            playerVelocities[client] = Vector(0, 0, 0)
        end

        for _, client2 in player.Iterator() do
            if ( !IsValid(client2) or !client2:Alive() or client == client2 ) then continue end

            local distSqr = client:GetPos():DistToSqr(client2:GetPos())
            if ( distSqr > 32 ^ 2 ) then continue end

            local direction = ( client:GetPos() - client2:GetPos() ):GetNormalized()
            direction.z = 0

            direction.x = math.Round(direction.x) * 2
            direction.y = math.Round(direction.y) * 2

            if ( direction.x != 0 or direction.y != 0 ) then
                local velocity = playerVelocities[client]
                playerVelocities[client] = LerpVector(0.1, velocity, direction * 4)

                -- Apply the velocity to the client
                if ( client:GetVelocity():Length() < 100 ) then
                    client:SetVelocity(playerVelocities[client])
                end
            end
        end
    end
end

function GM:ShouldCollide(ent1, ent2)
    local snca = ent1.ShouldNotCollide
    if snca and snca( ent1, ent2 ) then return false end

    local sncb = ent2.ShouldNotCollide
    if sncb and sncb( ent2, ent1 ) then return false end

    if ( ent1:IsPlayer() and ent2:IsPlayer() ) then
        return false
    end

    return true
end

function GM:PlayerBindPress(client, bind, pressed)
    if (bind:find("+zoom") and pressed) then
        return true
    end
end