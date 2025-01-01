local datapath = minetest.get_worldpath() .. "/mazedata/" -- if helpers is loaded, this should exist
local scriptpath = minetest.get_modpath("mapgen") .. "/scripts/"
dofile(scriptpath .. "dfs.lua")
dofile(scriptpath .. "serialize_compact.lua")

function get_metamaze(settings)
	return get_maze_compact(
		settings.metamaze_rows,
		settings.metamaze_cols,
		settings.seed,
		settings.metamaze_path,
		dfsGen
	)
end

function get_maze(settings)
	local maze = {
		settings = settings,
		cache = {},
		metamaze = get_metamaze(settings),
	}

	function maze:iterp(minp, maxp)
		local cell_width = self.settings.cell_width
		-- the minimum and maximum maze coordinates
		local mazeminp = vector.floor((minp - self.settings.minp) / cell_width)
		local mazemaxp = vector.floor((maxp - self.settings.minp) / cell_width)
		local coord_minp = self.settings.minp + mazeminp * cell_width
		local region = maze:get_region(mazeminp.z, mazeminp.x, mazemaxp.z, mazemaxp.x)
		local row, col = 1, 1
		return function () -- generic iterator
			if(col > region.cols) then -- wrap around if needed
				if(row == region.rows) then
					return nil -- exit condition
				else
					col = 1
					row = row + 1
				end
			end
			local mazenode = region[(row - 1) * region.rows + col]
			assert(mazenode)
			-- assert(mazenode.row == row + mazeminp.z - 1, "Expected equality: " .. row + mazeminp.z - 1 .. ", " .. mazenode.row)
			-- assert(mazenode.col == col + mazeminp.x - 1, "Expected equality: " .. col + mazeminp.x - 1 .. ", " .. mazenode.col)
			-- print(
			-- 	coord_minp.x + (col - 1) * cell_width,
			-- 	self.settings.minp.y,
			-- 	coord_minp.z + (row - 1) * cell_width
			-- )
			mazenode.minp = vector.new(
				coord_minp.x + (col - 1) * cell_width,
				self.settings.minp.y,
				coord_minp.z + (row - 1) * cell_width
			)
			col = col + 1
			return mazenode
		end
	end

	function maze:get_cell(row, col)
		local submaze_rows = self.settings.submaze_rows
		local submaze_cols = self.settings.submaze_cols
		local submaze_row = math.floor((row - 1) / submaze_rows + 1)
		local submaze_col = math.floor((col - 1) / submaze_cols + 1)
		return self:get_submaze(submaze_row, submaze_col):get_cell(row, col)
	end

	function maze:get_row(row, first_col, last_col)
		local cells = {}
		local submaze_cols = self.settings.submaze_cols
		local submaze_row = math.floor((row - 1) / self.settings.submaze_rows + 1)
		for submaze_col = math.floor((first_col - 1) / submaze_cols + 1), math.floor((last_col - 1) / submaze_cols + 1) do
			-- iterate through each submaze
			local submaze = self:get_submaze(submaze_row, submaze_col)
			local first_col_submaze = math.max((submaze_col - 1) * submaze_cols + 1, first_col)
			local last_col_submaze = math.min((submaze_col - 1) * submaze_cols + submaze_cols, last_col)
			-- print(row, first_col_submaze, last_col_submaze, (submaze_col - 1) * submaze_cols + submaze_cols)
			local tmp_cells = submaze:get_row(row, first_col_submaze, last_col_submaze)
			for i = 1, #tmp_cells do
				cells[#cells + 1] = tmp_cells[i]
			end
		end
		return cells
	end

	function maze:get_region(first_row, first_col, last_row, last_col) -- return a region with all pillars correctly placed
		-- Bounds checking
		assert(
			first_row > 0 and
			first_col > 0 and
			last_row <= self.settings.metamaze_rows * self.settings.submaze_rows and
			last_col <= self.settings.metamaze_cols * self.settings.submaze_cols,
			"Access out of bounds")
		-- print(first_row, first_col, last_row, last_col)
		local submaze_rows = self.settings.submaze_rows
		local submaze_cols = self.settings.submaze_cols
		local rows = last_row - first_row + 1
		local cols = last_col - first_col + 1
		local region = {}
		-- iterate through submazes
		-- Note, submaze_row, submaze_col refer to the row/col of the submaze in the metamaze
		for submaze_row = math.floor((first_row - 1) / submaze_rows + 1), math.floor((last_row - 1) / submaze_rows + 1) do
			for submaze_col = math.floor((first_col - 1) / submaze_cols + 1), math.floor((last_col - 1) / submaze_cols + 1) do
				-- iterate through each submaze
				local submaze = self:get_submaze(submaze_row, submaze_col)
				for row = math.max((submaze_row - 1) * submaze_rows + 1, first_row), math.min((submaze_row - 1) * submaze_rows + submaze_rows, last_row) do
					local first_col_submaze = math.max((submaze_col - 1) * submaze_cols + 1, first_col)
					local last_col_submaze = math.min((submaze_col - 1) * submaze_cols + submaze_cols, last_col)
					-- print(row, first_col_submaze, last_col_submaze, (submaze_col - 1) * submaze_cols + submaze_cols)
					local cells = submaze:get_row(row, first_col_submaze, last_col_submaze)
					-- If necessary, add pillars to the first col
					if first_col_submaze == first_col and (not cells[1].corner) then
						if ((first_col - 1) % self.settings.submaze_cols ~= 0) then
							cells[1].corner = submaze:get_cell(row, first_col - 1).down
						else
							-- attempt to access beyond the bounds of the submaze
							if submaze_col == 1 then
								cells[1].corner = true
							else
								cells[1].corner = self:get_submaze(submaze_row, submaze_col - 1):get_cell(row, first_col - 1).down
							end
							-- print("Not Implemented: attempt to access beyond the bounds of the submaze")
						end
					end
					-- If necessary add pillars to the first row
					if row == first_row then
						if first_row == (submaze_row - 1) * submaze_rows + 1 then
							if submaze_row == 1 then
								for i = 1, #cells do
									cells[i].corner = true
								end
							else
								local tmp_cells = self:get_submaze(submaze_row, submaze_col):get_row(row - 1, first_col_submaze, last_col_submaze)
								for i = 1, #cells do
									cells[i].corner = cells[i].corner or tmp_cells[i].left
								end
							end
						else
							-- print(row-1, first_col, last_col)
							local tmp_cells = submaze:get_row(row - 1, first_col_submaze, last_col_submaze)
							assert(#cells == #tmp_cells)
							for i = 1, #cells do
								cells[i].corner = cells[i].corner or tmp_cells[i].left
							end
						end
					end
					for i = 1, #cells do
						cells[i].row = row
						cells[i].col = first_col_submaze + i - 1
						-- assert(cells[i].row == row, tostring(row) .. ", " .. tostring(cells[i].row))
						-- assert(cells[i].col == first_col_submaze + i - 1, tostring(first_col_submaze + i - 1) .. ", " .. tostring(cells[i].col))
						region[(row - first_row) * cols + first_col_submaze - first_col + i] = cells[i]
					end
				end
			end
		end
		assert(#region == rows * cols, "expected " .. tostring(rows* cols) .. " got " .. tostring(#region) .. " cells.")
		-- Correct corners
		for row = 2, rows do  -- first row/column is already taken care of
			for col = 2, cols do
				local cell = region[(row - 1) * cols + col]
				cell.corner = cell.corner or region[(row - 2) * cols + col].left or region[(row - 1) * cols + col - 1].down
			end
		end
		region.rows = rows
		region.cols = cols
		return region
	end

	function maze:get_submaze(row, col) -- load a submaze
		local rows = self.settings.submaze_rows
		local cols = self.settings.submaze_cols
		local num = (row - 1) * self.settings.metamaze_rows + col
		local filename = datapath .. tostring(num) .. ".bmaze"
		-- TODO: caching
		settings.clearings.borders = self.metamaze:get_cell(row, col)
		-- print(row, col, num, features.borders.left, features.borders.down)
		return get_maze_compact(
			rows,
			cols,
			tonumber(string.sub(minetest.sha1(self.settings.seed .. num), 1,15), 16), -- necessary because lua's handling of numbers
			filename,
			dfsGen,
			settings.clearings,
			(row - 1) * rows,
			(col - 1) * cols
		)
	end

	return maze
end
