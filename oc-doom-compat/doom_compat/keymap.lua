local keyboard = require("keyboard")
local C = require("doom_compat.constants")

local codeToDoom = {}

local function bind(ocName, doomCode)
  local ocCode = keyboard.keys[ocName]
  if ocCode then
    codeToDoom[ocCode] = doomCode
  end
end

bind("left", C.KEY_LEFTARROW)
bind("right", C.KEY_RIGHTARROW)
bind("up", C.KEY_UPARROW)
bind("down", C.KEY_DOWNARROW)

bind("enter", C.KEY_ENTER)
bind("tab", C.KEY_TAB)
bind("back", C.KEY_BACKSPACE)
bind("delete", C.KEY_BACKSPACE)
bind("escape", C.KEY_ESCAPE)
bind("pause", C.KEY_PAUSE)

bind("f1", C.KEY_F1)
bind("f2", C.KEY_F2)
bind("f3", C.KEY_F3)
bind("f4", C.KEY_F4)
bind("f5", C.KEY_F5)
bind("f6", C.KEY_F6)
bind("f7", C.KEY_F7)
bind("f8", C.KEY_F8)
bind("f9", C.KEY_F9)
bind("f10", C.KEY_F10)
bind("f11", C.KEY_F11)
bind("f12", C.KEY_F12)

bind("minus", C.KEY_MINUS)
bind("equals", C.KEY_EQUALS)

bind("lshift", C.KEY_RSHIFT)
bind("rshift", C.KEY_RSHIFT)
bind("lcontrol", C.KEY_RCTRL)
bind("rcontrol", C.KEY_RCTRL)
bind("lmenu", C.KEY_RALT)
bind("rmenu", C.KEY_RALT)

local M = {}

function M.translate(charCode, keyCode)
  local mapped = codeToDoom[keyCode]
  if mapped then
    return mapped
  end

  if type(charCode) == "number" and charCode > 0 then
    if charCode >= 65 and charCode <= 90 then
      return charCode + 32
    end
    return charCode
  end

  return nil
end

return M
