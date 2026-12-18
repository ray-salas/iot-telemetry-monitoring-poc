output "instance_name" {
  description = "Name of the created Compute Engine instance."
  value       = google_compute_instance.iot_telemetry.name
}

output "external_ip" {
  description = "Ephemeral external IPv4 address of the instance."
  value       = google_compute_instance.iot_telemetry.network_interface[0].access_config[0].nat_ip
}

output "ssh_command" {
  description = "Command to connect using gcloud and OS Login."
  value       = "gcloud compute ssh ${google_compute_instance.iot_telemetry.name} --zone ${var.zone} --project ${var.project_id}"
}

output "web_endpoints" {
  description = "HTTP and HTTPS endpoints. They remain restricted to admin_source_cidr by the firewall rules."
  value = {
    http  = "http://${google_compute_instance.iot_telemetry.network_interface[0].access_config[0].nat_ip}"
    https = "https://${google_compute_instance.iot_telemetry.network_interface[0].access_config[0].nat_ip}"
  }
}
