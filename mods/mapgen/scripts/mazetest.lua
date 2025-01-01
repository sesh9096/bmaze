#!/bin/lua
-- A very small and specific test set for mazes
dofile "./test.lua"

dofile "./serialize_compact.lua"
dofile "./dfs.lua"
dofile "./clearings.lua"

-- shared variables/helpers
-- function cell(left, down) return {left = left, down = down} end

function cell_to_num(cell)
	if not cell then return 0
	elseif not cell.left and not cell.down then return 0
	elseif cell.left and not cell.down     then return 1
	elseif not cell.left and cell.down     then return 2
	elseif cell.left and cell.down         then return 3
	else error("invalid cell")
	end
end

function num_to_wall(num)
	if     num == 0 then return " "
	elseif num == 1 then return "▏"
	elseif num == 2 then return "▔"
	elseif num == 3 then return "🭽"
	else error("number not in range 1-4")
	end
end

function visualize_maze(maze, cols)
	local out = {}
	for j = 1, #maze do
		out[#out + 1] = num_to_wall(cell_to_num(maze[j]))
		if j % cols == 0 then
			out[#out + 1] = "▏\n"
		end
	end
	return table.concat(out) -- .. string.rep("▔", cols)
end

function visualize_maze_compact(s, cols)
	local out = {}
	for j = 1, #s do
		local n = string.byte(s,j)
		for i = 1, 4 do
			b = math.floor(n / 4^(4-i)) -- TODO: consider using bitwise operations to improve speed
			n = n - b * 4^(4-i)
			out[#out + 1] = num_to_wall(b)
			if ((j-1) * 4 + i) % cols == 0 then
				out[#out + 1] = "▏\n"
			end
		end
	end
	return table.concat(out) .. string.rep("▔", cols)
end

cachedir = ".cache/"

-- test definitions
local tests = {
	init = function ()
		os.execute("mkdir " .. cachedir)
	end,

	deinit = function ()
		os.execute("rm -r " .. cachedir)
	end,

	["print maze"] = function()
		error("skipped")
		local cols = 128
		local rows = 128
		local seed = 64
		local existing = {{row = rows / 4, col = cols / 2, size = 35, in_clearing = in_clearing_functions[2]}}
		local maze = dfsGen(rows, cols, seed, place_clearings {num_clearings_max = 16, seed = seed, last_row = rows, last_col = cols, size_max = 20, existing = existing})
		print(visualize_maze_compact(serialize_maze_compact(maze), cols))
	end,

	["maze index"] = function()
		-- error("skipped")
		-- maze = {cell(false,false), cell(true, false), cell(false, true), cell(true, true), cell(true, false), cell(false, true), cell(true, true), cell(false, false)}
		local cols = 32
		local start = 1
		local len = 22
		local maze = dfsGen(6, cols, 0)
		local data = serialize_maze_compact(maze)
		local expected = {}
		for i = 1, len do
			expected[i] = maze[i + start - 1]
		end
		local out = get_row_compact(data, start, len)
		expect.equal(visualize_maze(expected, cols), visualize_maze(out, cols))
	end,

	["compact maze"] = function()
		-- error("skipped")
		local filename = cachedir .. "maze"
		local rows = 32
		local cols = 32
		local start = 1
		local offset_cols = 4
		local offset_rows = 0
		local maze = get_maze_compact(rows, cols, 0, filename, dfsGen, {}, offset_rows, offset_cols)
		local last_col = 22
		local actual = maze:get_row(1, start + offset_cols + cols * offset_rows, last_col + offset_cols)
		local expected = get_row_compact(maze.data, start, last_col)
		expect.equal(visualize_maze(expected, cols), visualize_maze(actual, cols))
		expect.any_error(function() maze:get_row(offset_rows - 1, offset_cols, 1) end)
	end,

	["length 0"] = function()
		-- error("skipped")
		local filename = cachedir .. "maze2"
		local rows = 32
		local cols = 32
		local start = 1
		local offset_cols = 4
		local offset_rows = 0
		local maze = get_maze_compact(rows, cols, 0, filename, dfsGen, {}, offset_rows, offset_cols)
		local last_col = 1
		expect.any_error(function() maze:get_row(offset_rows - 1, offset_cols, 1) end)
		expect.any_error(get_maze_compact(rows, cols, 0, filename, dfsGen, {}, offset_rows, offset_cols))
	end,

	get_cell = function()
		-- error("skipped")
		local filename = cachedir .. "maze2"
		local rows = 32
		local cols = 32
		local start = 1
		local offset_cols = 0
		local offset_rows = 0
		local maze = get_maze_compact(rows, cols, 0, filename, dfsGen, {}, offset_rows, offset_cols)
		local last_col = 1
		local actual = maze:get_cell(1, 1)
		expect.equal("🭽", num_to_wall(cell_to_num(actual), cols))
		s = ""
		local first, last = 3, 21
		for i=first,last do
			s = s .. num_to_wall(cell_to_num(maze:get_cell(1, i)))
		end
		expect.equal(s, visualize_maze(maze:get_row(1, first, last), cols))

	end,

	["walls"] = function()
		error("skipped")
		local maze = dfsGen(rows, cols, seed)
		local filename = cachedir .. "maze_tmp"
		local rows = 32
		local cols = 32
		local start = 1
		local maze = get_maze_compact(rows, cols, 0, filename, dfsGen, { borders = {left = false, down = false}})
		print(visualize_maze_compact(maze.data, cols))
	end,
	metamaze = {
		init = function ()
			minetest = {
				get_worldpath = function ()
					return cachedir .. "world"
				end,
				get_modpath = function(modname)
					return ".."
				end,
				sha1 = function(data)
					return "421749374987329472" -- TODO: implement SHA1 or at least something random
				end
			}
			dofile "./metamaze.lua"
		end,
		deinit = function()
			minetest = nil
			settings = nil
		end,
		before_each = function ()
			os.execute("mkdir -p " ..  minetest.get_worldpath() .. "/mazedata")
		end,
		after_each = function ()
			os.execute("rm -r " ..  minetest.get_worldpath() .. "/mazedata")
		end,

		create = function ()
			local settings = {
				seed = 0,
				algorithm = "dfs",
				wall_thickness = 0,
				submaze_rows = 1,
				submaze_cols = 1,
				cell_width = 16,
				metamaze_rows = 60,
				metamaze_cols = 60,
				metamaze_path = cachedir .. "metamaze.bmaze",
				minp = nil,
				maxp = nil,
				clearings = {num_clearings_max = 0},
			}
			local maze = get_maze(settings)
			local first_row, first_col, last_row, last_col = 1,7,20,40
			local cols = last_col - first_col + 1
			local expected_region = maze.metamaze:get_region(first_row, first_col, last_row, last_col)
			-- print(visualize_maze(expected_region, cols))
			local actual_region = maze:get_region(first_row, first_col, last_row, last_col)
			expect.equal(visualize_maze(actual_region, cols), visualize_maze(expected_region, cols))
		end,
		triquality = function ()
			local settings = {
				seed = 0,
				algorithm = "dfs",
				wall_thickness = 0,
				submaze_rows = 3,
				submaze_cols = 3,
				cell_width = 16,
				metamaze_rows = 60,
				metamaze_cols = 60,
				metamaze_path = cachedir .. "tritest.bmaze",
				minp = nil,
				maxp = nil,
				clearings = {num_clearings_max = 0},
			}
			local maze = get_maze(settings)
			local row, first_col, last_col = 20,1,40
			local cols = last_col - first_col + 1
			local maze_region = visualize_maze(maze:get_region(row, first_col, row, last_col), cols)
			local maze_row = visualize_maze(maze:get_row(row, first_col, last_col), cols)
			local maze_cells = {}
			for i = 1, cols do
				maze_cells[#maze_cells + 1] = maze:get_cell(row, first_col + i - 1)
			end
			local maze_cells = visualize_maze(maze_cells, cols)
			expect.equal(maze_region, maze_row)
			expect.equal(maze_cells, maze_row)
		end,
	},
	perf = {
		skip = true,
		init = function ()
			dofile "./generic_mazes.lua"
		end,
		before_each = function ()
			collectgarbage()
		end,
		no_serialize = function ()
			local runs = 100
			local rows = 64
			math.randomseed(42)
			local start = os.clock()
			for _ = 1, 100 do
				dfsGen(rows, rows, math.random())
			end
			print("Time taken:" .. os.clock() - start)
			print("Memory: " .. collectgarbage("count") .. "KB")
		end,
		serialize = function ()
			local runs = 100
			local rows = 64
			math.randomseed(42)
			local start = os.clock()
			for _ = 1, 100 do
				dfsGen(rows, rows, math.random())
			end
			print("Time taken:" .. os.clock() - start)
			print("Memory: " .. collectgarbage("count") .. "KB")
		end,
	}
}

-- run tests
test(tests)
