#!/usr/bin/env python3
"""
Tuya Cloud -> MQTT bridge (example)

This is a template FastAPI service that uses the Tuya IoT SDK (if available)
to control a device via Tuya Cloud and publish telemetry to an MQTT broker.

Security notes:
- Store your client id/secret in `tuya_cloud_config.json` or in environment variables.
- Do NOT commit credentials to version control.

Usage:
1. Create `tuya_cloud_config.json` from `tuya_cloud_config.json.sample` and fill values.
2. Install requirements: pip3 install -r requirements-tuya.txt
3. Run: uvicorn tuya_cloud_bridge:app --host 0.0.0.0 --port 8081

Endpoints provided (example):
- POST /api/device/{device_id}/switch  {"switch":1, "value":true}
- GET  /api/device/{device_id}/status  -> returns last-known telemetry/status

This script will also poll the device periodically and publish telemetry to MQTT topics.
"""

import os
import json
import time
import threading
import logging
from typing import Optional

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

# try to import Tuya SDK (optional). If not present, the service will raise helpful error.
try:
    from tuya_connector import TuyaOpenAPI
    TUYA_SDK_AVAILABLE = True
except Exception:
    TUYA_SDK_AVAILABLE = False

try:
    import paho.mqtt.client as mqtt
except Exception:
    mqtt = None

# Config file locations to try
CONFIG_PATHS = [
    os.path.join(os.getcwd(), 'tuya_cloud_config.json'),
    os.path.expanduser('~/.tuya/tuya_cloud_config.json')
]

DEFAULT_POLL_INTERVAL = 10

logging.basicConfig(level=logging.INFO, format='%(asctime)s %(levelname)s %(message)s')
logger = logging.getLogger('tuya-cloud-bridge')

app = FastAPI(title='Tuya Cloud Bridge (example)')

class SwitchCommand(BaseModel):
    switch: int
    value: bool

class TuyaBridge:
    def __init__(self):
        self.config = self._load_config()
        self.device_id = self.config.get('device_id')
        self.client_id = self.config.get('client_id')
        self.client_secret = self.config.get('client_secret')
        self.region = self.config.get('region')
        self.poll_interval = int(self.config.get('poll_interval', DEFAULT_POLL_INTERVAL))
        self.mqtt_cfg = self.config.get('mqtt', {})

        if not (self.client_id and self.client_secret and self.region and self.device_id):
            raise RuntimeError('Tuya cloud credentials / device_id missing in configuration')

        if not TUYA_SDK_AVAILABLE:
            raise RuntimeError('Tuya SDK not installed. Install it with: pip install tuya-connector-python')

        if mqtt is None:
            raise RuntimeError('paho-mqtt not installed. Install it with: pip install paho-mqtt')

        # Create Tuya API client
        logger.info('Creating TuyaOpenAPI client...')
        self.api = TuyaOpenAPI(self.region, self.client_id, self.client_secret)
        self.api.connect()

        # Setup MQTT
        self.mqtt_client = mqtt.Client(client_id='tuya-cloud-bridge')
        if self.mqtt_cfg.get('user'):
            self.mqtt_client.username_pw_set(self.mqtt_cfg.get('user'), self.mqtt_cfg.get('password'))
        self.mqtt_client.connect(self.mqtt_cfg.get('broker', '127.0.0.1'), int(self.mqtt_cfg.get('port', 1883)))
        self.mqtt_client.loop_start()

        # In-memory last status
        self.last_status = {}

        # Start polling thread
        self.stop_event = threading.Event()
        self.poll_thread = threading.Thread(target=self._poll_loop, daemon=True)
        self.poll_thread.start()

    def _load_config(self):
        for p in CONFIG_PATHS:
            if os.path.isfile(p):
                logger.info(f'Using config file: {p}')
                with open(p, 'r') as f:
                    return json.load(f)
        raise RuntimeError('Configuration file not found. Copy tuya_cloud_config.json.sample -> tuya_cloud_config.json and fill it')

    def _poll_loop(self):
        logger.info('Starting poll loop (calls Tuya Cloud periodically)')
        while not self.stop_event.is_set():
            try:
                self.poll_once()
            except Exception as e:
                logger.exception('Error during poll_once: %s', e)
            time.sleep(self.poll_interval)

    def poll_once(self):
        """Fetch device status from Tuya Cloud and publish to MQTT."""
        # Using tuya-connector-python SDK
        path = f'/v1.0/devices/{self.device_id}/status'
        resp = self.api.get(path)
        
        if not resp or not resp.get('success'):
            logger.warning('Failed to get device status: %s', resp)
            return

        result = resp.get('result', [])
        
        # Parse status list into dps dict
        dps = {}
        for item in result:
            code = item.get('code')
            value = item.get('value')
            if code:
                dps[code] = value

        self.last_status = dps

        # Publish to MQTT topics
        base = self.mqtt_cfg.get('base_topic', 'home/lab/tuya')
        
        # Publish individual codes
        for k, v in dps.items():
            topic = f"{base}/{k}"
            # convert booleans true/false to ON/OFF when appropriate
            if isinstance(v, bool):
                payload = 'ON' if v else 'OFF'
            else:
                payload = str(v)
            self.mqtt_client.publish(topic, payload, qos=0, retain=True)

        # Publish consolidated telemetry for easy consumption
        # Format power measurements nicely
        measurements = {}
        if 'cur_power' in dps:
            measurements['power'] = dps['cur_power']  # watts
        if 'cur_voltage' in dps:
            measurements['voltage'] = dps['cur_voltage'] / 10.0  # convert to volts
        if 'cur_current' in dps:
            measurements['current'] = dps['cur_current'] / 1000.0  # convert to amps
        
        if measurements:
            self.mqtt_client.publish(f"{base}/measurements", json.dumps(measurements), qos=0, retain=False)

        logger.info('Published Tuya device status to MQTT base=%s (power=%sW)', base, measurements.get('power', 'N/A'))

    def set_switch(self, switch: int, value: bool):
        """Send a control command to Tuya Cloud for a switch.
        Switch numbers 1-6 map to switch_1 through switch_6.
        Switch number 7 maps to switch_usb1.
        """
        # Map switch number to DPS code
        if switch == 7:
            dps_code = 'switch_usb1'
        elif 1 <= switch <= 6:
            dps_code = f'switch_{switch}'
        else:
            raise ValueError(f'Invalid switch number: {switch}. Must be 1-7.')
        
        # Send command using tuya-connector-python API
        path = f'/v1.0/devices/{self.device_id}/commands'
        payload = {"commands": [{"code": dps_code, "value": value}]}
        resp = self.api.post(path, payload)
        
        if resp and resp.get('success'):
            logger.info('Switch %s set to %s successfully', dps_code, value)
        else:
            logger.warning('Failed to set switch: %s', resp)
        
        # Poll once after command to update state
        time.sleep(1)
        self.poll_once()
        return resp

    def shutdown(self):
        logger.info('Shutting down TuyaBridge...')
        self.stop_event.set()
        try:
            self.mqtt_client.loop_stop()
            self.mqtt_client.disconnect()
        except Exception:
            pass

bridge: Optional[TuyaBridge] = None

@app.on_event('startup')
def startup_event():
    global bridge
    try:
        bridge = TuyaBridge()
    except Exception as e:
        logger.exception('Failed to start TuyaBridge: %s', e)
        # don't crash the app, but subsequent endpoints will raise

@app.on_event('shutdown')
def shutdown_event():
    if bridge:
        bridge.shutdown()

@app.get('/api/health')
def health():
    return {'status': 'ok', 'tuya_bridge': bridge is not None}

@app.get('/api/device/{device_id}/status')
def device_status(device_id: str):
    if not bridge:
        raise HTTPException(status_code=503, detail='Bridge not available')
    if device_id != bridge.device_id:
        raise HTTPException(status_code=404, detail='Unknown device')
    return {'device_id': device_id, 'dps': bridge.last_status}

@app.post('/api/device/{device_id}/switch')
def device_switch(device_id: str, cmd: SwitchCommand):
    if not bridge:
        raise HTTPException(status_code=503, detail='Bridge not available')
    if device_id != bridge.device_id:
        raise HTTPException(status_code=404, detail='Unknown device')
    try:
        resp = bridge.set_switch(cmd.switch, cmd.value)
        return {'ok': True, 'resp': resp}
    except Exception as e:
        logger.exception('Error sending switch command: %s', e)
        raise HTTPException(status_code=500, detail=str(e))

# Quick CLI runner for testing without uvicorn (not recommended for production)
if __name__ == '__main__':
    import uvicorn
    uvicorn.run('tuya_cloud_bridge:app', host='0.0.0.0', port=8081, reload=False)
