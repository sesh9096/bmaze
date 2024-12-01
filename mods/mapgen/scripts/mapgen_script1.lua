-- proof of concept, DO NOT USE
local worldpath = minetest.get_worldpath()
-- local mazegen = require "mazegen"
local maze
local datafile = minetest.get_worldpath() .. "/mazedata/0"
local file = io.open(datafile, "r")
if file then
  -- print("loading from file")
  maze = file:read("*all")
  file:close()
else
  maze = [[
d9aacbaa8cba8ae9aaaa8ae9a8cb8acbac98a8e9ac9ac9aa8cbaa8ac9aaac9cd
53ac3aaa63ac3ac59c9c3ac3c53c3c3ac555b692e55d32ae559aa6d51c9c3655
3aa69ac9aac59a636553c94963c3c3cd16559c3c96538c9a636bac167573aa24
bc9a4b659e361aaaa26b65738e5d3c53696553a63a69653aac9ac53a869c9cd5
943c3aa61ac92aa8e9aac3aa6961c349c3c55bc98ae1c3cbc369659a69636516
53e3aaac3e369cb4969e3c9aa4b638653a653c343ac55d3a49e5b459c3cd963c
1aaaaac3aaaa63c73c1aa63cb69ac3e3cd94d3c3ac36559a63c5963659263cd5
5bc9ac3ac9c9ac3aa659a8a69a6d3aaa65532e59c5d9653c9c5559aa659ac536
3c32c1cd5536d38a8e55d3aa2aa49cd9a43aaa655365d1a6516532aae55d53ac
d59c753436d92c5b69632c9cbaa26536949acba43ac516ba45949aaaa65349a6
1653a6d59a65d53c969c9653aaaac3aa653c59c59c365b8a47553aaacd3c51ac
5949e9261aa2659459636d3ac9ac3cbaa2a63636538e3a4b69659ac961c553e5
5551c5ba69aa865755b8a49e55b2e3aac9a8ae9c3c38e969a6b26963a6553aa4
5755369ac59a696963c5d16961aaa8e963c3aa63a69496969acba49aaa659c96
3a63c94b265d96969c36349692ae96969e38e9ac9c573c3c5d3ac73c9c96555d
9ac96559ac553c3a659ac55b2e9a696969a696b2651aa2c363ac3c9657596365
1c7596369632c3ac963c55598a69a694969e38cbc579cb49ac92e16949659c94
53a6598e3cbc1ae36b86575579a69c532a69c75945963c369659c59655965365
3aac5759a69459aaa86b2c53c5ba653ac9a63a65736d969a6945536d555969c7
d9a63863c96753cbc3acd53c53ac969c53aaacd18aa63c3aa6553ac36553a61c
53c9e59a63aa2e3a2cd512a61c961c5559aaa6553c9ac3cbaa63c92aa63aac75
1c51c559aac9c98ae34579ac575b6553659c9a43c32e3c3c9aaa65d9cbaac3a4
55571653cd3636598c5596d51c3ac32ac5755d3c3c9c949659acd5553ac969c5
573c3e3a20aacd3655536965559c3ac963c12692e553675b269612659a61c555
1ac59aaac79c369c573cb4965361e963c943e969a63aaa69c94b2e9659c55536
3c363aac5943aa6559c3a43c59e3c3cb6579c1c59c9aa8a65559aa6d573632cd
96b8aaa63679cd96363c96d5559a4d59c1a655555759a69c3653aac53c9c9c55
3ac1aaaaa8a6551aaaa43865555d345553ae55551a63c963cd3aac53c3636555
9a63ac9ac59e5169cba696963653a6363aaa65361aae369c53aaa63a49aaa634
3c9cb65d516967963ac96d59ac59aaaa8ac9a6bc59aaaa651aaaa8e963c98ae5
d3659a6167969c38e945b43696349aaa4b6598a453c9aaa659aaa496d9653c96
1ac559c3aa4963a69673c38c59c759cb69c555b63c559acb61aac7594592e32c
3c55363cba659aae3aac3a65553a653aa63673aac5555d59c3e94965553c9ac7
96559ac59aa61ac9c9a2c9a6559ac3aaac9ac9ac165361653c9475b455b65d3c
3c363c365baa2e5536d9638e555d38aae36961c57969c5b2c36792a673c922c5
d3c9c3c969ac98659c369a696551c3c9aac5b653c59632ac59aa6d9aac369c75
1a653a43a6d3659653ac3cd5945759459a659a6d5579aac36598a459e3ac53a4
3c94ba2e982e963c38e3a265573865553aa61ac551c59c59a6759651aaa61ac7
9653ac9a63ac3ac3a69c9ac538a6967598ac796167555553c9a67963c9cb2e3c
5d5bc53cbac1ae3ac9636963c5bc3ac555d3c5d59845555961ac96ba263aaaa4
555963869a43aa8c53acd59a63c1ae55553a265575736555b2e53aac9a8c98c5
55169c3a6d3c9c553c96343cd963c96553aacb45949aa632aaa49aa63c575575
5369659ac3a455738638c3a632ac53a63cbc3c555559a8ae9ac7598e963a63a6
3c96b26d3ac553ac79c71ac9aac349a8e3c3c5326757969c3c59653c3cb8c9ae
9659c9c18e5759e3a63c3c369c5963c3ac3a43aaac3c3c53a636d3c3c3a651ac
596536571c5963c98c96b2e96365d969c38e5d98a2e3a43c9aac596d3ac963e5
51c59e3c55559c36553ac9c3c9e532e53a6965579aa8e5d55d9655d1c96598a4
575349a6555553ac579c363a61c3aac1c9a6943a69a49653655b063455967596
3c3a65bc536169c53c53a8c9c53ac96732aa65b8e5b63c38c53c3ac75369a63c
d3c9a69659c1e553c169c755369c369aaaaac3c5969ac1a63696d9692c969ac5
5963ac1a6736963a65d53a45b863c92ac9cd5b261a6d559aac5d16b4d3694b65
53aaa65b8aaa6bc9c343c963a69c53ae36553aac3c963638c36559c51cd53aa6
59ac9a69698aaa453a6d53e9a8473aac9c51a8e5d559aac73c9436365345b8ac
16945ba4b43acb45b8a43aa6d579aac36555d3a65163ac3aa6738c98696596b6
596559c3c3cd3c73a696b8aa43a6d92cd3651cba069c96baaa8a6755b4963aac
55b4363a6963c3a8ac3ac59c3aaa45d32cd363ac3e5369c9ac1aac53c55b8aa4
73c59aaae3aa2ac3c3e96551aaaa653ac30e9ac3aa69a6559679a65d573c3cd5
9a6559aa8e9a8c5d3c96d5559a8aa69c3a696d38aac3ac361aa69a653c969616
5ba245bc3a6d5751c36945553c59aa63aac592c3ac3ac3ac59aa69a0e369696d
1aac73c1aac53a671ac575579653cb8c9a655d1ae3ac3aa653ac92e38c969694
3cd3ac369a659a8c5961c53c3c3c3c753ac5163a8ac3cba869c559aa655b2c57
961ac3aa6ba02e5363c73690e3c3e3a2cd5579c9696969c5963671cd963c963c
5b4d59cba8c79c5d9c59aa659a69ac9c5553c536d59696575ba8c75169a659c5
3a63263aa63a63636326baa63aa2e363263a26ba263a2e3a2aa63a63a6ba2636
]]
  -- print("writing to file")
  local file = io.open(datafile, "w")
  file:write(maze)
  file:close()
end
local gridsize = 16
local wallsize = 1 - 1 -- note: will be double this due to generation peculiarities
local ymin = 0
local ymax = 48
-- local mod_storage = minetest.get_mod_storage()
minetest.register_on_generated(
  function(vm, minp, maxp, blockseed)
    local mazeblock = minetest.get_content_id("mapgen:mazeblock")
    -- print("generated chunk")
    -- print(minp)
    -- print(maxp)
    -- print(blockseed)
    -- print(_VERSION)
    -- print(os.getenv("PWD"))
    -- print(package.cpath)
    -- for n in pairs(_G) do print(n) end
    if minp.y >= -32 and maxp.y < 48 then
      local va = VoxelArea(vm:get_emerged_area())
      local data = vm:get_data()
      -- local time = os.time()
      for chunkz = (minp.z / gridsize), (maxp.z / gridsize) do
        for chunkx = (minp.x / gridsize), (maxp.x / gridsize) do
          -- print(chunkz, chunkx)
          local num = (chunkz + 32) * (64 + 1) + (chunkx + 32) + 1 -- because lua is 1 indexed
          local walls = charToWalls(string.sub(maze, num, num))
          local xmin = chunkx * gridsize
          local xmax = xmin + gridsize - 1
          local zmin = chunkz * gridsize
          local zmax = zmin + gridsize - 1
          -- ymin and ymax are defined above
          -- print("calculated corners for", num)
          if walls.left then
            -- print("left wall")
            for i in va:iter(xmin, ymin, zmin, xmin + wallsize, ymax, zmax) do
              data[i] = mazeblock
            end
          end
          if walls.up then
            -- print("up wall")
            for i in va:iter(xmin, ymin, zmax - wallsize, xmax, ymax, zmax) do
              data[i] = mazeblock
            end
          end
          if walls.right then
            -- print("right wall")
            for i in va:iter(xmax - wallsize, ymin, zmin, xmax, ymax, zmax) do
              data[i] = mazeblock
            end
          end
          if walls.down then
            -- print("down wall")
            for i in va:iter(xmin, ymin, zmin, xmax, ymax, zmin + wallsize) do
              data[i] = mazeblock
            end
          end
        end
      end
      vm:set_data(data)
    end
end)

function charToWalls(char)
  -- print(char)
  if char == '0' then
    return {left = false, up = false, right = false, down = false}
  elseif char == '1' then
    return {left = true, up = false, right = false, down = false}
  elseif char == '2' then
    return {left = false, up = true, right = false, down = false}
  elseif char == '3' then
    return {left = true, up = true, right = false, down = false}
  elseif char == '4' then
    return {left = false, up = false, right = true, down = false}
  elseif char == '5' then
    return {left = true, up = false, right = true, down = false}
  elseif char == '6' then
    return {left = false, up = true, right = true, down = false}
  elseif char == '7' then
    return {left = true, up = true, right = true, down = false}
  elseif char == '8' then
    return {left = false, up = false, right = false, down = true}
  elseif char == '9' then
    return {left = true, up = false, right = false, down = true}
  elseif char == 'a' then
    return {left = false, up = true, right = false, down = true}
  elseif char == 'b' then
    return {left = true, up = true, right = false, down = true}
  elseif char == 'c' then
    return {left = false, up = false, right = true, down = true}
  elseif char == 'd' then
    return {left = true, up = false, right = true, down = true}
  elseif char == 'e' then
    return {left = false, up = true, right = true, down = true}
  elseif char == 'f' then
    return {left = true, up = true, right = true, down = true}
  end
  print("ERROR: unreachable, char not in set", char)
  return {left = false, up = false, right = false, down = false}
end
