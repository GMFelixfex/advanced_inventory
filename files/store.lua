if NT then
    return
end
dofile("mods/advanced_inventory/files/stringstore/stringstore.lua")
dofile("mods/advanced_inventory/files/stringstore/noitaglobalstore.lua")
NT = stringstore.open_store(stringstore.noita.global("NTBNK_STORE"))

if (NT.initialized ~= true) then
    NT.initialized = true
    NT.refresh = true
    NT.lastId = 1
    NT.wsQueue = "[]"
    NT.queuedItems = "[]"
end