#!/bin/bash

# ==============================
# PS4 ELF FTP Tool for iSH + HEN
# ==============================
# Serves .elf files from your iPhone/iPad to your PS4

ELF_DIR="$HOME/ps4-elfs"
PORT=2121
PID_FILE="$HOME/.ps4-elf-ftp.pid"
VERSION="1.0"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

mkdir -p "$ELF_DIR"

clear_screen() {
    clear
    echo -e "${CYAN}================================${NC}"
    echo -e "${CYAN}   PS4 ELF FTP Tool  (iSH)     ${NC}"
    echo -e "${CYAN}          v$VERSION              ${NC}"
    echo -e "${CYAN}================================${NC}"
    echo
}

pause() {
    echo
    read -p "Press Enter to continue..."
}

get_ip() {
    # Try multiple methods to get local IP
    IP=$(ip route get 1 2>/dev/null | awk '{print $7; exit}')
    if [ -z "$IP" ]; then
        IP=$(hostname -i 2>/dev/null | awk '{print $1}')
    fi
    if [ -z "$IP" ]; then
        IP=$(ifconfig 2>/dev/null | grep 'inet ' | grep -v '127.0.0.1' | head -1 | awk '{print $2}')
    fi
    if [ -z "$IP" ]; then
        IP="unknown"
    fi
    echo "$IP"
}

is_running() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if kill -0 "$PID" 2>/dev/null; then
            return 0
        else
            rm -f "$PID_FILE"
            return 1
        fi
    fi
    return 1
}

check_deps() {
    echo -e "${YELLOW}Checking dependencies...${NC}"

    if ! command -v python3 >/dev/null; then
        echo "Installing python3..."
        apk add python3 py3-pip
    fi

    if ! python3 -c "import pyftpdlib" 2>/dev/null; then
        echo "Installing pyftpdlib..."
        pip3 install --break-system-packages pyftpdlib 2>/dev/null || pip3 install pyftpdlib
    fi

    echo -e "${GREEN}Dependencies ready.${NC}"
}

start_ftp() {
    if is_running; then
        echo -e "${YELLOW}FTP server is already running.${NC}"
        pause
        return
    fi

    check_deps

    echo -e "${GREEN}Starting FTP server...${NC}"
    echo "Serving folder: $ELF_DIR"
    echo "Port: $PORT"

    # Start in background
    nohup python3 -m pyftpdlib \
        --port=$PORT \
        --directory="$ELF_DIR" \
        --write \
        > /tmp/ps4-elf-ftp.log 2>&1 &

    echo $! > "$PID_FILE"
    sleep 1

    if is_running; then
        IP=$(get_ip)
        echo
        echo -e "${GREEN}FTP Server is RUNNING!${NC}"
        echo
        echo -e "  IP Address : ${CYAN}$IP${NC}"
        echo -e "  Port       : ${CYAN}$PORT${NC}"
        echo -e "  Folder     : ${CYAN}$ELF_DIR${NC}"
        echo
        echo -e "On your PS4 (with HEN), connect to:"
        echo -e "  ${YELLOW}ftp://$IP:$PORT${NC}"
        echo
        echo "Anonymous login (no username/password needed)"
        echo "Put your .elf files in: $ELF_DIR"
    else
        echo -e "${RED}Failed to start FTP server.${NC}"
        echo "Check log: cat /tmp/ps4-elf-ftp.log"
    fi
    pause
}

stop_ftp() {
    if is_running; then
        PID=$(cat "$PID_FILE")
        kill "$PID" 2>/dev/null
        rm -f "$PID_FILE"
        echo -e "${GREEN}FTP server stopped.${NC}"
    else
        echo -e "${YELLOW}FTP server is not running.${NC}"
    fi
    pause
}

status() {
    clear_screen
    IP=$(get_ip)

    if is_running; then
        echo -e "Status     : ${GREEN}RUNNING${NC}"
        PID=$(cat "$PID_FILE")
        echo -e "PID        : $PID"
    else
        echo -e "Status     : ${RED}STOPPED${NC}"
    fi

    echo -e "IP Address : ${CYAN}$IP${NC}"
    echo -e "Port       : ${CYAN}$PORT${NC}"
    echo -e "ELF Folder : ${CYAN}$ELF_DIR${NC}"
    echo

    echo "Files in $ELF_DIR:"
    echo "------------------------"
    if ls "$ELF_DIR"/*.elf 1>/dev/null 2>&1; then
        ls -lh "$ELF_DIR"/*.elf
    else
        echo "(no .elf files yet)"
    fi
    echo
    pause
}

list_elfs() {
    clear_screen
    echo -e "${YELLOW}ELF files in $ELF_DIR${NC}"
    echo "------------------------"
    if ls "$ELF_DIR"/*.elf 1>/dev/null 2>&1; then
        ls -lh "$ELF_DIR"/*.elf
    else
        echo "No .elf files found."
        echo
        echo "Put your .elf files in this folder:"
        echo "$ELF_DIR"
    fi
    pause
}

open_folder() {
    echo "ELF folder location:"
    echo "$ELF_DIR"
    echo
    echo "You can use the Files app or iSH file browser to put .elf files there."
    pause
}

show_menu() {
    while true; do
        clear_screen

        if is_running; then
            echo -e "FTP Status: ${GREEN}RUNNING${NC}"
            IP=$(get_ip)
            echo -e "Connect on PS4 to: ${YELLOW}ftp://$IP:$PORT${NC}"
        else
            echo -e "FTP Status: ${RED}STOPPED${NC}"
        fi

        echo
        echo -e "${GREEN}1)${NC} Start FTP Server"
        echo -e "${GREEN}2)${NC} Stop FTP Server"
        echo -e "${GREEN}3)${NC} Status / Show IP"
        echo -e "${GREEN}4)${NC} List .elf files"
        echo -e "${GREEN}5)${NC} Show ELF folder path"
        echo -e "${GREEN}0)${NC} Exit"
        echo
        read -p "Choose option: " choice

        case $choice in
            1) start_ftp ;;
            2) stop_ftp ;;
            3) status ;;
            4) list_elfs ;;
            5) open_folder ;;
            0) echo "Goodbye!"; exit 0 ;;
            *) echo "Invalid option"; sleep 1 ;;
        esac
    done
}

# Start
show_menu
