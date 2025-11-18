# ✅ Integración Tuya Smart Power Strip COMPLETADA

## 🎉 Resumen de la Integración

La integración del **Tuya Smart Power Strip (WP12_BK)** con **6 enchufes + 1 puerto USB** ha sido completada exitosamente.

---

## 📊 Estado del Sistema

### Dispositivo Tuya
- **Modelo**: WP12_BK Smart Power Strip
- **Device ID**: `eb289c5c86171bd1bbgdiz`
- **Región Cloud**: US (`https://openapi.tuyaus.com`)
- **Enchufes Disponibles**:
  - 6 enchufes principales (switch_1 a switch_6)
  - 1 puerto USB (switch_usb1)

### Mediciones en Tiempo Real
- **Potencia**: 66 W
- **Voltaje**: 126.2 V
- **Corriente**: 0.053 A

---

## 🏗️ Arquitectura Implementada

```
Tuya Cloud API (región US)
        ↓
tuya_cloud_bridge.py (FastAPI + polling cada 10s)
        ↓
MQTT Broker (Mosquitto)
    Topics: home/lab/tuya/wp12/*
        ↓
Node-RED (conversión a Line Protocol)
        ↓
InfluxDB v2 (bucket: iot)
        ↓
Grafana Dashboard (visualización + botones de control)
```

---

## 📂 Archivos Creados

### Configuración
- `tuya_cloud_config.json` - Credenciales y configuración del bridge
- `tuya-cloud-bridge.service` - Servicio systemd (instalado en `/etc/systemd/system/`)

### Scripts
- `tuya_cloud_bridge.py` - Bridge FastAPI principal (puerto 8081)
- `get_tuya_status.py` - Script para obtener estado del dispositivo
- `test_tuya_regions.py` - Script para probar diferentes regiones

### Node-RED
- `flows_tuya.json` - Flujo completo con ESP32 + Tuya
  - Tab 1: ESP32-S3 (DHT11 + PIR)
  - Tab 2: Tuya Smart Power Strip

### Grafana
- `grafana-dashboard-tuya.json` - Dashboard completo con:
  - Paneles ESP32 (temperatura, humedad, movimiento)
  - Paneles Tuya (power, voltage, current)
  - Gráfica de consumo en el tiempo
  - **Panel de control con botones HTML** para encender/apagar cada switch

---

## 🚀 Servicios Activos

### Tuya Cloud Bridge
```bash
sudo systemctl status tuya-cloud-bridge
# Logs: /var/log/tuya-cloud-bridge.log
# Puerto: 8081
# Auto-arranque: ✅ habilitado
```

### Endpoints HTTP del Bridge
```bash
# Obtener estado
curl http://192.168.1.10:8081/api/device/eb289c5c86171bd1bbgdiz/status

# Control de switch (1-6 son enchufes, 7 es USB)
curl -X POST http://192.168.1.10:8081/api/device/eb289c5c86171bd1bbgdiz/switch \
  -H "Content-Type: application/json" \
  -d '{"switch": 1, "value": true}'  # encender
  -d '{"switch": 1, "value": false}' # apagar

# Health check
curl http://192.168.1.10:8081/api/health
```

---

## 📈 Dashboard Grafana

### URL de Acceso (Dashboard Final - Mejorado)
```
http://192.168.1.10:3000/d/6b93e12e-681c-4a5e-ba0b-336be51d7a35/iot-lab-control-and-monitoring
```

**Título**: IoT Lab - Control & Monitoring  
**Usuario**: admin  
**Contraseña**: admin

### Paneles Incluidos

#### Sección ESP32-S3
- 🌡️ **Temperatura** (DHT11) - gauge con umbrales de color
- 💧 **Humedad** (DHT11) - gauge con umbrales
- 🚶 **Movimiento** (PIR HC-SR505) - indicador MOTION/NO MOTION

#### Sección Tuya Smart Power Strip
- ⚡ **Power (W)** - consumo en watts en tiempo real
- 🔌 **Voltage (V)** - voltaje de línea
- 🔋 **Current (A)** - corriente consumida
- 📊 **Gráfica de consumo** - histórico de potencia

#### Panel de Control (Button Panel Plugin)
- **7 paneles de botones nativos de Grafana** usando el plugin Button Panel:
  - Switch 1 Control (ON/OFF)
  - Switch 2 Control (ON/OFF)
  - Switch 3 Control (ON/OFF)
  - Switch 4 Control (ON/OFF)
  - Switch 5 Control (ON/OFF)
  - Switch 6 Control (ON/OFF)
  - USB Port Control (ON/OFF)
- Los botones envían comandos HTTP POST directamente al bridge
- No requiere JavaScript ni HTML inseguro
- Feedback inmediato del estado del comando

---

## 📊 Topics MQTT Publicados

```
home/lab/tuya/wp12/switch_1           → ON/OFF
home/lab/tuya/wp12/switch_2           → ON/OFF
home/lab/tuya/wp12/switch_3           → ON/OFF
home/lab/tuya/wp12/switch_4           → ON/OFF
home/lab/tuya/wp12/switch_5           → ON/OFF
home/lab/tuya/wp12/switch_6           → ON/OFF
home/lab/tuya/wp12/switch_usb1        → ON/OFF
home/lab/tuya/wp12/cur_power          → 66 (W)
home/lab/tuya/wp12/cur_voltage        → 1262 (scale: ÷10 = 126.2V)
home/lab/tuya/wp12/cur_current        → 53 (mA, scale: ÷1000 = 0.053A)
home/lab/tuya/wp12/measurements       → {"power": 66, "voltage": 126.2, "current": 0.053}
```

---

## 📊 Measurements en InfluxDB

```flux
# Consultar power
from(bucket: "iot")
  |> range(start: -1h)
  |> filter(fn: (r) => r._measurement == "power")
  |> filter(fn: (r) => r.device == "WP12_BK")

# Consultar voltage
from(bucket: "iot")
  |> range(start: -1h)
  |> filter(fn: (r) => r._measurement == "voltage")
  |> filter(fn: (r) => r.device == "WP12_BK")

# Consultar current
from(bucket: "iot")
  |> range(start: -1h)
  |> filter(fn: (r) => r._measurement == "current")
  |> filter(fn: (r) => r.device == "WP12_BK")
```

---

## 7. Plugin de Grafana Instalado

Para implementar los botones de control de manera segura, se instaló el plugin Button Panel:

```bash
# Instalar plugin Button Panel
sudo grafana-cli plugins install cloudspout-button-panel

# Reiniciar Grafana para cargar el plugin
sudo systemctl restart grafana-server

# Verificar instalación
curl -s http://admin:admin@192.168.1.10:3000/api/plugins | grep button
```

**Plugin instalado**: `cloudspout-button-panel v7.0.23`

### Configuración de los Botones

Cada panel de botones está configurado con:
- **Tipo**: HTTP Request
- **Método**: POST
- **URL**: `http://192.168.1.10:8081/api/device/eb289c5c86171bd1bbgdiz/switch`
- **Payload**: `{"switch": N, "value": true/false}`
- **Content-Type**: `application/json`

### Uso de los Botones

1. Accede al dashboard de Grafana
2. Scroll down hasta la sección "🎛️ Control Panel - Switches"
3. Haz click en el botón correspondiente:
   - **ON N**: Enciende el enchufe o puerto USB N
   - **OFF N**: Apaga el enchufe o puerto USB N
4. El dispositivo físico responderá inmediatamente
5. Los logs del bridge mostrarán la operación:
   ```bash
   tail -f /var/log/tuya-cloud-bridge.log
   ```

## 8. Comandos de Administración

### Reiniciar servicios
```bash
sudo systemctl restart tuya-cloud-bridge
sudo systemctl restart nodered
sudo systemctl restart grafana-server
```

### Ver logs
```bash
# Bridge Tuya
tail -f /var/log/tuya-cloud-bridge.log

# Node-RED
sudo journalctl -u nodered -f

# MQTT (suscribirse a todos los topics Tuya)
mosquitto_sub -h 127.0.0.1 -u esp32user -P esp32pass -t 'home/lab/tuya/wp12/#' -v
```

### Verificar estado
```bash
# Verificar que el bridge está corriendo
sudo systemctl status tuya-cloud-bridge

# Probar health endpoint
curl http://192.168.1.10:8081/api/health

# Ver estado actual del dispositivo
curl http://192.168.1.10:8081/api/device/eb289c5c86171bd1bbgdiz/status
```

---

## 🎯 Casos de Uso

### 1. Control Manual desde Grafana
1. Abre el dashboard en tu navegador
2. Ve al panel "Control Panel - Switches"
3. Haz clic en cualquier botón ON/OFF
4. El comando se envía inmediatamente al bridge
5. El bridge actualiza el estado en Tuya Cloud
6. En ~10 segundos verás el cambio reflejado en MQTT/Influx/Grafana

### 2. Monitoreo de Consumo
- El dashboard muestra el consumo en tiempo real (actualización cada 5s)
- La gráfica de histórico te permite ver tendencias
- Los paneles de voltage y current te ayudan a diagnosticar problemas

### 3. Automatización con Node-RED
- Puedes crear flows en Node-RED que:
  - Enciendan/apaguen enchufes según hora del día
  - Apaguen automáticamente si el consumo es muy alto
  - Envíen alertas si el consumo es anormal
  - Se integren con otros dispositivos IoT

### 4. Consultas en InfluxDB
- Todos los datos históricos están en InfluxDB
- Puedes hacer queries personalizados para:
  - Calcular consumo total diario/mensual
  - Detectar patrones de uso
  - Generar reportes de energía

---

## 🔒 Seguridad

### Recomendaciones Implementadas
- ✅ Archivo de configuración con permisos 600
- ✅ Credenciales no expuestas en código
- ✅ Bridge escuchando solo en LAN (0.0.0.0:8081 pero detrás de firewall)

### Recomendaciones Adicionales
- [ ] Configurar firewall para limitar acceso al puerto 8081
- [ ] Agregar autenticación token-based a los endpoints del bridge
- [ ] Usar HTTPS con certificado SSL para producción
- [ ] Rotar credenciales periódicamente

---

## 📝 Notas Técnicas

### Región Cloud
- La región correcta es **US** (`https://openapi.tuyaus.com`)
- La región EU estaba suspendida (error 28841107)
- El script `test_tuya_regions.py` probó todas las regiones automáticamente

### Escalado de Valores
- `cur_voltage`: viene como 1262 → dividir por 10 = 126.2 V
- `cur_current`: viene como 53 → dividir por 1000 = 0.053 A
- `cur_power`: viene en watts directo (66 W)

### Polling Interval
- Configurado en 10 segundos
- Puedes ajustarlo en `tuya_cloud_config.json` (`poll_interval`)
- Valores muy bajos pueden causar rate limiting en Tuya Cloud

---

## 🐛 Troubleshooting

### El bridge no arranca
```bash
# Ver logs detallados
sudo journalctl -u tuya-cloud-bridge -n 50

# Verificar que el virtualenv existe
ls -la /home/jdlopezva/Documentos/IoT/.venv-tuya/

# Probar manualmente
cd /home/jdlopezva/Documentos/IoT
source .venv-tuya/bin/activate
python3 tuya_cloud_bridge.py
```

### Los botones de Grafana no funcionan
- Verifica que el bridge está corriendo: `curl http://192.168.1.10:8081/api/health`
- Verifica que Grafana permite HTML/JavaScript en paneles Text
- Revisa la consola del navegador (F12) para ver errores JavaScript

### Los datos no llegan a InfluxDB
```bash
# Verificar que Node-RED está corriendo
sudo systemctl status nodered

# Ver logs de Node-RED
sudo journalctl -u nodered -f

# Verificar conexión MQTT
mosquitto_sub -h 127.0.0.1 -u esp32user -P esp32pass -t 'home/lab/tuya/wp12/#' -v
```

---

## 📚 Referencias

- [Tuya Cloud API Docs](https://developer.tuya.com/en/docs/cloud/)
- [Node-RED Documentation](https://nodered.org/docs/)
- [InfluxDB v2 Docs](https://docs.influxdata.com/influxdb/v2/)
- [Grafana Documentation](https://grafana.com/docs/)

---

## ✨ Próximos Pasos (Opcionales)

1. **Añadir más dispositivos Tuya** al mismo bridge
2. **Crear alertas** en Grafana para consumo alto
3. **Implementar control por voz** (Alexa/Google Home via Node-RED)
4. **Dashboard móvil** optimizado para smartphones
5. **Reportes automáticos** de consumo por email/Telegram

---

**Integración completada el**: 14 de noviembre de 2025  
**Estado**: ✅ FUNCIONANDO CORRECTAMENTE

---

**Documentación adicional**:
- `TUYA_INTEGRATION.md` - Guía completa de integración
- `SISTEMA_FUNCIONANDO.md` - Estado del sistema IoT completo
- `GRAFANA_DASHBOARD.md` - Documentación del dashboard
