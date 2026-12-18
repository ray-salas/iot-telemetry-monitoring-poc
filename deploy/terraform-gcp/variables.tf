variable "project_id" {
  description = "Google Cloud project ID where the PoC VM and firewall rules will be created."
  type        = string
}

variable "region" {
  description = "Google Cloud region for the VM."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Google Cloud zone for the VM."
  type        = string
  default     = "us-central1-a"
}

variable "network_name" {
  description = "Existing VPC network to use. This example intentionally targets the default network."
  type        = string
  default     = "default"
}

variable "instance_name" {
  description = "Name of the single Compute Engine instance."
  type        = string
  default     = "iot-telemetry-poc"
}

variable "machine_type" {
  description = "Compute Engine machine type. e2-medium is a starting point for a small multi-container lab; review pricing and workload needs."
  type        = string
  default     = "e2-medium"
}

variable "boot_disk_size_gb" {
  description = "Boot disk size in GB. Increase this if retaining substantial InfluxDB data."
  type        = number
  default     = 30

  validation {
    condition     = var.boot_disk_size_gb >= 20
    error_message = "Use at least 20 GB for this example; increase it based on telemetry retention needs."
  }
}

variable "admin_source_cidr" {
  description = "Your current public IPv4 address in /32 CIDR notation. SSH and HTTP/HTTPS entry points are restricted to this address. The Nginx Proxy Manager admin UI is loopback-only and accessed through an SSH tunnel."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.admin_source_cidr)) && can(regex("/32$", var.admin_source_cidr))
    error_message = "Provide one public IPv4 address with /32, for example 203.0.113.10/32. Do not use 0.0.0.0/0."
  }
}

variable "mqtt_source_cidr" {
  description = "Optional public IPv4 address of the ESP32 network in /32 CIDR notation. Leave null to keep MQTT closed at the GCP firewall. This is not necessarily the same as admin_source_cidr."
  type        = string
  default     = null

  validation {
    condition = var.mqtt_source_cidr == null || (
      can(cidrnetmask(var.mqtt_source_cidr)) && can(regex("/32$", var.mqtt_source_cidr))
    )
    error_message = "When set, mqtt_source_cidr must be one IPv4 address in /32 CIDR notation."
  }
}

variable "mqtt_port" {
  description = "MQTT listener port used by the current Compose example. Use 8883 after configuring TLS in Mosquitto and the ESP32 client."
  type        = number
  default     = 1883

  validation {
    condition     = contains([1883, 8883], var.mqtt_port)
    error_message = "mqtt_port must be 1883 (current lab setup) or 8883 (TLS-enabled setup)."
  }
}
