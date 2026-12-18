# Data Model and MQTT

## Broker and topic

- Broker port in original configuration: 1883.
- Device topic: `alerta/esp32-02`.
- Telegraf subscription: `alerta/#`.
- Device ID: `esp32-02`.
- Central identifier in the sanitized example: `LAB-01`.

## Example payload

The following is a synthetic example based on the firmware field names. Values are illustrative, not measured data.

```json
{
  "device_id": "esp32-02",
  "central": "LAB-01",
  "puerta": 1,
  "rectificador": 1,
  "fusible": 1,
  "ge": 0,
  "temp": 25.4,
  "voltaje": 48.2,
  "corriente": 3.7,
  "cfe": 1,
  "baterias": 1
}
```

## Telegraf mapping

The supplied Telegraf configuration sets:

- Measurement name override: `esp32_evento`.
- `topic_tag = "topic"`.
- `tag_keys = ["device_id", "central"]`.
- JSON parsing for the payload.

The remaining numeric JSON values are expected to become fields under the configured JSON parser. Confirm the actual schema in InfluxDB after ingestion, including field types and timestamps.

## Topic design considerations

The current topic includes the device ID (`alerta/esp32-02`) while the payload repeats the device ID as a field/tag. This is acceptable for a small PoC, but the topic convention should be documented and kept consistent as more nodes are added.

## Reliability considerations

The supplied firmware uses PubSubClient's default publish behavior and does not visibly implement application-level acknowledgements, persistent buffering, or offline message replay. These are possible future improvements, not current capabilities.
