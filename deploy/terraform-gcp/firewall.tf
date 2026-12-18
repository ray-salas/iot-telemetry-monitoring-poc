# Allow only the operator's workstation to access SSH and the HTTP/HTTPS
# entry points. Port 81 is intentionally not exposed by this firewall: the
# Compose file binds Nginx Proxy Manager's admin UI to 127.0.0.1 on the VM.
resource "google_compute_firewall" "allow_operator_access" {
  project     = var.project_id
  name        = "${var.instance_name}-allow-operator"
  description = "Allow SSH and web entry points only from the configured operator IPv4 address."
  network     = var.network_name
  direction   = "INGRESS"
  priority    = 800

  source_ranges = [var.admin_source_cidr]
  target_tags   = [local.instance_network_tag]

  allow {
    protocol = "tcp"
    ports    = local.admin_tcp_ports
  }
}

# MQTT stays closed unless a stable ESP32 public egress IPv4 /32 is supplied.
# This source can differ from the operator workstation's IP.
resource "google_compute_firewall" "allow_mqtt_from_device_network" {
  count = var.mqtt_source_cidr == null ? 0 : 1

  project     = var.project_id
  name        = "${var.instance_name}-allow-mqtt-device"
  description = "Allow MQTT only from the explicitly configured ESP32 egress IPv4 address."
  network     = var.network_name
  direction   = "INGRESS"
  priority    = 800

  source_ranges = [var.mqtt_source_cidr]
  target_tags   = [local.instance_network_tag]

  allow {
    protocol = "tcp"
    ports    = [tostring(var.mqtt_port)]
  }
}

# The default VPC comes with broad ingress rules (including SSH, RDP, ICMP and
# internal-VPC access). This higher-priority, tag-scoped IPv4 deny rule makes
# the VM an allowlist: only the explicit allow rules above can admit traffic.
# Lower numeric priority values take precedence in VPC firewall evaluation.
resource "google_compute_firewall" "deny_all_other_ipv4_ingress" {
  project     = var.project_id
  name        = "${var.instance_name}-deny-all-other-ingress"
  description = "Deny all other IPv4 ingress to the tagged IoT PoC VM."
  network     = var.network_name
  direction   = "INGRESS"
  priority    = 900

  source_ranges = ["0.0.0.0/0"]
  target_tags   = [local.instance_network_tag]

  deny {
    protocol = "all"
  }
}
