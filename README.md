# IoT Telemetry Monitoring PoC

**Independent Engineering Proof of Concept**

## Overview

This repository documents an independent IoT telemetry monitoring proof of concept. ESP32-based nodes collect digital and analog inputs, publish JSON telemetry through MQTT, and feed a time-series pipeline built with Eclipse Mosquitto, Telegraf, InfluxDB, and Grafana.

The project focuses on an understandable, reproducible end-to-end telemetry path using embedded firmware and containerized services.

## Goals

- Collect digital and analog measurements from an ESP32 device.
- Publish structured telemetry messages over MQTT.
- Ingest and parse MQTT messages with Telegraf.
- Persist time-series data in InfluxDB.
- Visualize telemetry in Grafana.
- Document design decisions, deployment, testing, security considerations, and limitations.

## Architecture

```mermaid
flowchart TD
    A[ESP32 telemetry node] -->|Wi-Fi / MQTT| B[Mosquitto broker]
    B -->|MQTT subscription| C[Telegraf]
    C -->|InfluxDB v2 output| D[(InfluxDB)]
    D --> E[Grafana]
    F[Nginx Proxy Manager] -. optional access layer .-> E
```

See [System Architecture](docs/04-system-architecture.md) for details.

## Repository layout

- `firmware/`: ESP32 Arduino firmware and a secrets template.
- `deploy/`: Docker Compose and service configuration templates.
- `docs/`: engineering documentation.
- `assets/`: diagrams and sanitized screenshots added by the maintainer.

## Current implementation status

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

## Getting started

The files under `deploy/` are **sanitized templates**, not a verified drop-in replacement for the original runtime configuration. Review `docs/06-deployment-guide.md` and `docs/08-security-considerations.md` before running them. Create local credentials from `.env.example`; do not commit them.

## Scope and disclaimer

This is an independent proof of concept for educational and engineering portfolio purposes. It is not a replica of any employer's production environment and contains no intended proprietary configurations, credentials, customer data, or operational telemetry.

The public PoC demonstrates selected concepts: embedded telemetry acquisition, MQTT messaging, time-series ingestion, storage, and visualization. It does **not** independently demonstrate every technology or workflow described in the owner's professional resume (for example, AWS IoT Core, Kubernetes, Twilio, Amazon Polly, or an LLM/RAG agent).

The current configuration is intended for controlled testing. The public repository is a separate educational PoC and is not a production deployment or a reproduction of an ISP's internal network. Production use would require additional security, availability, scaling, monitoring, backup, and operational controls.

## Known limitations

- Sensor models and calibration details are incomplete, especially the current sensor and voltage-divider design.
- The sample firmware contains placeholder secrets and requires a local `secrets.h` file.
- The supplied original Mosquitto setup allowed anonymous access; the template changes this and requires a password file. TLS is not yet configured.
- The original Docker image tags used `latest`; pin and test exact versions before publishing a reproducible release.
- A candidate dashboard screenshot was supplied separately, but it contains site and operational identifiers. It must not be published as-is. Any dashboard or mobile notification evidence must be reviewed, redacted, and approved for public release before adding it to `assets/`.
- Twilio, TTS, outbound call routing, AWS Lambda, and long-distance call behavior are not part of the verified PoC in this repository yet.

## Next steps

1. Validate the sanitized configs against the actual deployment.
2. Add a sanitized Grafana screenshot and describe what it proves.
3. Add a synthetic MQTT payload and an end-to-end test procedure.
4. Record exact hardware models and calibration assumptions.
5. Harden MQTT with authentication, ACLs, TLS, and network restrictions.
6. Consider Kubernetes only as a separately implemented and tested extension.

## Infrastructure as Code (Google Cloud)

A Terraform example is available in [`deploy/terraform-gcp/`](deploy/terraform-gcp/). It provisions one Debian VM in the existing `default` VPC. A tag-scoped IPv4 allowlist admits SSH and HTTP/HTTPS only from a user-supplied workstation `/32`; MQTT is closed by default and can optionally be allowed from a separate ESP32 egress `/32` after broker hardening. All other IPv4 ingress to that tagged VM is denied. Nginx Proxy Manager administration port 81 stays bound to VM loopback and is accessed through an SSH tunnel. See the [Terraform deployment guide](deploy/terraform-gcp/README.md) before applying.


## Publishing this repository

See the [GitHub publishing guide](docs/10-github-publishing-guide.md) for the repository setup, image placement, first commit, privacy review, and publication checklist. Private handoff notes and prompts are intentionally excluded from the public repository.
