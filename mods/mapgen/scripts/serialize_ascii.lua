-- Note: deprecated, use only for debugging
function serialize(maze)
	local s = {};
	local cols = maze.cols
	for j = 1, #maze, cols do
		local t = {}
		for i = j, j + cols - 1 do
			local cell = maze[i]
			if not cell.left and not cell.down and not cell.right and not cell.up then t[i - j + 1] = '0'
			elseif cell.left and not cell.down and not cell.right and not cell.up then t[i - j + 1] = '1'
			elseif not cell.left and cell.down and not cell.right and not cell.up then t[i - j + 1] = '2'
			elseif cell.left and cell.down and not cell.right and not cell.up     then t[i - j + 1] = '3'
			elseif not cell.left and not cell.down and cell.right and not cell.up then t[i - j + 1] = '4'
			elseif cell.left and not cell.down and cell.right and not cell.up     then t[i - j + 1] = '5'
			elseif not cell.left and cell.down and cell.right and not cell.up     then t[i - j + 1] = '6'
			elseif cell.left and cell.down and cell.right and not cell.up         then t[i - j + 1] = '7'
			elseif not cell.left and not cell.down and not cell.right and cell.up then t[i - j + 1] = '8'
			elseif cell.left and not cell.down and not cell.right and cell.up     then t[i - j + 1] = '9'
			elseif not cell.left and cell.down and not cell.right and cell.up     then t[i - j + 1] = 'a'
			elseif cell.left and cell.down and not cell.right and cell.up         then t[i - j + 1] = 'b'
			elseif not cell.left and not cell.down and cell.right and cell.up     then t[i - j + 1] = 'c'
			elseif cell.left and not cell.down and cell.right and cell.up         then t[i - j + 1] = 'd'
			elseif not cell.left and cell.down and cell.right and cell.up         then t[i - j + 1] = 'e'
			elseif cell.left and cell.down and cell.right and cell.up             then t[i - j + 1] = 'f'
			end
		end
		s[#s + 1] = table.concat(t)
	end
	s[#s + 1] = ""
	s = table.concat(s, "\n")
	return s
end

function get_row(s, pos, length) -- the caller must check they are calling this with a correct position and length
	local char = string.sub(s, pos, pos + length)
	local data = {}
	for i = 1, length do
		data[i] = get_maze_cell(s, pos + i)
	end
end

function visualize(s)
	local len = string.find(s, "\n") - 1
	s = string.gsub(s, "[048c]", " ")
	s = string.gsub(s, "[159d]", "▏")
	s = string.gsub(s, "[26ae]", "▔")
	s = string.gsub(s, "[37bf]", "🭽")
	-- the below lines are not strictly necessary, they simply make the maze look better
	s = string.gsub(s, "\n", "▏\n")
	s = s .. string.rep("▔", len)
	return s
end

function get_maze_cell(s, pos)
	local char = string.sub(s, pos, pos)
	if char == '0' then return {left = false, down = false}
	elseif char == '1' then return {left = true, down = false, col = true}
	elseif char == '2' then return {left = false, down = true, col = true}
	elseif char == '3' then return {left = true, down = true, col = true}
	elseif char == '4' then return {left = false, down = false}
	elseif char == '5' then return {left = true, down = false, col = true}
	elseif char == '6' then return {left = false, down = true, col = true}
	elseif char == '7' then return {left = true, down = true, col = true}
	elseif char == '8' then return {left = false, down = false}
	elseif char == '9' then return {left = true, down = false, col = true}
	elseif char == 'a' then return {left = false, down = true, col = true}
	elseif char == 'b' then return {left = true, down = true, col = true}
	elseif char == 'c' then return {left = false, down = false}
	elseif char == 'd' then return {left = true, down = false, col = true}
	elseif char == 'e' then return {left = false, down = true, col = true}
	elseif char == 'f' then return {left = true, down = true, col = true}
	end
	print("ERROR: unreachable, char not in set", char)
	return {left = false, up = false, right = false, down = false}
end

function get_ascii_maze(settings, row, col, rows, cols, seed, gen_fun, remove_walls)
	maze = { data = gen_fun(rows, cols, seed) }
	-- maze:
end
