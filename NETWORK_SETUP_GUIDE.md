# 🚀 SOLUCIÓN AUTOMÁTICA DE RED IOT - RASPBERRY PI 5

## ✅ PROBLEMA SOLUCIONADO

Al reiniciar la Raspberry Pi, se perdía la configuración de red:
1. ❌ eth0 sin IP (sin internet)
2. ❌ wlan0 sin IP (Access Point no funcional)
3. ❌ Dispositivos no podían conectarse a IoT-Demo-Lab

## 🎯 SOLUCIÓN IMPLEMENTADA

### **Script Automático al Iniciar**
Se creó un servicio systemd que ejecuta automáticamente al iniciar:

📄 **Script**: `/home/jdlopezva/Documentos/IoT/setup-iot-network.sh`
🔧 **Servicio**: `iot-network-setup.service`

**¿Qué hace el script?**
1. ✅ Configura eth0 con DHCP (internet via Ethernet)
2. ✅ Asigna IP estática 192.168.10.1 a wlan0
3. ✅ Habilita IP forwarding
4. ✅ Configura NAT para compartir internet
5. ✅ Reinicia hostapd y dnsmasq
6. ✅ Reinicia servicios IoT (tuya-bridge, nodered)
7. ✅ Genera log en `/var/log/iot-network-setup.log`

---

## 📋 COMANDOS ÚTILES

### **Comando de UN SOLO CLICK** (arreglar red manualmente):
```bash
fix-iot-network
```

### **Verificar estado del sistema**:
```bash
check-iot
```

O directamente:
```bash
/home/jdlopezva/Documentos/IoT/check-iot-network.sh
```

### **Ver logs de configuración**:
```bash
tail -f /var/log/iot-network-setup.log
```

### **Reiniciar manualmente Access Point**:
```bash
sudo systemctl restart hostapd dnsmasq
```

### **Verificar servicio automático**:
```bash
sudo systemctl status iot-network-setup.service
```

---

## 🌐 CONFIGURACIÓN FINAL

### **Red Ethernet (eth0)**
- 🔌 IP: `192.168.1.7/24` (DHCP automático)
- 🌍 Internet: ✅ Conectado
- 🚪 Gateway: `192.168.1.1` (tu router)

### **Red WiFi AP (wlan0)**
- 📡 SSID: `IoT-Demo-Lab`
- 🔐 Password: `Tutu2929`
- 📶 IP: `192.168.10.1/24`
- 📻 Frecuencia: 2.4 GHz (Canal 6)
- 🌍 Internet: ✅ Compartido desde eth0

### **Servicios IoT**
- ✅ `hostapd` - Access Point WiFi
- ✅ `dnsmasq` - Servidor DHCP/DNS
- ✅ `tuya-cloud-bridge` - Bridge Tuya Cloud
- ✅ `nodered` - Automatización
- ✅ `mosquitto` - Broker MQTT
- ✅ `grafana-server` - Dashboards
- ✅ `influxdb` - Base de datos

---

## 🔗 ACCESO A DASHBOARDS

Desde cualquier dispositivo conectado a **IoT-Demo-Lab**:

### **Grafana (Monitoreo)**
```
http://192.168.10.1:3000
Usuario: admin
Password: admin
```

### **Node-RED UI (Control de Switches)**
```
http://192.168.10.1:1880/ui
```

### **Node-RED Editor**
```
http://192.168.10.1:1880
```

---

## 🔄 COMPORTAMIENTO AL REINICIAR

### **✅ Ahora (AUTOMÁTICO)**
1. Enciendes la Raspberry Pi
2. Esperas ~30 segundos
3. ✅ eth0 tiene internet automáticamente
4. ✅ wlan0 crea red IoT-Demo-Lab automáticamente
5. ✅ Todos los servicios IoT funcionando
6. ✅ Dispositivos pueden conectarse sin problema

### **⚙️ Si necesitas ejecutar manualmente**
```bash
fix-iot-network
```

---

## 📱 CONECTAR DISPOSITIVOS

### **ESP32 (ya configurado)**
```cpp
WIFI_SSID: "IoT-Demo-Lab"
WIFI_PASS: "Tutu2929"
MQTT_BROKER: "192.168.10.1"
```
✅ Se conecta automáticamente al encender

### **Smart Strip Tuya**
1. Abre app Smart Life / Tuya Smart
2. Ve al dispositivo → Configuración → Red WiFi
3. Conecta a: **IoT-Demo-Lab** / **Tutu2929**

### **Tu Laptop/Móvil**
1. Busca red: **IoT-Demo-Lab**
2. Password: **Tutu2929**
3. IP asignada: `192.168.10.x` (automática vía DHCP)
4. ✅ Acceso a dashboards + Internet

---

## 🛠️ SOLUCIÓN DE PROBLEMAS

### **Problema: No aparece red IoT-Demo-Lab**
```bash
# Verificar estado
sudo systemctl status hostapd

# Si está inactivo, ejecutar:
fix-iot-network
```

### **Problema: Me conecto pero no tengo IP**
```bash
# Verificar DHCP
sudo systemctl status dnsmasq

# Reiniciar DHCP
sudo systemctl restart dnsmasq
```

### **Problema: No tengo internet en la Pi**
```bash
# Verificar eth0
ip addr show eth0

# Si no tiene IP:
sudo dhclient eth0
```

### **Problema: Dispositivos no pueden acceder a internet**
```bash
# Verificar IP forwarding
cat /proc/sys/net/ipv4/ip_forward
# Debe mostrar: 1

# Si muestra 0:
fix-iot-network
```

---

## 📊 VERIFICACIÓN RÁPIDA

Ejecuta este comando para ver el estado completo:
```bash
check-iot
```

Verás algo como:
```
🌐 ETHERNET (eth0):
   Estado: UP
   IP: 192.168.1.7/24

📡 WIFI ACCESS POINT (wlan0):
   Estado: UP
   IP: 192.168.10.1/24
   SSID: IoT-Demo-Lab
   Canal: 6

🔧 SERVICIOS:
   ✅ hostapd
   ✅ dnsmasq
   ✅ tuya-cloud-bridge
   ✅ nodered
   ...

🌍 IP FORWARDING: ✅ Habilitado
```

---

## 🎯 PORTABILIDAD PARA DEMOS

### **En tu casa** (configuración actual)
```
[Router] ─── Ethernet ─── [Raspberry Pi]
                               │
                            WiFi AP: IoT-Demo-Lab
                               ├── ESP32
                               ├── Smart Strip
                               └── Tu Laptop
```
✅ Internet compartido desde Ethernet

### **En la demo** (sin Ethernet)
```
[Raspberry Pi] (sin internet)
      │
   WiFi AP: IoT-Demo-Lab
      ├── ESP32
      ├── Smart Strip
      └── Tu Laptop
```
✅ Sistema IoT funcional sin internet
✅ Dashboards accesibles localmente
⚠️ Sin acceso a internet (pero no es necesario para la demo)

### **En la demo** (con Ethernet disponible)
```
[Router local] ─── Ethernet ─── [Raspberry Pi]
                                      │
                                   WiFi AP: IoT-Demo-Lab
                                      ├── ESP32
                                      ├── Smart Strip
                                      └── Tu Laptop
```
✅ Sistema IoT funcional
✅ Internet compartido automáticamente

---

## ✅ RESUMEN EJECUTIVO

**Antes del reinicio:**
- ❌ Configuración manual necesaria cada vez
- ❌ Comandos complicados (dhclient, iptables, etc.)
- ❌ 5-10 minutos configurando cada reinicio

**Después de esta solución:**
- ✅ **TODO AUTOMÁTICO al encender**
- ✅ Script de emergencia: `fix-iot-network`
- ✅ Verificación rápida: `check-iot`
- ✅ **0 minutos de configuración**

---

## 📁 ARCHIVOS CREADOS

```
/home/jdlopezva/Documentos/IoT/
├── setup-iot-network.sh         # Script principal (automático)
├── check-iot-network.sh         # Script de verificación
└── NETWORK_SETUP_GUIDE.md       # Esta guía

/etc/systemd/system/
└── iot-network-setup.service    # Servicio systemd

/var/log/
└── iot-network-setup.log        # Log de configuraciones

~/.bashrc
├── alias fix-iot-network        # Comando de arreglo rápido
└── alias check-iot              # Comando de verificación
```

---

## 🎓 FECHA DE IMPLEMENTACIÓN
**18 de Noviembre de 2025**

---

¡Sistema completamente automatizado y listo para demos portátiles! 🚀
