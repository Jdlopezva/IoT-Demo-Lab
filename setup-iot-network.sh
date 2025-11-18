#!/bin/bash
#
# Script de configuración automática de red IoT para Raspberry Pi 5
# Configura eth0 (Ethernet) y wlan0 (Access Point) al iniciar
#
# Uso: sudo /home/jdlopezva/Documentos/IoT/setup-iot-network.sh
#

set -e  # Salir si hay error

LOG_FILE="/var/log/iot-network-setup.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "========================================="
log "Iniciando configuración de red IoT..."
log "========================================="

# 1. CONFIGURAR ETHERNET (eth0)
log "1. Configurando eth0 (Ethernet)..."
ip link set eth0 up 2>/dev/null || log "  ⚠️  eth0 ya estaba UP"
sleep 2

# Verificar si ya tiene IP
if ! ip addr show eth0 | grep -q "inet "; then
    log "  Solicitando IP vía DHCP..."
    dhclient eth0
    sleep 3
else
    log "  ✅ eth0 ya tiene IP asignada"
fi

ETH_IP=$(ip addr show eth0 | grep "inet " | awk '{print $2}')
log "  📡 eth0: $ETH_IP"

# 2. CONFIGURAR WIFI ACCESS POINT (wlan0)
log "2. Configurando wlan0 (Access Point)..."

# Limpiar configuración anterior
ip addr flush dev wlan0 2>/dev/null || true

# Asignar IP estática
ip addr add 192.168.10.1/24 dev wlan0 2>/dev/null || log "  ⚠️  IP ya asignada"
ip link set wlan0 up
sleep 2

log "  📡 wlan0: 192.168.10.1/24"

# 3. HABILITAR IP FORWARDING
log "3. Habilitando IP forwarding..."
echo 1 > /proc/sys/net/ipv4/ip_forward
log "  ✅ IP forwarding habilitado"

# 4. CONFIGURAR NAT/IPTABLES
log "4. Configurando NAT (iptables)..."

# Limpiar reglas previas (solo NAT, no todo el firewall)
iptables -t nat -F POSTROUTING 2>/dev/null || true
iptables -F FORWARD 2>/dev/null || true

# Reglas NAT para compartir internet de eth0 a wlan0
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
iptables -A FORWARD -i eth0 -o wlan0 -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -A FORWARD -i wlan0 -o eth0 -j ACCEPT

log "  ✅ NAT configurado (eth0 → wlan0)"

# 5. REINICIAR SERVICIOS WIFI
log "5. Reiniciando servicios WiFi..."
systemctl restart hostapd
sleep 2
systemctl restart dnsmasq
sleep 2

# Verificar estado
if systemctl is-active --quiet hostapd; then
    log "  ✅ hostapd activo"
else
    log "  ❌ hostapd falló al iniciar"
fi

if systemctl is-active --quiet dnsmasq; then
    log "  ✅ dnsmasq activo"
else
    log "  ❌ dnsmasq falló al iniciar"
fi

# 6. VERIFICAR CONFIGURACIÓN
log "6. Verificando configuración..."

# Verificar wlan0 info
if iw dev wlan0 info &>/dev/null; then
    SSID=$(iw dev wlan0 info | grep ssid | awk '{print $2}')
    CHANNEL=$(iw dev wlan0 info | grep channel | awk '{print $2}')
    log "  📡 SSID: $SSID"
    log "  📻 Canal: $CHANNEL"
else
    log "  ⚠️  No se pudo verificar wlan0"
fi

# 7. REINICIAR SERVICIOS IOT
log "7. Reiniciando servicios IoT..."
systemctl restart tuya-cloud-bridge 2>/dev/null && log "  ✅ tuya-cloud-bridge reiniciado" || log "  ⚠️  tuya-cloud-bridge no disponible"
systemctl restart nodered 2>/dev/null && log "  ✅ nodered reiniciado" || log "  ⚠️  nodered no disponible"

log "========================================="
log "✅ Configuración completada exitosamente"
log "========================================="
log ""
log "📋 RESUMEN:"
log "  🌐 Ethernet (eth0): $ETH_IP"
log "  📡 WiFi AP (wlan0): 192.168.10.1/24"
log "  📶 SSID: IoT-Demo-Lab"
log "  🔐 Password: Tutu2929"
log "  🌍 Internet: Compartido vía eth0"
log ""
log "🔗 Dashboards IoT:"
log "  • Grafana: http://192.168.10.1:3000"
log "  • Node-RED: http://192.168.10.1:1880/ui"
log ""

exit 0
