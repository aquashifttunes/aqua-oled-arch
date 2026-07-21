#!/bin/bash

# Ask for sudo password upfront so it doesn't timeout later
sudo -v

echo "=== EMPTYING TRASH ==="
rm -rf ~/.local/share/Trash/*

echo "=== REMOVING ORPHANED PACKAGES ==="
orphans=$(pacman -Qtdq)
if [ -n "$orphans" ]; then
    # We use sudo here, so it will prompt you for your password
    sudo pacman -Rns --noconfirm $orphans
else
    echo "No orphaned packages to remove."
fi

echo "=== CLEARING PACMAN & YAY CACHES ==="
if command -v paccache >/dev/null; then
    sudo paccache -r
else
    sudo pacman -Sc --noconfirm
fi
rm -rf ~/.cache/yay/*

echo "=== VACUUMING SYSTEM LOGS ==="
sudo journalctl --vacuum-size=50M

echo "=== DISABLING SERVICES ==="
sudo systemctl disable ollama.service libvirtd.service virtlogd.service virtnetworkd.service virtproxyd.service virtqemud.service virtstoraged.service
sudo systemctl stop ollama.service libvirtd.service virtlogd.service virtnetworkd.service virtproxyd.service virtqemud.service virtstoraged.service

echo "=== MAINTENANCE COMPLETE ==="
echo "Here are the top remaining folders in your ~/.cache directory:"
du -sh ~/.cache/* 2>/dev/null | sort -h | tail -n 10
