-- A small testing library
-- Includes:
-- expect
--   testing functions
expect = {
	equal = function (expected, actual, msg) -- error if not equal
		if expected ~= actual then
			error(msg or ("expected: \"" .. tostring(expected) .. "\", actual: \"" .. tostring(actual) .. "\""))
		end
		return true
	end,
	not_equal = function (expected, actual, msg) -- error if not equal
		if expected == actual then
			error(msg or ("expected not equal: \"" .. tostring(expected) .. "\""))
		end
		return true
	end,
	any_error = function (fun, given_msg) -- error if not equal
		ok, actual_error = pcall(fun)
		if ok or (expected_error and expected_error ~= actual_error) then
			error(msg or ("expected error, got ok"))
		end
		return true
	end,
	error = function (fun, expected_error, given_msg) -- error if not equal
		ok, actual_error = pcall(fun)
		if ok or (expected_error ~= actual_error) then
			error(msg or ("expected error: \"" .. tostring(expected_error) .. "\", actual: \"" .. tostring(actual_error) .. "\""))
		end
		return true
	end,
}

local identity = function(...) return ... end
local pop_and_check = function(t, i, default)
	local obj = t[i]
	t[i] = nil
	if type(obj) ~= type(default) then obj = default end
	return obj
end
local result_mt = {
	__index = function (t,key)
		if key == "passed" then return t[1]
		elseif key == "failed" then return t[2]
		elseif key == "skipped" then return t[3]
		elseif key == "subresults" then return t[4]
		end
		return nil
end}
local function new_results()
	local res = {0,0,0,{}}
	setmetatable(res, result_mt)
	res.add = function (self, other, name)
		name = name or #self.subresults + 1
		self.passed = self.passed + other.passed
		self.failed = self.failed + other.failed
		self.skipped = self.skipped + other.skipped
		self.subresults[name] = other
	end
	res.report = function (self)
			return string.format([[
%d passed
%d failed
%d skipped]], self.passed, self.failed, self.skipped)
	end

	return res
end

function test_int(tests)
	if type(tests) ~= "table" then error("Expected table, got type " .. type(tests)) end

	local init = pop_and_check(tests, "init", identity)
	local deinit = pop_and_check(tests, "deinit", identity)
	local before_each = pop_and_check(tests, "before_each", identity)
	local after_each = pop_and_check(tests, "after_each", identity)
	local skip = pop_and_check(tests, "skip", false)
	local results = new_results()
	if skip then
		print("Skipping tests")
		for _,_ in pairs(tests) do results.skipped = results.skipped + 1 end
		return results
	end

	init()
	for name, run in pairs(tests) do
		local run_type = type(run)
		if run_type == "function" then
			before_each()
			local ok, msg = pcall(run)
			if ok then
				results.passed = results.passed + 1
			else
				if string.sub(msg, #msg - 6, #msg) == "skipped" then
					results.skipped = results.skipped + 1
				else
					results.failed = results.failed + 1
					print("test " .. name .. " failed: " .. msg)
				end
			end
			after_each()
		elseif run_type == "table" then
			print("Testing " .. name)
			results:add(test_int(run), name)
		else
			error("Invalid type " .. run_type)
		end
	end
	if type(deinit) == "function" then
		deinit()
	end
	return results
end

function test(tests)
	function report_rec(results, label)
		if results.subresults then
			for name, val in pairs(results.subresults) do
				report_rec(val, "\"" .. name .."\" results:")
			end
			print(label)
			print(results:report())
		end
	end
	print("Testing...")
	local res = test_int(tests)
	report_rec(res, "Summary: ")
end
