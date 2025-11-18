# 🚀 Flujo Optimizado Node-RED para Sistema IoT

## 📋 Descripción

Este flujo ha sido diseñado específicamente para tu sistema IoT basado en ESP32-S3, eliminando completamente el error **"No measurement specified"** y garantizando el almacenamiento correcto en InfluxDB v2.

## ✨ Características Principales

### 1. **Flujo Principal: Topic `/tele`**
- Procesa mensajes JSON agregados: `{"t":23.0,"h":53.9,"pir":"MOTION"}`
- Convierte automáticamente a **Line Protocol** (formato correcto para InfluxDB v2)
- Incluye timestamps precisos en nanosegundos
- Validación robusta de datos (maneja NaN, strings, etc.)

### 2. **Flujos de Respaldo (Redundancia)**
- Procesa topics individuales por separado:
  - `/dht/temp` → temperatura
  - `/dht/hum` → humedad
  - `/pir/state` → movimiento
- Si `/tele` falla, estos flujos garantizan que no se pierdan datos

### 3. **Monitoreo de Estado**
- Suscripción a `/lwt` (Last Will Testament)
- Muestra estado ONLINE/OFFLINE del ESP32 en tiempo real

### 4. **Herramienta de Prueba**
- Nodo **Inject** manual para enviar datos de prueba
- Útil para validar el flujo sin depender del ESP32

### 5. **Debug Inteligente**
- **Debug RAW**: Datos originales del MQTT (desactivado por defecto)
- **Debug Line Protocol**: Muestra el formato que se envía a InfluxDB (activado)
- Permite verificar que la conversión es correcta

## 📊 Estructura de Datos

### Entrada (MQTT)
```json
{
  "t": 23.0,
  "h": 53.9,
  "pir": "MOTION"
}
```

### Salida (Line Protocol para InfluxDB)
```
dht,device=esp32s3,location=lab temp=23.0 1731563040000000000
dht,device=esp32s3,location=lab hum=53.9 1731563040000000000
pir,device=esp32s3,location=lab motion=1i 1731563040000000000
```

## 🔧 Instalación

### Opción 1: Script Automático (RECOMENDADO)
```bash
cd ~/Documentos/IoT
./install_flows.sh
```

Este script:
- ✅ Hace backup automático de tu flujo actual
- ✅ Instala el nuevo flujo optimizado
- ✅ Reinicia Node-RED
- ✅ Verifica que no haya errores
- ✅ Si algo falla, restaura el backup automáticamente

### Opción 2: Manual
1. Abre Node-RED: http://192.168.1.10:1880
2. Menú → Import → Clipboard
3. Pega el contenido de `flows.json`
4. Click en "Import"
5. Click en "Deploy"

## ✅ Verificación

### 1. Verificar que no hay errores
```bash
# Ver logs en tiempo real
journalctl -u nodered -f

# Contar errores en últimos 5 minutos
journalctl -u nodered --since "5 minutes ago" | grep -c "No measurement specified"
# Debe devolver: 0
```

### 2. Verificar datos en InfluxDB
```bash
# Ver últimas 10 mediciones
influx query 'from(bucket:"iot") 
  |> range(start:-10m) 
  |> filter(fn:(r)=> r._measurement=="dht") 
  |> tail(n:10)'

# Ver eventos de movimiento PIR
influx query 'from(bucket:"iot") 
  |> range(start:-10m) 
  |> filter(fn:(r)=> r._measurement=="pir") 
  |> tail(n:10)'
```

### 3. Verificar en Node-RED UI
1. Abre Node-RED: http://192.168.1.10:1880
2. Click en el ícono 🐛 (Debug) en el panel derecho
3. Deberías ver mensajes como:
   ```
   dht,device=esp32s3,location=lab temp=23.0 1731563040000000000
   ```

## 🎯 Ventajas de este Flujo

| Aspecto | Antes | Ahora |
|---------|-------|-------|
| **Errores** | ❌ "No measurement specified" constante | ✅ Sin errores |
| **Formato** | ❌ Objeto/Array (incompatible) | ✅ Line Protocol (correcto) |
| **Timestamps** | ❌ Sin timestamps o incorrectos | ✅ Nanosegundos precisos |
| **Validación** | ❌ Datos corruptos pasan | ✅ Validación robusta |
| **Redundancia** | ❌ Un solo flujo | ✅ Flujo principal + backups |
| **Debug** | ❌ Sin visibilidad | ✅ Debug en cada etapa |
| **Pruebas** | ❌ Depende del ESP32 | ✅ Inyección manual de datos |

## 🔍 Troubleshooting

### ¿Siguen apareciendo errores?
```bash
# Ver logs detallados
journalctl -u nodered -n 50 --no-pager

# Verificar configuración de InfluxDB
grep -A 10 "influxdb_config" ~/.node-red/flows.json
```

### ¿No aparecen datos en InfluxDB?
1. Verifica en Debug que el Line Protocol se está generando
2. Confirma credenciales de InfluxDB (token, org, bucket)
3. Verifica conectividad: `curl -I http://127.0.0.1:8086/health`

### ¿El ESP32 no se conecta?
```bash
# Ver mensajes MQTT en vivo
mosquitto_sub -h 127.0.0.1 -p 1883 -u esp32user -P 'esp32pass' -t 'home/#' -v
```

## 📈 Siguiente Paso: Grafana

Una vez que los datos se estén guardando correctamente en InfluxDB, puedes crear dashboards en Grafana:

1. Abre Grafana (típicamente en puerto 3000)
2. Añade fuente de datos InfluxDB v2:
   - URL: `http://127.0.0.1:8086`
   - Organization: `smarthome`
   - Token: (tu token)
   - Bucket: `iot`
3. Crea paneles con queries Flux:

```flux
// Temperatura y Humedad
from(bucket:"iot")
  |> range(start:-1h)
  |> filter(fn:(r)=> r._measurement=="dht")
  |> filter(fn:(r)=> r._field=="temp" or r._field=="hum")
  |> filter(fn:(r)=> r.device=="esp32s3")

// Eventos de Movimiento
from(bucket:"iot")
  |> range(start:-1h)
  |> filter(fn:(r)=> r._measurement=="pir")
  |> filter(fn:(r)=> r._field=="motion")
  |> filter(fn:(r)=> r.device=="esp32s3")
```

## 📞 Soporte

Si encuentras algún problema:
1. Revisa los logs: `journalctl -u nodered -f`
2. Verifica el debug en Node-RED UI
3. Ejecuta el script de validación: `./validate_iot_system.sh`

---

**Autor**: GitHub Copilot  
**Fecha**: 14 de noviembre de 2025  
**Versión**: 1.0
