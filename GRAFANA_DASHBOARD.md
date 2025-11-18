# 📊 Grafana Dashboard - Sistema IoT ESP32-S3

## 🎉 Dashboard Instalado y Funcionando

**Fecha de instalación**: 14 de noviembre de 2025  
**Estado**: ✅ Operacional

---

## 🌐 Acceso a Grafana

### URLs de Acceso:
```
http://192.168.1.10:3000  (WLAN)
http://192.168.1.9:3000   (ETH)
```

### Credenciales Iniciales:
- **Usuario**: `admin`
- **Contraseña**: `admin`

⚠️ **Importante**: En el primer login, Grafana te pedirá cambiar la contraseña por seguridad.

---

## 📈 Dashboard "IoT ESP32-S3"

### Características Generales:
- **Nombre**: IoT ESP32-S3 Dashboard
- **Actualización**: Automática cada 5 segundos
- **Período por defecto**: Última 1 hora
- **Tema**: Dark (oscuro)
- **Opciones de refresh**: 5s, 10s, 30s, 1m, 5m, 15m, 30m, 1h

---

## 🎨 Paneles Incluidos

### 1. 🌡️ **Temperatura (DHT11)** - Gráfica de Línea
- **Ubicación**: Superior izquierda
- **Tipo**: Time series con línea suave
- **Rango**: 0-50°C
- **Características**:
  - Interpolación suave
  - Relleno gradiente
  - Puntos automáticos
  - Color adaptativo

### 2. 💧 **Humedad (DHT11)** - Gráfica de Línea
- **Ubicación**: Superior derecha
- **Tipo**: Time series con línea suave
- **Rango**: 0-100%
- **Características**:
  - Interpolación suave
  - Relleno gradiente
  - Unidad: % humedad

### 3. 🌡️ **Temperatura Actual** - Stat Panel
- **Ubicación**: Centro izquierda
- **Tipo**: Valor grande con fondo de color
- **Umbrales**:
  - `< 20°C` → Azul
  - `20-25°C` → Verde
  - `25-30°C` → Amarillo
  - `> 30°C` → Rojo
- **Características**:
  - Gráfica de área pequeña
  - Último valor no nulo

### 4. 💧 **Humedad Actual** - Stat Panel
- **Ubicación**: Centro
- **Tipo**: Valor grande con fondo de color
- **Umbrales**:
  - `< 30%` → Rojo (muy seco)
  - `30-40%` → Amarillo (seco)
  - `40-70%` → Verde (ideal)
  - `> 70%` → Azul (húmedo)
- **Características**:
  - Gráfica de área pequeña
  - Último valor no nulo

### 5. 👁️ **Detección de Movimiento (PIR)** - Barras
- **Ubicación**: Centro derecha
- **Tipo**: Time series con barras
- **Valores**:
  - `0` = CLEAR (verde)
  - `1` = MOTION (rojo)
- **Características**:
  - Barras verticales
  - Interpolación por pasos
  - 80% opacidad

### 6. 🌡️ **Gauge Temperatura** - Indicador Circular
- **Ubicación**: Inferior izquierda
- **Tipo**: Gauge (semicírculo)
- **Rango**: 0-50°C
- **Umbrales visuales**:
  - `0-15°C` → Azul
  - `15-25°C` → Verde
  - `25-30°C` → Amarillo
  - `30-35°C` → Naranja
  - `> 35°C` → Rojo

### 7. 💧 **Gauge Humedad** - Indicador Circular
- **Ubicación**: Inferior centro
- **Tipo**: Gauge (semicírculo)
- **Rango**: 0-100%
- **Umbrales visuales**:
  - `0-20%` → Rojo
  - `20-40%` → Amarillo
  - `40-70%` → Verde
  - `70-80%` → Azul
  - `> 80%` → Púrpura

### 8. 👁️ **Estado PIR** - Estado Grande
- **Ubicación**: Inferior derecha
- **Tipo**: Stat con texto grande
- **Valores**:
  - `0` → ✅ CLEAR (fondo verde)
  - `1` → 🚨 MOTION (fondo rojo)
- **Actualización**: Último minuto

### 9. 📊 **Últimas Lecturas** - Tabla
- **Ubicación**: Parte inferior (ancho completo)
- **Tipo**: Tabla ordenada por tiempo
- **Contenido**:
  - Timestamp
  - Temperatura
  - Humedad
  - Estado de movimiento
  - Device y Location
- **Cantidad**: Últimas 20 lecturas
- **Ordenamiento**: Por tiempo descendente (más reciente primero)

---

## 🔍 Queries Flux Utilizadas

### Temperatura y Humedad (Time Series)
```flux
from(bucket: "iot")
  |> range(start: v.timeRangeStart, stop: v.timeRangeStop)
  |> filter(fn: (r) => r["_measurement"] == "dht")
  |> filter(fn: (r) => r["_field"] == "temp")  // o "hum"
  |> filter(fn: (r) => r["device"] == "esp32s3")
  |> filter(fn: (r) => r["location"] == "lab")
  |> aggregateWindow(every: v.windowPeriod, fn: mean, createEmpty: false)
  |> yield(name: "mean")
```

### Valores Actuales (Stats y Gauges)
```flux
from(bucket: "iot")
  |> range(start: -5m)
  |> filter(fn: (r) => r["_measurement"] == "dht")
  |> filter(fn: (r) => r["_field"] == "temp")  // o "hum"
  |> filter(fn: (r) => r["device"] == "esp32s3")
  |> last()
```

### Movimiento PIR
```flux
from(bucket: "iot")
  |> range(start: v.timeRangeStart, stop: v.timeRangeStop)
  |> filter(fn: (r) => r["_measurement"] == "pir")
  |> filter(fn: (r) => r["_field"] == "motion")
  |> filter(fn: (r) => r["device"] == "esp32s3")
  |> filter(fn: (r) => r["location"] == "lab")
```

### Tabla de Lecturas
```flux
from(bucket: "iot")
  |> range(start: -1h)
  |> filter(fn: (r) => r["device"] == "esp32s3")
  |> pivot(rowKey:["_time"], columnKey: ["_field"], valueColumn: "_value")
  |> sort(columns: ["_time"], desc: true)
  |> limit(n: 20)
```

---

## ⚙️ Configuración del Data Source

### InfluxDB v2 (Flux)
```yaml
Nombre: InfluxDB-IoT
Tipo: InfluxDB
Query Language: Flux
URL: http://127.0.0.1:8086
Organization: smarthome
Default Bucket: iot
Token: KcNH...orzQ==
```

**Ubicación del archivo**: `/etc/grafana/provisioning/datasources/grafana-datasource.yml`

---

## 🎨 Personalización del Dashboard

### Cambiar Rangos de Tiempo
1. Click en el selector de tiempo (superior derecha)
2. Opciones disponibles:
   - Últimos 5 minutos
   - Últimos 15 minutos
   - Última hora
   - Últimas 6 horas
   - Últimas 24 horas
   - Últimos 7 días
   - Personalizado

### Ajustar Actualización Automática
1. Click en el botón de refresh (junto al selector de tiempo)
2. Opciones: 5s, 10s, 30s, 1m, 5m, 15m, 30m, 1h, off

### Editar Paneles
1. Hover sobre el panel
2. Click en el ícono `⋮` (tres puntos)
3. Seleccionar "Edit"
4. Modificar:
   - Query Flux
   - Visualización
   - Umbrales
   - Colores
   - Unidades

### Añadir Nuevos Paneles
1. Click en el ícono `➕` (superior derecha)
2. Seleccionar "Add panel"
3. Configurar query y visualización
4. Click en "Apply"

---

## 🔧 Troubleshooting

### Dashboard no muestra datos

**1. Verificar InfluxDB**
```bash
influx query 'from(bucket:"iot") |> range(start:-10m) |> tail(n:10)'
```

**2. Verificar Data Source en Grafana**
- Ir a Configuration → Data Sources
- Click en "InfluxDB-IoT"
- Click en "Save & Test"
- Debe decir: "datasource is working"

**3. Verificar Query en el Panel**
- Editar el panel
- Ver la pestaña "Query"
- Click en "Run queries"
- Verificar que devuelva datos

### Error "Bad Gateway" o Grafana no responde
```bash
# Reiniciar Grafana
sudo systemctl restart grafana-server

# Ver logs
sudo journalctl -u grafana-server -f
```

### Cambiar contraseña de admin
```bash
# Resetear a "admin"
sudo grafana-cli admin reset-admin-password admin

# O crear nuevo admin
sudo grafana-cli admin reset-admin-password TuNuevaPassword
```

---

## 📱 Acceso Remoto

### Desde la misma red Wi-Fi:
```
http://192.168.1.10:3000
```

### Desde navegador móvil:
1. Conecta tu teléfono a la misma Wi-Fi
2. Abre el navegador
3. Visita: `http://192.168.1.10:3000`
4. El dashboard es responsive

---

## 🎯 Mejoras Futuras

### Alertas
Puedes configurar alertas para:
- Temperatura > 30°C
- Humedad < 30% o > 80%
- Sin datos recibidos en X minutos
- Movimiento detectado fuera de horario

### Dashboards Adicionales
- Dashboard histórico (7 días, 30 días)
- Dashboard comparativo (día vs noche)
- Dashboard de eventos PIR

### Variables
- Selector de dispositivo (cuando tengas más ESP32)
- Selector de ubicación
- Selector de rango de fechas

---

## 📂 Archivos del Sistema

### Configuración Grafana:
```
/etc/grafana/grafana.ini                           # Configuración principal
/etc/grafana/provisioning/datasources/             # Data sources
/var/lib/grafana/grafana.db                        # Base de datos SQLite
/var/log/grafana/                                  # Logs
```

### Archivos del proyecto:
```
~/Documentos/IoT/grafana-datasource.yml           # Config datasource
~/Documentos/IoT/grafana-dashboard.json           # Dashboard JSON
~/Documentos/IoT/setup_grafana.sh                 # Script de instalación
```

---

## 🔄 Backup y Restauración

### Exportar Dashboard
1. Abrir el dashboard
2. Click en el ícono ⚙️ (Settings)
3. Seleccionar "JSON Model"
4. Copiar el JSON
5. Guardar en archivo

### Importar Dashboard
1. Click en `➕` → "Import"
2. Pegar JSON o subir archivo
3. Seleccionar datasource
4. Click en "Import"

### Backup de Grafana completo
```bash
# Detener Grafana
sudo systemctl stop grafana-server

# Backup de la base de datos
sudo cp /var/lib/grafana/grafana.db ~/backups/grafana_$(date +%Y%m%d).db

# Backup de configuración
sudo tar -czf ~/backups/grafana_config_$(date +%Y%m%d).tar.gz /etc/grafana/

# Reiniciar Grafana
sudo systemctl start grafana-server
```

---

## 📊 Métricas del Sistema

### Rendimiento Esperado:
- **Latencia de visualización**: < 1 segundo
- **Uso de CPU**: < 5% (Grafana)
- **Uso de RAM**: ~150-200 MB (Grafana)
- **Actualización de datos**: Cada 5 segundos

### Verificar rendimiento:
```bash
# CPU y RAM de Grafana
ps aux | grep grafana

# Estado del servicio
systemctl status grafana-server
```

---

## 🎓 Recursos Adicionales

### Documentación Oficial:
- Grafana: https://grafana.com/docs/grafana/latest/
- InfluxDB Flux: https://docs.influxdata.com/flux/
- Paneles: https://grafana.com/docs/grafana/latest/panels/

### Plugins Recomendados:
- Clock Panel (reloj en el dashboard)
- Stat Panel (ya incluido)
- Gauge Panel (ya incluido)

---

## ✅ Checklist de Verificación

- [x] Grafana instalado y corriendo
- [x] Data Source InfluxDB configurado
- [x] Dashboard importado correctamente
- [x] Todos los paneles mostrando datos
- [x] Actualización automática funcionando
- [x] Acceso web disponible

---

## 🎉 ¡Dashboard Listo!

Tu sistema IoT ahora tiene visualización en tiempo real:
- ✅ 9 paneles informativos
- ✅ Actualización cada 5 segundos
- ✅ Datos históricos disponibles
- ✅ Interfaz responsive
- ✅ Accesible desde cualquier dispositivo en la red

**¡Disfruta de tu dashboard IoT profesional!** 🚀

---

**Autor**: GitHub Copilot  
**Fecha**: 14 de noviembre de 2025, 02:50 AM  
**Versión**: 1.0  
**Estado**: ✅ PRODUCCIÓN
