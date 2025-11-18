#!/usr/bin/env python3
"""
Bridge Tuya-MQTT para Smart Power Strip
Lee el estado del dispositivo Tuya y lo publica en MQTT
Escucha comandos MQTT para controlar el dispositivo
"""

import sys

# Verificar dependencias
try:
    import tinytuya
except ImportError:
    print("❌ Error: tinytuya no está instalado")
    print("Instala con: pip3 install tinytuya --break-system-packages")
    sys.exit(1)

try:
    import paho.mqtt.client as mqtt
except ImportError:
    print("❌ Error: paho-mqtt no está instalado")
    print("Instala con: pip3 install paho-mqtt --break-system-packages")
    sys.exit(1)

import json
import time
import logging
from datetime import datetime

# ============================================
# CONFIGURACIÓN - EDITA ESTOS VALORES
# ============================================

TUYA_CONFIG = {
    'device_id': 'tu_device_id_aqui',
    'local_key': 'tu_local_key_aqui',
    'ip': '192.168.1.XXX',
    'version': '3.3',
    'num_switches': 4  # Número de enchufes en tu power strip
}

MQTT_CONFIG = {
    'broker': '127.0.0.1',
    'port': 1883,
    'user': 'esp32user',
    'password': 'esp32pass',
    'base_topic': 'home/lab/powerstrip'
}

# Data Points típicos (ajusta según tu dispositivo)
DP_MAPPING = {
    '18': {'name': 'current', 'unit': 'A', 'divisor': 1000},     # Corriente
    '19': {'name': 'power', 'unit': 'W', 'divisor': 10},         # Potencia
    '20': {'name': 'voltage', 'unit': 'V', 'divisor': 10},       # Voltaje
    '21': {'name': 'energy', 'unit': 'kWh', 'divisor': 100}      # Energía
}

# ============================================
# CONFIGURACIÓN DE LOGGING
# ============================================

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.StreamHandler(),
        logging.FileHandler('/var/log/tuya-mqtt-bridge.log')
    ]
)
logger = logging.getLogger(__name__)

# ============================================
# CLASE PRINCIPAL
# ============================================

class TuyaMQTTBridge:
    def __init__(self):
        """Inicializar el bridge"""
        logger.info("Inicializando Tuya MQTT Bridge...")
        
        # Verificar configuración
        if 'tu_' in TUYA_CONFIG['device_id'] or 'XXX' in TUYA_CONFIG['ip']:
            logger.error("❌ Configuración incompleta. Edita TUYA_CONFIG en el script.")
            sys.exit(1)
        
        # Crear dispositivo Tuya
        try:
            self.device = tinytuya.OutletDevice(
                dev_id=TUYA_CONFIG['device_id'],
                address=TUYA_CONFIG['ip'],
                local_key=TUYA_CONFIG['local_key'],
                version=TUYA_CONFIG['version']
            )
            self.device.set_socketTimeout(5)
            logger.info("✅ Dispositivo Tuya configurado")
        except Exception as e:
            logger.error(f"❌ Error configurando dispositivo Tuya: {e}")
            sys.exit(1)
        
        # Crear cliente MQTT
        self.mqtt_client = mqtt.Client(client_id="tuya-bridge")
        self.mqtt_client.username_pw_set(
            MQTT_CONFIG['user'],
            MQTT_CONFIG['password']
        )
        self.mqtt_client.on_connect = self.on_mqtt_connect
        self.mqtt_client.on_message = self.on_mqtt_message
        self.mqtt_client.on_disconnect = self.on_mqtt_disconnect
        
        self.connected = False
        self.last_read_time = 0
        self.read_interval = 5  # segundos
        
    def on_mqtt_connect(self, client, userdata, flags, rc):
        """Callback cuando se conecta a MQTT"""
        if rc == 0:
            self.connected = True
            logger.info("✅ Conectado a MQTT broker")
            
            # Suscribirse a comandos
            cmd_topic = f"{MQTT_CONFIG['base_topic']}/cmd/#"
            client.subscribe(cmd_topic)
            logger.info(f"📡 Suscrito a: {cmd_topic}")
            
            # Publicar LWT
            client.publish(
                f"{MQTT_CONFIG['base_topic']}/status",
                "online",
                retain=True
            )
        else:
            logger.error(f"❌ Error conectando a MQTT: código {rc}")
            self.connected = False
    
    def on_mqtt_disconnect(self, client, userdata, rc):
        """Callback cuando se desconecta de MQTT"""
        self.connected = False
        logger.warning(f"⚠️  Desconectado de MQTT: código {rc}")
    
    def on_mqtt_message(self, client, userdata, msg):
        """Manejar comandos MQTT"""
        topic = msg.topic
        payload = msg.payload.decode().strip().upper()
        
        logger.info(f"📥 Comando recibido: {topic} = {payload}")
        
        try:
            # Comando para switch individual: home/lab/powerstrip/cmd/switch1
            if '/cmd/switch' in topic:
                # Extraer número de switch
                switch_num = int(topic.split('switch')[-1])
                
                if switch_num < 1 or switch_num > TUYA_CONFIG['num_switches']:
                    logger.warning(f"⚠️  Switch {switch_num} fuera de rango")
                    return
                
                if payload == 'ON':
                    logger.info(f"➡️  Encendiendo switch {switch_num}...")
                    self.device.turn_on(switch=switch_num)
                    time.sleep(0.5)
                elif payload == 'OFF':
                    logger.info(f"➡️  Apagando switch {switch_num}...")
                    self.device.turn_off(switch=switch_num)
                    time.sleep(0.5)
                else:
                    logger.warning(f"⚠️  Comando desconocido: {payload}")
                    return
                
                # Leer estado inmediatamente después
                self.read_and_publish()
                    
            # Comando para todos los switches: home/lab/powerstrip/cmd/all
            elif topic.endswith('/cmd/all'):
                if payload == 'ON':
                    logger.info("➡️  Encendiendo todos los switches...")
                    for i in range(1, TUYA_CONFIG['num_switches'] + 1):
                        self.device.turn_on(switch=i)
                        time.sleep(0.2)
                elif payload == 'OFF':
                    logger.info("➡️  Apagando todos los switches...")
                    for i in range(1, TUYA_CONFIG['num_switches'] + 1):
                        self.device.turn_off(switch=i)
                        time.sleep(0.2)
                else:
                    logger.warning(f"⚠️  Comando desconocido: {payload}")
                    return
                
                # Leer estado inmediatamente después
                time.sleep(0.5)
                self.read_and_publish()
            
            logger.info("✅ Comando ejecutado")
                        
        except Exception as e:
            logger.error(f"❌ Error ejecutando comando: {e}")
    
    def read_and_publish(self):
        """Leer estado del dispositivo y publicar en MQTT"""
        try:
            # Obtener estado
            status = self.device.status()
            
            if 'dps' not in status:
                logger.warning("⚠️  No se pudieron obtener Data Points")
                return
            
            dps = status['dps']
            base_topic = MQTT_CONFIG['base_topic']
            
            # Publicar estado de cada switch
            for i in range(1, TUYA_CONFIG['num_switches'] + 1):
                if str(i) in dps and isinstance(dps[str(i)], bool):
                    state = 'ON' if dps[str(i)] else 'OFF'
                    self.mqtt_client.publish(
                        f"{base_topic}/switch{i}/state",
                        state,
                        retain=True,
                        qos=1
                    )
            
            # Publicar mediciones de energía
            measurements = {}
            
            for dp_id, config in DP_MAPPING.items():
                if dp_id in dps:
                    raw_value = dps[dp_id]
                    value = raw_value / config['divisor']
                    measurements[config['name']] = round(value, 3)
                    
                    # Publicar individualmente
                    self.mqtt_client.publish(
                        f"{base_topic}/{config['name']}",
                        f"{value:.3f}",
                        retain=False,
                        qos=0
                    )
            
            # Publicar todas las mediciones como JSON
            if measurements:
                self.mqtt_client.publish(
                    f"{base_topic}/measurements",
                    json.dumps(measurements),
                    retain=False,
                    qos=0
                )
            
            # Log de estado
            switches_on = sum(1 for i in range(1, TUYA_CONFIG['num_switches'] + 1) 
                            if str(i) in dps and dps[str(i)])
            power = measurements.get('power', 0)
            
            logger.info(f"📊 Estado: {switches_on}/{TUYA_CONFIG['num_switches']} ON, "
                       f"Potencia: {power:.1f}W")
            
        except Exception as e:
            logger.error(f"❌ Error leyendo estado: {e}")
    
    def run(self):
        """Ejecutar el bridge"""
        try:
            # Configurar LWT (Last Will Testament)
            self.mqtt_client.will_set(
                f"{MQTT_CONFIG['base_topic']}/status",
                "offline",
                retain=True,
                qos=1
            )
            
            # Conectar a MQTT
            logger.info(f"🔌 Conectando a MQTT broker {MQTT_CONFIG['broker']}:{MQTT_CONFIG['port']}...")
            self.mqtt_client.connect(
                MQTT_CONFIG['broker'],
                MQTT_CONFIG['port'],
                60
            )
            self.mqtt_client.loop_start()
            
            # Esperar conexión
            timeout = 10
            while not self.connected and timeout > 0:
                time.sleep(0.5)
                timeout -= 0.5
            
            if not self.connected:
                logger.error("❌ No se pudo conectar a MQTT")
                return
            
            logger.info("🚀 Bridge Tuya-MQTT iniciado correctamente")
            logger.info(f"📡 Topics base: {MQTT_CONFIG['base_topic']}/...")
            logger.info(f"⏱️  Intervalo de lectura: {self.read_interval}s")
            
            # Loop principal
            while True:
                current_time = time.time()
                
                # Leer y publicar según intervalo
                if current_time - self.last_read_time >= self.read_interval:
                    self.read_and_publish()
                    self.last_read_time = current_time
                
                time.sleep(0.5)
                
        except KeyboardInterrupt:
            logger.info("🛑 Deteniendo bridge (Ctrl+C)...")
        except Exception as e:
            logger.error(f"❌ Error fatal: {e}")
        finally:
            # Cleanup
            if self.connected:
                self.mqtt_client.publish(
                    f"{MQTT_CONFIG['base_topic']}/status",
                    "offline",
                    retain=True
                )
            self.mqtt_client.loop_stop()
            self.mqtt_client.disconnect()
            logger.info("👋 Bridge detenido")

# ============================================
# PUNTO DE ENTRADA
# ============================================

if __name__ == '__main__':
    logger.info("=" * 60)
    logger.info("  TUYA MQTT BRIDGE - SMART POWER STRIP")
    logger.info("=" * 60)
    
    bridge = TuyaMQTTBridge()
    bridge.run()
