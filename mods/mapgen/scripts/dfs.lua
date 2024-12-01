local left, right, up, down = 1, 2, 3, 4
function dfsGen(rows, cols, seed, clearings)
	math.randomseed(seed)
	local maze = {cols = cols}
	maze[rows*cols] = false -- optimization to avoid resizing
	for i = 1, (rows * cols) do
		maze[i] = {down = true, left = true}
	end
	-- maze[1].prev = left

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
