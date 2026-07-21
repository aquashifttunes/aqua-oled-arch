# 🌌 Aqua OLED Arch - Hyprland & Dotfiles Configuration

A clean, modern, high-performance Arch Linux / CachyOS setup tailored for OLED displays, built around **Hyprland**, **Fish**, **Waybar**, **Kvantum / Qt6ct**, and custom productivity TUI tools.

[![Arch Linux](https://img.shields.io/badge/OS-Arch%20Linux-blue?logo=archlinux)](https://archlinux.org)
[![Wayland](https://img.shields.io/badge/Display-Wayland-orange)](https://wayland.freedesktop.org)
[![Hyprland](https://img.shields.io/badge/WM-Hyprland-blueviolet)](https://hyprland.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## ⚡ Quick One-Line Installation

To replicate this exact setup on a fresh Arch Linux or CachyOS installation, run:

```bash
curl -fsSL https://raw.githubusercontent.com/aquashifttunes/aqua-oled-arch/main/install.sh | bash
```

> **Interactive Installer**: Features an interactive selection menu allowing you to perform a full system setup or select individual components (Core Tools, Hyprland, Theming, PipeWire Audio, Helium Browser, Custom Scripts, Dotfiles).

---

## 🖥️ System Architecture & Stack

| Category | Software / Tool | Description |
| :--- | :--- | :--- |
| **Window Manager** | **Hyprland** (Wayland) | Dynamic tiling compositor configured with Lua modules & custom keybindings |
| **Status Bar** | **Waybar** | OLED Catppuccin Mocha themed status bar with workspace & system indicators |
| **Shell & Terminal** | **Fish** + **Kitty** | Customized Fish shell, Starship prompt, Fastfetch/Neofetch, and Kitty terminal |
| **Web Browser** | **Helium Browser** | Hardware-accelerated Wayland browser with custom flags |
| **Audio Engine** | **PipeWire** + **EasyEffects** | High-fidelity audio backend with DSP preset support |
| **Audio Switcher** | **`audio-switcher`** | Custom Python Curses TUI to switch sinks, sources, and EasyEffects presets |
| **File Manager** | **Yazi** & **Thunar** | Blazing fast TUI file manager + GUI file manager |
| **Theme & Style** | **Kvantum** + **Qt6ct** + **GTK3/4** | Dark OLED-tailored Graphite & Black-Blueberry themes with Papirus icons |
| **Session Control** | **Wlogout** | Animated power / logout menu |

---

## 🎛️ Custom Tools & Features

### 🎙️ Audio Profile Switcher (`audio-switcher`)
A custom Python/curses terminal application created specifically for this setup to manage sound pipelines:
* View and toggle default audio outputs (Sinks) and inputs (Sources).
* Switch active EasyEffects output & input DSP presets on the fly.
* Launch via terminal: `audio-switcher`

### 🚀 Custom App Launcher (`apps`)
Type `apps` in Fish to open an `fzf`-powered fuzzy search launcher for quick application execution.

### 📜 Utility Scripts (`~/Scripts` & `~/.local/bin`)
* `power-menu`: Custom power menu launcher
* `battery-warning.sh`: Low battery notification daemon
* `arch_cleanup.sh`: Pacman cache & orphan package cleanup script

---

## 📂 Repository Structure

```
├── .config/
│   ├── fish/                  # Fish configuration & custom functions (apps, moonlight)
│   ├── hypr/                  # Hyprland modules (keybinds, monitors, rules, animations)
│   ├── waybar/                # Waybar style & module config
│   ├── kitty/                 # Kitty terminal configuration & session files
│   ├── wlogout/               # Logout menu layouts & styling
│   ├── Kvantum/               # Kvantum widget themes (Graphite, Black-BlueBerry)
│   ├── qt6ct/                 # Qt6 appearance settings & color schemes
│   ├── gtk-3.0/ & gtk-4.0/    # GTK dark theme settings & assets
│   ├── neofetch/              # Custom Neofetch config & ASCII logo
│   └── helium-browser-flags.conf # Helium browser Wayland flags
├── .local/bin/
│   └── audio-switcher        # Custom Python curses Audio Switcher TUI
├── Scripts/                   # System maintenance & helper scripts
└── install.sh                 # Interactive Arch Linux setup script
```

---

## 🔧 Managing Dotfiles

This repository is managed as a bare Git repository using the `config` alias defined in `~/.bashrc` and `~/.config/fish/config.fish`:

```bash
# Check status of tracked dotfiles
config status

# Track new configuration files
config add ~/.config/hypr/

# Commit & Push changes
config commit -m "Update Hyprland keybindings"
config push origin main
```
