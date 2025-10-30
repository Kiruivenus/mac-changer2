#!/bin/bash
# Combined Network Management Script
# Functions: Scan networks, Change MAC, Restore MAC, Switch to Managed Mode

echo "Enter your wireless interface name (e.g., wlan0, wlp3s0, etc.):"
read iface

# Check if interface exists
if ! ip link show "$iface" &>/dev/null; then
    echo "❌ Error: Interface '$iface' not found. Please check and try again."
    exit 1
fi

while true; do
    clear
    echo "========= NETWORK TOOLKIT ========="
    echo "Interface: $iface"
    echo "1) Scan nearby Wi-Fi networks"
    echo "2) Randomize MAC address"
    echo "3) Restore original MAC address"
    echo "4) Switch to Managed Mode"
    echo "5) Exit"
    echo "==================================="
    read -p "Choose an option [1-5]: " choice

    case $choice in
        1)
            echo "🔍 Scanning for nearby Wi-Fi networks..."
            output_file="scan_results_$(date +%Y%m%d_%H%M%S).txt"
            sudo iwlist "$iface" scan | grep "Address\|ESSID\|Signal level" | tee "$output_file"
            echo "✅ Scan complete! Results saved to $output_file"
            read -p "Press Enter to continue..."
            ;;
        2)
            echo "⚙️ Randomizing MAC address for $iface..."
            sudo ip link set "$iface" down
            sudo macchanger -r "$iface"
            sudo ip link set "$iface" up
            sudo macchanger -s "$iface"
            read -p "Press Enter to continue..."
            ;;
        3)
            echo "🔁 Restoring original MAC address for $iface..."
            sudo ip link set "$iface" down
            sudo macchanger -p "$iface"
            sudo ip link set "$iface" up
            sudo macchanger -s "$iface"
            read -p "Press Enter to continue..."
            ;;
        4)
            echo "🔄 Switching $iface to managed mode..."
            sudo airmon-ng stop "$iface"mon 2>/dev/null
            sudo ip link set "$iface" down
            sudo iw "$iface" set type managed
            sudo ip link set "$iface" up
            echo "✅ $iface is now in managed mode."
            read -p "Press Enter to continue..."
            ;;
        5)
            echo "👋 Exiting Network Toolkit."
            exit 0
            ;;
        *)
            echo "Invalid option. Try again."
            sleep 1
            ;;
    esac
done
