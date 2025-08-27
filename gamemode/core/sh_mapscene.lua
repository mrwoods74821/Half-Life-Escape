MapScene = {}

function MapScene:Start(client)
    if ( client:Team() != TEAM_UNASSIGNED ) then
        print("MapScene: Player is not in the unassigned team, cannot start map scene")
        return false
    end

    if ( SERVER ) then
        client:SetPos(MAPSCENE_POS)
        client:SetEyeAngles(MAPSCENE_ANG)
        client:SetMoveType(MOVETYPE_NONE)
        client:SetNotSolid(true)
        client:SetNoDraw(true)
        client:SetNWBool("InMapScene", true)

        net.Start("MapSceneStart")
        net.Send(client)
    else
        hook.Add("CalcView", "MapScene_CalcView", MapScene.CalcView)
        hook.Add("ShouldDrawLocalPlayer", "MapScene_ShouldDrawLocalPlayer", MapScene.ShouldDrawLocalPlayer)
    end
end

function MapScene:Stop(client)
    if ( client:Team() != TEAM_UNASSIGNED ) then
        print("MapScene: Player is not in the unassigned team, cannot stop map scene")
        return false
    end

    if ( SERVER ) then
        client:SetMoveType(MOVETYPE_WALK)
        client:SetNotSolid(false)
        client:SetNoDraw(false)
        client:SetNWBool("InMapScene", false)

        client:Spawn()

        net.Start("MapSceneStop")
        net.Send(client)
    else
        hook.Remove("CalcView", "MapScene_CalcView")
        hook.Remove("ShouldDrawLocalPlayer", "MapScene_ShouldDrawLocalPlayer")
    end
end

function MapScene:CalcView()
    return {
        origin = MAPSCENE_POS,
        angles = MAPSCENE_ANG,
        fov = MAPSCENE_FOV
    }
end

function MapScene:ShouldDrawLocalPlayer()
    return false
end