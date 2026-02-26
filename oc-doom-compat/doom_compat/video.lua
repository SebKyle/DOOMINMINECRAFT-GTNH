local component = require("component")

local Video = {}
Video.__index = Video

local RAMP = {" ", ".", ":", "-", "=", "+", "*", "#", "%", "@"}

function Video.new(config)
  local self = setmetatable({}, Video)
  self.config = config or {}
  self.doomWidth = self.config.doomWidth or 320
  self.doomHeight = self.config.doomHeight or 200
  self.screenWidth = self.config.screenWidth
  self.screenHeight = self.config.screenHeight
  self.palette = {}
  self.framebuffer = nil
  self.initialized = false
  self.gpu = nil
  return self
end

local function toLuma(rgb)
  local r = math.floor(rgb / 0x10000) % 0x100
  local g = math.floor(rgb / 0x100) % 0x100
  local b = rgb % 0x100
  return math.floor(0.299 * r + 0.587 * g + 0.114 * b)
end

function Video:_initDefaultPalette()
  for i = 0, 255 do
    self.palette[i] = (i * 0x010101)
  end
end

function Video:I_InitGraphics()
  if not component.isAvailable("gpu") then
    error("OpenComputers GPU component is required", 0)
  end

  self.gpu = component.gpu
  local maxW, maxH = self.gpu.maxResolution()

  local targetW = math.min(self.screenWidth or maxW, maxW)
  local targetH = math.min(self.screenHeight or maxH, maxH)

  self.gpu.setResolution(targetW, targetH)
  self.gpu.setBackground(0x000000)
  self.gpu.setForeground(0xFFFFFF)
  self.gpu.fill(1, 1, targetW, targetH, " ")

  self.screenWidth = targetW
  self.screenHeight = targetH
  self:_initDefaultPalette()
  self.initialized = true
end

function Video:I_ShutdownGraphics()
  if self.gpu and self.screenWidth and self.screenHeight then
    self.gpu.setBackground(0x000000)
    self.gpu.setForeground(0xFFFFFF)
    self.gpu.fill(1, 1, self.screenWidth, self.screenHeight, " ")
  end
  self.initialized = false
end

function Video:I_SetPalette(palette)
  if type(palette) ~= "table" then
    return
  end

  for i = 0, 255 do
    local p = i * 3
    local r = palette[p + 1] or 0
    local g = palette[p + 2] or 0
    local b = palette[p + 3] or 0
    self.palette[i] = r * 0x10000 + g * 0x100 + b
  end
end

function Video:I_UpdateNoBlit()
end

function Video:I_ReadScreen()
  return self.framebuffer
end

function Video:setIndexedFrame(frame)
  self.framebuffer = frame
end

function Video:_samplePixel(frame, x, y)
  local ix = math.max(1, math.min(self.doomWidth, x))
  local iy = math.max(1, math.min(self.doomHeight, y))
  local index = (iy - 1) * self.doomWidth + ix
  local colorIndex = frame[index] or 0
  return self.palette[colorIndex] or 0
end

function Video:I_FinishUpdate()
  if not self.initialized or not self.framebuffer then
    return
  end

  local w = self.screenWidth
  local h = self.screenHeight
  local sx = self.doomWidth / w
  local sy = self.doomHeight / h

  for y = 1, h do
    local row = {}
    local py = math.floor((y - 0.5) * sy) + 1
    for x = 1, w do
      local px = math.floor((x - 0.5) * sx) + 1
      local rgb = self:_samplePixel(self.framebuffer, px, py)
      local luma = toLuma(rgb)
      local rampIdx = math.floor((luma / 255) * (#RAMP - 1)) + 1
      row[x] = RAMP[rampIdx]
    end
    self.gpu.set(1, y, table.concat(row))
  end
end

return Video
