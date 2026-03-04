local _spawn_hp = _spawn_hp or spawn_hp
RegisterSpawnFunction(0xffc9490a, "spawn_spell_eater")
RegisterSpawnFunction(0xff63c408, "spawn_spell_spitter")

function spawn_hp(x, y)
    _spawn_hp(x, y)
    LoadPixelScene("mods/advanced_inventory/files/pixel_scenes/co_op_mail.png", "", x - 49, y, "", true)
end

function spawn_spell_eater(x, y)
    EntityLoad("mods/advanced_inventory/files/entities/spell_eater.xml", x, y)
end

function spawn_spell_spitter(x, y)
    EntityLoad("mods/advanced_inventory/files/entities/spell_spitter.xml", x, y)
end
