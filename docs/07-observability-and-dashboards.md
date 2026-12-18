# Observability and Dashboards

## Available evidence

A candidate Grafana screenshot was supplied separately from this starter package. It contains a site/central name, an RPU identifier, customer-related information, capacity values, and operational status. It is therefore not included in the public draft. Do not publish the original image. Add a separately redacted copy to `assets/screenshots/` only after confirming that its disclosure is authorized and that no sensitive details remain.

## Dashboard documentation template

For each dashboard or panel, record:

| Item | Description |
|---|---|
| Panel name | Exact title visible in Grafana |
| Measurement | Actual InfluxDB measurement name |
| Field | Actual field queried |
| Aggregation | Query function / window, if any |
| Tags / filters | Device, central, topic, or other filters |
| Purpose | What operational question the panel answers |
| Validation | How the displayed value was checked |

Do not invent panel names or metrics. Use the screenshot and dashboard export, if available, to reconstruct exact queries.

## Alert evidence

The owner also has screenshots of notifications received on a phone. These may demonstrate delivery of a notification, but they do not by themselves prove the internal Twilio processing path, TTS generation, outbound voice calling, or call completion. Keep alert screenshots separate from the verified data pipeline unless the integration is evidenced and documented.
