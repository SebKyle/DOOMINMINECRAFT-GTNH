local Runtime = require("doom_compat.runtime")

return {
  new = function(config)
    return Runtime.new(config)
  end,
  constants = Runtime.constants
}
