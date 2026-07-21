#!/usr/bin/env bash
# ==============================================================================
# Arch Linux / CachyOS Interactive Setup Script
# Repository: https://github.com/aquashifttunes/aqua-oled-arch
# ==============================================================================

set -eo pipefail

COLOR_RESET="\e[0m"
COLOR_INFO="\e[1;34m"
COLOR_SUCCESS="\e[1;32m"
COLOR_WARN="\e[1;33m"
COLOR_ERROR="\e[1;31m"
COLOR_MENU="\e[1;36m"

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

# ------------------------------------------------------------------------------
# Interactive Selection Menu
# ------------------------------------------------------------------------------
echo -e "${COLOR_MENU}=================================================================${COLOR_RESET}"
echo -e "${COLOR_MENU}         SELECT COMPONENTS TO INSTALL / CONFIGURE                ${COLOR_RESET}"
echo -e "${COLOR_MENU}=================================================================${COLOR_RESET}"

INSTALL_CORE=1
INSTALL_HYPR=1
INSTALL_THEMES=1
INSTALL_AUDIO=1
INSTALL_HELIUM=1
INSTALL_SCRIPTS=1
INSTALL_DOTFILES=1

if [ -t 0 ]; then
    echo -e "Choose installation mode:"
    echo -e "  [1] ${COLOR_SUCCESS}Full Install${COLOR_RESET} (Install all components listed below)"
    echo -e "  [2] ${COLOR_INFO}Custom Selection${COLOR_RESET} (Pick individual components)"
    echo -e "  [3] ${COLOR_WARN}Cancel${COLOR_RESET}"
    read -rp "Enter choice [1-3] (default: 1): " MODE_CHOICE
    MODE_CHOICE=${MODE_CHOICE:-1}

    if [ "$MODE_CHOICE" = "3" ]; then
        log_warn "Installation cancelled."
        exit 0
    elif [ "$MODE_CHOICE" = "2" ]; then
        read -rp "Install Core Tools (Fish, Kitty, Starship, Yazi, BTOP)? [Y/n]: " REPLY
        [[ "$REPLY" =~ ^[Nn]$ ]] && INSTALL_CORE=0

        read -rp "Install Hyprland & Wayland Desktop Environment? [Y/n]: " REPLY
        [[ "$REPLY" =~ ^[Nn]$ ]] && INSTALL_HYPR=0

        read -rp "Install Theming (Kvantum, Qt6ct, GTK3/4, Papirus Icons)? [Y/n]: " REPLY
        [[ "$REPLY" =~ ^[Nn]$ ]] && INSTALL_THEMES=0

        read -rp "Install PipeWire Audio Stack & Custom Audio Switcher? [Y/n]: " REPLY
        [[ "$REPLY" =~ ^[Nn]$ ]] && INSTALL_AUDIO=0

        read -rp "Install Helium Browser & restore browser flags config? [Y/n]: " REPLY
        [[ "$REPLY" =~ ^[Nn]$ ]] && INSTALL_HELIUM=0

        read -rp "Install Custom Utility Scripts (~/Scripts & ~/.local/bin)? [Y/n]: " REPLY
        [[ "$REPLY" =~ ^[Nn]$ ]] && INSTALL_SCRIPTS=0

        read -rp "Clone & Checkout Dotfiles from GitHub? [Y/n]: " REPLY
        [[ "$REPLY" =~ ^[Nn]$ ]] && INSTALL_DOTFILES=0
    fi
fi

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
# 3. Package Installation
# ------------------------------------------------------------------------------
OFFICIAL_PACKAGES=()
AUR_PACKAGES=()

if [ $INSTALL_CORE -eq 1 ]; then
    log_info "Adding Core tools to installation queue..."
    OFFICIAL_PACKAGES+=(fish kitty starship fastfetch neofetch fzf yazi btop htop jq unzip tar)
fi

if [ $INSTALL_HYPR -eq 1 ]; then
    log_info "Adding Hyprland desktop ecosystem to installation queue..."
    OFFICIAL_PACKAGES+=(hyprland waybar wlogout waypaper dunst rofi-wayland nwg-look nwg-displays touchegg uwsm xorg-xwayland qt5-wayland qt6-wayland polkit-kde-agent)
fi

if [ $INSTALL_THEMES -eq 1 ]; then
    log_info "Adding themes and appearance to installation queue..."
    OFFICIAL_PACKAGES+=(kvantum qt6ct gtk3 gtk4 papirus-icon-theme)
fi

if [ $INSTALL_AUDIO -eq 1 ]; then
    log_info "Adding Audio & PipeWire to installation queue..."
    OFFICIAL_PACKAGES+=(pipewire pipewire-pulse pipewire-alsa pipewire-jack wireplumber pavucontrol easyeffects python python-pip)
fi

if [ $INSTALL_HELIUM -eq 1 ]; then
    log_info "Adding Helium Browser to installation queue..."
    AUR_PACKAGES+=(helium-browser-bin)
fi

if [ ${#OFFICIAL_PACKAGES[@]} -gt 0 ]; then
    log_info "Installing official packages via pacman..."
    sudo pacman -S --needed --noconfirm "${OFFICIAL_PACKAGES[@]}"
fi

if [ ${#AUR_PACKAGES[@]} -gt 0 ]; then
    log_info "Installing AUR packages via yay..."
    yay -S --needed --noconfirm "${AUR_PACKAGES[@]}"
fi

# ------------------------------------------------------------------------------
# 4. Clone & Checkout Dotfiles
# ------------------------------------------------------------------------------
if [ $INSTALL_DOTFILES -eq 1 ]; then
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
fi

# ------------------------------------------------------------------------------
# 5. Set Fish as Default Shell
# ------------------------------------------------------------------------------
if [ $INSTALL_CORE -eq 1 ]; then
    if [ "$SHELL" != "$(which fish)" ]; then
        log_info "Changing default shell to Fish..."
        chsh -s "$(which fish)" || true
        log_success "Default shell set to Fish."
    fi
fi

# ------------------------------------------------------------------------------
# 6. Make Custom Scripts Executable & Verify Permissions
# ------------------------------------------------------------------------------
if [ $INSTALL_SCRIPTS -eq 1 ]; then
    log_info "Setting permissions on custom scripts..."

    if [ -d "$HOME/.local/bin" ]; then
        chmod +x $HOME/.local/bin/* 2>/dev/null || true
    fi

    if [ -d "$HOME/Scripts" ]; then
        chmod +x $HOME/Scripts/* 2>/dev/null || true
    fi

    log_success "Script execution permissions set."
fi

# ------------------------------------------------------------------------------
# 7. Enable Services
# ------------------------------------------------------------------------------
if [ $INSTALL_AUDIO -eq 1 ]; then
    log_info "Enabling PipeWire audio services..."
    systemctl --user enable --now pipewire pipewire-pulse wireplumber || true
fi

echo ""
log_success "================================================================="
log_success " System Setup Complete! Reboot or log into Hyprland to finish. "
log_success "================================================================="
