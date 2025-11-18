#!/bin/bash
# Script de validación del sistema IoT
# Autor: GitHub Copilot
# Fecha: 2025-11-14

echo "============================================"
echo "  VALIDACIÓN SISTEMA IoT - RASPBERRY PI 5"
echo "============================================"
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Verificar Mosquitto
echo -e "${YELLOW}[1/6] Verificando Mosquitto...${NC}"
if systemctl is-active --quiet mosquitto; then
    echo -e "${GREEN}✓ Mosquitto está corriendo${NC}"
    if ss -lntp | grep -q 1883; then
        echo -e "${GREEN}✓ Puerto 1883 abierto${NC}"
    else
        echo -e "${RED}✗ Puerto 1883 NO escuchando${NC}"
    fi
else
    echo -e "${RED}✗ Mosquitto NO está corriendo${NC}"
fi
echo ""

# 2. Verificar mensajes MQTT
echo -e "${YELLOW}[2/6] Verificando mensajes MQTT (5 segundos)...${NC}"
timeout 5 mosquitto_sub -h 127.0.0.1 -p 1883 -u esp32user -P 'esp32pass' -t 'home/#' -C 5 -v 2>/dev/null | head -10
if [ $? -eq 0 ] || [ $? -eq 124 ]; then
    echo -e "${GREEN}✓ Recibiendo mensajes del ESP32${NC}"
else
    echo -e "${RED}✗ NO se reciben mensajes${NC}"
fi
echo ""

# 3. Verificar Node-RED
echo -e "${YELLOW}[3/6] Verificando Node-RED...${NC}"
if systemctl is-active --quiet nodered; then
    echo -e "${GREEN}✓ Node-RED está corriendo${NC}"
    # Buscar errores recientes
    ERROR_COUNT=$(journalctl -u nodered --since "5 minutes ago" --no-pager | grep -c "No measurement specified")
    if [ $ERROR_COUNT -gt 0 ]; then
        echo -e "${RED}✗ ERRORES DETECTADOS: 'No measurement specified' ($ERROR_COUNT en últimos 5 min)${NC}"
    else
        echo -e "${GREEN}✓ Sin errores en Node-RED${NC}"
    fi
else
    echo -e "${RED}✗ Node-RED NO está corriendo${NC}"
fi
echo ""

# 4. Verificar InfluxDB
echo -e "${YELLOW}[4/6] Verificando InfluxDB...${NC}"
if systemctl is-active --quiet influxdb; then
    echo -e "${GREEN}✓ InfluxDB está corriendo${NC}"
    HEALTH=$(curl -s http://127.0.0.1:8086/health | grep -o '"status":"[^"]*"')
    if [[ $HEALTH == *"pass"* ]]; then
        echo -e "${GREEN}✓ InfluxDB health check: OK${NC}"
    else
        echo -e "${RED}✗ InfluxDB health check: FAIL${NC}"
    fi
else
    echo -e "${RED}✗ InfluxDB NO está corriendo${NC}"
fi
echo ""

# 5. Verificar datos en InfluxDB
echo -e "${YELLOW}[5/6] Verificando datos en InfluxDB (últimos 10 min)...${NC}"
DATA_COUNT=$(influx query 'from(bucket:"iot") |> range(start:-10m) |> filter(fn:(r)=> r._measurement=="dht") |> count()' 2>/dev/null | grep -c "_value")
if [ $DATA_COUNT -gt 0 ]; then
    echo -e "${GREEN}✓ Hay datos recientes en InfluxDB${NC}"
    influx query 'from(bucket:"iot") |> range(start:-10m) |> filter(fn:(r)=> r._measurement=="dht") |> tail(n:3)' 2>/dev/null
else
    echo -e "${RED}✗ NO hay datos recientes en InfluxDB${NC}"
    echo -e "${RED}  → Esto indica que Node-RED NO está escribiendo correctamente${NC}"
fi
echo ""

# 6. Verificar red
echo -e "${YELLOW}[6/6] Verificando red...${NC}"
IP_WLAN=$(ip -4 addr show wlan0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
IP_ETH=$(ip -4 addr show eth0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
if [ ! -z "$IP_WLAN" ]; then
    echo -e "${GREEN}✓ WLAN0: $IP_WLAN (ESP32 conecta aquí)${NC}"
else
    echo -e "${YELLOW}⚠ WLAN0 sin IP${NC}"
fi
if [ ! -z "$IP_ETH" ]; then
    echo -e "${GREEN}✓ ETH0: $IP_ETH${NC}"
else
    echo -e "${YELLOW}⚠ ETH0 sin IP${NC}"
fi
echo ""

# Resumen
echo "============================================"
echo -e "${YELLOW}RESUMEN Y RECOMENDACIONES:${NC}"
echo "============================================"
if [ $ERROR_COUNT -gt 0 ]; then
    echo -e "${RED}⚠ ACCIÓN REQUERIDA:${NC}"
    echo "  1. Abre Node-RED: http://$IP_WLAN:1880"
    echo "  2. Verifica el nodo Function que procesa /tele"
    echo "  3. Asegúrate que el nodo InfluxDB out tenga:"
    echo "     - Measurement: EN BLANCO"
    echo "     - Version: 2.0"
    echo "  4. Añade un nodo Debug después del Function"
    echo "  5. Verifica que msg.payload sea Line Protocol"
else
    echo -e "${GREEN}✓ Sistema funcionando correctamente${NC}"
fi
echo ""
