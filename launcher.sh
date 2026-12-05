#!/bin/bash

# ======================
# iSH Advanced Launcher
# ======================
# GitHub: https://github.com/karter-captain/ish-launcher

LAUNCHER_DIR="$HOME/launcher"
APPS_DIR="$LAUNCHER_DIR/apps"
CONFIG="$LAUNCHER_DIR/config"
FAVORITES="$CONFIG/favorites.txt"
CUSTOM_APPS="$CONFIG/custom_apps.txt"
VERSION="1.3"
REPO_RAW="https://raw.githubusercontent.com/karter-captain/ish-launcher/main/launcher.sh"

mkdir -p "$APPS_DIR" "$CONFIG"
touch "$FAVORITES" "$CUSTOM_APPS"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

clear_screen() {
    clear
    echo -e "${CYAN}================================${NC}"
    echo -e "${CYAN}     iSH Advanced Launcher     ${NC}"
    echo -e "${CYAN}          v$VERSION             ${NC}"
    echo -e "${CYAN}================================${NC}"
    echo
}

pause() {
    echo
    read -p "Press Enter to continue..."
}

# ---------- Built-in Apps Database ----------
declare -A BUILTIN_APPS=(
    ["neofetch"]="apk add neofetch && neofetch"
    ["htop"]="apk add htop && htop"
    ["vim"]="apk add vim && vim"
    ["nano"]="apk add nano && nano"
    ["python3"]="apk add python3 py3-pip && python3"
    ["nodejs"]="apk add nodejs npm && node"
    ["git"]="apk add git && git --version"
    ["curl"]="apk add curl && curl --version"
    ["wget"]="apk add wget && wget --version"
    ["ffmpeg"]="apk add ffmpeg && ffmpeg -version"
    ["cmatrix"]="apk add cmatrix && cmatrix"
    ["sl"]="apk add sl && sl"
    ["cowsay"]="apk add cowsay && cowsay Hello from iSH"
    ["figlet"]="apk add figlet && figlet iSH"
    ["nethack"]="apk add nethack && nethack"
    ["tetris"]="apk add bastet && bastet"
)

# Categories
TOOLS=("neofetch" "htop" "curl" "wget" "ffmpeg")
DEV=("vim" "nano" "python3" "nodejs" "git")
GAMES=("cmatrix" "sl" "cowsay" "figlet" "nethack" "tetris")
SYSTEM=("htop" "neofetch")

show_main_menu() {
    clear_screen
    echo -e "${GREEN}1)${NC} Favorites"
    echo -e "${GREEN}2)${NC} Tools"
    echo -e "${GREEN}3)${NC} Development"
    echo -e "${GREEN}4)${NC} Games / Fun"
    echo -e "${GREEN}5)${NC} System"
    echo -e "${GREEN}6)${NC} Custom Apps"
    echo -e "${GREEN}7)${NC} Sideload App"
    echo -e "${GREEN}8)${NC} Run any command"
    echo -e "${GREEN}9)${NC} Manage Favorites"
    echo -e "${GREEN}10)${NC} Update Launcher"
    echo -e "${GREEN}0)${NC} Exit"
    echo
    read -p "Choose option: " choice

    case $choice in
        1) show_favorites ;;
        2) show_category "Tools" TOOLS[@] ;;
        3) show_category "Development" DEV[@] ;;
        4) show_category "Games / Fun" GAMES[@] ;;
        5) show_category "System" SYSTEM[@] ;;
        6) show_custom_apps ;;
        7) sideload_app ;;
        8) run_any_command ;;
        9) manage_favorites ;;
        10) update_launcher ;;
        0) echo "Goodbye!"; exit 0 ;;
        *) echo "Invalid option"; pause; show_main_menu ;;
    esac
}

show_category() {
    local title=$1
    local -n items=$2

    clear_screen
    echo -e "${YELLOW}$title${NC}"
    echo "------------------------"
    local i=1
    for app in "${items[@]}"; do
        echo -e "${GREEN}$i)${NC} $app"
        ((i++))
    done
    echo -e "${GREEN}0)${NC} Back"
    echo
    read -p "Choose app: " choice

    if [[ "$choice" == "0" ]]; then
        show_main_menu
        return
    fi

    if [[ "$choice" -ge 1 && "$choice" -le ${#items[@]} ]]; then
        local selected="${items[$((choice-1))]}"
        run_app "$selected"
    else
        echo "Invalid choice"
        pause
        show_category "$title" items
    fi
}

run_app() {
    local app=$1
    clear_screen
    echo -e "Running ${YELLOW}$app${NC}..."
    echo

    if [[ -n "${BUILTIN_APPS[$app]}" ]]; then
        eval "${BUILTIN_APPS[$app]}"
    else
        # Check if it's a custom app
        if grep -q "^$app|" "$CUSTOM_APPS" 2>/dev/null; then
            local cmd=$(grep "^$app|" "$CUSTOM_APPS" | cut -d'|' -f2)
            eval "$cmd"
        else
            echo "App not found."
        fi
    fi
    pause
    show_main_menu
}

show_favorites() {
    clear_screen
    echo -e "${YELLOW}Favorites${NC}"
    echo "------------------------"

    if [[ ! -s "$FAVORITES" ]]; then
        echo "No favorites yet."
        pause
        show_main_menu
        return
    fi

    mapfile -t favs < "$FAVORITES"
    local i=1
    for f in "${favs[@]}"; do
        echo -e "${GREEN}$i)${NC} $f"
        ((i++))
    done
    echo -e "${GREEN}0)${NC} Back"
    echo
    read -p "Choose favorite: " choice

    if [[ "$choice" == "0" ]]; then
        show_main_menu
        return
    fi

    if [[ "$choice" -ge 1 && "$choice" -le ${#favs[@]} ]]; then
        run_app "${favs[$((choice-1))]}"
    else
        echo "Invalid choice"
        pause
        show_favorites
    fi
}

show_custom_apps() {
    clear_screen
    echo -e "${YELLOW}Custom / Sideloaded Apps${NC}"
    echo "------------------------"

    if [[ ! -s "$CUSTOM_APPS" ]]; then
        echo "No custom apps yet. Use Sideload first."
        pause
        show_main_menu
        return
    fi

    mapfile -t customs < <(cut -d'|' -f1 "$CUSTOM_APPS")
    local i=1
    for c in "${customs[@]}"; do
        echo -e "${GREEN}$i)${NC} $c"
        ((i++))
    done
    echo -e "${GREEN}0)${NC} Back"
    echo
    read -p "Choose app: " choice

    if [[ "$choice" == "0" ]]; then
        show_main_menu
        return
    fi

    if [[ "$choice" -ge 1 && "$choice" -le ${#customs[@]} ]]; then
        run_app "${customs[$((choice-1))]}"
    else
        echo "Invalid choice"
        pause
        show_custom_apps
    fi
}

sideload_app() {
    clear_screen
    echo -e "${YELLOW}Sideload App${NC}"
    echo "------------------------"
    echo "1) Download script/binary from URL"
    echo "2) Add local script"
    echo "0) Back"
    echo
    read -p "Choose: " choice

    case $choice in
        1)
            read -p "Enter name for the app: " name
            read -p "Enter download URL: " url
            read -p "Command to run it (e.g. bash script.sh or ./binary): " cmd

            echo "Downloading..."
            mkdir -p "$APPS_DIR/$name"
            cd "$APPS_DIR/$name" || return

            if command -v curl >/dev/null; then
                curl -L -o app "$url"
            else
                wget -O app "$url"
            fi

            chmod +x app 2>/dev/null
            echo "$name|$cmd" >> "$CUSTOM_APPS"
            echo -e "${GREEN}Sideloaded successfully!${NC}"
            ;;
        2)
            read -p "Enter name for the app: " name
            read -p "Full path to the script: " path
            read -p "Command to run it: " cmd
            echo "$name|$cmd" >> "$CUSTOM_APPS"
            echo -e "${GREEN}Added successfully!${NC}"
            ;;
        0) show_main_menu; return ;;
        *) echo "Invalid"; pause; sideload_app; return ;;
    esac
    pause
    show_main_menu
}

run_any_command() {
    clear_screen
    echo -e "${YELLOW}Run any command${NC}"
    echo "------------------------"
    read -p "Enter command: " cmd
    echo
    eval "$cmd"
    pause
    show_main_menu
}

manage_favorites() {
    clear_screen
    echo -e "${YELLOW}Manage Favorites${NC}"
    echo "1) Add to favorites"
    echo "2) Remove from favorites"
    echo "3) View current favorites"
    echo "0) Back"
    echo
    read -p "Choose: " choice

    case $choice in
        1)
            read -p "Enter app name to add: " name
            echo "$name" >> "$FAVORITES"
            echo "Added!"
            ;;
        2)
            if [[ -s "$FAVORITES" ]]; then
                mapfile -t favs < "$FAVORITES"
                local i=1
                for f in "${favs[@]}"; do
                    echo "$i) $f"
                    ((i++))
                done
                read -p "Number to remove: " num
                if [[ "$num" -ge 1 && "$num" -le ${#favs[@]} ]]; then
                    unset 'favs[$((num-1))]'
                    printf "%s\n" "${favs[@]}" > "$FAVORITES"
                    echo "Removed!"
                fi
            else
                echo "No favorites."
            fi
            ;;
        3)
            cat "$FAVORITES"
            ;;
        0) show_main_menu; return ;;
    esac
    pause
    manage_favorites
}

update_launcher() {
    clear_screen
    echo -e "${YELLOW}Update Launcher${NC}"
    echo "This will download the latest version from GitHub."
    echo "Are you sure? (y/n)"
    read -p "> " confirm
    if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
        echo "Downloading latest version..."
        if command -v curl >/dev/null; then
            curl -fsSL "$REPO_RAW" -o "$LAUNCHER_DIR/launcher.sh"
        else
            wget -q -O "$LAUNCHER_DIR/launcher.sh" "$REPO_RAW"
        fi
        chmod +x "$LAUNCHER_DIR/launcher.sh"
        echo -e "${GREEN}Updated successfully! Restarting...${NC}"
        sleep 1
        exec bash "$LAUNCHER_DIR/launcher.sh"
    else
        echo "Update cancelled."
        pause
        show_main_menu
    fi
}

# Start
show_main_menu
