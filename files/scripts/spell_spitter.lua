dofile_once("mods/advanced_inventory/files/scripts/utils.lua")
dofile_once("mods/advanced_inventory/files/scripts/core.lua")

local gs = GlobalsGetValue("ADV_INV_GLOBAL_SPITOUT")

if(gs == "0") then
    local entity_id = GetUpdatedEntityID()
    local x, y = EntityGetTransform(entity_id)

    local player = GetPlayer()
    local distance = 999
    if (player ~= nil) then
        local px, py = EntityGetTransform(player)
        distance = math.abs(x - px) + math.abs(y - py)
    end

    if (distance < 24) then
        Spitout(x, y)
    end
end