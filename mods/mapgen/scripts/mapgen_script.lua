-- local datapath = minetest.get_worldpath() .. "/mazedata/"
local scriptpath = minetest.get_modpath("mapgen") .. "/scripts/"
-- local mazegen = require "mazegen"

dofile(scriptpath .. "helpers.lua")
dofile(scriptpath .. "metamaze.lua")

-- get settings for mazegen, stored in a file, from helpers.lua
local settings = get_settings()
local cell_width = settings.cell_width
local wall_thickness = settings.wall_thickness

-- from metamaze.lua
local maze = get_maze(settings)

local mazeblock = minetest.get_content_id("mapgen:mazeblock")

minetest.register_on_generated(
	function(vm, minp, maxp, blockseed)
		-- print(blockseed)
		-- for n in pairs(_G) do print(n) end
		local cmin = settings.minp - (maxp - minp) -- minp must be greater than this
		if vector.in_area(minp, cmin, settings.maxp) then -- do not render outside the min/max of the maze
			-- print(minp, maxp)
			local va = VoxelArea(vm:get_emerged_area())
			local data = vm:get_data()
			-- local time = os.time()
			local ymin, ymax =  math.max(minp.y, settings.minp.y), math.min(maxp.y, settings.maxp.y)
			for cell in maze:iterp(minp, maxp) do
				local xmin, zmin = cell.minp.x, cell.minp.z
				if cell.left then
					-- print(xmin, ymin, zmin + wall_thickness, xmin + wall_thickness - 1, ymax, zmin + cell_width - 1)
					for i in va:iter(xmin, ymin, zmin + wall_thickness, xmin + wall_thickness - 1, ymax, zmin + cell_width - 1) do
						data[i] = mazeblock
					end
				end
				if cell.down then
					for i in va:iter(xmin + wall_thickness, ymin, zmin, xmin + cell_width - 1, ymax, zmin + wall_thickness - 1) do
						data[i] = mazeblock
					end
				end
				if cell.corner then
					for i in va:iter(xmin, ymin, zmin, xmin + wall_thickness - 1, ymax, zmin + wall_thickness - 1) do
						data[i] = mazeblock
					end
				end
			end
			vm:set_data(data)
		end
end)

