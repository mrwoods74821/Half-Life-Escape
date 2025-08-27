-- Thirdperson Core File

-- Add client convars for thirdperson customization
local enabled = CreateClientConVar("thirdperson_enable", "0", true, false, "Enable or disable thirdperson mode.")
local offsetX = CreateClientConVar("thirdperson_offset_x", "0", true, false, "Set the horizontal offset of the thirdperson camera.")
local offsetY = CreateClientConVar("thirdperson_offset_y", "0", true, false, "Set the vertical offset of the thirdperson camera.")
local offsetZ = CreateClientConVar("thirdperson_offset_z", "0", true, false, "Set the height offset of the thirdperson camera.")

-- Hook to modify the player's view
hook.Add("CalcView", "ThirdpersonCalcView", function(client, pos, angles, fov)
    if not enabled:GetBool() or not IsValid(client) then return end

    local trace = util.TraceLine({
        start = pos,
        endpos = pos - angles:Forward() * offsetZ:GetFloat() + angles:Right() * offsetX:GetFloat() + angles:Up() * offsetY:GetFloat(),
        filter = client
    })

    return {
        origin = trace.HitPos + trace.HitNormal * 5, -- Adjust to avoid clipping
        angles = angles,
        fov = fov
    }
end)

-- Hook to toggle thirdperson mode with a keybind
hook.Add("PlayerBindPress", "ThirdpersonToggleBind", function(client, bind, pressed)
    if bind == "+thirdperson" and pressed then
        RunConsoleCommand("thirdperson_enable", thirdpersonEnabled and "0" or "1")
        return true
    end
end)

hook.Add("ShouldDrawLocalPlayer", "ThirdpersonShouldDraw", function(client)
    if not enabled:GetBool() or not IsValid(client) then return false end
    return true -- Always draw the player model in thirdperson
end)

-- Add a console command to toggle thirdperson mode
concommand.Add("toggle_thirdperson", function()
    RunConsoleCommand("thirdperson_enable", enabled:GetBool() and "0" or "1")
end)
