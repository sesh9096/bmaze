function not_overlaps(clearing, clearings)
	for i = 1, #clearings do
		if math.abs(clearings[i].row - clearing.row) <= clearings[i].size + clearing.size + 1
			and math.abs(clearings[i].col - clearing.col) <= clearings[i].size + clearing.size + 1 then
			return false
		end
	end
	return true
end

in_clearing_functions = {
	function(self, row, col) -- rectangle
		return math.abs(self.row - row) <= self.size and math.abs(self.col - col) <= self.size
	end,
	function(self, row, col) -- circle
		return (self.row - row)^2 + (self.col - col)^2 < (self.size + 0.5)^2
	end,
	function(self, row, col) -- diamond
		return math.abs(self.row - row) + math.abs(self.col - col) < self.size
	end,
}
local in_clearing_functions_mt = {
	__index = function (t, k)
		if k == "rectangle" then return t[1]
		elseif k == "circle" then return t[2]
		elseif k == "diamond" then return t[3]
		end
		return nil
	end
}
setmetatable(in_clearing_functions, in_clearing_functions_mt)

local place_clearings_params_mt = {
	__index = {
		first_row = 1,
		first_col = 1,
		last_row = 64,
		last_col = 64,
		num_clearings_max = 10,
		seed = 0,
		size_max = 10,
		size_generator = function(self) return math.random(self.size_max) end,
	}
}

function place_clearings(params) -- note: will mutate params
	setmetatable(params, place_clearings_params_mt)
	math.randomseed(params.seed)
	local clearings = params
	for i = 1, params.num_clearings_max do
		local size = params:size_generator()
		local clearing = {
			row = math.random(params.first_row + size + 1, params.last_row - size - 1),
			col = math.random(params.first_col + size + 1, params.last_col - size - 1),
			size = size,
			in_clearing = in_clearing_functions[math.random(#in_clearing_functions)],
		}
		if(not_overlaps(clearing, clearings)) then
			clearings[#clearings + 1] = clearing
		end
	end
	return clearings
end
