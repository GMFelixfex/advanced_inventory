dofile("mods/advanced_inventory/files/scripts/json.lua")
dofile("mods/advanced_inventory/files/scripts/json_unjank.lua")
dofile("data/scripts/lib/utilities.lua")
if not async then
    dofile("mods/advanced_inventory/files/scripts/coroutines.lua")
end

function GetPlayer()
    local player = EntityGetWithTag("player_unit") or nil
    if player ~= nil then
        return player[1]
    end
end

function GetPlayerPos(do_return_scale)
    local x, y, rot, scale_x = EntityGetTransform(GetPlayer())
    if do_return_scale then
        if (x ~= nil) then
            return x, y, scale_x
        end
    end
    if (x ~= nil) then
        return x, y
    end
end

function GetPlayerOrCameraPos()
    local x, y = EntityGetTransform(GetPlayer())
    if x == nil then
        return GameGetCameraPos()
    else
        return x, y
    end
end

function ConvertStrToNumberTable(data)
    local ret = {}
    for value in string.gmatch(data, "([^,]+)") do
        table.insert(ret, tonumber(value))
    end
    return unpack(ret)
end

function ConvertStrToTable(data)
    local ret = {}
    for value in string.gmatch(data, "([^,]+)") do
        table.insert(ret, value)
    end
    return ret
end

function GetPlayerWands()
    local player = GetPlayer()
    if (player == nil) then return {} end
    local childs = EntityGetAllChildren(player)
    local inven = nil
    if childs ~= nil then
        for _, child in ipairs(childs) do
            if EntityGetName(child) == "inventory_quick" then
                inven = child
            end
        end
    end
    local wands = {}
    if inven ~= nil then
        local items = EntityGetAllChildren(inven) or {}
        for _, child_item in ipairs(items) do
            if EntityHasTag(child_item, "wand") then
                wands[_] = child_item
            end
        end
    end

    return wands or nil
end

function GetPlayerInventory()
    local childs = EntityGetAllChildren(GetPlayer())
    local inven = nil
    if childs ~= nil then
        for _, child in ipairs(childs) do
            if EntityGetName(child) == "inventory_full" then
                inven = child
            end
        end
    end
    return inven or nil
end

function AppendName(entity, name)
        local text = {
            string = name,
            offset_y = "-6",
            scale_x="0.7",
            scale_y="0.7"
        }
        local name_entity = EntityCreateNew()
        EntityAddComponent(name_entity, "InheritTransformComponent", {
            _tags = "enabled_in_world",
            use_root_parent = "1"
        })
        AppendText(name_entity, text)
        EntityAddChild(entity, name_entity)
end

function AppendText(entity, text)
    if EntityGetIsAlive(entity) == false then return nil end
    text.offset_x = string.len(text.string)*1.9
    local component = EntityAddComponent( entity, "SpriteComponent", {
        _tags = "enabled_in_world",
        image_file = text.font or "data/fonts/font_pixel_white.xml",
        emissive = "1",
        is_text_sprite = "1",
        offset_x = text.offset_x or "0",
        offset_y = text.offset_y or "0",
        alpha = text.alpha or "1",
        update_transform = "1",
        update_transform_rotation = "0",
        text = text.string or "",
        has_special_scale = "1",
        special_scale_x = text.scale_x or "1",
        special_scale_y = text.scale_y or "1",
        z_index = "-9000"
    } )
    return component
end

function RemoveItemWithId(target, id)
    for index, item in ipairs(target) do
        if (item.id == id) then
            table.remove(target, index)
        end
    end
end

function GetItemWithId(target, id)
    for index, item in ipairs(target) do
        if (item.id == id) then
            return item
        end
    end
end

function UpdateItemWithId(target, id, new_item)
    for index, item in ipairs(target) do
        if (item.id == id) then
            target[index] = new_item
        end
    end
end


function PopulateSpellList()
    dofile_once("data/scripts/gun/gun_enums.lua")
    dofile_once("data/scripts/gun/gun_actions.lua")
    for _, spell in ipairs(actions) do
        SpellSprites[spell.id] = {
            name = GameTextGetTranslatedOrNot(spell.name),
            sprite = spell.sprite,
            type = spell.type
        }
    end
end

function GetWandStats(id)
    local serialized = {}

    local ability_comp = EntityGetFirstComponentIncludingDisabled(id, "AbilityComponent")
    serialized.sprite = ComponentGetValue2(ability_comp, "sprite_file")
    serialized.uiName = ComponentGetValue2(ability_comp, "ui_name")
    serialized.manaMax = ComponentGetValue2(ability_comp, "mana_max")
    serialized.manaChargeSpeed = ComponentGetValue2(ability_comp, "mana_charge_speed")

    serialized.reloadTime = ComponentObjectGetValue2(ability_comp, "gun_config", "reload_time")
    serialized.actionsPerRound = ComponentObjectGetValue2(ability_comp, "gun_config", "actions_per_round")
    serialized.deckCapacity = ComponentObjectGetValue2(ability_comp, "gun_config", "deck_capacity")
    serialized.shuffleDeckWhenEmpty = ComponentObjectGetValue2(ability_comp, "gun_config", "shuffle_deck_when_empty")

    serialized.spreadDegrees = ComponentObjectGetValue2(ability_comp, "gunaction_config", "spread_degrees")
    serialized.speedMultiplier = ComponentObjectGetValue2(ability_comp, "gunaction_config", "speed_multiplier")
    serialized.fireRateWait = ComponentObjectGetValue2(ability_comp, "gunaction_config", "fire_rate_wait")
    local item_comp = EntityGetFirstComponentIncludingDisabled(id, "ItemComponent")
    serialized.inven_slot = ComponentGetValue2(item_comp, "inventory_slot")
    return serialized
end

function GetWandSpells(id)
    if (id == nil or id == 0) then return {}, {} end
    local childs = EntityGetAllChildren(id)
    local always_cast = {}
    local deck = {}
    if childs ~= nil then
        local last_slot = 0
        for _, child in ipairs(childs) do
            local item_comp = EntityGetFirstComponentIncludingDisabled(child, "ItemComponent")
            local item_action_component = EntityGetFirstComponentIncludingDisabled(child, "ItemActionComponent")
            local is_always_cast = ComponentGetValue2(item_comp, "permanently_attached")
            local action_id = ComponentGetValue2(item_action_component, "action_id")
            local slot = ComponentGetValue2(item_comp, "inventory_slot")
            local empty_slots = slot - last_slot

            if empty_slots > 0 then
                for s = 1, empty_slots do
                    table.insert(deck, {gameId="0"})
                    last_slot = last_slot + 1
                end
            end
            if (is_always_cast) then
                table.insert(always_cast, {gameId=action_id})
            else
                table.insert(deck, {gameId=action_id})
                last_slot = last_slot + 1
            end
        end
    end
    return always_cast, deck
end

function SerializeWands()
    local player = GetPlayer()
    if (player == nil) then
        return "";
    end
    local serialized = {}
    local wands_ids = GetPlayerWands()

    for _, wand in ipairs(wands_ids) do
        local stats = GetWandStats(wand)
        local always_cast, deck = GetWandSpells(wand)
        table.insert( serialized, {stats=stats, alwaysCast=always_cast, deck=deck} )
    end
    return jankson.encode(serialized)
end

function ConvertStrToTable(data)
    local ret = {}
    for value in string.gmatch(data, "([^,]+)") do
        table.insert(ret, tonumber(value))
    end
    return ret
end
function ConvertTableToStr(data)
    local ret = ","
    for _, value in pairs(data) do
        ret = ret .. value .. ","
    end
    return ret
end
function GetStuff(data)
    local ret = {arm={}}
    if (#data < 7) then return nil end
    ret.arm.r = tonumber(table.remove(data,1))
    ret.arm.sy = tonumber(table.remove(data,1))
    ret.x = tonumber(table.remove(data,1))
    ret.y = tonumber(table.remove(data,1))
    ret.scale_x = tonumber(table.remove(data,1))
    ret.anim = tonumber(table.remove(data,1))
    ret.h = tonumber(table.remove(data,1))
    return ret
end

function Empty_container_of_materials(idx)
  for _ = 1, 1000 do -- avoid infinite loop
    local material = GetMaterialInventoryMainMaterial(idx)
    if material <= 0 then break end
    local matname = CellFactory_GetName(material)
    AddMaterialInventoryMaterial(idx, matname, 0)
  end
end