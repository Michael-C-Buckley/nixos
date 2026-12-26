local rb = require("rootbeer")

-- Check the distribution before evaluating any profile, including CLI overrides.
assert(rb.host.os == "linux", "Rootbeer homes are only configured for Linux")
local release = rb.read_file(rb.is_file("/etc/os-release") and "/etc/os-release" or "/usr/lib/os-release")
local distro = ("\n" .. release):match("\nID=[\"']?([%w._-]+)")
assert(distro, "Could not identify the Linux distribution")
assert(distro ~= "nixos", "NixOS homes are managed by Hjem")

rb.profile.define({
  profiles = { base = {}, linux_desktop = { "linux_desktop" } },
  strategy = function(ctx)
    local cli = ctx.cli()
    if cli then
      return cli
    end
    if rb.is_file(".profile") then
      local profile = rb.read_file(".profile"):match("^%s*(.-)%s*$")
      if profile ~= "" then
        return profile
      end
    end
    return "base"
  end,
})

require("modules/presets/base/rootbeer")
rb.profile.when("linux_desktop", function()
  require("modules/presets/desktop/rootbeer")
end)
