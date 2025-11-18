# 🚀 IoT-Demo-Lab

**Sistema completo de IoT con Raspberry Pi 5 como hub central**

![Estado](https://img.shields.io/badge/estado-operacional-brightgreen)
![Plataforma](https://img.shields.io/badge/plataforma-Raspberry%20Pi%205-red)
![Python](https://img.shields.io/badge/python-3.11-blue)

---

## 📋 Descripción

Sistema IoT completamente funcional y portátil que integra:

- 🔌 **Tuya Smart Power Strip** (6 enchufes + USB) - Control remoto y monitoreo de consumo
- 🌡️ **ESP32-S3** con sensores DHT11 (temperatura/humedad) y PIR HC-SR505 (movimiento)
- 📊 **Dashboards en tiempo real** con Grafana y Node-RED
- 🌐 **Access Point WiFi portátil** para demos sin dependencia de red externa
- 📡 **MQTT Broker** (Mosquitto) para comunicación IoT
- 💾 **InfluxDB** para almacenamiento de series temporales

---

## 🏗️ Arquitectura del Sistema

```
┌─────────────────────────────────────────────────────────────────┐
│                    RASPBERRY PI 5 (Hub Central)                  │
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   Mosquitto  │  │   InfluxDB   │  │   Grafana    │          │
│  │  MQTT Broker │  │   Database   │  │  Dashboards  │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   Node-RED   │  │ Tuya Bridge  │  │   hostapd    │          │
│  │ Automation   │  │  FastAPI     │  │   WiFi AP    │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│                                                                   │
│  Ethernet (eth0): 192.168.1.x (DHCP)                            │
│  WiFi AP (wlan0): 192.168.10.1 (IoT-Demo-Lab)                   │
└─────────────────────────────────────────────────────────────────┘
                              │
                 ┌────────────┴────────────┐
                 │                         │
         ┌───────▼──────┐         ┌───────▼──────┐
         │    ESP32-S3   │         │  Tuya Strip  │
         │   + Sensors   │         │  (6 outlets) │
         │               │         │              │
         │  DHT11 + PIR  │         │  Power Mon.  │
         └───────────────┘         └──────────────┘
```

---

## ✨ Características

### 🎯 **Control y Monitoreo**
- ✅ Control remoto de 6 enchufes + USB (Tuya Smart Strip)
- ✅ Monitoreo en tiempo real: temperatura, humedad, movimiento
- ✅ Medición de consumo eléctrico (potencia, voltaje, corriente)
- ✅ Dashboards interactivos con actualización automática (5s)

### 🌐 **Red Portátil**
- ✅ Access Point WiFi 2.4 GHz (IoT-Demo-Lab)
- ✅ Servidor DHCP integrado
- ✅ NAT para compartir internet desde Ethernet
- ✅ Configuración automática al iniciar

### 🔧 **Automatización**
- ✅ Flujos Node-RED para procesamiento de datos
- ✅ Bridge Python para Tuya Cloud API
- ✅ MQTT para comunicación pub/sub
- ✅ Almacenamiento automático en InfluxDB

### 📦 **Portabilidad**
- ✅ Sistema completamente autocontenido
- ✅ Funciona con o sin internet
- ✅ Script de configuración automática
- ✅ Ideal para demos y presentaciones

---

## 🛠️ Componentes Hardware

| Componente | Descripción | Conexión |
|------------|-------------|----------|
| **Raspberry Pi 5** | Hub central (8GB RAM) | Ethernet + WiFi |
| **ESP32-S3** | Microcontrolador con sensores | WiFi → MQTT |
| **DHT11** | Sensor temperatura/humedad | GPIO ESP32 |
| **HC-SR505** | Sensor PIR de movimiento | GPIO ESP32 |
| **Tuya Smart Strip** | 6 enchufes + USB, medidor de consumo | WiFi → Tuya Cloud |

---

## 💻 Stack Tecnológico

### **Backend**
- **Python 3.11**: Bridge Tuya, scripts de configuración
- **Node-RED v4.0.6**: Automatización y flujos de datos
- **FastAPI**: API REST para control Tuya

### **Bases de Datos**
- **InfluxDB v2**: Series temporales para métricas IoT
- **Mosquitto**: Broker MQTT para pub/sub

### **Visualización**
- **Grafana v12.2.1**: Dashboards de monitoreo
- **Node-RED Dashboard v3.6.6**: Interfaz de control

### **Red**
- **hostapd**: Access Point WiFi
- **dnsmasq**: Servidor DHCP/DNS
- **iptables**: NAT y forwarding

---

## 🚀 Instalación y Configuración

### **Prerequisitos**
- Raspberry Pi 5 con Raspberry Pi OS Bookworm
- Acceso a internet (vía Ethernet)
- Python 3.11+
- Node.js 20.x

### **Instalación Rápida**

```bash
# 1. Clonar repositorio
git clone https://github.com/Jdlopezva/IoT-Demo-Lab.git
cd IoT-Demo-Lab

# 2. Ejecutar script de configuración de red
sudo ./setup-iot-network.sh

# 3. Instalar dependencias Python
python3 -m venv .venv-tuya
source .venv-tuya/bin/activate
pip install -r requirements-tuya.txt

# 4. Configurar credenciales Tuya
cp tuya_cloud_config.json.sample tuya_cloud_config.json
nano tuya_cloud_config.json  # Editar con tus credenciales

# 5. Iniciar servicios
sudo systemctl start tuya-cloud-bridge
sudo systemctl start nodered
```

### **Configuración Automática al Iniciar**

El script `setup-iot-network.sh` se ejecuta automáticamente al iniciar gracias al servicio systemd `iot-network-setup.service`.

---

## 📱 Acceso a Dashboards

Conecta tu dispositivo a la red WiFi **IoT-Demo-Lab** (password: `Tutu2929`) y accede a:

| Dashboard | URL | Descripción |
|-----------|-----|-------------|
| **Grafana** | http://192.168.10.1:3000 | Monitoreo de sensores y consumo |
| **Node-RED UI** | http://192.168.10.1:1880/ui | Control de switches |
| **Node-RED Editor** | http://192.168.10.1:1880 | Editor de flujos |

**Credenciales Grafana:**
- Usuario: `admin`
- Password: `admin`

---

## 🌐 Configuración de Red

### **Red WiFi Access Point**
- **SSID**: `IoT-Demo-Lab`
- **Password**: `Tutu2929`
- **Frecuencia**: 2.4 GHz (Canal 6)
- **Gateway**: 192.168.10.1
- **DHCP Range**: 192.168.10.10 - 192.168.10.50

### **Interfaces de Red**
- **eth0**: Ethernet (DHCP automático) - Internet
- **wlan0**: Access Point (192.168.10.1) - Red IoT

---

## 🔧 Comandos Útiles

### **Verificar estado del sistema**
```bash
./check-iot-network.sh
```

### **Reconfigurar red (si hay problemas)**
```bash
sudo ./setup-iot-network.sh
```

O usando el alias:
```bash
fix-iot-network
```

### **Ver logs de configuración**
```bash
tail -f /var/log/iot-network-setup.log
```

### **Reiniciar servicios IoT**
```bash
sudo systemctl restart tuya-cloud-bridge
sudo systemctl restart nodered
sudo systemctl restart mosquitto
```

### **Ver estado de servicios**
```bash
sudo systemctl status hostapd
sudo systemctl status dnsmasq
sudo systemctl status tuya-cloud-bridge
```

---

## 📊 Flujos de Datos

### **ESP32 → InfluxDB**
```
ESP32 → MQTT (home/lab/esp32s3/tele)
     → Node-RED (JSON parsing)
     → InfluxDB (Line Protocol)
     → Grafana (Visualización)
```

### **Tuya Strip → InfluxDB**
```
Tuya Cloud ← Bridge Python (polling 10s)
          → MQTT (home/lab/tuya/wp12/measurements)
          → Node-RED (JSON parsing)
          → InfluxDB (Line Protocol)
          → Grafana (Visualización)
```

### **Control de Switches**
```
Node-RED Dashboard UI → HTTP POST
                     → Bridge Python FastAPI
                     → Tuya Cloud API
                     → Smart Strip
```

---

## 📁 Estructura del Proyecto

```
IoT-Demo-Lab/
├── README.md                          # Este archivo
├── .gitignore                         # Archivos ignorados
├── requirements-tuya.txt              # Dependencias Python
├── tuya_cloud_config.json.sample      # Plantilla de configuración Tuya
│
├── setup-iot-network.sh               # Script de configuración de red (AUTOMÁTICO)
├── check-iot-network.sh               # Script de verificación
├── setup_grafana.sh                   # Instalación de Grafana
├── install_flows.sh                   # Instalación de flujos Node-RED
│
├── tuya_cloud_bridge.py               # Bridge Python Tuya <-> MQTT
├── tuya_mqtt_bridge.py                # Bridge alternativo
├── tuya-cloud-bridge.service          # Servicio systemd Tuya
│
├── get_tuya_status.py                 # Script de test Tuya
├── test_tuya_connection.py            # Test de conexión
├── test_tuya_regions.py               # Test de regiones Tuya
│
├── flows.json                         # Flujos Node-RED principales
├── flows_tuya.json                    # Flujos MQTT → InfluxDB
├── flows_tuya_dashboard_ui.json       # Flujos UI de control
│
├── grafana-dashboard-tuya-fixed.json  # Dashboard Grafana ESP32 + Tuya
├── grafana-datasource.yml             # Configuración datasource InfluxDB
│
├── NETWORK_SETUP_GUIDE.md             # Guía detallada de configuración de red
├── TUYA_INTEGRATION.md                # Guía de integración Tuya
├── SISTEMA_FUNCIONANDO.md             # Documentación del sistema
└── validacionred.sh                   # Script de validación de red
```

---

## 🎓 Uso para Demos

### **Preparación**
1. ✅ Carga el firmware actualizado en el ESP32 (SSID: IoT-Demo-Lab)
2. ✅ Configura el Smart Strip en la app Tuya para la red IoT-Demo-Lab
3. ✅ Verifica que todos los servicios estén activos: `check-iot`

### **Durante la Demo**
1. Enciende la Raspberry Pi (con o sin Ethernet)
2. Espera ~30 segundos (configuración automática)
3. Conecta tu laptop a WiFi "IoT-Demo-Lab"
4. Abre dashboards en el navegador
5. ¡Presenta tu sistema IoT funcionando!

### **Transporte**
- Raspberry Pi 5 + fuente
- Protoboard con ESP32 + sensores
- Smart Strip + cable
- Cable Ethernet (opcional, para internet)

---

## 🔐 Seguridad

⚠️ **Importante**: Este es un sistema de demostración. Para producción:

- [ ] Cambia las contraseñas por defecto
- [ ] Habilita HTTPS en Grafana
- [ ] Configura autenticación en Node-RED
- [ ] Usa tokens seguros para Tuya API
- [ ] Configura firewall restrictivo
- [ ] Actualiza el sistema regularmente

---

## 🐛 Troubleshooting

### **No aparece red IoT-Demo-Lab**
```bash
sudo systemctl status hostapd
sudo ./setup-iot-network.sh
```

### **No obtengo IP al conectarme**
```bash
sudo systemctl restart dnsmasq
```

### **Dashboards no cargan**
```bash
sudo systemctl status grafana-server
sudo systemctl status nodered
```

### **Sensores no envían datos**
- Verifica que el ESP32 esté encendido
- Confirma conexión a WiFi IoT-Demo-Lab
- Revisa logs de Mosquitto: `sudo journalctl -u mosquitto -f`

### **Smart Strip no responde**
- Verifica conexión en app Tuya
- Revisa logs del bridge: `tail -f /var/log/tuya-cloud-bridge.log`
- Reinicia el servicio: `sudo systemctl restart tuya-cloud-bridge`

---

## 📝 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

---

## 👤 Autor

**Juan David López Valencia**

- GitHub: [@Jdlopezva](https://github.com/Jdlopezva)
- Proyecto: IoT Demo Lab con Raspberry Pi 5

---

## 🙏 Agradecimientos

- Tuya Cloud API por la integración de dispositivos inteligentes
- Comunidad de Node-RED por los nodos de automatización
- Grafana Labs por las herramientas de visualización
- InfluxData por la base de datos de series temporales

---

## 📅 Última Actualización

**18 de Noviembre de 2025**

---

⭐ **Si este proyecto te fue útil, considera darle una estrella en GitHub!**
