#!/usr/bin/env python3
"""
Probar conexión a Tuya Cloud con diferentes regiones
"""
import json
from tuya_connector import TuyaOpenAPI

# Cargar config
with open('/home/jdlopezva/Documentos/IoT/tuya_cloud_config.json', 'r') as f:
    config = json.load(f)

# Regiones posibles para Tuya
regions = [
    ('Europa', 'https://openapi.tuyaeu.com'),
    ('US', 'https://openapi.tuyaus.com'),
    ('China', 'https://openapi.tuyacn.com'),
    ('India', 'https://openapi.tuyain.com'),
]

device_id = config['device_id']
client_id = config['client_id']
client_secret = config['client_secret']

print("=" * 60)
print("Probando conexión con diferentes regiones...")
print("=" * 60)

for region_name, endpoint in regions:
    print(f"\n🔍 Probando región: {region_name} ({endpoint})")
    try:
        api = TuyaOpenAPI(
            endpoint=endpoint,
            access_id=client_id,
            access_secret=client_secret
        )
        api.connect()
        
        response = api.get(f'/v1.0/devices/{device_id}/status')
        
        if response.get('success'):
            print(f"✅ ¡Éxito con {region_name}!")
            status_list = response.get('result', [])
            print(f"\nEncontrados {len(status_list)} DPS:\n")
            
            for item in status_list:
                code = item.get('code', 'N/A')
                value = item.get('value')
                print(f"  {code:20} = {value}")
            
            # Actualizar config con región correcta
            config['region'] = endpoint
            with open('/home/jdlopezva/Documentos/IoT/tuya_cloud_config.json', 'w') as f:
                json.dump(config, f, indent=2)
            print(f"\n✅ Configuración actualizada con región: {endpoint}")
            break
        else:
            error_code = response.get('code')
            error_msg = response.get('msg', 'Unknown error')
            print(f"❌ Error {error_code}: {error_msg}")
            
    except Exception as e:
        print(f"❌ Excepción: {e}")

print("\n" + "=" * 60)
