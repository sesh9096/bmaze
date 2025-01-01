local scriptpath = minetest and minetest.get_modpath("mapgen") .. "/scripts/" or "./"
dofile(scriptpath .. "clearings.lua")

function serialize_maze_compact(maze)
	local s = {}
	for j = 1, #maze, 4 do
		local n = 0
		for i = 1, 4 do
			-- print(i,j, n, maze[j+i-1], cell_to_num(maze[j+i-1]))
			n = n * 4 + cell_to_num(maze[j+i-1])
		end
		s[#s + 1] = string.char(n)
	end
	s = table.concat(s)
	return s
end

function cell_to_num(cell)
	if not cell then return 0
	elseif not cell.left and not cell.down then return 0
	elseif cell.left and not cell.down     then return 1
	elseif not cell.left and cell.down     then return 2
	elseif cell.left and cell.down         then return 3
	else error("invalid cell")
	end
end

function num_to_cell(num)
	if     num == 0 then return {left = false, down = false}
	elseif num == 1 then return {left = true,  down = false, corner = true}
	elseif num == 2 then return {left = false, down = true,  corner = true}
	elseif num == 3 then return {left = true,  down = true,  corner = true}
	else error("number not in range 1-4")
	end
end

function get_row_compact(data, first_cell, last_cell) -- note: this does not do any kind of bound checking, call the wrapper instead
	-- note: I hate 1 based indexing
	local res = {}
	local bytenum = math.floor((first_cell - 1) / 4) + 1
	local offset = (first_cell - 1) % 4 + 1
	local last_byte = math.floor(last_cell / 4) + 1
	local n = string.byte(data, bytenum)
	n = n % 4^(5-offset) -- remove leading unnecessary bits
	while bytenum ~= last_byte do
		for i = offset, 4 do
			local b = math.floor(n / 4^(4-i)) -- TODO: consider using bitwise operations to improve speed
			n = n - b * 4^(4-i)
			res[#res + 1] = num_to_cell(b)
		end
		bytenum = bytenum + 1
		offset = 1
		n = string.byte(data, bytenum)
	end
	last_cell = last_cell % 4
	for i = offset, last_cell do
		local b = math.floor(n / 4^(4-i)) -- TODO: consider using bitwise operations to improve speed
		n = n - b * 4^(4-i)
		res[#res + 1] = num_to_cell(b)
	end
	return res
end

-- TODO: consider a simpler file signature
function get_maze_compact(rows, cols, seed, filename, generator_function, clearings, offset_rows, offset_cols) -- a facade
	offset_rows = offset_rows or 0
	offset_cols = offset_cols or 0
	clearings = clearings or {}
	local file = io.open(filename, "r")
	local data = nil
	if file then
		data = file:read("*all")
		-- TODO: maybe make this regenerate the maze instead?
		assert(#data == math.ceil((rows * cols) / 4), filename .. " corrupted, exiting")
	else
		-- TODO: add clearings
		local adjusted_clearings = {
			last_row = rows,
			last_col = cols,
			seed = seed,
		}
		for i, clearing in ipairs(clearings) do
			local adjusted_row, adjusted_col = clearing.row - offset_rows, clearing.col - offset_cols
			if adjusted_row >= 1 and adjusted_col >= 1 and adjusted_row <= rows and adjusted_col <= cols then
				-- for k,v in pairs(clearing) do print(k,v) end
				adjusted_clearings[#adjusted_clearings + 1] = {
					row = adjusted_row,
					col = adjusted_col,
					size = clearing.size,
					in_clearing = type(clearing.in_clearing) == "function" and clearing.in_clearing or in_clearing_functions[clearing.in_clearing],
				}
			end
		end
		for k, v in pairs(clearings) do
			if type(k) ~= "number" then
				adjusted_clearings[k] = v
			end
		end
		clearings = place_clearings(adjusted_clearings)
		local maze = generator_function(rows, cols, seed, clearings)
		local cell = clearings.borders
		math.randomseed(seed)
		if cell then
			if not cell.left then
				maze[math.random(rows) * rows - rows + 1].left = false
			end
			if not cell.down then
				maze[math.random(rows)].down = false
			end
		end
		data = serialize_maze_compact(maze)
		file = io.open(filename, "w")
		file:write(data)
		file:close()
	end
	local maze = {
		data = data,
		rows = rows,
		cols = cols,
		offset_rows = offset_rows,
		offset_cols = offset_cols,
	}
	function maze:get_row(row, first_col, last_col)
		-- print(row, first_col, last_col)
		local adj_row = row - self.offset_rows
		local adj_first_col = first_col - self.offset_cols
		local adj_last_col = last_col - self.offset_cols
		assert(adj_row >= 1 and adj_row <= self.rows and adj_first_col >= 1 and adj_first_col <= self.cols, "Access out of bounds " .. tostring(adj_row) .. ", " .. tostring(adj_first_col) .. ", last " .. tostring(adj_last_col))
		assert(adj_last_col - 1 <= self.cols, "Access out of bounds: row:" .. tostring(adj_row) .. ", first:" .. tostring(adj_first_col) .. ", last: " .. tostring(adj_last_col))
		assert(adj_first_col <= adj_last_col, "last column should be after first")
		local first_cell = (adj_row - 1) * self.cols + adj_first_col
		local last_cell = (adj_row - 1) * self.cols + adj_last_col
		local cells = get_row_compact(self.data, first_cell, last_cell)
		-- for i=1,#cells do
		-- 	cells[i].row = row
		-- 	cells[i].col = first_col + i - 1
		-- end
		return cells
	end
	function maze:get_cell(row, col)
		return self:get_row(row, col, col)[1]
	end
	function maze:get_region(first_row, first_col, last_row, last_col)
		local region = {}
		for row = first_row,last_row do
			local tmp = self:get_row(row, first_col, last_col)
			for i = 1,#tmp do
				region[#region + 1] = tmp[i]
			end
		end
		return region
	end
	return maze
end

