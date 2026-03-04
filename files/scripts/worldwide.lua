dofile_once("mods/advanced_inventory/files/scripts/utils.lua")
dofile_once("mods/advanced_inventory/files/scripts/core.lua")

function Spit_item()
    local player = GetPlayer()
    local x, y = EntityGetTransform(player)
    Spitout(x, y)
end

function Eat_item()
    local player = GetPlayer()
    local x, y = EntityGetTransform(player)
    Pickup(x, y)
end







