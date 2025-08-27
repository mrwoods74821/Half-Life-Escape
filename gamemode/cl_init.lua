include("shared.lua")
include("spawnmenu/init.lua")

DEFINE_BASECLASS("gamemode_base")

local families = {
    ["tiny"] = {
        size = ScreenScaleH(6),
    },
    ["small"] = {
        size = ScreenScaleH(10),
    },
    ["regular"] = {
        size = ScreenScaleH(16),
    },
    ["large"] = {
        size = ScreenScaleH(22),
    },
    ["huge"] = {
        size = ScreenScaleH(28),
    },
    ["giant"] = {
        size = ScreenScaleH(36),
    }
}

function GM:CreateFontFamily(name, font)
    for family, data in pairs(families) do
        family = family:gsub("^%l", string.upper) -- Capitalize first letter
        surface.CreateFont(name .. family, {
            font = font or "Roboto Black",
            size = data.size
        })
    end
end

GM:CreateFontFamily("Button")
GM:CreateFontFamily("RoundTimer")
GM:CreateFontFamily("Role")
GM:CreateFontFamily("Developer", "Courier New")