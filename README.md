# Traffic Monitor enviroplus-monitor
[Pimoroni Enviro+ air quality monitor sensors](https://shop.pimoroni.com/products/enviro-plus) for the open source [Traffic Monitor](https://www.trafficmonitor.ai) project at [glossyio/traffic-monitor](https://github.com/glossyio/traffic-monitor).

Based on the amazing work at [roscoe81/enviro-monitor](https://github.com/roscoe81/enviro-monitor) (cloned from 
[73a8e02](https://github.com/roscoe81/enviro-monitor/commit/73a8e02923434d8c7555ff91899c8f04f73aaf47), version `8.2 Gen`) and the manufactuer's repo at [pimoroni/enviroplus-python](https://github.com/pimoroni/enviroplus-python).
- Updated 2026-07-23 for Commit [3d42c22](https://github.com/roscoe81/enviro-monitor/commit/3d42c225f027f223785a4d86a9cffdd640ac3722)

# Installation
1. Run `sudo apt update && sudo apt install -y git`
1. Run `git clone https://github.com/greendormer/enviroplus-monitor enviroplus-monitor` 
1. Run `bash enviroplus-monitor/setup.sh`

`setup.sh` adds `dtoverlay=spi0-2cs,no_miso` to `config.txt`. Without it, SPI holds GPIO 9, which the screen needs, and on a Raspberry Pi 5 the service won't start.

You will need Traffic Monitor v0.3.0 or greater to feed data into your TM.

# Config settings for TM
Relevant settings for Python script to interact with the Traffic Monitor Node-RED instance.

See [config_readme.md](config_readme.md) for table with full description and TM defaults.  Minimum required TM config fields also listed below:

## Configure MQTT communications settings
- `"enable_send_data_to_homemanager": true` in order to send MQTT payloads to specified broker
- `"mqtt_broker_name": "localhost"` to send to Node-RED MQTT broker (assumes port 1883)
- `"indoor_outdoor_function": "Outdoor"` to utilize `outdoor_mqtt_topic`
- `"enable_display": false` since the AQ sensor will be in an enclosure
- `"outdoor_mqtt_topic": "aq/readings"` for message topic
- `"serial_port": "/dev/ttyAMA0"`: Allows the serial port of the particle sensor to be specified. Typically set to "/dev/ttyAMA0" for older model Raspberry Pis or "/dev/ttyS0" for newer models. It can be completely omitted (including the "serial_port" key) and the particle sensor library will use its default serial port setting ("/dev/ttyAMA0").
## Configure deployment-specific settings
These need to be configured per-deployment for your location.  They are utilized by the [Astral package]([url](https://astral.readthedocs.io/en/stable/index.html)) for calculating the times of various aspects of the sun and phases of the moon.

```
    "altitude": 49,
    "city_name": "Portland",
    "time_zone": "America/Los_Angeles",
    "custom_locations": [
        "Portland, United States of America, America/Los_Angeles, 45.52, -122.681944"
    ]
```
