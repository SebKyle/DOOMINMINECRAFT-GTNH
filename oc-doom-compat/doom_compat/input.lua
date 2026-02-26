local event = require("event")

local C = require("doom_compat.constants")
local keymap = require("doom_compat.keymap")

local Input = {}
Input.__index = Input

function Input.new(config)
  local self = setmetatable({}, Input)
  self.config = config or {}
  self.maxQueue = self.config.maxEventQueue or 64
  self.queue = {}
  return self
end

function Input:push(evType, data1, data2, data3)
  if #self.queue >= self.maxQueue then
    table.remove(self.queue, 1)
  end

  self.queue[#self.queue + 1] = {
    type = evType,
    data1 = data1 or 0,
    data2 = data2 or 0,
    data3 = data3 or 0
  }
end

function Input:pop()
  if #self.queue == 0 then
    return nil
  end
  return table.remove(self.queue, 1)
end

function Input:drain(limit)
  local out = {}
  local max = limit or #self.queue
  while #self.queue > 0 and #out < max do
    out[#out + 1] = table.remove(self.queue, 1)
  end
  return out
end

function Input:handleSignal(name, p1, p2, p3)
  if name == "interrupted" then
    self:push(C.ev_keydown, C.KEY_ESCAPE, 0, 0)
    self:push(C.ev_keyup, C.KEY_ESCAPE, 0, 0)
    return true
  end

  if name == "key_down" or name == "key_up" then
    local charCode = p2
    local keyCode = p3
    local doomKey = keymap.translate(charCode, keyCode)

    if doomKey then
      local evType = name == "key_down" and C.ev_keydown or C.ev_keyup
      self:push(evType, doomKey, 0, 0)
      return true
    end
  end

  return false
end

function Input:pump(timeout)
  local added = 0
  local maxPulls = self.config.maxSignalPullsPerPump or 32
  local t = timeout or 0

  local first = {event.pull(t)}
  if #first > 0 and first[1] ~= nil then
    if self:handleSignal(first[1], first[2], first[3], first[4]) then
      added = added + 1
    end
  end

  for _ = 1, maxPulls do
    local sig = {event.pull(0)}
    if #sig == 0 or sig[1] == nil then
      break
    end
    if self:handleSignal(sig[1], sig[2], sig[3], sig[4]) then
      added = added + 1
    end
  end

  return added
end

return Input
