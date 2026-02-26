local compat = require("doom_compat")

local doom = compat.new({
  screenWidth = 80,
  screenHeight = 25,
  maxSignalPullsPerPump = 64
})

doom:I_Init()

local width, height = 320, 200
local t = 0

local function makeFrame(frameTics)
  local frame = {}
  for y = 1, height do
    for x = 1, width do
      local v = math.floor((x + y + frameTics) % 256)
      frame[(y - 1) * width + x] = v
    end
  end
  return frame
end

local running = true

while running do
  doom:I_StartFrame()

  local events = doom:pollEvents(32)
  for i = 1, #events do
    local ev = events[i]
    if ev.type == compat.constants.ev_keydown and ev.data1 == compat.constants.KEY_ESCAPE then
      running = false
      break
    end
  end

  doom:setIndexedFrame(makeFrame(t))
  doom:I_FinishUpdate()

  t = t + 1
  doom:I_WaitVBL(1)
end

doom:I_Quit("Demo ended")
