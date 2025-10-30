#!/bin/bash
# Restore wireless interface to managed mode

# Ensure root
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root. Use sudo."
   exit 1
fi

# Ask user for interface
read -p "Enter your wireless interface name (e.g., wlan0, wlp3s0): " INTERFACE

# Validate interface
if ! ip link show "$INTERFACE" &>/dev/null; then
    echo "❌ Interface '$INTERFACE' not found. Please check the name."
    exit 1
fi

# Colors
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}Setting $INTERFACE down...${NC}"
ip link set "$INTERFACE" down

echo -e "${GREEN}Switching $INTERFACE to managed mode...${NC}"
iw "$INTERFACE" set type managed

echo -e "${GREEN}Bringing $INTERFACE up...${NC}"
ip link set "$INTERFACE" up

echo -e "${GREEN}Restarting NetworkManager...${NC}"
systemctl restart NetworkManager

echo -e "${GREEN}Mode restored for $INTERFACE:${NC}"
iwconfig "$INTERFACE" | grep "Mode"

echo -e "${GREEN}✅ $INTERFACE is now in managed mode.${NC}"

