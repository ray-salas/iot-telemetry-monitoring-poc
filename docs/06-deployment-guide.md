# Deployment Guide

## Important status

The files in this folder are sanitized templates prepared from configuration snippets shared by the project owner. They have not been executed or validated against the original cloud host. Google Cloud Compute Engine is the target for the next test deployment. Compare these templates with the original working files before replacing anything.

## Prerequisites

- Docker Engine and Docker Compose plugin.
- A host suitable for running the services.
- An ESP32 development environment with the ESP32 Arduino core.
- PubSubClient library installed for the firmware.
- Local secret values created by the maintainer.

## Configure local environment

1. Copy `.env.example` to `.env` in the repository root.
2. Generate unique values for all passwords and tokens.
3. Copy `deploy/mosquitto/mosquitto.conf.example` to `deploy/mosquitto/mosquitto.conf`.
4. Copy `deploy/mosquitto/acl.example` to `deploy/mosquitto/acl` and adapt topic permissions.
5. Create a Mosquitto password file using the `mosquitto_passwd` utility, then place it at `deploy/mosquitto/password_file` (this file is ignored by Git).
6. Create a local firmware header from `firmware/esp32-node/include/secrets.example.h`, naming the copy `secrets.h`. The real file is ignored by Git.
7. Configure broker host, Wi-Fi credentials, and MQTT credentials in that local header.

## Review before startup

The Compose template maps MQTT port 1883 and does not configure TLS. Use only in a controlled environment with suitable firewall restrictions. For a public Internet-facing deployment, implement TLS (typically port 8883), certificate validation on the ESP32, authentication, ACLs, and ingress restrictions before use.

The Nginx Proxy Manager admin interface is bound to `127.0.0.1:81` in this template. Access it through a controlled SSH tunnel; do not publish the admin interface directly. The Terraform firewall example keeps port 81 closed.

## Start services

From the repository root:

```bash
docker compose --env-file .env -f deploy/docker-compose/docker-compose.yml config
docker compose --env-file .env -f deploy/docker-compose/docker-compose.yml up -d
```

Inspect service status and logs:

```bash
docker compose --env-file .env -f deploy/docker-compose/docker-compose.yml ps
docker compose --env-file .env -f deploy/docker-compose/docker-compose.yml logs -f telegraf
```

## Validate the pipeline

1. Confirm the broker accepts an authenticated test client.
2. Publish a synthetic JSON message to `alerta/test-device`.
3. Confirm Telegraf logs show successful consumption and output.
4. Query InfluxDB and verify the measurement, tags, fields, and timestamp.
5. Confirm Grafana can query the bucket and render a panel.
6. Test from the ESP32 only after the broker and firmware credentials are configured.

Document actual results and timestamps in the testing page. Do not mark a stage as passed based only on a configuration file existing.
