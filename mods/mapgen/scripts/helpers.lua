local datapath = minetest.get_worldpath() .. "/mazedata/"
local scriptpath = minetest.get_modpath("mapgen") .. "/scripts/"
dofile(scriptpath .. "clearings.lua")

local ymin = 0
local submaze_rows = 64
local initial_clearing_size = 64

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

		local num_clearings_max = minetest.settings:get("bmaze_clearings")
		local clearings = {num_clearings_max = num_clearings_max == nil and 10 or num_clearings_max}

		local min, max = minetest.get_mapgen_edges()
		local max_possible_width = max.x - min.x + 1 - buffer_width * 2
		-- local zblocks = max.z - min.z + 1 - buffer_width * 2
		local metamaze_cell_width = cell_width * submaze_rows
		local metamaze_rows = math.floor(max_possible_width / metamaze_cell_width)
		local mincoord = metamaze_rows / 2 * metamaze_cell_width
		local initial_clearing_size = math.ceil(initial_clearing_size/cell_width)
		local worldspawn = math.floor(metamaze_rows * submaze_rows / 2)
		if worldspawn % submaze_rows < initial_clearing_size + 1 then
			worldspawn = math.floor(worldspawn / submaze_rows) * submaze_rows + initial_clearing_size + 2
			-- print("adjusting worldspawn up to ", worldspawn, metamaze_rows * submaze_rows)
		elseif worldspawn % submaze_rows > submaze_rows - initial_clearing_size - 1 then
			worldspawn = math.floor(worldspawn / submaze_rows) * submaze_rows + submaze_rows - initial_clearing_size - 2
			-- print("adjusting worldspawn down to ", worldspawn)
		end
		-- note: we are storing in_clearing as a string because functions cannot be serialized
		clearings[1] = { row = worldspawn, col = worldspawn, size = initial_clearing_size, in_clearing = "circle",}

		local settings = {
			seed = minetest.get_mapgen_setting("seed"),
			algorithm = minetest.settings:get("bmaze_mazegen_algorithm"),
			wall_thickness = wall_thickness,
			submaze_rows = submaze_rows,
			submaze_cols = submaze_rows,
			cell_width = cell_width,
			metamaze_rows = metamaze_rows,
			metamaze_cols = metamaze_rows,
			metamaze_path = metamaze_path,
			minp = vector.new(-mincoord, ymin, -mincoord),
			maxp = vector.new(mincoord - 1, ymax, mincoord - 1),
			clearings = clearings, -- clearings table with positions as vectors in maze coords(col, size, row), autoplace indicates whether to place other clearings automatically
		}
		file = io.open(setting_path, "w")
		file:write(minetest.serialize(settings))
		file:close()
		return settings
	end
end

settings = get_settings()

function get_worldspawn(settings)
	local worldspawn = settings.clearings[1]
	local x = settings.minp.x + settings.cell_width * worldspawn.col + math.floor((settings.cell_width + settings.wall_thickness)/2) -- convert to minetest coordinate
	local z = settings.minp.z + settings.cell_width * worldspawn.row + math.floor((settings.cell_width + settings.wall_thickness)/2) -- convert to minetest coordinate
	-- local y = initial_clearing_size
	local y = minetest.get_spawn_level(x, z)
	return vector.new(x, y, z)
end
