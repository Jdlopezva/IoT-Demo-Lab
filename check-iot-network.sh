#!/bin/bash
#
# Script de verificación rápida del estado de la red IoT
#

echo "========================================="
echo "🔍 ESTADO DE RED IOT"
echo "========================================="
echo ""

# Ethernet
ETH_STATUS=$(ip link show eth0 | grep -o "state [A-Z]*" | awk '{print $2}')
ETH_IP=$(ip addr show eth0 | grep "inet " | awk '{print $2}' || echo "SIN IP")
echo "🌐 ETHERNET (eth0):"
echo "   Estado: $ETH_STATUS"
echo "   IP: $ETH_IP"
echo ""

# WiFi AP
WLAN_STATUS=$(ip link show wlan0 | grep -o "state [A-Z]*" | awk '{print $2}')
WLAN_IP=$(ip addr show wlan0 | grep "inet " | awk '{print $2}' || echo "SIN IP")
SSID=$(iw dev wlan0 info 2>/dev/null | grep ssid | awk '{print $2}' || echo "N/A")
CHANNEL=$(iw dev wlan0 info 2>/dev/null | grep channel | awk '{print $2}' || echo "N/A")

echo "📡 WIFI ACCESS POINT (wlan0):"
echo "   Estado: $WLAN_STATUS"
echo "   IP: $WLAN_IP"
echo "   SSID: $SSID"
echo "   Canal: $CHANNEL"
echo ""

# Servicios
echo "🔧 SERVICIOS:"
for service in hostapd dnsmasq tuya-cloud-bridge nodered mosquitto grafana-server influxdb; do
    if systemctl is-active --quiet $service 2>/dev/null; then
        echo "   ✅ $service"
    else
        echo "   ❌ $service (inactivo)"
    fi
done
echo ""

# IP Forwarding
FORWARD=$(cat /proc/sys/net/ipv4/ip_forward)
if [ "$FORWARD" = "1" ]; then
    echo "🌍 IP FORWARDING: ✅ Habilitado"
else
    echo "🌍 IP FORWARDING: ❌ Deshabilitado"
fi
echo ""

# Clientes conectados (si hay)
echo "👥 CLIENTES CONECTADOS:"
CLIENTS=$(grep "DHCPACK" /var/log/syslog 2>/dev/null | tail -5 | awk '{print $NF}' | sort -u)
if [ -z "$CLIENTS" ]; then
    echo "   (ninguno detectado recientemente)"
else
    echo "$CLIENTS" | while read ip; do
        echo "   • $ip"
    done
fi
echo ""

echo "========================================="
echo "📋 COMANDOS ÚTILES:"
echo "   • Arreglar red: fix-iot-network"
echo "   • Ver logs: tail -f /var/log/iot-network-setup.log"
echo "   • Reiniciar AP: sudo systemctl restart hostapd dnsmasq"
echo "========================================="
