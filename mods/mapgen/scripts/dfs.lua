local left, right, up, down = 1, 2, 3, 4
function dfsGen(rows, cols, seed, clearings)
	math.randomseed(seed)
	local maze = {cols = cols}
	maze[rows*cols] = false -- optimization to avoid resizing
	for i = 1, (rows * cols) do
		maze[i] = {down = true, left = true}
	end
	-- maze[1].prev = left
	local empty = {}
	-- local get_cell = function(row, col) -- unfortunately, this slows down the code considerably
	-- 	if row < 1 or col < 1 or row > rows or col > cols then return empty end
	-- 	return maze[(row - 1) * cols + col]
	-- end

	-- generate clearings
	clearings = clearings or empty
	for i = 1, #clearings do
		local clearing = clearings[i]
		-- print(clearing.row, clearing.col, clearing.size)
		local size = clearing.size
		local edges = {}
		for row = math.max(clearing.row - size, 1), math.min(clearing.row + size + 1, rows) do
			for col = math.max(clearing.col - size, 1), math.min(clearing.col + size + 1, cols) do
				local cell = maze[(row - 1) * cols + col]
				local left = col ~= 1 and maze[(row - 1) * cols + col - 1] or empty
				local down = row ~= 1 and maze[(row - 2) * cols + col] or empty
				if clearing:in_clearing(row,col) then
					cell.visited = true
					if left.visited then cell.left = false
					else edges[#edges + 1] = {true, cell}
					end
					if down.visited then cell.down = false
					else edges[#edges + 1] = {false, cell}
					end
				else
					if left.visited then edges[#edges + 1] = {true, cell} end
					if down.visited then edges[#edges + 1] = {false, cell} end
				end
			end
		end
		local opening = edges[math.random(#edges)]
		if opening[1] then -- left case
			-- print(opening)
			opening[2].left = false
		else
			opening[2].down = false
		end
	end

	local row, col = 1, 1
	local order = {left, right, up, down}

	while true do
		-- print(row,col)
		-- ::continue:: -- not supported in lua 5.1
		-- if not maze[currentCell] then maze[currentCell] = {} end
		local undo = true
		local node = maze[(row-1) * cols + col]
		node.visited = true
		shuffle(order)
		for i = 1, #order do
			if order[i] == left and col ~= 1 and (not maze[(row-1) * cols + col-1].visited) then
				col = col - 1
				local nnode = maze[(row-1) * cols + col]
				node.left = false
				nnode.right = false
				nnode.prev = right
				undo = false
				break
			elseif order[i] == right and col ~= cols and (not maze[(row-1) * cols + col+1].visited) then
				col = col + 1
				local nnode = maze[(row-1) * cols + col]
				node.right = false
				nnode.left = false
				nnode.prev = left
				undo = false
				break
			elseif order[i] == down and row ~= 1 and (not maze[(row-1-1) * cols + col].visited) then
				row = row - 1
				local nnode = maze[(row-1) * cols + col]
				node.down = false
				nnode.up = false
				nnode.prev = up
				undo = false
				break
			elseif order[i] == up and row ~= rows and (not maze[(row+1-1) * cols + col].visited) then
				row = row + 1
				local nnode = maze[(row-1) * cols + col]
				node.up = false
				nnode.down = false
				nnode.prev = down
				undo = false
				break
			end
		end
		if undo then
			if node.prev == left then
				if col == 1 then return maze end
				col = col - 1
			elseif node.prev == right then col = col + 1
			elseif node.prev == down then
				if row == 1 then return maze end
				row = row - 1
			elseif node.prev == up then row = row + 1
			else return maze
			end
		end
	end
end

-- https://www.programming-idioms.org/idiom/10/shuffle-a-list/2019/lua
function shuffle(x)
	for i = #x, 2, -1 do
		local j = math.random(i)
		x[i], x[j] = x[j], x[i]
	end
end
