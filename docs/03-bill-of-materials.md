# Bill of Materials

## Hardware

| Item | Purpose | Details / status |
|---|---|---|
| ESP32 development board | Embedded telemetry node | Exact board variant to confirm |
| LM35 temperature sensor | Temperature input | Model identified by owner; circuit details to confirm |
| Voltage divider circuit | Voltage measurement | Resistor values and schematic not supplied |
| Current sensor | Current measurement | Exact sensor model not supplied |
| Digital input interfaces | Equipment state signals | Electrical isolation/conditioning details to confirm |
| Power supply | Power for node and sensors | Exact specifications not supplied |

## Software

| Component | Role |
|---|---|
| Arduino framework / ESP32 core | Firmware environment |
| PubSubClient | MQTT client library for ESP32 |
| Eclipse Mosquitto | MQTT broker |
| Telegraf | MQTT consumer and data forwarding |
| InfluxDB 2.x | Time-series storage |
| Grafana | Visualization |
| Docker Engine / Docker Compose | Container runtime and multi-service deployment |
| Nginx Proxy Manager | Reverse proxy / certificate management; actual usage to confirm |

## Reproducibility notes

Record exact board revision, sensor part numbers, library versions, container image tags, and calibration values after verifying them against the actual hardware and deployment. Do not infer specifications from generic component names.
