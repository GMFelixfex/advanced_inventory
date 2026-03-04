dofile_once("mods/advanced_inventory/files/scripts/utils.lua")
dofile_once("mods/advanced_inventory/files/scripts/core.lua")

local gp = GlobalsGetValue("ADV_INV_GLOBAL_PICKUP")

if(gp == "0" ) then
    local entity_id = GetUpdatedEntityID()
    local x, y = EntityGetTransform(entity_id)

    Pickup(x, y)
end