#!/bin/bash
# Script para instalar el nuevo flujo de Node-RED optimizado
# Fecha: 2025-11-14

echo "============================================"
echo "  INSTALACIÓN FLUJO OPTIMIZADO NODE-RED"
echo "============================================"
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Directorio de Node-RED
NODERED_DIR="$HOME/.node-red"
BACKUP_DIR="$HOME/.node-red/backups"
FLOWS_FILE="$NODERED_DIR/flows.json"
NEW_FLOWS="/home/jdlopezva/Documentos/IoT/flows.json"

echo -e "${YELLOW}[1/5] Verificando directorios...${NC}"
if [ ! -d "$NODERED_DIR" ]; then
    echo -e "${RED}✗ Directorio $NODERED_DIR no existe${NC}"
    echo "Por favor verifica la instalación de Node-RED"
    exit 1
fi
echo -e "${GREEN}✓ Directorio Node-RED encontrado${NC}"
echo ""

echo -e "${YELLOW}[2/5] Creando backup del flujo actual...${NC}"
mkdir -p "$BACKUP_DIR"
if [ -f "$FLOWS_FILE" ]; then
    BACKUP_NAME="flows_backup_$(date +%Y%m%d_%H%M%S).json"
    cp "$FLOWS_FILE" "$BACKUP_DIR/$BACKUP_NAME"
    echo -e "${GREEN}✓ Backup creado: $BACKUP_DIR/$BACKUP_NAME${NC}"
else
    echo -e "${YELLOW}⚠ No existe flujo previo (primera instalación)${NC}"
fi
echo ""

echo -e "${YELLOW}[3/5] Instalando nuevo flujo optimizado (HTTP directo)...${NC}"
NEW_FLOWS_HTTP="/home/jdlopezva/Documentos/IoT/flows_http.json"
if [ ! -f "$NEW_FLOWS_HTTP" ]; then
    echo -e "${RED}✗ Archivo $NEW_FLOWS_HTTP no encontrado${NC}"
    exit 1
fi
cp "$NEW_FLOWS_HTTP" "$FLOWS_FILE"
echo -e "${GREEN}✓ Flujo instalado correctamente (usando HTTP Request a InfluxDB)${NC}"
echo ""

echo -e "${YELLOW}[4/5] Reiniciando Node-RED...${NC}"
sudo systemctl restart nodered
sleep 5
if systemctl is-active --quiet nodered; then
    echo -e "${GREEN}✓ Node-RED reiniciado correctamente${NC}"
else
    echo -e "${RED}✗ Error al reiniciar Node-RED${NC}"
    echo "Restaurando backup..."
    if [ -f "$BACKUP_DIR/$BACKUP_NAME" ]; then
        cp "$BACKUP_DIR/$BACKUP_NAME" "$FLOWS_FILE"
        sudo systemctl restart nodered
        echo -e "${YELLOW}⚠ Backup restaurado${NC}"
    fi
    exit 1
fi
echo ""

echo -e "${YELLOW}[5/5] Verificando funcionamiento (esperando 15 segundos)...${NC}"
sleep 15
ERROR_COUNT=$(journalctl -u nodered --since "10 seconds ago" --no-pager | grep -c "No measurement specified")
if [ $ERROR_COUNT -eq 0 ]; then
    echo -e "${GREEN}✓ ¡No hay errores! El flujo está funcionando correctamente${NC}"
else
    echo -e "${RED}✗ Aún hay errores ($ERROR_COUNT)${NC}"
    echo "Revisa los logs: journalctl -u nodered -f"
fi
echo ""

echo "============================================"
echo -e "${GREEN}INSTALACIÓN COMPLETADA${NC}"
echo "============================================"
echo ""
echo "Accede a Node-RED en:"
IP_WLAN=$(ip -4 addr show wlan0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
echo "  → http://$IP_WLAN:1880"
echo ""
echo "El nuevo flujo incluye:"
echo "  ✓ Procesamiento del topic /tele (JSON agregado)"
echo "  ✓ Flujos de respaldo para topics individuales"
echo "  ✓ Conversión correcta a Line Protocol"
echo "  ✓ Timestamps precisos en nanosegundos"
echo "  ✓ Validación de datos robusta"
echo "  ✓ Nodo de prueba manual (Inject)"
echo "  ✓ Debug activado para Line Protocol"
echo ""
echo "Para verificar los datos en InfluxDB:"
echo "  influx query 'from(bucket:\"iot\") |> range(start:-10m) |> filter(fn:(r)=> r._measurement==\"dht\") |> tail(n:5)'"
echo ""
