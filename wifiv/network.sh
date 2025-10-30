#!/bin/bash

# Must run as root
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root. Use sudo."
   exit 1
fi

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if required scripts exist
for script in mon.sh nom.sh mac_changer.sh; do
    if [ ! -f "$script" ]; then
        echo -e "${RED}Required script $script not found.${NC}"
        exit 1
    fi
    if [ ! -x "$script" ]; then
        echo -e "${YELLOW}Making $script executable...${NC}"
        chmod +x "$script"
    fi
done

# Title
echo -e "${GREEN}"
cat << "EOF"
 __      __ _ _    __
 \ \    / /(_) |   ||
  \ \  / /  _| | __||
  
EOF
echo -e "Network Tool ${NC}"
echo "---------------------------"

# Ask for interface once
read -p "Enter your wireless interface name (e.g. wlan0, wlp3s0): " INTERFACE
if [ -z "$INTERFACE" ]; then
    echo -e "${RED}No interface entered. Exiting.${NC}"
    exit 1
fi

# Export for other scripts
export INTERFACE

while true; do
    echo -e "\n${GREEN}Select an option:${NC}"
    echo -e "${YELLOW}1. Switch to Monitor Mode${NC}"
    echo -e "${YELLOW}2. Switch to Managed Mode${NC}"
    echo -e "${YELLOW}3. Change MAC Address${NC}"
    echo -e "${YELLOW}4. Exit${NC}"
    read -p "Enter your choice (1-4): " choice

    case $choice in
        1)
            ./mon.sh
            ;;
        2)
            ./nom.sh
            ;;
        3)
            ./mac_changer.sh
            ;;
        4)
            echo -e "${GREEN}Goodbye!${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option.${NC}"
            ;;
    esac
done

