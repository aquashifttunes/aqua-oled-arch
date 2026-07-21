#!/usr/bin/env bash
# ==============================================================================
# Arch Linux / CachyOS Automated Setup Script
# Repository: https://github.com/aquashifttunes/aqua-oled-arch
# ==============================================================================

set -eo pipefail

COLOR_RESET="\e[0m"
COLOR_INFO="\e[1;34m"
COLOR_SUCCESS="\e[1;32m"
COLOR_WARN="\e[1;33m"
COLOR_ERROR="\e[1;31m"

log_info() { echo -e "${COLOR_INFO}[INFO]${COLOR_RESET} $1"; }
log_success() { echo -e "${COLOR_SUCCESS}[SUCCESS]${COLOR_RESET} $1"; }
log_warn() { echo -e "${COLOR_WARN}[WARN]${COLOR_RESET} $1"; }
log_error() { echo -e "${COLOR_ERROR}[ERROR]${COLOR_RESET} $1"; }

DOTFILES_REPO="https://github.com/aquashifttunes/aqua-oled-arch.git"
DOTFILES_DIR="$HOME/.dotfiles"

echo -e "${COLOR_INFO}"
cat << "EOF"
  █████╗  ██████╗  ██╗███╗   ██╗████████╗██╗   ██╗███╗   ██╗███████╗███████╗
 ██╔══██╗██╔═══██╗ ██║████╗  ██║╚══██╔══╝██║   ██║████╗  ██║██╔════╝██╔════╝
 ███████║██║   ██║ ██║██╔██╗ ██║   ██║   ██║   ██║██╔██╗ ██║█████╗  ███████╗
 ██╔══██║██║  ██║  ██║██║╚██╗██║   ██║   ██║   ██║██║╚██╗██║██╔══╝  ╚════██║
 ██║  ██║╚██████╔╗ ██║██║ ╚████║   ██║   ╚██████╔╝██║ ╚████║███████╗███████║
 ╚═╝  ╚═╝ ╚═════╝  ╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═════╝ ╚═╝  ╚═══╝╚══════╝╚══════╝
EOF
echo -e "${COLOR_RESET}"
log_info "Starting full system initialization for aqua-oled-arch..."

# ------------------------------------------------------------------------------
# 1. Update system & verify dependencies
# ------------------------------------------------------------------------------
log_info "Updating system package databases..."
sudo pacman -Syu --noconfirm base-devel git curl wget

# ------------------------------------------------------------------------------
# 2. Ensure AUR Helper (yay) is installed
# ------------------------------------------------------------------------------
if ! command -v yay &> /dev/null; then
    log_warn "'yay' not found. Building and installing yay-bin..."
    TEMP_DIR=$(mktemp -d)
    git clone https://aur.archlinux.org/yay-bin.git "$TEMP_DIR/yay-bin"
    cd "$TEMP_DIR/yay-bin"
    makepkg -si --noconfirm
    cd "$HOME"
    rm -rf "$TEMP_DIR"
    log_success "'yay' successfully installed."
else
    log_info "'yay' AUR helper already installed."
fi

# ------------------------------------------------------------------------------
# 3. Core Packages Installation
# ------------------------------------------------------------------------------
log_info "Installing core packages via pacman and yay..."

OFFICIAL_PACKAGES=(
    # Shell & Terminal
    fish kitty starship fastfetch neofetch fzf yazi btop htop jq unzip tar
    
    # Hyprland & Wayland Ecosystem
    hyprland waybar wlogout waypaper dunst rofi-wayland nwg-look nwg-displays
    touchegg uwsm xorg-xwayland qt5-wayland qt6-wayland polkit-kde-agent
    
    # Theming & Appearance
    kvantum qt6ct gtk3 gtk4 papirus-icon-theme
    
    # Audio & Sound
    pipewire pipewire-pulse pipewire-alsa pipewire-jack wireplumber
    pavucontrol easyeffects python python-pip cava rmpc mpd cmus
    
    # Applications & Media
    chromium thunar steam libreoffice-fresh qbittorrent mpv yt-dlp
)

AUR_PACKAGES=(
    vesktop-bin
    mullvad-vpn-bin
    moonlight-qt
    sunshine
    sidequest-bin
    alvr
    rpcs3-bin
)

log_info "Installing official repository packages..."
sudo pacman -S --needed --noconfirm "${OFFICIAL_PACKAGES[@]}"

log_info "Installing AUR packages..."
yay -S --needed --noconfirm "${AUR_PACKAGES[@]}"

# ------------------------------------------------------------------------------
# 4. Clone & Checkout Dotfiles
# ------------------------------------------------------------------------------
log_info "Setting up dotfiles from $DOTFILES_REPO..."

if [ ! -d "$DOTFILES_DIR" ]; then
    log_info "Cloning bare dotfiles repository into $DOTFILES_DIR..."
    git clone --bare "$DOTFILES_REPO" "$DOTFILES_DIR"
else
    log_info "Dotfiles directory $DOTFILES_DIR already exists."
fi

function config {
   git --git-dir="$DOTFILES_DIR" --work-tree="$HOME" "$@"
}

log_info "Backing up existing conflicting config files if any..."
mkdir -p "$HOME/.dotfiles-backup"
config checkout 2>&1 | grep -E "\s+\." | awk '{print $1}' | while read -r file; do
    log_warn "Backing up existing file: $file"
    mkdir -p "$HOME/.dotfiles-backup/$(dirname "$file")"
    mv "$HOME/$file" "$HOME/.dotfiles-backup/$file" || true
done

log_info "Checking out dotfiles..."
config checkout
config config --local status.showUntrackedFiles no
log_success "Dotfiles checked out successfully."

# ------------------------------------------------------------------------------
# 5. Set Fish as Default Shell
# ------------------------------------------------------------------------------
if [ "$SHELL" != "$(which fish)" ]; then
    log_info "Changing default shell to Fish..."
    chsh -s "$(which fish)"
    log_success "Default shell set to Fish."
fi

# ------------------------------------------------------------------------------
# 6. Make Custom Scripts Executable & Verify Permissions
# ------------------------------------------------------------------------------
log_info "Setting permissions on custom scripts..."

if [ -d "$HOME/.local/bin" ]; then
    chmod +x $HOME/.local/bin/* 2>/dev/null || true
fi

if [ -d "$HOME/Scripts" ]; then
    chmod +x $HOME/Scripts/* 2>/dev/null || true
fi

log_success "Script execution permissions set."

# ------------------------------------------------------------------------------
# 7. Enable Services
# ------------------------------------------------------------------------------
log_info "Enabling system user services..."
systemctl --user enable --now pipewire pipewire-pulse wireplumber || true

echo ""
log_success "================================================================="
log_success " System Setup Complete! Reboot or log into Hyprland to finish. "
log_success "================================================================="
