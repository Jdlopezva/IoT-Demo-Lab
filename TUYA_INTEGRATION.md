# 🔌 Integración Smart Power Strip Tuya/Smart Life

## 📋 Guía Completa de Integración

**Fecha**: 14 de noviembre de 2025  
**Dispositivo**: GHome Smart Power Strip (Tuya/Smart Life)  
**Objetivo**: Control ON/OFF y monitoreo de consumo eléctrico

---

## 🎯 Características que Implementaremos

### Control:
- ✅ Encender/Apagar enchufes individuales
- ✅ Encender/Apagar todos los enchufes
- ✅ Botones en dashboard de Grafana
- ✅ Control desde Node-RED

### Monitoreo:
- ✅ Consumo de energía en tiempo real (W)
- ✅ Voltaje (V)
- ✅ Corriente (A)
- ✅ Consumo acumulado (kWh)
- ✅ Gráficas históricas en Grafana

---

## 📱 PASO 1: Obtener Credenciales de Tuya IoT Platform

### 1.1 Registrar cuenta en Tuya IoT Platform

1. Ve a: https://iot.tuya.com/
2. Click en **"Sign Up"** (si no tienes cuenta)
3. Usa el mismo email de tu app Smart Life
4. Verifica tu email

### 1.2 Crear un Cloud Project

1. Login en https://iot.tuya.com/
2. Ve a **"Cloud"** → **"Development"**
3. Click en **"Create Cloud Project"**
4. Configura:
   - **Project Name**: `HomeIoT` (o el nombre que prefieras)
   - **Industry**: `Smart Home`
   - **Development Method**: `Smart Home`
   - **Data Center**: `Americas` (o el más cercano a Colombia)
5. Click en **"Create"**

### 1.3 Obtener Access ID y Access Secret

1. En tu proyecto, ve a la pestaña **"Overview"**
2. Copia y guarda:
   ```
   Access ID/Client ID: __________________
   Access Secret/Client Secret: __________________
   ```

### 1.4 Vincular tu cuenta Smart Life

1. En el proyecto, ve a **"Devices"** → **"Link Tuya App Account"**
2. Click en **"Add App Account"**
3. Escanea el QR con la app **Smart Life**:
   - Abre Smart Life
   - Ve a perfil → QR Code Scanner
   - Escanea el código
4. Autoriza la vinculación

### 1.5 Suscribirse a APIs necesarias

1. Ve a **"Service API"** → **"Go to Authorize"**
2. Suscríbete a:
   - ✅ **IoT Core** (gratis)
   - ✅ **Authorization** (gratis)
   - ✅ **Smart Home Scene Linkage** (opcional)

---

## 🔍 PASO 2: Obtener Device ID y Local Key

### 2.1 Obtener Device ID desde Tuya Platform

1. En tu proyecto, ve a **"Devices"** → **"All Devices"**
2. Busca tu **Smart Power Strip**
3. Anota el **Device ID** (algo como `bf...xxxxx`)

### 2.2 Obtener Local Key usando TinyTuya

Ejecuta en la Raspberry Pi:

```bash
cd ~/Documentos/IoT
python3 -m tinytuya wizard
```

Sigue las instrucciones:
1. Ingresa tu **API Key** (Access ID)
2. Ingresa tu **API Secret**
3. Selecciona tu región
4. El wizard escaneará y encontrará tus dispositivos

**Guarda la información generada** en:
- `~/Documentos/IoT/tuya_devices.json`

---

## 🔧 PASO 3: Probar Conexión Local

### 3.1 Script de Prueba

Crea este script de prueba:

```python
#!/usr/bin/env python3
# test_tuya_connection.py

import tinytuya
import json

# CONFIGURA ESTOS VALORES CON TUS DATOS
DEVICE_ID = "tu_device_id_aqui"
LOCAL_KEY = "tu_local_key_aqui"
IP_ADDRESS = "192.168.1.XXX"  # IP de tu Smart Power Strip
VERSION = "3.3"  # Normalmente 3.3 para dispositivos Tuya

# Crear conexión
device = tinytuya.OutletDevice(
    dev_id=DEVICE_ID,
    address=IP_ADDRESS,
    local_key=LOCAL_KEY,
    version=VERSION
)

# Establecer timeout
device.set_socketTimeout(5)

print("Conectando al dispositivo...")
status = device.status()
print(json.dumps(status, indent=2))

# Probar encender/apagar
print("\nProbando control...")
print("Encendiendo enchufe 1...")
device.turn_on(switch=1)

import time
time.sleep(2)

print("Apagando enchufe 1...")
device.turn_off(switch=1)

print("\n✅ Prueba completada")
```

### 3.2 Ejecutar prueba

```bash
cd ~/Documentos/IoT
chmod +x test_tuya_connection.py
python3 test_tuya_connection.py
```

Si funciona, verás el estado del dispositivo y se encenderá/apagará el enchufe 1.

---

## 📊 PASO 4: Estructura de Datos

### Típicos Data Points (DPs) de un Smart Power Strip:

```json
{
  "1": true/false,      // Switch 1 (ON/OFF)
  "2": true/false,      // Switch 2
  "3": true/false,      // Switch 3
  "4": true/false,      // Switch 4
  "9": 0,               // Countdown (segundos)
  "18": 2345,           // Corriente (mA)
  "19": 2200,           // Potencia (W * 10)
  "20": 2400,           // Voltaje (V * 10)
  "21": 12345           // Consumo acumulado (kWh * 100)
}
```

**Nota**: Los DPs pueden variar según el modelo. Usa el script de prueba para ver los tuyos.

---

## 🔌 PASO 5: Servicio Python para Control Continuo

Vamos a crear un servicio que:
- Lee el estado cada 5 segundos
- Publica en MQTT
- Escucha comandos por MQTT

### 5.1 Script Principal

```python
#!/usr/bin/env python3
# tuya_mqtt_bridge.py

import tinytuya
import paho.mqtt.client as mqtt
import json
import time
import logging

# Configuración
TUYA_CONFIG = {
    'device_id': 'tu_device_id',
    'local_key': 'tu_local_key',
    'ip': '192.168.1.XXX',
    'version': '3.3'
}

MQTT_CONFIG = {
    'broker': '127.0.0.1',
    'port': 1883,
    'user': 'esp32user',
    'password': 'esp32pass',
    'base_topic': 'home/lab/powerstrip'
}

# Logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

class TuyaMQTTBridge:
    def __init__(self):
        # Tuya device
        self.device = tinytuya.OutletDevice(
            dev_id=TUYA_CONFIG['device_id'],
            address=TUYA_CONFIG['ip'],
            local_key=TUYA_CONFIG['local_key'],
            version=TUYA_CONFIG['version']
        )
        self.device.set_socketTimeout(5)
        
        # MQTT client
        self.mqtt_client = mqtt.Client()
        self.mqtt_client.username_pw_set(
            MQTT_CONFIG['user'],
            MQTT_CONFIG['password']
        )
        self.mqtt_client.on_connect = self.on_mqtt_connect
        self.mqtt_client.on_message = self.on_mqtt_message
        
    def on_mqtt_connect(self, client, userdata, flags, rc):
        logger.info(f"Conectado a MQTT con código: {rc}")
        # Suscribirse a comandos
        client.subscribe(f"{MQTT_CONFIG['base_topic']}/cmd/#")
        
    def on_mqtt_message(self, client, userdata, msg):
        """Manejar comandos MQTT"""
        topic = msg.topic
        payload = msg.payload.decode()
        
        logger.info(f"Comando recibido: {topic} = {payload}")
        
        try:
            # Comando para switch individual: home/lab/powerstrip/cmd/switch1
            if '/cmd/switch' in topic:
                switch_num = int(topic.split('switch')[-1])
                if payload.upper() == 'ON':
                    self.device.turn_on(switch=switch_num)
                elif payload.upper() == 'OFF':
                    self.device.turn_off(switch=switch_num)
                    
            # Comando para todos: home/lab/powerstrip/cmd/all
            elif topic.endswith('/cmd/all'):
                if payload.upper() == 'ON':
                    for i in range(1, 5):  # 4 enchufes
                        self.device.turn_on(switch=i)
                elif payload.upper() == 'OFF':
                    for i in range(1, 5):
                        self.device.turn_off(switch=i)
                        
        except Exception as e:
            logger.error(f"Error ejecutando comando: {e}")
            
    def read_and_publish(self):
        """Leer estado y publicar en MQTT"""
        try:
            status = self.device.status()
            
            if 'dps' not in status:
                logger.warning("No se pudo obtener estado del dispositivo")
                return
                
            dps = status['dps']
            
            # Publicar estado de cada switch
            for i in range(1, 5):
                if str(i) in dps:
                    state = 'ON' if dps[str(i)] else 'OFF'
                    self.mqtt_client.publish(
                        f"{MQTT_CONFIG['base_topic']}/switch{i}/state",
                        state,
                        retain=True
                    )
            
            # Publicar mediciones de energía
            measurements = {}
            
            # Corriente (mA)
            if '18' in dps:
                current_ma = dps['18']
                measurements['current'] = current_ma / 1000.0  # A
                
            # Potencia (W*10)
            if '19' in dps:
                power_w10 = dps['19']
                measurements['power'] = power_w10 / 10.0  # W
                
            # Voltaje (V*10)
            if '20' in dps:
                voltage_v10 = dps['20']
                measurements['voltage'] = voltage_v10 / 10.0  # V
                
            # Consumo acumulado (kWh*100)
            if '21' in dps:
                energy_kwh100 = dps['21']
                measurements['energy'] = energy_kwh100 / 100.0  # kWh
            
            # Publicar mediciones como JSON
            if measurements:
                self.mqtt_client.publish(
                    f"{MQTT_CONFIG['base_topic']}/measurements",
                    json.dumps(measurements)
                )
                
                # También publicar individualmente
                for key, value in measurements.items():
                    self.mqtt_client.publish(
                        f"{MQTT_CONFIG['base_topic']}/{key}",
                        f"{value:.2f}"
                    )
            
            logger.info(f"Estado publicado: {len(measurements)} mediciones")
            
        except Exception as e:
            logger.error(f"Error leyendo estado: {e}")
    
    def run(self):
        """Ejecutar el bridge"""
        try:
            # Conectar MQTT
            self.mqtt_client.connect(
                MQTT_CONFIG['broker'],
                MQTT_CONFIG['port'],
                60
            )
            self.mqtt_client.loop_start()
            
            logger.info("Bridge Tuya-MQTT iniciado")
            
            # Loop principal
            while True:
                self.read_and_publish()
                time.sleep(5)  # Leer cada 5 segundos
                
        except KeyboardInterrupt:
            logger.info("Deteniendo bridge...")
            self.mqtt_client.loop_stop()
            self.mqtt_client.disconnect()
        except Exception as e:
            logger.error(f"Error fatal: {e}")

if __name__ == '__main__':
    bridge = TuyaMQTTBridge()
    bridge.run()
```

---

## 🚀 PASO 6: Crear Servicio Systemd

Para que se ejecute automáticamente al iniciar:

```bash
sudo nano /etc/systemd/system/tuya-mqtt-bridge.service
```

Contenido:

# 🔌 Integración Smart Power Strip Tuya/Smart Life

## 📋 Guía Completa de Integración

```ini
[Unit]
Description=Tuya MQTT Bridge for Smart Power Strip
After=network.target mosquitto.service

[Service]
Type=simple
User=jdlopezva
WorkingDirectory=/home/jdlopezva/Documentos/IoT
ExecStart=/usr/bin/python3 /home/jdlopezva/Documentos/IoT/tuya_mqtt_bridge.py
Restart=always
RestartSec=10

---

## ☁️ Integración vía Tuya Cloud (usando Access ID / Secret)

Si prefieres usar la API cloud (tu caso, porque tienes Access ID/Secret), usa el servicio `tuya_cloud_bridge.py` incluido en este repositorio que actúa como puente entre la Tuya Cloud, MQTT e Influx/Node-RED.

Pasos rápidos:

1) Crea el archivo de configuración (no lo subas a git):

```json
{
    "client_id": "<TUYA_CLIENT_ID>",
    "client_secret": "<TUYA_CLIENT_SECRET>",
    "region": "https://openapi.tuyaeu.com",
    "device_id": "<YOUR_DEVICE_ID>",
    "mqtt": {
        "broker": "127.0.0.1",
        "port": 1883,
        "user": "esp32user",
        "password": "esp32pass",
        "base_topic": "home/lab/tuya/wp12"
    },
    "poll_interval": 10
}
```

Guarda el archivo como `tuya_cloud_config.json` en este directorio (`~/Documentos/IoT`) o en `~/.tuya/tuya_cloud_config.json`.

2) Instala dependencias (recomendado en un virtualenv):

```bash
python3 -m venv .venv-tuya
source .venv-tuya/bin/activate
pip install -r requirements-tuya.txt
# Si la SDK oficial de Tuya tiene otro nombre, instálala según su documentación
```

3) Ejecuta el servicio (FastAPI + polling + MQTT):

```bash
# modo desarrollo (uvicorn)
uvicorn tuya_cloud_bridge:app --host 0.0.0.0 --port 8081

# o ejecutar el script directamente (usa uvicorn recomendado)
python3 tuya_cloud_bridge.py
```

4) Qué hace el servicio:
- autentica en Tuya Cloud usando `client_id`/`client_secret`
- cada `poll_interval` segundos consulta el estado del dispositivo y publica los dps en MQTT bajo `base_topic`
- expone endpoints HTTP para control directo (ej: `POST /api/device/{device_id}/switch`)

5) Probar un comando desde la Raspberry Pi (curl):

```bash
curl -X POST http://127.0.0.1:8081/api/device/<YOUR_DEVICE_ID>/switch \
    -H "Content-Type: application/json" \
    -d '{"switch":1, "value": true}'
```

---

## 🔘 Añadir botones de control en Grafana

Hay dos opciones simples para crear botones que envíen comandos al `tuya_cloud_bridge`:

Opción A — Panel "Text (HTML)" (rápida):

1. En tu dashboard, añade un panel de tipo "Text" y selecciona el modo HTML.
2. Pega este HTML (ajusta la URL y el device_id):

```html
<div>
    <button onclick="fetch('http://192.168.1.10:8081/api/device/<YOUR_DEVICE_ID>/switch', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({switch:1, value:true})})">Encender 1</button>
    <button onclick="fetch('http://192.168.1.10:8081/api/device/<YOUR_DEVICE_ID>/switch', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({switch:1, value:false})})">Apagar 1</button>
    &nbsp; <!-- Repite para más switches o un botón global -->
</div>
```

Nota: algunas instalaciones de Grafana restringen JS en el panel Text. Si ese es tu caso, usa la Opción B.

Opción B — Button Panel plugin o Node-RED Dashboard:

- Instala el plugin "Button Panel" desde Grafana Plugins y configura cada botón para llamar a la URL del bridge.
- Alternativamente, crea un pequeño UI en Node-RED Dashboard (más sencillo y seguro) que haga POST al bridge.

---

## 🔁 Conectar telemetría a Influx/Node-RED

Si usas el `tuya_cloud_bridge` y publicas en MQTT `home/lab/tuya/wp12/measurements` y tópicos individuales como `home/lab/tuya/wp12/power`, ya tienes todo listo para Node-RED:

1. En Node-RED, añade un nodo `mqtt in` con broker `127.0.0.1:1883` y suscríbete a `home/lab/tuya/wp12/#`.
2. Si estás usando el flujo Line Protocol que ya tienes, adapta el Function para recibir `msg.payload` como JSON y convertir a Line Protocol:

```js
// Espera payload: {"power":12.3,"voltage":230.1,"current":0.053}
let obj = msg.payload;
if (typeof obj === 'string') obj = JSON.parse(obj);
const tags = 'device=WP12_BK,location=lab';
const lines = [];
if (obj.power != null) lines.push(`power,${tags} value=${obj.power}`);
if (obj.voltage != null) lines.push(`voltage,${tags} value=${obj.voltage}`);
if (obj.current != null) lines.push(`current,${tags} value=${obj.current}`);
if (!lines.length) return null;
msg.payload = lines.join('\n');
return msg;
```

3. Conecta ese Function al nodo InfluxDB out (dejando Measurement en blanco) o al HTTP write si sigues con el workaround HTTP.

---

## 🔒 Seguridad y buenas prácticas

- No expongas el servicio FastAPI a Internet sin autenticación.
- Usa firewall / iptables para limitar acceso a `127.0.0.1` o a tu LAN.
- Considera añadir un token simple en headers y validarlo en `tuya_cloud_bridge.py`.
- Guarda `tuya_cloud_config.json` con permisos restringidos (`chmod 600`).

---

Si quieres, pego aquí un paso a paso con TUYA Access ID / Secret ya en tu archivo `tuya_cloud_config.json` y pruebo (en tu Pi) el comando `curl` para encender/apagar y mostrar la telemetría en MQTT — dime si quieres que lo ejecute ahora y dónde colocaste el `tuya_cloud_config.json`.
[Install]
WantedBy=multi-user.target
```

Habilitar e iniciar:

```bash
sudo systemctl daemon-reload
sudo systemctl enable tuya-mqtt-bridge
sudo systemctl start tuya-mqtt-bridge
sudo systemctl status tuya-mqtt-bridge
```

---

## 📊 PASO 7: Node-RED - Procesamiento y Control

### Flujo Node-RED para Power Strip:

**Topics MQTT:**

**Estado (publicado por el bridge):**
- `home/lab/powerstrip/switch1/state` → ON/OFF
- `home/lab/powerstrip/switch2/state` → ON/OFF
- `home/lab/powerstrip/switch3/state` → ON/OFF
- `home/lab/powerstrip/switch4/state` → ON/OFF
- `home/lab/powerstrip/measurements` → JSON con power, voltage, current, energy
- `home/lab/powerstrip/power` → Potencia (W)
- `home/lab/powerstrip/voltage` → Voltaje (V)
- `home/lab/powerstrip/current` → Corriente (A)
- `home/lab/powerstrip/energy` → Consumo (kWh)

**Comandos (escucha el bridge):**
- `home/lab/powerstrip/cmd/switch1` → ON/OFF
- `home/lab/powerstrip/cmd/switch2` → ON/OFF
- `home/lab/powerstrip/cmd/switch3` → ON/OFF
- `home/lab/powerstrip/cmd/switch4` → ON/OFF
- `home/lab/powerstrip/cmd/all` → ON/OFF

---

## 🎨 PASO 8: Dashboard Grafana - Paneles de Control

### Paneles a crear:

1. **Switches de Control** (usando Button Panel plugin)
2. **Potencia en Tiempo Real** (gauge)
3. **Gráfica de Consumo** (time series)
4. **Voltaje y Corriente** (stat)
5. **Energía Acumulada** (stat)
6. **Tabla de eventos ON/OFF**

---

## ⚡ Próximos Pasos

1. **Ejecutar wizard de TinyTuya** para obtener credenciales
2. **Probar conexión** con script de prueba
3. **Configurar y ejecutar** el bridge Tuya-MQTT
4. **Añadir flujos** en Node-RED para guardar en InfluxDB
5. **Crear paneles** en Grafana con botones de control

---

## 📝 Notas Importantes

- Los dispositivos Tuya **deben estar en la misma red** (2.4 GHz)
- El **Local Key** puede cambiar si desvinculas/vinculas el dispositivo
- Algunos modelos requieren **habilitar el modo LAN** en la app
- La API de Tuya Cloud tiene límites en la versión gratuita

---

¿Estás listo para comenzar? 
Te guiaré paso a paso comenzando por el wizard de TinyTuya.
