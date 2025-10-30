#!/bin/bash

# Must run as root
if [[ $EUID -ne 0 ]]; then
   echo "Run this script as root. Use sudo."
   exit 1
fi

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Ask for interface if not provided
if [ -z "$INTERFACE" ]; then
    read -p "Enter your wireless interface name (e.g. wlan0): " INTERFACE
fi

# Verify interface exists
if ! ip link show "$INTERFACE" >/dev/null 2>&1; then
    echo -e "${RED}Interface $INTERFACE not found. Please check your interface name.${NC}"
    exit 1
fi

echo -e "${GREEN}Stopping network services...${NC}"
airmon-ng check kill

echo -e "${GREEN}Setting $INTERFACE down...${NC}"
ip link set "$INTERFACE" down

echo -e "${GREEN}Enabling monitor mode...${NC}"
airmon-ng start "$INTERFACE"

MON=$(iw dev | awk '/Interface/ && /mon/{print $2}' | head -n1)
if [ -z "$MON" ]; then
    echo -e "${RED}Failed to enable monitor mode.${NC}"
    exit 1
fi

echo -e "${GREEN}Monitor mode enabled on: $MON${NC}"
echo -e "${YELLOW}Starting airodump-ng... Press Ctrl+C to stop.${NC}"
sleep 2
airodump-ng "$MON"

