function moonlight --description 'Launch Moonlight with Wayland support'
    env QT_QPA_PLATFORM="wayland;xcb" SDL_VIDEODRIVER=wayland,x11 /usr/bin/moonlight $argv
end
