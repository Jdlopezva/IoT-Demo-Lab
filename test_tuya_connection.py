#!/usr/bin/env python3
"""
Test de conexión con Smart Power Strip Tuya
Uso: Edita las variables de configuración y ejecuta
"""

import sys
try:
    import tinytuya
except ImportError:
    print("❌ Error: tinytuya no está instalado")
    print("Instala con: pip3 install tinytuya --break-system-packages")
    sys.exit(1)

import json
import time

print("=" * 60)
print("  TEST DE CONEXIÓN - SMART POWER STRIP TUYA")
print("=" * 60)
print()

# ============================================
# CONFIGURA ESTOS VALORES CON TUS DATOS
# ============================================
DEVICE_ID = "tu_device_id_aqui"      # Ej: bf1234567890abcdef
LOCAL_KEY = "tu_local_key_aqui"       # Ej: 1234567890abcdef
IP_ADDRESS = "192.168.1.XXX"          # IP de tu Smart Power Strip
VERSION = "3.3"                        # Normalmente 3.3

print("📋 Configuración:")
print(f"   Device ID: {DEVICE_ID}")
print(f"   IP: {IP_ADDRESS}")
print(f"   Version: {VERSION}")
print()

# Verificar configuración
if "tu_" in DEVICE_ID or "XXX" in IP_ADDRESS:
    print("❌ Error: Debes configurar DEVICE_ID, LOCAL_KEY e IP_ADDRESS")
    print()
    print("Pasos:")
    print("1. Ejecuta: python3 -m tinytuya wizard")
    print("2. Obtén tus credenciales de Tuya IoT Platform")
    print("3. Edita este script con tus valores")
    sys.exit(1)

print("🔌 Creando conexión al dispositivo...")
try:
    device = tinytuya.OutletDevice(
        dev_id=DEVICE_ID,
        address=IP_ADDRESS,
        local_key=LOCAL_KEY,
        version=VERSION
    )
    device.set_socketTimeout(5)
    print("✅ Objeto dispositivo creado")
except Exception as e:
    print(f"❌ Error creando dispositivo: {e}")
    sys.exit(1)

print()
print("📡 Obteniendo estado del dispositivo...")
try:
    status = device.status()
    print("✅ Respuesta recibida")
    print()
    print("📊 Estado completo:")
    print(json.dumps(status, indent=2))
    print()
    
    if 'dps' in status:
        dps = status['dps']
        print("🔍 Data Points detectados:")
        print()
        
        # Switches
        for i in range(1, 10):
            if str(i) in dps and isinstance(dps[str(i)], bool):
                state = "🟢 ON" if dps[str(i)] else "🔴 OFF"
                print(f"   Switch {i}: {state}")
        
        # Mediciones de energía
        if '18' in dps:
            current = dps['18'] / 1000.0  # mA to A
            print(f"   ⚡ Corriente: {current:.3f} A")
            
        if '19' in dps:
            power = dps['19'] / 10.0  # W*10 to W
            print(f"   ⚡ Potencia: {power:.1f} W")
            
        if '20' in dps:
            voltage = dps['20'] / 10.0  # V*10 to V
            print(f"   ⚡ Voltaje: {voltage:.1f} V")
            
        if '21' in dps:
            energy = dps['21'] / 100.0  # kWh*100 to kWh
            print(f"   ⚡ Energía acumulada: {energy:.2f} kWh")
            
    else:
        print("⚠️  No se encontraron Data Points (dps)")
        print("   Verifica que el dispositivo esté encendido y conectado")
        
except Exception as e:
    print(f"❌ Error obteniendo estado: {e}")
    print()
    print("Posibles causas:")
    print("- IP incorrecta (verifica en tu router)")
    print("- Local Key incorrecto (obtenlo con tinytuya wizard)")
    print("- Dispositivo apagado o desconectado")
    print("- Firewall bloqueando la conexión")
    sys.exit(1)

print()
print("🧪 Probando control de switches...")
print()

try:
    # Probar encender switch 1
    print("➡️  Encendiendo switch 1...")
    result = device.turn_on(switch=1)
    print(f"   Respuesta: {result}")
    time.sleep(2)
    
    # Verificar estado
    status = device.status()
    if 'dps' in status and '1' in status['dps']:
        if status['dps']['1']:
            print("   ✅ Switch 1 está ON")
        else:
            print("   ⚠️  Switch 1 aún está OFF")
    
    time.sleep(1)
    
    # Probar apagar switch 1
    print()
    print("➡️  Apagando switch 1...")
    result = device.turn_off(switch=1)
    print(f"   Respuesta: {result}")
    time.sleep(2)
    
    # Verificar estado
    status = device.status()
    if 'dps' in status and '1' in status['dps']:
        if not status['dps']['1']:
            print("   ✅ Switch 1 está OFF")
        else:
            print("   ⚠️  Switch 1 aún está ON")
    
    print()
    print("=" * 60)
    print("✅ PRUEBA COMPLETADA EXITOSAMENTE")
    print("=" * 60)
    print()
    print("📝 Próximos pasos:")
    print("1. Anota los Data Points (DPs) que viste arriba")
    print("2. Configura el bridge MQTT con estos valores")
    print("3. Ejecuta: python3 tuya_mqtt_bridge.py")
    print()
    
except Exception as e:
    print(f"❌ Error durante prueba de control: {e}")
    print()
    print("El dispositivo responde pero no se pudo controlar.")
    print("Verifica que el Local Key sea correcto.")
    sys.exit(1)
