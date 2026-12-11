-- Rules that redact private surfaces from every compositor capture.
-- They register here so a capture script can lift them for a single frame
-- through `hyprctl eval 'PrivateCapture.set_enabled(false)'`.
local M = { rules = {} }

function M.window_rule(spec)
  local rule = hl.window_rule(spec)
  table.insert(M.rules, rule)
  return rule
end

function M.layer_rule(spec)
  local rule = hl.layer_rule(spec)
  table.insert(M.rules, rule)
  return rule
end

function M.set_enabled(enabled)
  for _, rule in ipairs(M.rules) do
    rule:set_enabled(enabled)
  end
end

-- hyprctl eval only reaches globals.
-- selene: allow(unscoped_variables, unused_variable)
PrivateCapture = M

return M
