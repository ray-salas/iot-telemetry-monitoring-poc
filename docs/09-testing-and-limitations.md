# Testing and Limitations

## Current reported status

| Test area | Status | Evidence |
|---|---|---|
| ESP32 Wi-Fi and MQTT connection | Reported working | Original firmware supplied; execution log not supplied |
| Periodic JSON publishing | Reported working | Firmware logic supplied |
| MQTT broker receipt | Reported working | Original broker config supplied; broker logs not supplied |
| Telegraf MQTT consumption | Reported integrated | Telegraf config supplied; logs not supplied |
| InfluxDB writes | Reported integrated | Output config supplied; query result not supplied |
| Grafana visualization | Partially documented | One dashboard screenshot reported |
| Mobile notification arrival | Evidence available | Phone screenshots reported |
| Twilio TTS / voice-call path | Not verified | Source, TwiML, call logs, and TTS evidence not supplied |
| Kubernetes deployment | Not implemented | No manifests supplied |

## Test plan

1. Publish one synthetic MQTT payload and confirm broker receipt.
2. Confirm Telegraf consumes the topic and reports successful output.
3. Query InfluxDB for measurement `esp32_evento` and inspect actual field/tag types.
4. Confirm Grafana panels show the same test values.
5. Disconnect and reconnect the ESP32 Wi-Fi network; observe recovery behavior.
6. Restart Mosquitto and observe whether the ESP32 reconnects.
7. Test malformed JSON and unexpected field values.
8. Record timestamps, software versions, expected results, actual results, and logs.

## Known limitations and open questions

- Exact ESP32 board variant is unknown.
- Exact current sensor model is unknown.
- Voltage-divider resistor values and schematic are missing.
- Sensor calibration and ADC conversion accuracy are unverified.
- MQTT firmware sample has no TLS or application-level offline buffering.
- No formal reliability, throughput, or load test results have been supplied.
- Grafana dashboard export and exact panel queries are missing.
- Twilio, Amazon Polly, TTS and voice-call processing have not been documented.
- The exact cloud provider, host hardening, firewall policy, and proxy routing are unconfirmed.

## Future work

- Add an authenticated and TLS-protected MQTT profile.
- Add device-side reconnection and bounded local buffering tests.
- Add automated integration tests for broker-to-database ingestion.
- Export and document the Grafana dashboard.
- Add Kubernetes as a separately tested deployment option, if it provides a useful learning objective.
