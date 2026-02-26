local computer = require("computer")
local C = require("doom_compat.constants")

local System = {}
System.__index = System

function System.new(config)
  local self = setmetatable({}, System)
  self.config = config or {}
  self.ticrate = self.config.ticrate or C.TICRATE
  self.startUptime = computer.uptime()
  self.onQuit = self.config.onQuit
  return self
end

function System:I_Init()
  self.startUptime = computer.uptime()
end

function System:I_GetTime()
  local elapsed = computer.uptime() - self.startUptime
  return math.floor(elapsed * self.ticrate)
end

function System:I_WaitVBL(count)
  local frames = math.max(1, tonumber(count) or 1)
  computer.pullSignal(frames / 70)
end

function System:I_ZoneBase()
  return nil, 0
end

function System:I_AllocLow(length)
  local size = math.max(0, tonumber(length) or 0)
  local buffer = {}
  for i = 1, size do
    buffer[i] = 0
  end
  return buffer
end

function System:I_Quit(message)
  if type(self.onQuit) == "function" then
    self.onQuit(message)
    return
  end

  if message and message ~= "" then
    io.stderr:write(("DOOM quit: %s\n"):format(tostring(message)))
  end
  os.exit()
end

function System:I_Error(fmt, ...)
  local message = tostring(fmt)
  if select("#", ...) > 0 then
    message = string.format(message, ...)
  end
  error("DOOM runtime error: " .. message, 0)
end

return System
