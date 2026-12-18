# IoT Telemetry Monitoring PoC

**Independent Engineering Proof of Concept**

## 1. Background and Problem Statement

Internet Service Providers (ISPs) rely on supporting infrastructure to maintain service continuity across their facilities. This includes diesel generators, backup battery banks, UPS systems, and electrical power plants.

However, some legacy installations lack native telemetry capabilities or integration with centralized monitoring platforms. Although these systems may have local sensors and control mechanisms, their operational data is not always readily available for centralized monitoring and analysis.

This creates an observability gap: infrastructure components may operate independently without providing a unified view of their operational status.

One possible approach to addressing this limitation is to introduce an additional data acquisition layer using PLCs (Programmable Logic Controllers) and sensors, allowing legacy equipment to expose relevant operational parameters to modern monitoring platforms.

The following diagram illustrates a generic ISP network environment and provides context for the infrastructure monitoring challenge addressed by this project.

![Generic ISP network infrastructure context](assets/architecture/isp-network-context.webp)

*Figure 1. Generic ISP network infrastructure context. Illustrative diagram, not a representation of a specific provider's production network.*

## 2. Proposed Solution

This project presents an IoT telemetry monitoring proof of concept that demonstrates the collection, transportation, processing, storage, and visualization of telemetry data.

Using ESP32 devices as telemetry sources, MQTT for message transport, Telegraf for data ingestion, InfluxDB for time-series storage, and Grafana for visualization, the PoC demonstrates the foundations of a centralized observability pipeline.

The architecture illustrates an approach that can be extended to integrate telemetry from additional sources, including industrial controllers and legacy infrastructure systems. PLC integration is a potential extension, not a capability demonstrated by the current ESP32-based PoC.

## 3. IoT Solution Architecture

The implemented telemetry path is:

```mermaid
flowchart TD
    A[ESP32 telemetry node] -->|Wi-Fi / MQTT| B[Mosquitto broker]
    B -->|MQTT subscription| C[Telegraf]
    C -->|InfluxDB v2 output| D[(InfluxDB)]
    D --> E[Grafana]
    F[Nginx Proxy Manager] -. optional access layer .-> E
```

See [System Architecture](docs/04-system-architecture.md) for details.

## 4. Goals

- Collect digital and analog measurements from an ESP32 device.
- Publish structured telemetry messages over MQTT.
- Ingest and parse MQTT messages with Telegraf.
- Persist time-series data in InfluxDB.
- Visualize telemetry in Grafana.
- Document design decisions, deployment, testing, security considerations, and limitations.

## 5. Technology Stack

| Layer | Technology |
|---|---|
| Telemetry acquisition | ESP32 |
| Messaging | Eclipse Mosquitto / MQTT |
| Data ingestion | Telegraf |
| Time-series database | InfluxDB |
| Visualization | Grafana |
| Optional access layer | Nginx Proxy Manager |
| Infrastructure as Code | Terraform |
| Cloud example | Google Cloud |

## 6. Repository Layout

- `firmware/`: ESP32 Arduino firmware and a secrets template.
- `deploy/`: Docker Compose and service configuration templates.
- `docs/`: Engineering documentation.
- `assets/`: Diagrams and sanitized screenshots added by the maintainer.

## 7. Current Implementation Status

This status reflects information provided by the project owner; it has not been independently re-tested from this repository.

| Component | Reported status | Evidence currently available |
|---|---|---|
| ESP32 telemetry publishing | Functioning | Firmware source supplied |
| Mosquitto broker | Used in the previous working stack; next test deployment target is Google Cloud Compute Engine | Configuration supplied; new GCP deployment not yet verified |
| Telegraf ingestion | Integrated | Configuration supplied |
| InfluxDB storage | Integrated | Configuration supplied |
| Grafana dashboards | Owner-reported as functioning in the original environment | A reference screenshot was supplied separately; it is not included until privacy, confidentiality, and publication rights are reviewed |
| Mobile alerts | Owner-reported as received in the original environment | Phone screenshots are not included until redacted and reviewed |
| Twilio TTS and outbound-call flow | Not yet documented | No implementation evidence supplied yet |
| Kubernetes | Not implemented in this PoC | Future extension only |

## 8. Getting Started

The files under `deploy/` are **sanitized templates**, not a verified drop-in replacement for the original runtime configuration. Create local credentials from `.env.example`; do not commit them.

## 9. Scope and Disclaimer

This is an independent proof of concept for educational and engineering portfolio purposes. It is not a replica of any employer's production environment and contains no intended proprietary configurations, credentials, customer data, or operational telemetry.

The public PoC demonstrates selected concepts: embedded telemetry acquisition, MQTT messaging, time-series ingestion, storage, and visualization. It does **not** independently demonstrate every technology or workflow described in the owner's professional resume (for example, AWS IoT Core, Kubernetes, Twilio, Amazon Polly, or an LLM/RAG agent).

The current configuration is intended for controlled testing. The public repository is a separate educational PoC and is not a production deployment or a reproduction of an ISP's internal network. Production use would require additional security, availability, scaling, monitoring, backup, and operational controls.

## 10. Known Limitations

- Sensor models and calibration details are incomplete, especially the current sensor and voltage-divider design.
- The sample firmware contains placeholder secrets and requires a local `secrets.h` file.
- The supplied original Mosquitto setup allowed anonymous access; the template changes this and requires a password file. TLS is not yet configured.
- The original Docker image tags used `latest`; pin and test exact versions before publishing a reproducible release.
- A candidate dashboard screenshot was supplied separately, but it contains site and operational identifiers. It must not be published as-is. Any dashboard or mobile notification evidence must be reviewed, redacted, and approved for public release before adding it to `assets/`.
- Twilio, TTS, outbound call routing, AWS Lambda, and long-distance call behavior are not part of the verified PoC in this repository yet.

## 11. Dashboard Preview

The following screenshot shows the Grafana dashboard used to visualize telemetry collected by the IoT monitoring pipeline.

It provides a visual representation of the monitoring interface and the telemetry data available through the PoC.

<img width="232" height="232" alt="Dashboard" src="https://github.com/user-attachments/assets/f9c3152b-837b-45ae-812b-8c4bdc22974c" />

**Note:** This is a proof-of-concept demonstration, not a production monitoring platform. The screenshot has been sanitized to remove sensitive information.

## 12. Infrastructure as Code (Google Cloud)

A Terraform example is available in [`deploy/terraform-gcp/`](deploy/terraform-gcp/). It provisions one Debian VM in the existing `default` VPC. A tag-scoped IPv4 allowlist admits SSH and HTTP/HTTPS only from a user-supplied workstation `/32`; MQTT is closed by default and can optionally be allowed from a separate ESP32 egress `/32` after broker hardening. All other IPv4 ingress to that tagged VM is denied. Nginx Proxy Manager administration port 81 stays bound to VM loopback and is accessed through an SSH tunnel. See the [Terraform deployment guide](deploy/terraform-gcp/README.md) before applying.




