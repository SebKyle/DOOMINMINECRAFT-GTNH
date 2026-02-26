local Sound = {}
Sound.__index = Sound

function Sound.new(config)
  local self = setmetatable({}, Sound)
  self.config = config or {}
  self.enabled = self.config.enableSound == true
  return self
end

function Sound:I_InitSound()
end

function Sound:I_UpdateSound()
end

function Sound:I_SubmitSound()
end

function Sound:I_ShutdownSound()
end

function Sound:I_SetChannels()
end

function Sound:I_GetSfxLumpNum()
  return 0
end

function Sound:I_StartSound()
  return 0
end

function Sound:I_StopSound()
end

function Sound:I_SoundIsPlaying()
  return 0
end

function Sound:I_UpdateSoundParams()
end

function Sound:I_InitMusic()
end

function Sound:I_ShutdownMusic()
end

function Sound:I_SetMusicVolume()
end

function Sound:I_PauseSong()
end

function Sound:I_ResumeSong()
end

function Sound:I_RegisterSong()
  return 0
end

function Sound:I_PlaySong()
end

function Sound:I_StopSong()
end

function Sound:I_UnRegisterSong()
end

function Sound:I_QrySongPlaying()
  return 0
end

return Sound
