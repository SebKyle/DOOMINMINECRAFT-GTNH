wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/oc_doom_demo.lua
wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/doom_compat/video.lua
wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/doom_compat/system.lua
wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/doom_compat/sound.lua
wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/doom_compat/runtime.lua
wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/doom_compat/keymap.lua
wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/doom_compat/input.lua
wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/doom_compat/init.lua
wget https://raw.githubusercontent.com/SebKyle/DOOMINMINECRAFT-GTNH/refs/heads/main/oc-doom-compat/doom_compat/constants.lua

mkdir -p doom_compat
mv video.lua doom_compat/
mv system.lua doom_compat/
mv sound.lua doom_compat/
mv runtime.lua doom_compat/
mv keymap.lua doom_compat/
mv input.lua doom_compat/
mv init.lua doom_compat/
mv constants.lua doom_compat/

