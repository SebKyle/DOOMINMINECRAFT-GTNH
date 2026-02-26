local C = require("doom_compat.constants")
local System = require("doom_compat.system")
local Video = require("doom_compat.video")
local Input = require("doom_compat.input")
local Sound = require("doom_compat.sound")

local Runtime = {}
Runtime.__index = Runtime

function Runtime.new(config)
  local self = setmetatable({}, Runtime)
  self.config = config or {}

  self.system = System.new(self.config)
  self.video = Video.new(self.config)
  self.input = Input.new(self.config)
  self.sound = Sound.new(self.config)

  return self
end

function Runtime:I_Init()
  self.system:I_Init()
  self.sound:I_InitSound()
  self.sound:I_InitMusic()
  self.video:I_InitGraphics()
end

function Runtime:I_Quit(message)
  self.sound:I_ShutdownSound()
  self.sound:I_ShutdownMusic()
  self.video:I_ShutdownGraphics()
  self.system:I_Quit(message)
end

function Runtime:I_Error(...)
  return self.system:I_Error(...)
end

function Runtime:I_GetTime()
  return self.system:I_GetTime()
end

function Runtime:I_WaitVBL(count)
  return self.system:I_WaitVBL(count)
end

function Runtime:I_ZoneBase()
  return self.system:I_ZoneBase()
end

function Runtime:I_AllocLow(length)
  return self.system:I_AllocLow(length)
end

function Runtime:I_StartFrame()
  self.input:pump(0)
end

function Runtime:I_StartTic()
  self.input:pump(0)
end

function Runtime:I_BaseTiccmd()
  return {
    forwardmove = 0,
    sidemove = 0,
    angleturn = 0,
    consistancy = 0,
    chatchar = 0,
    buttons = 0
  }
end

function Runtime:pollEvent()
  return self.input:pop()
end

function Runtime:pollEvents(limit)
  return self.input:drain(limit)
end

function Runtime:I_SetPalette(palette)
  self.video:I_SetPalette(palette)
end

function Runtime:I_UpdateNoBlit()
  self.video:I_UpdateNoBlit()
end

function Runtime:I_FinishUpdate()
  self.video:I_FinishUpdate()
end

function Runtime:I_ReadScreen()
  return self.video:I_ReadScreen()
end

function Runtime:setIndexedFrame(frame)
  self.video:setIndexedFrame(frame)
end

Runtime.constants = C

return Runtime
