local rb = require("rootbeer")

-- Sources are relative to the checkout containing init.lua.
local function link_config(feature, files)
  local src = "modules/" .. feature .. "/config/"
  for _, file in ipairs(files) do
    rb.link_file(src .. file[1], "~/.config/" .. file[2])
  end
end

return { link_config = link_config }
