if initialized == nil then initialized = false; end


if not initialized then
    wand_cache = {}
    initialized = true
    dofile_once("mods/advanced_inventory/files/scripts/item_list.lua")
    dofile_once("data/scripts/gun/procedural/wands.lua")
    dofile_once( "data/scripts/lib/utilities.lua" )
    dofile_once("mods/advanced_inventory/files/scripts/utils.lua")
    local textbox = dofile_once("mods/advanced_inventory/files/scripts/lamas/textbox.lua")
    local gui = gui or GuiCreate();
    textbox.gui = gui
    local gui_id = 6969
    GuiStartFrame( gui );
    local screen_width, screen_height = GuiGetScreenDimensions(gui)
    show_bank = false
    local bankfilter = ""
    
    local filteredItems = {}
    local bank_offset = 0
    local just_exccluded_tab_sorted = false
    local last_excluded_toggle = ""
    local last_inven_is_open = false
    local _wand_tooltip = {
        "$inventory_shuffle",
        "$inventory_actionspercast",
        "$inventory_castdelay",
        "$inventory_rechargetime",
        "$inventory_manamax",
        "$inventory_manachargespeed",
        "$inventory_capacity",
        "$inventory_spread"
    }
    local sortOptions = {"Unsorted", "Standard", "Alphabetical", "Reverse Alphabetical", "Item Count", "Reverse Item Count"}
    local selectedSortOption = 1
    local sortText = "Sort: Unsorted"
    local selectedTab = "all"
    local bankTabs = {
        {id="all", icon = "all.png"},
        {id="wands", icon = "wands.png"},
        {id="spells", icon = "spells.png"},
        {id="items", icon = "items.png"}
    }
    local sortKeyHax = "" -- dont do this eww
    local function sort_shuffle(a,b)
        if (a.stats == nil or b.stats == nil) then return false end
        return not a.stats[sortKeyHax] and b.stats[sortKeyHax]
    end

    local function sort_bicc(a,b)
        if (a.stats == nil or b.stats == nil) then return false end
        return a.stats[sortKeyHax] > b.stats[sortKeyHax]
    end

    local function sort_smol(a,b)
        if (a.stats == nil or b.stats == nil) then return false end
        return a.stats[sortKeyHax] < b.stats[sortKeyHax]
    end

    local tabToggles = {
        all={},
        wands={
            {icon="mods/advanced_inventory/files/ui/wands_sorting/icon_gun_shuffle-1.png", tooltip="Shuffle", key="shuffle_deck_when_empty", enabled=true, fn=sort_shuffle},
            {icon="mods/advanced_inventory/files/ui/wands_sorting/icon_gun_actions_per_round-1.png", tooltip="Casts", key="actions_per_round", enabled=true, fn=sort_smol},
            {icon="mods/advanced_inventory/files/ui/wands_sorting/icon_fire_rate_wait-1.png", tooltip="Cast Delay", key="fire_rate_wait", enabled=true, fn=sort_smol},
            {icon="mods/advanced_inventory/files/ui/wands_sorting/icon_reload_time-1.png", tooltip="Recharge Time", key="reload_time", enabled=true, fn=sort_smol},
            {icon="mods/advanced_inventory/files/ui/wands_sorting/icon_mana_max-1.png", tooltip="Mana Max", key="mana_max", enabled=false, fn=sort_bicc},
            {icon="mods/advanced_inventory/files/ui/wands_sorting/icon_mana_charge_speed-1.png", tooltip="Mana Charge Speed", key="mana_charge_speed", enabled=false, fn=sort_bicc},
            {icon="mods/advanced_inventory/files/ui/wands_sorting/icon_gun_capacity-1.png", tooltip="Capacity", key="deck_capacity", enabled=false, fn=sort_bicc},
            {icon="mods/advanced_inventory/files/ui/wands_sorting/icon_spread_degrees-1.png", tooltip="Spread", key="spread_degrees", enabled=false, fn=sort_smol},
        },
        spells={
            {icon="mods/advanced_inventory/files/ui/buttons/light_bullet_trigger.png", tooltip="Projectiles", enabled=true},
            {icon="mods/advanced_inventory/files/ui/buttons/polymorph_field.png", tooltip="Static Projectiles", enabled=true},
            {icon="mods/advanced_inventory/files/ui/buttons/bloodlust.png", tooltip="Modifiers", enabled=true},
            {icon="mods/advanced_inventory/files/ui/buttons/burst_4.png", tooltip="Multicasts", enabled=true},
            {icon="mods/advanced_inventory/files/ui/buttons/material_water.png", tooltip="Materials", enabled=true},
            {icon="mods/advanced_inventory/files/ui/buttons/alpha.png", tooltip="Other", enabled=true},
            {icon="mods/advanced_inventory/files/ui/buttons/x_ray.png", tooltip="Utility", enabled=true},
            {icon="mods/advanced_inventory/files/ui/buttons/torch.png", tooltip="Passive", enabled=true},
        },
        items={}
    }

    -- typename -> path to sprite; 
    -- projectile, static_projectile, modifier, material, passive, utility, draw_many, other
    --[[
    ACTION_TYPE_PROJECTILE	= 0
    ACTION_TYPE_STATIC_PROJECTILE = 1
    ACTION_TYPE_MODIFIER	= 2
    ACTION_TYPE_DRAW_MANY	= 3
    ACTION_TYPE_MATERIAL	= 4
    ACTION_TYPE_OTHER		= 5
    ACTION_TYPE_UTILITY		= 6
    ACTION_TYPE_PASSIVE		= 7
    ]]--
    local SpellTypeSprites = {
        [0] = {sprite="data/ui_gfx/inventory/item_bg_projectile.png"},
        [1] = {sprite="data/ui_gfx/inventory/item_bg_static_projectile.png"},
        [2] = {sprite="data/ui_gfx/inventory/item_bg_modifier.png"},
        [3] = {sprite="data/ui_gfx/inventory/item_bg_draw_many.png"},
        [4] = {sprite="data/ui_gfx/inventory/item_bg_material.png"},
        [5] = {sprite="data/ui_gfx/inventory/item_bg_other.png"},
        [6] = {sprite="data/ui_gfx/inventory/item_bg_utility.png"},
        [7] = {sprite="data/ui_gfx/inventory/item_bg_passive.png"}, 
    }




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
    PopulateSpellList()
    local function reset_id()
        gui_id = 6969
    end
    
    local function next_id()
        local id = gui_id
        gui_id = gui_id + 1
        return id
    end

    local function previous_data( gui )
        local left_click,right_click,hover,x,y,width,height,draw_x,draw_y,draw_width,draw_height = GuiGetPreviousWidgetInfo( gui );
        if left_click == 1 then left_click = true; elseif left_click == 0 then left_click = false; end
        if right_click == 1 then right_click = true; elseif right_click == 0 then right_click = false; end
        if hover == 1 then hover = true; elseif hover == 0 then hover = false; end
        return left_click,right_click,hover,x,y,width,height,draw_x,draw_y,draw_width,draw_height;
    end

    -- Bank window drag state and helpers
    local bank_window = { x = nil, y = nil, w = 254, h = 224, drag_x = 0, drag_y = 0, id = "bank" }
    local drag_window_id = nil

    local function scaled_mouse_position()
        local sw, sh = GuiGetScreenDimensions( gui )
        local sx, sy = sw / 1280, sh / 720
        local mx, my = InputGetMousePosOnScreen()
        return mx * sx, my * sy
    end

    local function clamp_bank()
        local screen_width, screen_height = GuiGetScreenDimensions( gui )
        bank_window.x = math.max( 0, math.min( bank_window.x, screen_width - bank_window.w ) )
        bank_window.y = math.max( 13, math.min( bank_window.y, screen_height - bank_window.h ) )
    end

    local function try_drag_bank( hovered, mouse_x, mouse_y )
        if not bank_window then return end
        if (not drag_window_id) and hovered == true and InputIsMouseButtonJustDown(1) then
            bank_window.drag_x, bank_window.drag_y = mouse_x - bank_window.x, mouse_y - bank_window.y
            drag_window_id = bank_window.id
        end
        if drag_window_id == bank_window.id then
            bank_window.x = mouse_x - bank_window.drag_x
            bank_window.y = mouse_y - bank_window.drag_y
            clamp_bank()
            if not InputIsMouseButtonDown(1) then
                drag_window_id = nil
            end
        end
    end

    local function wand_tooltip(wand)
        local ret = {
            wand.shuffle_deck_when_empty and "Yes" or "No",
            tostring(wand.actions_per_round),
            string.format("%.2f",wand.fire_rate_wait / 60),
            string.format("%.2f",wand.reload_time / 60),
            string.format("%.0f",wand.mana_max),
            string.format("%.0f",wand.mana_charge_speed),
            tostring(wand.deck_capacity),
            string.format("%.2f DEG",wand.spread_degrees)
        }
        return ret
    end

    local function flask_info(flask, chest)
        local materials = ""
        local d = 10
        if (chest) then d = 15 end
        for i, inv in ipairs(flask) do
            local translated_text = ""
            translated_text = GameTextGetTranslatedOrNot(CellFactory_GetUIName(inv.id))
            materials = materials .. string.format("%s%s %s\n",
            math.ceil(inv.amount / d),
            "%",
            translated_text)
        end
        return materials
    end

    local function change_bank_offset(num, pages)
        local offset = bank_offset + num
        if (offset >= 0 and offset <= pages) then
            bank_offset = offset
        end
        if (offset < 0) then
            bank_offset = 0
        end
        if (offset > pages) then
            bank_offset = pages
        end
    end

    local function get_wand_sprite(filename)
        if (wand_cache[filename] ~= nil) then return wand_cache[filename] end
        local wand = {}
        wand.sprite = filename
        if (filename:sub(-#".xml") == ".xml") then
            wand.sprite = _ModTextFileGetContent(filename):match([[filename="([^"]+)]])
        end

        local w, h = GuiGetImageDimensions(gui, wand.sprite, 1)
        local ox = ((w - 20) / 2) * -1
        local oy = ((h - 20) / 2) * -1
        wand.ox = ox
        wand.oy = oy
        wand_cache[filename] = wand
        return wand_cache[filename]
    end

    local function render_wand(item, x, y, nx, ny, force, hover)
        local wand = get_wand_sprite(item.stats.sprite)
        local always_casts = item.always_cast or {}
        if (#always_casts > 0) then
            GuiZSetForNextWidget(gui, 5)
            GuiImage(gui, next_id(), x-3, y-3, "mods/advanced_inventory/files/ui/item_wand_ac.png", 1,1.3)
        else
            GuiZSetForNextWidget(gui, 5)
            GuiImage(gui, next_id(), x-3, y-3, "mods/advanced_inventory/files/ui/item_wand_n.png", 1,1.3)
        end
        if (hover or force) then
            local player = PlayerList[item.sentBy] or {name="Me"}
            local nox, nyx = 5, 0
            GuiZSetForNextWidget(gui, 6)
            GuiImageNinePiece(gui, next_id(), nx, ny, 160, 160, 1)
            GuiZSetForNextWidget(gui, 5)
            GuiImage(gui, next_id(), nx + 125, ny + 80, wand.sprite, 1, 2.2, 0, -1.5708)
            GuiZSetForNextWidget(gui, 5)
            if (not force) then
                GuiText(gui, nx + nox, ny + nyx, "Sent By " .. player.name)
            end
            nyx = nyx + 15

            for key, value in ipairs(wand_tooltip(item.stats))do
                GuiZSetForNextWidget(gui, 5)
                GuiText(gui, nx + nox, ny + nyx, _wand_tooltip[key])
                GuiZSetForNextWidget(gui, 5)
                GuiText(gui, nx + 80, ny + nyx, tostring(value))
                nyx = nyx + 10
            end
            nyx = nyx + 10
            local deck = item.deck or {}
            if (#always_casts > 0) then
                GuiZSetForNextWidget(gui, 5)
                GuiText(gui, nx + 5, ny + nyx, "Always casts")
                nox = 60
                for index, value in ipairs(always_casts) do
                    if (value.gameId ~= "0") then
                        GuiZSetForNextWidget(gui, 5)
                        GuiImage(gui, next_id(), nx + nox, ny + nyx, SpellSprites[value.gameId].sprite, 1, 0.8, 0.8)
                        nox = nox + 15
                    end
                end
                nox = 5
                nyx = nyx + 15
            end
            for index, value in ipairs(deck) do
                if (value.gameId ~= "0") then
                    GuiZSetForNextWidget(gui, 5)
                    GuiImage(gui, next_id(), nx + nox, ny + nyx, SpellSprites[value.gameId].sprite, 1, 0.8, 0.8)
                    nox = nox + 15
                    if (index % 10 == 0) then
                        nyx = nyx + 20
                        nox = 5
                    end
                end
            end
            
        end

        
        --local wand = get_wand_sprite(item.stats.sprite)
        if (not force) then
            GuiZSetForNextWidget(gui, 7)
            GuiImage(gui, next_id(), x + wand.ox, y + wand.oy, wand.sprite, 1, 1, 1)
        end
        
    end

    local function draw_item_sprite(item, x,y, hover, left, right)
        --GuiZSetForNextWidget(gui, 8)
        if (item.gameId ~= nil) then --spell
            local player = PlayerList[item.sentBy] or {name="Me"}
            local spell_description = ""
            if (tonumber(item.usesRemaining) > -1) then
                spell_description = spell_description .. "\nUses Remaining: " .. item.usesRemaining
            end
            if (player ~= nil) then
                spell_description = spell_description .. "\nSent by: " .. player.name
            end
            local spell = SpellSprites[item.gameId]
            GuiTooltip(gui, spell.name, spell_description)
            GuiZSetForNextWidget(gui, 8)
            GuiImage(gui, next_id(), x +2, y +2,  spell.sprite, 1,1,1)--SpellSprites[item.gameId], 1)
            GuiZSetForNextWidget(gui, 8)
            -- Get spell type sprites
            local spell_type = spell.type
            if (spell_type ~= nil) then
                GuiImage(gui, next_id(), x-3, y-3, SpellTypeSprites[spell_type].sprite, 1,1.3)
            end
            
            local itemcount = tonumber(item.itemCount)
            if (itemcount > 99) then
                GuiText(gui, x + 10, y + 10, "99+") --Item counter
            elseif (itemcount > 9) then
                GuiText(gui, x + 12, y + 10, tostring(itemcount)) --Item counter
            elseif (itemcount > 0) then
                GuiText(gui, x + 14, y + 10, tostring(itemcount)) --Item counter
            end

            --[[
                local uses_remaining = tonumber(item.usesRemaining)
                if (uses_remaining > 99) then
                    GuiText(gui, x + 10, y , tostring(uses_remaining)) --Uses remaining counter
                elseif (uses_remaining > 9) then
                    GuiText(gui, x + 12, y, tostring(uses_remaining)) --Uses remaining counter
                elseif (uses_remaining > -1) then
                    GuiText(gui, x + 14, y, tostring(uses_remaining)) --Uses remaining counter
                end
            ]]

            
        elseif (item.stats ~= nil) then --wand
            local nx, ny = (screen_width / 2) - 260, (screen_height/2) - 95
            render_wand(item, x, y, nx, ny, false, hover)
        elseif (item.content ~= nil) then --flask
            local player = PlayerList[item.sentBy] or {name="Me"}
            local container_name = item.isChest and "Powder Pouch" or "Flask"
            if (player ~= nil) then
                container_name = container_name .. "\nSent by: " .. player.name
            end
            GuiTooltip(gui, container_name, flask_info(item.content, item.isChest))
            GuiZSetForNextWidget(gui, 7)
            if (item.isChest) then
                GuiImage(gui, next_id(), x + 2, y + 2, "data/ui_gfx/items/material_pouch.png", 1, 1, 1)
            else
                GuiColorSetForNextWidget(gui, item.color.r, item.color.g, item.color.b, 1)
                GuiImage(gui, next_id(), x + 2, y + 2, "data/ui_gfx/items/potion.png", 1, 1, 1)
            end
            
            local itemcount = tonumber(item.itemCount)
            if (itemcount > 99) then
                GuiText(gui, x + 10, y + 10, "99+") --Item counter
            elseif (itemcount > 9) then
                GuiText(gui, x + 12, y + 10, tostring(itemcount)) --Item counter
            elseif (itemcount > 0) then
                GuiText(gui, x + 14, y + 10, tostring(itemcount)) --Item counter
            end
        elseif (item.path ~= nil) then
            local player = PlayerList[item.sentBy] or {name="Me"}
            local item_name = item.name or ""
            item_name = GameTextGetTranslatedOrNot(item_name)
            if (player ~= nil) then
                item_name = item_name .. "\nSent by: " .. player.name
            end
            GuiTooltip(gui, item_name, "")
            local w, h = GuiGetImageDimensions(gui, item.sprite, 1)
            local ox = ((w - 20) / 2) * -1
            local oy = ((h - 20) / 2) * -1
            GuiZSetForNextWidget(gui, 7)
            GuiImage(gui, next_id(), x + ox, y + oy, item.sprite, 1, 1, 1)
            local itemcount = tonumber(item.itemCount)
            if (itemcount > 99) then
                GuiText(gui, x + 10, y + 10, "99+") --Item counter
            elseif (itemcount > 9) then
                GuiText(gui, x + 12, y + 10, tostring(itemcount)) --Item counter
            elseif (itemcount > 0) then
                GuiText(gui, x + 14, y + 10, tostring(itemcount)) --Item counter
            end
        end
    end

    local function draw_bank_item(x, y, i)
        local item_offset = i + bank_offset * 40
        local item = filteredItems[item_offset]
        

        GuiZSetForNextWidget(gui, 9)
        GuiImageButton(gui, next_id(), x, y, "", "mods/advanced_inventory/files/ui/slot.png")
        local left, right, hover = previous_data(gui)
        if (left or (hover and Drop_Item_Hotkey)) then
            if (item ~= nil) then
                local wsQueue = json.decode(NT.wsQueue)
                local item = GetItemWithId(BankItems, item.id)
                -- Reduce item count or remove from queue and bank
                if (item.itemCount ~= nil) then
                    local itemCount = tonumber(item.itemCount)
                    if (itemCount > 1) then
                        item.itemCount = itemCount - 1
                        UpdateItemWithId(wsQueue, item.id, item)
                        UpdateItemWithId(BankItems, item.id, item)
                    else
                        RemoveItemWithId(wsQueue, item.id)
                        RemoveItemWithId(BankItems, item.id)
                    end
                else
                    RemoveItemWithId(wsQueue, item.id)
                    RemoveItemWithId(BankItems, item.id)
                end
                if(GlobalsGetValue("ADV_INV_GLOBAL_SPITOUT")=="0") then 
                    GamePrint("Stay on the left wing altar in the holy mountain to receive your item.")
                elseif (Drop_Item_Hotkey) then
                    GamePrint("Item Dropped on the ground.")
                    Drop_Item_Hotkey = false
                    Drop_Item = true
                else
                    GamePrint("Item received, directly into your inventory.")

                end
                local queue = json.decode(NT.queuedItems)
                table.insert(queue, item)
                NT.wsQueue = json.encode(wsQueue)
                NT.queuedItems = json.encode(queue)
            end
        end

        if (item ~= nil) then
            draw_item_sprite(item, x, y, hover, left, right)
        end
    end

    local function filterItems()
        local filterkey = bankfilter
        if (filterkey == "" and selectedTab == "all") then
            filteredItems = BankItems
            return
        end
        local idk = {}
        local ret = {}

        for _, item in ipairs(BankItems) do
            if ((selectedTab == "wands" or selectedTab == "all") and item.stats ~= nil) then
                table.insert(idk, item)
            elseif ((selectedTab == "spells" or selectedTab == "all") and item.gameId ~= nil) then
                if (selectedTab == "spells") then
                    local spell = SpellSprites[item.gameId]
                    if (tabToggles[selectedTab][spell.type + 1].enabled) then
                        table.insert(idk, item)
                    end
                else
                    table.insert(idk, item)
                end
            elseif ((selectedTab == "items" or selectedTab == "all") and (item.path ~= nil or item.content ~= nil)) then
                table.insert(idk, item)
            end
        end
        if (selectedTab == "wands") then
            local wandFilters = tabToggles[selectedTab]
            for _, filter in pairs(wandFilters) do
                if (filter.enabled) then
                    sortKeyHax = filter.key -- ewww dont do
                    table.sort(idk, filter.fn)
                end
            end
        end

        if (filterkey == "") then
            filteredItems = idk
            return
        end

        --print("Bank filter: " .. filterkey)

        for _, item in ipairs(idk) do
            if (item.gameId ~= nil) then -- spell
                local spell = SpellSprites[item.gameId]
                if (string.find(string.lower(spell.name), string.lower(filterkey))) then
                    table.insert(ret, item)
                end
            elseif (item.stats ~= nil) then -- wand
                local found = false
                for _, action in ipairs(item.alwaysCast or {}) do
                    local spell = SpellSprites[action.gameId]
                    if (spell ~= nil) then
                        if (string.find(string.lower(spell.name), string.lower(filterkey))) then
                            found = true
                        end
                    end
                end
                for _, action in ipairs(item.deck or {}) do
                    local spell = SpellSprites[action.gameId]
                    if (spell ~= nil) then
                        if (string.find(string.lower(spell.name), string.lower(filterkey))) then
                            found = true
                        end
                    end
                end

                if (found) then
                    table.insert(ret, item)
                end
            elseif (item.content ~= nil) then -- flask
                local container = item.isChest and "Powder Stash\n" or "Flask\n"
                container = container .. flask_info(item.content, item.isChest)
                if (string.find(string.lower(container), string.lower(filterkey))) then
                    table.insert(ret, item)
                end
            elseif (item.path ~= nil) then -- entity item
                local item_name = item.name or ""
                item_name = GameTextGetTranslatedOrNot(item_name)
                if (string.find(string.lower(item_name), string.lower(filterkey))) then
                    table.insert(ret, item)
                end
            end
        end

        filteredItems = ret
    end

    local function getLocalizedMaterialName(id)
        local string = CellFactory_GetUIName(id)
        local pattern = "%$%w[%w_]+"
        string = string:gsub(pattern, GameTextGetTranslatedOrNot, 1)
        if string:find(pattern) then
            return self:Locale(string)
        else
            return string
        end
    end

    function SortItems()
        if (sortOptions[selectedSortOption] == "Unsorted") then
            if (not Refreshed_this_frame) then
                ReloadBankItems()
            end
            
            return
        end

        table.sort(BankItems, function (a, b)

            if sortOptions[selectedSortOption] == "Standard" then
                if (a.gameId) then
                    if (b.gameId) then return a.gameId < b.gameId end
                    if (b.stats) then return false end
                    if (b.content) then return true end
                    if (b.path) then return true end
                elseif (a.stats) then
                    if (b.gameId) then return true end
                    if (b.stats) then return a.stats.sprite < b.stats.sprite end
                    if (b.content) then return true end
                    if (b.path) then return true end
                elseif (a.content) then
                    if (b.gameId) then return false end
                    if (b.stats) then return false end
                    if (b.content) then return false end
                    if (b.path) then return true end
                elseif (a.path) then
                    return false
                end
                return false

            elseif sortOptions[selectedSortOption] == "Alphabetical" then
                local a_name = ""
                local b_name = ""
                if (a.gameId) then
                    a_name = SpellSprites[a.gameId] and SpellSprites[a.gameId].name or ""
                elseif (a.stats) then
                    a_name = a.stats.sprite or ""
                elseif (a.content) then
                    a_name = getLocalizedMaterialName(a.content[1].id) or "Flask"
                elseif (a.path) then
                    a_name = a.name or ""
                    a_name = GameTextGetTranslatedOrNot(a_name)
                end

                if (b.gameId) then
                    b_name = SpellSprites[b.gameId] and SpellSprites[b.gameId].name or ""
                elseif (b.stats) then
                    b_name = b.stats.sprite or ""
                elseif (b.content) then
                    b_name = getLocalizedMaterialName(b.content[1].id) or "Flask"
                elseif (b.path) then
                    b_name = b.name or ""
                    b_name = GameTextGetTranslatedOrNot(b_name)
                end
                a_name = string.lower(a_name)
                b_name = string.lower(b_name)
                --print("a content name: " .. a_name)
                --print("b content name: " .. b_name)

                return a_name < b_name
            elseif sortOptions[selectedSortOption] == "Reverse Alphabetical" then
                local a_name = ""
                local b_name = ""
                if (a.gameId) then
                    a_name = SpellSprites[a.gameId] and SpellSprites[a.gameId].name or ""
                elseif (a.stats) then
                    a_name = a.stats.sprite or ""
                elseif (a.content) then
                    a_name = getLocalizedMaterialName(a.content[1].id) or "Flask"
                elseif (a.path) then
                    a_name = a.name or ""
                    a_name = GameTextGetTranslatedOrNot(a_name)
                end

                if (b.gameId) then
                    b_name = SpellSprites[b.gameId] and SpellSprites[b.gameId].name or ""
                elseif (b.stats) then
                    b_name = b.stats.sprite or ""
                elseif (b.content) then
                    b_name = getLocalizedMaterialName(b.content[1].id) or "Flask"
                elseif (b.path) then
                    b_name = b.name or ""
                    b_name = GameTextGetTranslatedOrNot(b_name)
                end
                a_name = string.lower(a_name)
                b_name = string.lower(b_name)
                --print("a content name: " .. a_name)
                --print("b content name: " .. b_name)

                return a_name > b_name
            elseif sortOptions[selectedSortOption] == "Item Count" then
                local a_count = tonumber(a and a.itemCount) or 1
                local b_count = tonumber(b and b.itemCount) or 1

                -- If either item has an itemCount, prioritize sorting by it (descending)
                if (a_count ~= 0 or b_count ~= 0) then
                    if (a_count ~= b_count) then
                        return a_count > b_count
                    end
                    -- counts equal -> fallthrough to existing type/name tiebreakers
                end

                if (a.gameId) then
                    if (b.gameId) then return a.gameId < b.gameId end
                    if (b.stats) then return false end
                    if (b.content) then return true end
                    if (b.path) then return true end
                elseif (a.stats) then
                    if (b.gameId) then return true end
                    if (b.stats) then return a.stats.sprite < b.stats.sprite end
                    if (b.content) then return true end
                    if (b.path) then return true end
                elseif (a.content) then
                    if (b.gameId) then return false end
                    if (b.stats) then return false end
                    if (b.content) then return false end
                    if (b.path) then return true end
                elseif (a.path) then
                    return false
                end
                return false
            else -- Reverse Item Count
                local a_count = tonumber(a and a.itemCount) or 1
                local b_count = tonumber(b and b.itemCount) or 1

                -- If either item has an itemCount, prioritize sorting by it (ascending)
                if (a_count ~= 0 or b_count ~= 0) then
                    if (a_count ~= b_count) then
                        return a_count < b_count
                    end
                    -- counts equal -> fallthrough to existing type/name tiebreakers
                end

                if (a.gameId) then
                    if (b.gameId) then return a.gameId < b.gameId end
                    if (b.stats) then return false end
                    if (b.content) then return true end
                    if (b.path) then return true end
                elseif (a.stats) then
                    if (b.gameId) then return true end
                    if (b.stats) then return a.stats.sprite < b.stats.sprite end
                    if (b.content) then return true end
                    if (b.path) then return true end
                elseif (a.content) then
                    if (b.gameId) then return false end
                    if (b.stats) then return false end
                    if (b.content) then return false end
                    if (b.path) then return true end
                elseif (a.path) then
                    return false
                end
                return false
            end


        end)
    end

    local function draw_tab(id, icon, x, y)
        local background = "deselected.png"
        if (id == selectedTab) then background = "selected.png" end
        GuiZSetForNextWidget(gui, 9)
        GuiImage(gui, next_id(), x-8, y-8, "mods/advanced_inventory/files/ui/" .. background, 1, 1, 1)
        GuiZSetForNextWidget(gui, 8)
        if (GuiImageButton(gui, next_id(), x-3, y-3, "", "mods/advanced_inventory/files/ui/" .. icon)) then
            selectedTab = id
        end
        GuiTooltip(gui, id, "")
    end

    local function draw_item_bank()
        local screen_width, screen_height = GuiGetScreenDimensions(gui)
        if (bank_window.x == nil or bank_window.y == nil) then
            bank_window.x = math.floor(screen_width / 3)
            bank_window.y = math.floor(screen_height / 4) - 30
        end
        local pos_x, pos_y = bank_window.x, bank_window.y
        local offx, offy = 35, 50
        GuiOptionsAdd(gui, GUI_OPTION.NoPositionTween)
        GuiZSetForNextWidget(gui, 12)
        GuiImageNinePiece(gui, next_id(), pos_x, pos_y, bank_window.w, bank_window.h, 1, "mods/advanced_inventory/files/ui/outer.png")
        GuiZSetForNextWidget(gui, 10)
        GuiImageNinePiece(gui, next_id(), pos_x+33, pos_y+28, 200, 180, 1, "mods/advanced_inventory/files/ui/middle.png")
        GuiZSetForNextWidget(gui, 9)
        if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y, "", "mods/advanced_inventory/files/ui/close.png")) then
            show_bank = false
        end
        GuiTooltip(gui, "Close Bank", "")

        -- Drag Button to drag the bank around
        GuiZSetForNextWidget(gui, 9)
        GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 15, "", "mods/advanced_inventory/files/ui/drag.png")
        local _l, _r, _hover = previous_data(gui)
        if not InputIsMouseButtonDown(1) then
            GuiTooltip(gui, "Drag to move", "")
        end
        try_drag_bank(_hover, scaled_mouse_position())

        --Global pickup and spitout toggle buttons
        local global_pickup = GlobalsGetValue("ADV_INV_GLOBAL_PICKUP")
        GuiZSetForNextWidget(gui, 9)
        if (global_pickup == "1") then 
            
            if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 30, "", "mods/advanced_inventory/files/ui/global_pickup.png")) then
                global_pickup = "0"
                GamePrint("Global Pickup Dissabled")
            end
        else
            if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 30, "", "mods/advanced_inventory/files/ui/global_pickup_off.png")) then
                global_pickup = "1"
                GamePrint("Global Pickup: Items will be picked up directly from the ground")
            end
        end
        GuiTooltip(gui, "Toggle Global Pickup", "")
        GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", global_pickup)

        local global_spitout = GlobalsGetValue("ADV_INV_GLOBAL_SPITOUT")
        GuiZSetForNextWidget(gui, 9)
        if (global_spitout == "1") then 
            
            if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 45, "", "mods/advanced_inventory/files/ui/global_spitout.png")) then
                global_spitout = "0"
                GamePrint("Global Spitout Dissabled")
            end
        else
            if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 45, "", "mods/advanced_inventory/files/ui/global_spitout_off.png")) then
                global_spitout = "1"
                GamePrint("Global Spitout: Items will be spit out directly into your inventory.")
            end
        end
        GuiTooltip(gui, "Toggle Global Spitout", "")
        GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", global_spitout)

        -- Toggle Autostrip wands on/off (removes spells from wands when picked up, putting them in the bank instead)
        GuiZSetForNextWidget(gui, 9)
        if (Strip_spells_from_wands) then 
            
            if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 60, "", "mods/advanced_inventory/files/ui/autostrip_wands_on.png")) then
                Strip_spells_from_wands = false
                GamePrint("Auto Strip Wands: Off")
            end
        else
            if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 60, "", "mods/advanced_inventory/files/ui/autostrip_wands_off.png")) then
                Strip_spells_from_wands = true
                GamePrint("Auto Strip Wands: On")
            end
        end
        GuiTooltip(gui, "Toggle Auto Strip Wands", "")

        -- Toggle Autosort on/off (automatically sorts items in the bank when picking up or removing items)
        GuiZSetForNextWidget(gui, 9)
        if (Auto_sort) then 
            
            if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 75, "", "mods/advanced_inventory/files/ui/auto_sort_on.png")) then
                Auto_sort = false
                GamePrint("Auto Sort: Off")
            end
        else
            if (GuiImageButton(gui, next_id(), pos_x + 243, pos_y + 75, "", "mods/advanced_inventory/files/ui/auto_sort_off.png")) then
                Auto_sort = true
                GamePrint("Auto Sort: On")
            end
        end
        GuiTooltip(gui, "Toggle Auto Sort", "")

        -- Toggle Autosort on/off (automatically sorts items in the bank when picking up or removing items)
 

        GuiZSetForNextWidget(gui, 9)
        --GuiText(gui, pos_x + 26, pos_y + 5, "BANK")
        --GuiText(gui, pos_x + 3, pos_y + 5, "BANK")
        GuiZSetForNextWidget(gui, 9)
        --if (GuiImageButton(gui, next_id(), pos_x + 52, pos_y + 5, "", "mods/advanced_inventory/files/ui/sort.png")) then
        --    SortItems()
        --end
        GuiImageButton(gui, next_id(), pos_x + 11, pos_y + 5, "", "mods/advanced_inventory/files/ui/sort.png")
        local rc, lc = previous_data(gui)
        if (rc) then
            --[[
            local oldOption = selectedSortOption
            if (oldOption == 1) then selectedSortOption = 2
            elseif (oldOption == 2) then selectedSortOption = 3
            elseif (oldOption == 3) then selectedSortOption = 4
            elseif (oldOption == 4) then selectedSortOption = 5
            elseif (oldOption == 5) then selectedSortOption = 6
            elseif (oldOption == 6) then selectedSortOption = 7
            elseif (oldOption == 7) then selectedSortOption = 1
            end
            ]]--
            if (selectedSortOption == #sortOptions) then selectedSortOption = 1 else selectedSortOption = selectedSortOption + 1 end

            Sort_items = true
        elseif (lc) then
            --[[
            local oldOption = selectedSortOption
            if (oldOption == 1) then selectedSortOption = 7
            elseif (oldOption == 2) then selectedSortOption = 1
            elseif (oldOption == 3) then selectedSortOption = 2
            elseif (oldOption == 4) then selectedSortOption = 3
            elseif (oldOption == 5) then selectedSortOption = 4
            elseif (oldOption == 6) then selectedSortOption = 5
            elseif (oldOption == 7) then selectedSortOption = 6
            end
            ]]--
                
            if (selectedSortOption == 1) then selectedSortOption = #sortOptions else selectedSortOption = selectedSortOption - 1 end

            Sort_items = true
        end
        
        sortText = "Sort: " .. sortOptions[selectedSortOption]

        local nextSort = "Next: " .. sortOptions[selectedSortOption + 1 > #sortOptions and 1 or selectedSortOption + 1]
        local prevSort = "Previous: " .. sortOptions[selectedSortOption - 1 < 1 and #sortOptions or selectedSortOption - 1]
        GuiTooltip(gui, nextSort .. "\n" .. prevSort, "")
        GuiZSetForNextWidget(gui, 9)
        GuiText(gui, pos_x + 28, pos_y + 5, sortText)
        local tabOff = 0
        for _, tab in ipairs(bankTabs) do
            draw_tab(tab.id, tab.icon, pos_x+11, pos_y + 34 + tabOff)
            tabOff = tabOff + 28
        end
        local offy_hax = false
        for i, toggle in ipairs(tabToggles[selectedTab]) do
            GuiZSetForNextWidget(gui, 9)
            GuiImageButton(gui, next_id(), pos_x + offx+1, pos_y + 25, "", "mods/advanced_inventory/files/ui/buttons/button.png")
            local left_click, right_click = previous_data(gui)
            -- smart toggleing for tabs
            if (left_click) then
                tabToggles[selectedTab][i].enabled = not toggle.enabled
                just_exccluded_tab_sorted = false
            end
            if (right_click) then
                -- a bit hacky with the icon, but i could not be bothers to add a consistent key to the toggle data
                if just_exccluded_tab_sorted == false or last_excluded_toggle ~= tabToggles[selectedTab][i].icon then
                    last_excluded_toggle = tabToggles[selectedTab][i].icon
                    -- toggle all other toggles to false
                    for j, tab in ipairs(tabToggles[selectedTab]) do
                        if j ~= i then
                            tabToggles[selectedTab][j].enabled = false
                        else
                            tabToggles[selectedTab][i].enabled = true
                        end
                    end
                    just_exccluded_tab_sorted = true
                else
                    just_exccluded_tab_sorted = false
                    -- enable all tabs
                    for j, tab in ipairs(tabToggles[selectedTab]) do
                        tabToggles[selectedTab][j].enabled = true
                    end
                end

            end
            GuiTooltip(gui, toggle.tooltip, "")
            GuiZSetForNextWidget(gui, 8)
            if (toggle.enabled == false) then
                GuiColorSetForNextWidget( gui, 0.5, 0.5, 0.5, 0.5 )
            end
            GuiImage(gui, next_id(), pos_x + offx+3, pos_y + 27, toggle.icon, 1, 1, 1)
            if (i > 1 and not offy_hax) then
                offy = offy + 10
                offy_hax = true
            end
            offx = offx + 25
        end
        offx = 35
        --GuiZSetForNextWidget(gui, 9)
        --GuiText(gui, pos_x + 119, pos_y + 5, "Filter")
        --GuiZSetForNextWidget(gui, 9)
        --bankfilter = GuiTextInput(gui, next_id(), pos_x + 140, pos_y + 5, bankfilter, 100, 32)
        --textbox:draw_textbox(next_id, x, y, z, width, height, text)
        bankfilter = textbox:draw_textbox(next_id(), pos_x + 140, pos_y + 5, 9, 100, 9, bankfilter)
        if (bankfilter == " ") then bankfilter = "" end
        filterItems()
        local pages = math.floor(#filteredItems / 40)
        if (bank_offset > pages) then bank_offset = pages end
        for i = 1, 40 do
            draw_bank_item(pos_x + offx,pos_y + offy, i)

            offx = offx + 25

            if (i % 8 == 0) then
                offx = 35
                offy = offy + 25
            end
        end
        
        
        --[[
            if (GuiImageButton(gui, next_id(), pos_x + 45, pos_y + 190, "", "mods/advanced_inventory/files/ui/arrows/arrow_back.png")) then
                change_bank_offset(-10, pages)
            end
            if (GuiImageButton(gui, next_id(), pos_x + 85, pos_y + 190, "", "mods/advanced_inventory/files/ui/arrows/arrow_back_alt.png")) then
                change_bank_offset(-1, pages)
            end
            GuiText(gui, pos_x + 126, pos_y + 195, tostring(bank_offset+1) .. "/" .. tostring(pages+1))
            if GuiImageButton(gui, next_id(), pos_x + 160, pos_y + 190, "", "mods/advanced_inventory/files/ui/arrows/arrow_alt.png")then
                change_bank_offset(1, pages)
            end
            if GuiImageButton(gui, next_id(), pos_x + 200, pos_y + 190, "", "mods/advanced_inventory/files/ui/arrows/arrow.png")then
                change_bank_offset(10, pages)
            end
        ]]
        GuiImageButton(gui, next_id(), pos_x + 45, pos_y + 190, "", "mods/advanced_inventory/files/ui/arrows/arrow_back.png")
        local lc1, rc1 = previous_data(gui)
        if (rc1) then
            change_bank_offset(-999, pages)
        elseif (lc1) then
            change_bank_offset(-10, pages)
        end
        --GuiTooltip(gui, "Previous Page", "Left-Click: 10 Pages Back\nRight-Click: First Page")
        GuiImageButton(gui, next_id(), pos_x + 85, pos_y + 190, "", "mods/advanced_inventory/files/ui/arrows/arrow_back_alt.png")
        local lc2, rc2 = previous_data(gui)
        if (rc2) then
            change_bank_offset(-5, pages)
        elseif (lc2) then
            change_bank_offset(-1, pages)
        end
        --GuiTooltip(gui, "Previous Page", "Left-Click: 1 Page Back\nRight-Click: 5 Pages Back")
        
        GuiImageButton(gui, next_id(), pos_x + 160, pos_y + 190, "", "mods/advanced_inventory/files/ui/arrows/arrow_alt.png")
        local lc3, rc3 = previous_data(gui)
        if (rc3) then
            change_bank_offset(5, pages)
        elseif (lc3) then
            change_bank_offset(1, pages)
        end
        --GuiTooltip(gui, "Next Page", "Left-Click: 1 Page Forward\nRight-Click: 5 Pages Forward")
        GuiImageButton(gui, next_id(), pos_x + 200, pos_y + 190, "", "mods/advanced_inventory/files/ui/arrows/arrow.png")
        local lc4, rc4 = previous_data(gui)
        if (rc4) then
            change_bank_offset(999, pages)
        elseif (lc4) then
            change_bank_offset(10, pages)
        end
        --GuiTooltip(gui, "Next Page", "Left-Click: 10 Pages Forward\nRight-Click: Last Page")
       
        local textShift = 0
        if (pages >= 9) then
            textShift = -4
        end
        if (bank_offset >= 9) then
            textShift = -8
        end
        GuiText(gui, pos_x + textShift + 126, pos_y + 195, tostring(bank_offset+1) .. "/" .. tostring(pages+1))


        GuiOptionsClear(gui)
    end

    function draw_gui()
        --local frame = GameGetFrameNum()
        reset_id()
        GuiStartFrame(gui)
        GuiIdPushString( gui, "ntbank")

        -- controller stuff
        local player = GetPlayer()
        if (player) then
            local platform_shooter_player = EntityGetFirstComponentIncludingDisabled(player, "PlatformShooterPlayerComponent")
            if (platform_shooter_player) then
                local is_gamepad = ComponentGetValue2(platform_shooter_player, "mHasGamepadControlsPrev")
                if (is_gamepad) then
                    GuiOptionsAdd(gui, GUI_OPTION.NonInteractive)
                    GuiOptionsAdd(gui, GUI_OPTION.AlwaysClickable)
                end
            end
            --close on inventory change
            local inven_gui = EntityGetFirstComponent(player, "InventoryGuiComponent")
            if (inven_gui ~= nil) then
                local is_open = ComponentGetValue2(inven_gui, "mActive")

                if (is_open and not last_inven_is_open) then
                    show_bank = false
                end
                last_inven_is_open = is_open
            end
        end
        -- close on escape (pause)
        if (show_bank and GamePaused) then
            show_bank = false
            if (textbox and textbox.enable_controls) then
                textbox.inputting = false
                textbox:enable_controls()
            end
        end

        if (GuiImageButton(gui, next_id(), 160, 0, "", "mods/advanced_inventory/files/ui/buttons/bank.png")) then
            if (show_message) then show_message = false end
            ToggleBank()
        end
        GuiTooltip(gui, "Item Bank", "")
        --[[
        -- Test Button to spawn an item for testing purposes, will be removed eventually
        if (GuiImageButton(gui, next_id(), 175, 3, "", "mods/advanced_inventory/files/ui/buttons/alpha.png")) then
            GamePrint("Test Item Spawned")
            local player = GetPlayer()
            if (player) then
                local x, y = EntityGetTransform(player)
                EntityLoad("data/entities/items/wand_leukaluu.xml", x, y)
            end
        end
        ]]--
        --[[
        if (GuiImageButton(gui, next_id(), 185, 3, "", "mods/advanced_inventory/files/ui/buttons/x_ray.png")) then
            local globalpickup = GlobalsGetValue("ADV_INV_GLOBAL_PICKUP")
            if(globalpickup == "0") then 
                GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", "1")  
                GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", "1") 
                GamePrint("Global Pickup/Spitout: Enabled")
            
            end
            if(globalpickup == "1") then 
                GlobalsSetValue("ADV_INV_GLOBAL_PICKUP", "0") 
                GlobalsSetValue("ADV_INV_GLOBAL_SPITOUT", "0")  
                GamePrint("Global Pickup/Spitout: Disabled")
            end
            
        end
        GuiTooltip(gui, "Global Pickup/Spitout", "")
        ]]--

        --[[
        if (GuiImageButton(gui, next_id(), 200, 3, "", "mods/advanced_inventory/files/ui/items.png")) then
            local players_rand = EntityGetWithTag("player_unit")
            local rand_x, rand_y = EntityGetTransform(players_rand[1])
            local perk_pickup_ent = EntityGetClosestWithTag( rand_x, rand_y, "item_perk" )
            local rand_x2, rand_y2 = EntityGetTransform(perk_pickup_ent)
            SetRandomSeed( rand_x2, rand_y2 )
            local rand = Random(1, 100)
            GamePrint("Random Number: " .. rand)
            
        end
        ]]--
        
        

        if (show_bank) then
            draw_item_bank()
        end

        GuiIdPop(gui)
    end
end

draw_gui()
