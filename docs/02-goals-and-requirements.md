# Goals and Requirements

## Functional requirements

1. Read the configured digital input signals.
2. Read analog channels used for temperature, voltage, and current measurements.
3. Associate each payload with a device identifier and central identifier.
4. Publish JSON telemetry to an MQTT topic at a configured interval.
5. Subscribe to the telemetry topic hierarchy using Telegraf.
6. Parse the JSON payload and forward points to InfluxDB.
7. Make stored measurements available to Grafana.

## Initial non-functional requirements

- Modularity: device firmware and backend services have separate responsibilities.
- Observability: the flow should be inspectable at the MQTT, ingestion, storage, and dashboard layers.
- Reproducibility: deployment and configuration should be documented.
- Security: secrets must not be committed; broker access must be authenticated and network-restricted before Internet exposure.
- Maintainability: use explicit service configuration and pin tested image versions before release.

## Known constraints

- Sensor models and calibration data are incomplete.
- The current project evidence includes one dashboard screenshot, not a complete Grafana export.
- TTS/voice-call processing details have not yet been supplied.
- The sanitized template is not proven to reproduce the original runtime without adjustment.
