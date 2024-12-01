local mod_name = minetest.get_current_modname()
local mod_path = minetest.get_modpath(mod_name)
-- local insecure = minetest.request_insecure_environment()

local min, max = minetest.get_mapgen_edges()

minetest.register_alias("mapgen_stone", "mapgen:stone")
minetest.register_alias("mapgen_water_source", "mapgen:grass")
minetest.register_alias("mapgen_river_water_source", "mapgen:river_water_source")

minetest.register_node("mapgen:stone", {
	description = "Stone",
	tiles = {"stone.png"},
	groups = {cracky = 3, stone = 1},
	drop = "mapgen:stone",
	legacy_mineral = true,
})

minetest.register_node("mapgen:mazeblock", {
	description = "Maze brick",
	tiles = {"brick1.png"},
	groups = {cracky = 3, stone = 1},
	drop = "mapgen:mazeblock",
	legacy_mineral = true,
})

minetest.register_node("mapgen:grass", {
	description = "Grass",
	tiles = {"grass.png"},
	groups = {cracky = 3},
	drop = "mapgen:grass",
})

minetest.register_node("mapgen:river_water_source", {
	description = "water source block",
	tiles = {"grass.png"},
	groups = {cracky = 3},
	drop = "mapgen:grass",
})
-- type: flags possible values: caves, dungeons, light, decorations, biomes, ores, nocaves, nodungeons, nolight, nodecorations, nobiomes, noores
minetest.set_mapgen_setting("mg_flags", "nocaves", true)
minetest.register_mapgen_script(mod_path .. DIR_DELIM .. "scripts" .. DIR_DELIM .. "mapgen_script.lua")

-- local storage = minetest.get_mod_storage()
