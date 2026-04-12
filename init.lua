if not async then
    dofile("mods/advanced_inventory/files/scripts/coroutines.lua")
end
dofile_once("mods/advanced_inventory/files/scripts/json.lua")
local mod_util = dofile_once("mods/advanced_inventory/files/scripts/mod_util.lua")


PlayerList = {}
BankItems = {}
SpellSprites = {}
InsertQueue = {}
local updateTimer = 0
show_bank = false
hotkey_controls = true
Sort_items = false
Refreshed_this_frame = false
Strip_spells_from_wands = false
Auto_sort = false
Drop_Item = false
Drop_Item_Hotkey = false
Drop_Item_Hotkey_hold = false
local drop_item_cooldown = 15
local drop_item_cooldown_current = 0
ModLuaFileAppend("data/scripts/biomes/temple_altar.lua", "mods/advanced_inventory/files/append/co_op_mail.lua")
ModLuaFileAppend("data/scripts/biomes/boss_arena.lua", "mods/advanced_inventory/files/append/co_op_mail.lua")

imgui = load_imgui and load_imgui({ mod = "advanced_inventory", version = "1.0.0" })

local mnee_hotkeys_enabled = ModSettingGet("advanced_inventory.mnee_hotkeys")
print("M-Nee hotkeys enabled: " .. tostring(mnee_hotkeys_enabled))

if ModIsEnabled("mnee") and mnee_hotkeys_enabled then
	ModLuaFileAppend("mods/mnee/bindings.lua", "mods/advanced_inventory/mnee.lua")
	dofile_once("mods/mnee/lib.lua")
end


function OnWorldPreUpdate()
    dofile("mods/advanced_inventory/files/scripts/ui.lua")
    
end

function OnPlayerSpawned(player_entity)
    dofile("mods/advanced_inventory/files/store.lua")
    dofile_once("mods/advanced_inventory/files/store.lua")
    dofile_once("mods/advanced_inventory/files/scripts/json.lua")
    dofile_once("mods/advanced_inventory/files/scripts/utils.lua")
    dofile_once("mods/advanced_inventory/files/scripts/worldwide.lua")
    GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", "0")
    GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", "0")
    local global_pickup = ModSettingGet("advanced_inventory.global_pickup_enabled")
    local global_spitout = ModSettingGet("advanced_inventory.global_spitout_enabled")
    if (global_pickup) then
        GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", "1")
    end
    if (global_spitout) then
        GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", "1")
    end
    Auto_sort = ModSettingGet("advanced_inventory.auto_sorting_enabled")
    Strip_spells_from_wands = ModSettingGet("advanced_inventory.auto_wand_stripping_enabled")
    NT.refresh = true
end

function OnPausePreUpdate()
    if (not GamePaused) then
        GamePaused = true
    end
end

function OnWorldPostUpdate()
    if (GamePaused) then GamePaused = false end

    if(updateTimer >= 30) then
        if #InsertQueue > 0 then
            InsertItemsIntoQueue()
        end
        updateTimer = 0
    end
    updateTimer = updateTimer + 1

    if (NT ~= nil and NT.refresh) then
        ReloadBankItems()
        Autosort()
        NT.refresh = false
        Refreshed_this_frame = true
    end
    if (Sort_items) then
        SortItems()
        Sort_items = false
    end
    Refreshed_this_frame = false

    -- global pickup and spitout handling
    local global_pickup = GlobalsGetValue("ADV_INV_GLOBAL_PICKUP")
    local global_spitout = GlobalsGetValue("ADV_INV_GLOBAL_SPITOUT")
    if(NT ~= nil and NT.initialized) then 
        if(updateTimer % 3 == 0) then
            if(global_pickup == "1") then
                Eat_item()
            end

            if(global_spitout == "1") then
                Spit_item()
            end
        end
    end

    -- Prevent hotkeys from working when the player is typing in a textbox
    if (hotkey_controls == false) then return end

    -- M-Nee hotkey handling
    if mnee_hotkeys_enabled then
        if (get_binding_pressed("GlobalPickup", "Pickup")) 
        then
            if (global_pickup == "0") then
                    GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", "1")
                    GamePrint("Global Pickup M-Nee: Enabled")
                end
            if (global_pickup == "1") then
                    GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", "0")
                    GamePrint("Global Pickup M-Nee: Disabled")
                end
        end
        if (get_binding_pressed("GlobalPickup", "Spitout"))
        then
            if (global_spitout == "0") then
                    GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", "1")
                    GamePrint("Global Spitout M-Nee: Enabled")
                end
            if (global_spitout == "1") then
                    GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", "0")
                    GamePrint("Global Spitout M-Nee: Disabled")
                end
        end
        if (get_binding_pressed("GlobalPickup", "Bank"))
        then
            ToggleBank()
        end

        Drop_Item_Hotkey_hold = get_binding_pressed("GlobalPickup", "Drop")
            


    else

    -- regular hotkeys if M-Nee hotkeys are not enabled
        local global_pickup_key = mod_util:get_hotkey("global_pickup_hotkey")
        local global_spitout_key = mod_util:get_hotkey("global_spitout_hotkey")
        local open_bank_key = mod_util:get_hotkey("open_bank_hotkey")
        if (global_pickup_key()) then
            if (global_pickup == "0") then
                GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", "1")
                GamePrint("Global Pickup: Enabled")
            else
                GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", "0")
                GamePrint("Global Pickup: Disabled")
            end
        end
        if (global_spitout_key()) then
            if (global_spitout == "0") then
                GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", "1")
                GamePrint("Global Spitout: Enabled")
            else
                GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", "0")
                GamePrint("Global Spitout: Disabled")
            end
        end
        if (open_bank_key()) then
            ToggleBank()
        end
        if ModIsEnabled("quick_drop") then
            local keycode = tonumber(ModSettingGet("quick_drop.hotkey")) or 0
            local type = ModSettingGet("quick_drop.hotkey_type")
            local is_mouse = type == "mouse"
            Drop_Item_Hotkey_hold = is_mouse and InputIsMouseButtonJustDown(keycode) or InputIsKeyJustDown(keycode)
        else
            Drop_Item_Hotkey_hold = mod_util:get_hotkey("drop_item_hotkey")()
        end

        -- Todo: Start Cooldown for Drop Item Hotkey to prevent multiple drops in one key pressed
        
        if (Drop_Item_Hotkey_hold and drop_item_cooldown_current <= 0) then
            Drop_Item_Hotkey = true
            drop_item_cooldown_current = drop_item_cooldown
        end

        if (not Drop_Item_Hotkey_hold and drop_item_cooldown_current <= 0) then
            Drop_Item_Hotkey = false
        end

        if (drop_item_cooldown_current > 0) then
            drop_item_cooldown_current = drop_item_cooldown_current - 1
        end

    end

    
end


function OnModInit()
    _G._ModTextFileGetContent = ModTextFileGetContent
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

function ToggleBank()
    show_bank = not show_bank
    Autosort()
end

function ReloadBankItems()
    BankItems = {}
    local queue = json.decode(NT.wsQueue)
    for index, item in ipairs(queue) do
        table.insert(BankItems, item)
    end
end

function Autosort() 
    if (show_bank) then
        
        if (Auto_sort) then
            Sort_items = true
        end
    end
end

function InsertItemsIntoQueue()
    local wsQueue = json.decode(NT.wsQueue)
    --print("Inserting items into queue. Current wsQueue length: " .. tostring(#wsQueue)) --- IGNORE ---
    --print("-----------------------------------------------------")
    --print("Current InsertQueue length: " .. tostring(#InsertQueue)) --- IGNORE ---
    --print("InsertQueue contents: " .. json.encode(InsertQueue)) --- IGNORE --- 
    for i, item in ipairs(InsertQueue) do
        -- Get the last item form the InsertQueue
        local type = item.type -- "s", "w", "f", "i"
        if (type == "s") then
            -- Check if item is already in wsQueue
            local alreadyInQueue = false
            for index, queuedItem in ipairs(wsQueue) do
                if (queuedItem.gameId == item.gameId) then
                    wsQueue[index].itemCount = queuedItem.itemCount + item.itemCount
                    alreadyInQueue = true
                    break
                end
            end
            if (not alreadyInQueue) then
                NT.lastId = NT.lastId + 1
                local newId = "b" .. tostring(NT.lastId)
                table.insert(wsQueue, {
                    id = newId,
                    gameId = item.gameId,
                    usesRemaining=item.usesRemaining,
                    itemCount = item.itemCount
                })
            end
        elseif (type == "w") then
            NT.lastId = NT.lastId + 1
            local newId = "b" .. tostring(NT.lastId)
            table.insert(wsQueue, {
                id = newId,
                stats = item.stats,
                always_cast = item.always_cast,
                deck = item.deck
            })
        elseif (type == "f") then
            local alreadyInQueue = false
            for index, queuedItem in ipairs(wsQueue) do
                if (item.content ~= nil and json.encode(item.content) == json.encode(queuedItem.content) and item.isChest == queuedItem.isChest) then
                    wsQueue[index].itemCount = wsQueue[index].itemCount + item.itemCount
                    alreadyInQueue = true
                    break
                end
            end
            if (not alreadyInQueue) then
                NT.lastId = NT.lastId + 1
                local newId = "b" .. tostring(NT.lastId)
                table.insert(wsQueue, {
                    id = newId,
                    content = item.content,
                    isChest = item.isChest,
                    color = item.color,
                    itemCount = item.itemCount
                })
            end
        elseif (type == "i") then
            local alreadyInQueue = false
            for index, queuedItem in ipairs(wsQueue) do
                if (item.path ~= nil and item.path == queuedItem.path) then
                    wsQueue[index].itemCount = wsQueue[index].itemCount + item.itemCount
                    alreadyInQueue = true
                    break
                end
            end
            if (not alreadyInQueue) then
                NT.lastId = NT.lastId + 1
                local newId = "b" .. tostring(NT.lastId)
                table.insert(wsQueue, {
                    id = newId,
                    path = item.path,
                    sprite = item.sprite,
                    itemCount = item.itemCount
                })
            end
        end
    end
    InsertQueue = {}
    NT.wsQueue = json.encode(wsQueue)
    NT.refresh = true
end