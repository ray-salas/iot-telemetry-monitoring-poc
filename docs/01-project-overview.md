# Project Overview

## Goal

Develop and document an independent proof of concept for collecting, transporting, storing, and visualizing telemetry from ESP32-based sensor nodes.

## Problem context

Distributed equipment produces operational signals that are useful only when they can be collected consistently, transported reliably, stored with timestamps, and presented in a form that supports inspection. This PoC demonstrates one small end-to-end telemetry path.

This project is educational and independent. It is not a representation or copy of any employer's production network.

## Scope

In scope:
- ESP32 sensor input acquisition.
- JSON telemetry payload construction.
- MQTT message transport.
- Telegraf MQTT ingestion and JSON parsing.
- InfluxDB time-series storage.
- Grafana visualization.
- Containerized deployment using Docker Compose.

Out of scope for the current verified PoC:
- Kubernetes deployment.
- AWS IoT Core integration.
- Production-grade high availability or disaster recovery.
- Verified predictive analytics or machine-learning models.
- Twilio voice/TTS workflows.
- Any employer-specific system integration.

## Reported implementation status

The project owner reports that the ESP32 and Docker-based stack functioned in the original environment. A candidate Grafana dashboard screenshot and phone notification screenshots were supplied separately, but are not included in the public draft pending redaction and publication-rights review. The sanitized repository itself has not been independently executed or validated yet.
