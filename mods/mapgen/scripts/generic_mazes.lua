function get_maze_filled(rows, cols, seed, filename, generator_function, clearings, offset_rows, offset_cols) -- a facade
	local cell = {left = true, down = true, pil = true}
	local maze = {}
	local mt = {__index = function () return cell end}
	setmetatable(maze, mt)
	function maze:get_row(row, first_col, last_col)
		-- print(row, first_col, last_col)
		local cells = {}
		for i = 1,last_col-first_col+1 do
			cells[#cells + 1] = cell
		end
		return cells
	end
	function maze:get_cell(row, col)
		return cell
	end
	function maze:get_region(first_row, first_col, last_row, last_col)
		local cells = {}
		for i = 1,(last_row-first_row+1) * (last_col-first_col+1) do
			cells[#cells + 1] = cell
		end
		return cells
	end
	return maze
end


function get_maze_region(rows, cols, seed, filename, generator_function, clearings, offset_rows, offset_cols) -- a facade
	local cell = {left = true, down = true, pil = true}
	local maze = {}
	local mt = {__index = function () return cell end}
	setmetatable(maze, mt)
	function maze:get_row(row, first_col, last_col)
		-- print(row, first_col, last_col)
		local cells = {}
		for i = 1,last_col-first_col+1 do
			cells[#cells + 1] = cell
		end
		return cells
	end
	function maze:get_cell(row, col)
		return cell
	end
	function maze:get_region(first_row, first_col, last_row, last_col)
		local cells = {}
		for i = 1,(last_row-first_row+1) * (last_col-first_col+1) do
			cells[#cells + 1] = cell
		end
		return cells
	end
	return maze
end
