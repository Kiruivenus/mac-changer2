#!/bin/bash
# Manual MAC address changer

# Ensure root
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root. Use sudo."
   exit 1
fi

# Ask user for interface
read -p "Enter your wireless interface name (e.g., wlan0, wlp3s0): " INTERFACE

# Validate interface
if ! ip link show "$INTERFACE" &>/dev/null; then
    echo "❌ Interface '$INTERFACE' not found. Please check and try again."
    exit 1
fi

# Ask user for new MAC
read -p "Enter the new MAC address (e.g., 00:11:22:33:44:55): " NEW_MAC

# Validate MAC format (basic check)
if ! [[ "$NEW_MAC" =~ ^([a-fA-F0-9]{2}:){5}[a-fA-F0-9]{2}$ ]]; then
    echo "❌ Invalid MAC address format. Please use format XX:XX:XX:XX:XX:XX"
    exit 1
fi

# Colors
GREEN='\033[0;32m'
NC='\033[0m'

# Change MAC
echo -e "${GREEN}Setting $INTERFACE down...${NC}"
ip link set "$INTERFACE" down

echo -e "${GREEN}Changing MAC address to $NEW_MAC...${NC}"
ip link set "$INTERFACE" address "$NEW_MAC"

echo -e "${GREEN}Bringing $INTERFACE up...${NC}"
ip link set "$INTERFACE" up

# Show result
echo -e "${GREEN}✅ MAC address successfully changed.${NC}"
ip link show "$INTERFACE" | grep ether

