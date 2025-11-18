#!/usr/bin/env python3
"""
Script rápido para obtener el estado del dispositivo Tuya
y mostrar todos los DPS codes disponibles.
"""
import json
from tuya_connector import TuyaOpenAPI

# Cargar config
with open('/home/jdlopezva/Documentos/IoT/tuya_cloud_config.json', 'r') as f:
    config = json.load(f)

# Conectar a Tuya Cloud
api = TuyaOpenAPI(
    endpoint=config['region'],
    access_id=config['client_id'],
    access_secret=config['client_secret']
)
api.connect()

# Obtener estado del dispositivo
device_id = config['device_id']
response = api.get(f'/v1.0/devices/{device_id}/status')

print("=" * 60)
print(f"Estado del dispositivo: {device_id}")
print("=" * 60)

if response.get('success'):
    status_list = response.get('result', [])
    print(f"\nEncontrados {len(status_list)} puntos de datos (DPS):\n")
    
    for item in status_list:
        code = item.get('code', 'N/A')
        value = item.get('value')
        print(f"  Code: {code:20} -> Value: {value}")
    
    print("\n" + "=" * 60)
    print("JSON completo:")
    print(json.dumps(response, indent=2))
else:
    print(f"\n❌ Error: {response}")

print("\n" + "=" * 60)
