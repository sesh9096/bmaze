local mod_name = minetest.get_current_modname()
local mod_path = minetest.get_modpath(mod_name)
dofile(minetest.get_modpath("mapgen") .. "/scripts/helpers.lua")

minetest.register_on_newplayer(function(objref)
		local worldspawn = get_worldspawn(settings)
    local name = objref:get_player_name()
    if name == "singleplayer" then
      print("singleplayer detected")
      minetest.change_player_privs("singleplayer", {fast = true, fly = true})
			objref:set_pos(worldspawn)
      -- for n in pairs(minetest.registered_chatcommands) do print(n) end
    end
    -- print(minetest.registered_chatcommands)
end)

minetest.register_on_respawnplayer(function(objref)
		local worldspawn = get_worldspawn(settings)
		print("Respawning " .. objref:get_player_name() .. " at " .. worldspawn)
		return true
end)
