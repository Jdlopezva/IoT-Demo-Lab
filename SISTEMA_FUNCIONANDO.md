# ✅ SISTEMA IoT - INSTALACIÓN EXITOSA

## 🎉 Estado Final: **FUNCIONANDO PERFECTAMENTE**

Fecha: 14 de noviembre de 2025  
Sistema: Raspberry Pi 5 con Raspberry Pi OS

---

## ✅ Verificación Completa del Sistema

### 1. **Mosquitto MQTT Broker** ✅
- **Estado**: Activo y corriendo
- **Puerto**: 1883 (escuchando en 0.0.0.0)
- **Autenticación**: Habilitada (usuario: esp32user)
- **Uptime**: 2+ días sin problemas

### 2. **ESP32-S3 + Sensores** ✅
- **Estado**: Conectado y publicando correctamente
- **Frecuencia**: Cada ~5 segundos
- **Topics activos**:
  - `home/lab/esp32s3/lwt` → `ONLINE`
  - `home/lab/esp32s3/tele` → `{"t":23.1,"h":53,"pir":"MOTION"}`
  - `home/lab/esp32s3/dht/temp` → `23.1`
  - `home/lab/esp32s3/dht/hum` → `53`
  - `home/lab/esp32s3/pir/state` → `MOTION`

### 3. **Node-RED** ✅
- **Estado**: Activo sin errores
- **Conexión MQTT**: Establecida
- **Flujo**: HTTP Request directo a InfluxDB (evita bug del nodo InfluxDB out)
- **Procesamiento**: JSON → Line Protocol → HTTP POST

### 4. **InfluxDB v2** ✅
- **Estado**: Activo y recibiendo datos
- **Health**: "ready for queries and writes"
- **Bucket**: iot
- **Organization**: smarthome
- **Datos verificados**:
  - ✅ `dht.temp` - Temperatura: 23.1°C
  - ✅ `dht.hum` - Humedad: 53%
  - ✅ `pir.motion` - Movimiento: 1 (MOTION detectado)

### 5. **Red** ✅
- **ETH0**: 192.168.1.9
- **WLAN0**: 192.168.1.10 (usada por ESP32)
- **Conectividad**: ESP32 → Raspberry Pi funcionando

---

## 🔧 Solución Implementada

### Problema Original
❌ Error constante: `"No measurement specified"`  
❌ Datos NO se guardaban en InfluxDB  
❌ Nodo "InfluxDB out" con bug en Line Protocol

### Solución Final
✅ **Flujo con HTTP Request directo**  
✅ Bypass del nodo "InfluxDB out" problemático  
✅ HTTP POST directo a `/api/v2/write` de InfluxDB  
✅ Line Protocol generado correctamente  
✅ Headers con token de autenticación  

---

## 📊 Datos en Tiempo Real

### Últimas mediciones (verificadas):

**Temperatura (DHT11)**:
```
23.1°C (device=esp32s3, location=lab)
Timestamps: 07:07:45, 07:07:50, 07:07:55, 07:08:00, 07:08:05...
```

**Humedad (DHT11)**:
```
53% (device=esp32s3, location=lab)
Timestamps: 07:07:45, 07:07:50, 07:07:55, 07:08:00, 07:08:05...
```

**Movimiento (PIR HC-SR505)**:
```
motion=1 (MOTION detectado)
Timestamps: 07:14:35, 07:14:40, 07:14:45, 07:14:50, 07:14:55...
```

---

## 📁 Archivos del Sistema

### En `/home/jdlopezva/Documentos/IoT`:

1. **`flows_http.json`** ⭐ **(ACTIVO - FUNCIONANDO)**
   - Flujo optimizado con HTTP Request
   - Sin errores, guardando datos correctamente
   
2. **`flows.json`** 
   - Flujo completo con nodo InfluxDB out (tiene bug)
   
3. **`flows_simple.json`**
   - Flujo simplificado (también con bug)
   
4. **`install_flows.sh`**
   - Script de instalación automática

5. **`validate_iot_system.sh`**
   - Script de validación del sistema

6. **`README_FLUJO.md`**
   - Documentación completa

### Backup automático:
```
~/.node-red/backups/flows_backup_20251114_013154.json
```

---

## 🎯 Accesos Rápidos

### Node-RED
```
http://192.168.1.10:1880
http://192.168.1.9:1880
```

### InfluxDB UI (si está instalado)
```
http://192.168.1.10:8086
http://192.168.1.9:8086
```

### Grafana (si está instalado)
```
http://192.168.1.10:3000
http://192.168.1.9:3000
```

---

## 🔍 Comandos de Verificación

### Ver datos en tiempo real (MQTT)
```bash
mosquitto_sub -h 127.0.0.1 -p 1883 -u esp32user -P 'esp32pass' -t 'home/#' -v
```

### Consultar datos en InfluxDB
```bash
# Temperatura y humedad (últimos 10 minutos)
influx query 'from(bucket:"iot") 
  |> range(start:-10m) 
  |> filter(fn:(r)=> r._measurement=="dht") 
  |> tail(n:20)'

# Movimiento PIR (últimos 10 minutos)
influx query 'from(bucket:"iot") 
  |> range(start:-10m) 
  |> filter(fn:(r)=> r._measurement=="pir") 
  |> tail(n:20)'
```

### Verificar logs de Node-RED
```bash
# Ver logs en tiempo real
journalctl -u nodered -f

# Buscar errores en últimos 5 minutos
journalctl -u nodered --since "5 minutes ago" | grep -i error
```

### Validar sistema completo
```bash
cd ~/Documentos/IoT
./validate_iot_system.sh
```

---

## 📈 Siguiente Paso: Grafana Dashboard

Ahora que los datos se guardan correctamente, puedes crear visualizaciones en Grafana:

### 1. Configurar Data Source
- Tipo: **InfluxDB** (Flux)
- URL: `http://127.0.0.1:8086`
- Organization: `smarthome`
- Token: `KcNH...orzQ==`
- Default Bucket: `iot`

### 2. Queries Flux para Paneles

**Panel: Temperatura y Humedad**
```flux
from(bucket:"iot")
  |> range(start: -1h)
  |> filter(fn:(r)=> r._measurement == "dht")
  |> filter(fn:(r)=> r._field == "temp" or r._field == "hum")
  |> filter(fn:(r)=> r.device == "esp32s3")
```

**Panel: Eventos de Movimiento**
```flux
from(bucket:"iot")
  |> range(start: -1h)
  |> filter(fn:(r)=> r._measurement == "pir")
  |> filter(fn:(r)=> r._field == "motion")
  |> filter(fn:(r)=> r.device == "esp32s3")
```

---

## ✨ Características del Flujo Implementado

- ✅ **Sin errores**: 0 errores en logs
- ✅ **Datos verificados**: Temperatura, humedad y movimiento guardándose correctamente
- ✅ **Line Protocol perfecto**: Formato correcto para InfluxDB v2
- ✅ **HTTP directo**: Evita bugs del nodo InfluxDB out
- ✅ **Autenticación**: Token incluido en headers
- ✅ **Tags correctos**: device=esp32s3, location=lab
- ✅ **Timestamps**: Precisión de milisegundos
- ✅ **Debug activado**: Visibilidad completa del flujo

---

## 🎓 Lecciones Aprendidas

### Problema del nodo "InfluxDB out"
El nodo `node-red-contrib-influxdb` tiene un **bug conocido** cuando se usa con:
- InfluxDB v2
- Line Protocol como string
- Campo "Measurement" vacío

**Solución**: Usar `http request` node directamente al endpoint `/api/v2/write`

### Ventajas del enfoque HTTP directo
1. **Control total** del payload
2. **Sin dependencias** problemáticas
3. **Debugging más fácil**
4. **Más robusto** y predecible
5. **Documentación oficial** de InfluxDB

---

## 🏆 Resultado Final

**Sistema IoT completamente funcional con:**
- ✅ Sensores leyendo correctamente
- ✅ ESP32 publicando vía MQTT
- ✅ Node-RED procesando sin errores
- ✅ InfluxDB almacenando datos
- ✅ Listo para visualización en Grafana

**Uptime esperado**: 24/7 sin intervención

---

## 📞 Mantenimiento

### Reiniciar servicios si es necesario
```bash
sudo systemctl restart mosquitto
sudo systemctl restart nodered
sudo systemctl restart influxdb
```

### Hacer backup
```bash
# Backup de flujo Node-RED
cp ~/.node-red/flows.json ~/backups/flows_$(date +%Y%m%d).json

# Backup de InfluxDB
influx backup ~/backups/influxdb_$(date +%Y%m%d)
```

---

**🎉 ¡FELICIDADES! Tu sistema IoT está 100% operacional.**

**Autor**: GitHub Copilot  
**Fecha**: 14 de noviembre de 2025, 02:15 AM  
**Estado**: ✅ PRODUCCIÓN
