# System Architecture

## Logical data flow

```mermaid
flowchart TD
    A[ESP32 node\nDigital and analog inputs] -->|Wi-Fi / MQTT JSON| B[Mosquitto broker]
    B -->|Subscribe: alerta/#| C[Telegraf MQTT consumer]
    C -->|InfluxDB v2 output| D[(InfluxDB\norg: iot-org\nbucket: alertas)]
    D --> E[Grafana dashboards]
    F[Nginx Proxy Manager] -. optional reverse proxy .-> E
```

## Component responsibilities

### ESP32

Reads six digital inputs and three analog channels, constructs a JSON payload, and publishes it every five seconds. The supplied firmware uses device ID `esp32-02`, sanitized central identifier `LAB-01`, and topic `alerta/esp32-02`.

### Mosquitto

Receives MQTT messages from the ESP32 and provides topic-based message distribution. The original supplied configuration allowed anonymous access on port 1883. The sanitized template changes that behavior and requires a password file. TLS is not configured in the template; do not expose it to the public Internet without additional controls.

### Telegraf

Subscribes to `alerta/#`, parses incoming JSON, adds the MQTT topic as a tag, extracts `device_id` and `central` as tags, and writes points to InfluxDB v2.

### InfluxDB

Stores time-series measurements in organization `iot-org` and bucket `alertas`.

### Grafana

Queries InfluxDB and displays measurements. One screenshot is reported to exist. Add it to `assets/screenshots/` only after redacting internal details and confirming the screenshot's meaning.

### Nginx Proxy Manager

The Compose file includes the service and its ports. The actual proxy-host configuration and whether Grafana is routed through it must be verified before describing that access path as implemented.

## Data flow timing

- ESP32 publish interval: 5 seconds (from supplied firmware).
- Telegraf agent interval: 10 seconds (from supplied configuration).

The meaning of Telegraf's `interval` for this MQTT input should not be misrepresented as an MQTT poll interval; MQTT is event-driven. Validate actual write and dashboard update timing in a running system.
