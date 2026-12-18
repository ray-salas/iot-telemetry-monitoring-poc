# Security Considerations

## Issues identified in supplied configuration

The original snippets shared by the project owner contained credentials and an anonymous MQTT listener. The sanitized starter package removes the literal secrets and changes the Mosquitto template to require authentication.

If any credentials shared in chat or used in the original config are real and remain active, rotate them immediately.

## Required safeguards before public publication

- Keep `.env`, local `secrets.h`, MQTT password files, certificates, and private keys out of Git.
- Use unique generated credentials; never use sample values in a deployed environment.
- Disable anonymous MQTT access.
- Apply topic-level ACLs so devices can publish only to their own topics.
- Configure MQTT over TLS for untrusted networks and validate the server certificate in the ESP32 client.
- Restrict broker access using firewall rules and network controls.
- Do not expose InfluxDB or Grafana admin ports unnecessarily.
- Change default administrative credentials.
- Restrict Nginx Proxy Manager's administrative interface (port 81).
- Pin tested container versions before publishing a reproducible release.
- Review images, logs, screenshots, and Git history for secrets and identifying details.

## Limitations of this template

The supplied firmware currently uses `WiFiClient` and unencrypted MQTT on port 1883. The template's password requirement is an improvement over anonymous access but is not a substitute for TLS on an Internet-facing network. A secure TLS implementation requires firmware changes, broker certificates, and end-to-end testing.

## Publication checklist

- [ ] Rotate any exposed active credentials.
- [ ] Search repository files for passwords, tokens, keys, IPs, phone numbers, and internal hostnames.
- [ ] Confirm `.gitignore` excludes local secrets.
- [ ] Check Git history before making the repository public.
- [ ] Redact dashboard and phone screenshots.
- [ ] Obtain authorization before publishing any employer-derived information.
