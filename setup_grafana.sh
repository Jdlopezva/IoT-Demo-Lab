#!/bin/bash
# Script para configurar Grafana con dashboard IoT ESP32
# Fecha: 2025-11-14

echo "============================================"
echo "  CONFIGURACIÓN GRAFANA - DASHBOARD IoT"
echo "============================================"
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Variables
GRAFANA_URL="http://127.0.0.1:3000"
ADMIN_USER="admin"
ADMIN_PASS="admin"
DASHBOARD_FILE="/home/jdlopezva/Documentos/IoT/grafana-dashboard.json"

echo -e "${YELLOW}[1/5] Verificando Grafana...${NC}"
if ! systemctl is-active --quiet grafana-server; then
    echo -e "${RED}✗ Grafana no está corriendo${NC}"
    echo "Iniciando Grafana..."
    sudo systemctl start grafana-server
    sleep 10
fi
echo -e "${GREEN}✓ Grafana está corriendo${NC}"
echo ""

echo -e "${YELLOW}[2/5] Esperando a que Grafana esté listo...${NC}"
for i in {1..30}; do
    if curl -s "$GRAFANA_URL/api/health" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Grafana está listo${NC}"
        break
    fi
    echo -n "."
    sleep 1
done
echo ""

echo -e "${YELLOW}[3/5] Verificando datasource InfluxDB...${NC}"
DATASOURCE_CHECK=$(curl -s -u "$ADMIN_USER:$ADMIN_PASS" "$GRAFANA_URL/api/datasources/name/InfluxDB-IoT" 2>/dev/null)
if echo "$DATASOURCE_CHECK" | grep -q "id"; then
    echo -e "${GREEN}✓ Datasource InfluxDB-IoT configurado${NC}"
    DATASOURCE_UID=$(echo "$DATASOURCE_CHECK" | grep -o '"uid":"[^"]*"' | cut -d'"' -f4)
    echo -e "  UID: $DATASOURCE_UID"
else
    echo -e "${YELLOW}⚠ Datasource no encontrado, verificando archivo de provisioning...${NC}"
    if [ -f "/etc/grafana/provisioning/datasources/grafana-datasource.yml" ]; then
        echo -e "${GREEN}✓ Archivo de provisioning existe${NC}"
        sudo systemctl restart grafana-server
        sleep 10
    else
        echo -e "${RED}✗ Error: No se pudo configurar el datasource${NC}"
        exit 1
    fi
fi
echo ""

echo -e "${YELLOW}[4/5] Obteniendo UID del datasource...${NC}"
sleep 3
DATASOURCE_CHECK=$(curl -s -u "$ADMIN_USER:$ADMIN_PASS" "$GRAFANA_URL/api/datasources/name/InfluxDB-IoT" 2>/dev/null)
if echo "$DATASOURCE_CHECK" | grep -q "id"; then
    DATASOURCE_UID=$(echo "$DATASOURCE_CHECK" | grep -o '"uid":"[^"]*"' | cut -d'"' -f4)
    echo -e "${GREEN}✓ Datasource UID: $DATASOURCE_UID${NC}"
    
    # Actualizar el dashboard JSON con el UID correcto
    if [ -f "$DASHBOARD_FILE" ]; then
        sed -i "s/\"uid\": \"influxdb-iot\"/\"uid\": \"$DATASOURCE_UID\"/g" "$DASHBOARD_FILE"
        echo -e "${GREEN}✓ Dashboard actualizado con UID correcto${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Usando UID por defecto${NC}"
fi
echo ""

echo -e "${YELLOW}[5/5] Importando dashboard...${NC}"
if [ ! -f "$DASHBOARD_FILE" ]; then
    echo -e "${RED}✗ Archivo $DASHBOARD_FILE no encontrado${NC}"
    exit 1
fi

RESPONSE=$(curl -s -X POST -u "$ADMIN_USER:$ADMIN_PASS" \
    -H "Content-Type: application/json" \
    -d @"$DASHBOARD_FILE" \
    "$GRAFANA_URL/api/dashboards/db")

if echo "$RESPONSE" | grep -q "success"; then
    DASHBOARD_UID=$(echo "$RESPONSE" | grep -o '"uid":"[^"]*"' | cut -d'"' -f4)
    echo -e "${GREEN}✓ Dashboard importado exitosamente${NC}"
    echo -e "  UID: $DASHBOARD_UID"
else
    echo -e "${RED}✗ Error al importar dashboard${NC}"
    echo "Respuesta: $RESPONSE"
fi
echo ""

# Obtener IPs
IP_WLAN=$(ip -4 addr show wlan0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
IP_ETH=$(ip -4 addr show eth0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')

echo "============================================"
echo -e "${GREEN}CONFIGURACIÓN COMPLETADA${NC}"
echo "============================================"
echo ""
echo -e "${BLUE}📊 Accede a Grafana:${NC}"
if [ ! -z "$IP_WLAN" ]; then
    echo -e "  → http://$IP_WLAN:3000"
fi
if [ ! -z "$IP_ETH" ]; then
    echo -e "  → http://$IP_ETH:3000"
fi
echo ""
echo -e "${BLUE}🔐 Credenciales por defecto:${NC}"
echo "  Usuario: admin"
echo "  Contraseña: admin"
echo "  (Te pedirá cambiarla en el primer login)"
echo ""
echo -e "${BLUE}📈 Dashboard:${NC}"
echo "  Nombre: IoT ESP32-S3 Dashboard"
echo "  Refresh: Cada 5 segundos"
echo "  Paneles incluidos:"
echo "    ✓ Gráfica de Temperatura (línea)"
echo "    ✓ Gráfica de Humedad (línea)"
echo "    ✓ Valores actuales (stats)"
echo "    ✓ Gauges de temperatura y humedad"
echo "    ✓ Detección de movimiento PIR (barras)"
echo "    ✓ Estado PIR actual"
echo "    ✓ Tabla de últimas 20 lecturas"
echo ""
echo -e "${YELLOW}💡 Tip:${NC} El dashboard se actualiza automáticamente cada 5 segundos"
echo ""
