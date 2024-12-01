local datapath = minetest.get_worldpath() .. "/mazedata/"
local scriptpath = minetest.get_modpath("mapgen") .. "/scripts/"

local ymin = 0

-- ensure this exists
minetest.mkdir(datapath)

function get_settings()
	-- print(minetest.settings:get("bmaze_mazegen_algorithm"))
	-- for n in pairs(minetest.settings:to_table()) do print(n) end
	local setting_path = datapath .. "settings"
	local metamaze_path = datapath .. "metamaze.bmaze"
	local file = io.open(setting_path, "r")
	if file then
		local data = file:read("*all")
		file:close()
		return minetest.deserialize(data)
	else
		local cell_width = tonumber(minetest.settings:get("bmaze_cell_width")) or 16
		if cell_width < 2 then -- should never happen if settings are configured correctly, but doesn't hurt to check
			cell_width = 2
			minetest.log("warning", "Maze width invalid, set to 2")
		end

		local wall_thickness = tonumber(minetest.settings:get("bmaze_maze_wall_thickness")) or 2
		if wall_thickness >= cell_width then
			wall_thickness = cell_width - 1
			minetest.log("warning", "Maze wall width invalid, set to" .. toString(wall_thickness))
		end

		local ymax = tonumber(minetest.settings:get("bmaze_max_height")) or 48
		if ymax < 0 then
			ymax = 0
			minetest.log("warning", "Maze wall height invalid, set to" .. toString(ymax))
		end

		local buffer_width = tonumber(minetest.settings:get("bmaze_buffer_min")) or 16

		local min, max = minetest.get_mapgen_edges()
		local max_possible_width = max.x - min.x + 1 - buffer_width * 2
		-- local zblocks = max.z - min.z + 1 - buffer_width * 2
		local metamaze_cell_width = cell_width * 64
		local metamaze_rows = math.floor(max_possible_width / metamaze_cell_width)
		local mincoord = metamaze_rows / 2 * metamaze_cell_width

		local settings = {
			seed = minetest.get_mapgen_setting("seed"),
			algorithm = minetest.settings:get("bmaze_mazegen_algorithm"),
			wall_thickness = wall_thickness,
			submaze_rows = 64,
			submaze_cols = 64,
			cell_width = cell_width,
			metamaze_rows = metamaze_rows,
			metamaze_cols = metamaze_rows,
			metamaze_path = metamaze_path,
			minp = vector.new(-mincoord, ymin, -mincoord),
			maxp = vector.new(mincoord - 1, ymax, mincoord - 1),
		}
		file = io.open(setting_path, "w")
		file:write(minetest.serialize(settings))
		file:close()
		return settings
	end
end
