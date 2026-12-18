locals {
  instance_network_tag = "iot-telemetry-poc"
  admin_tcp_ports        = ["22", "80", "443"]
}

resource "google_compute_instance" "iot_telemetry" {
  project                   = var.project_id
  name                      = var.instance_name
  zone                      = var.zone
  machine_type              = var.machine_type
  tags                      = [local.instance_network_tag]
  allow_stopping_for_update = true
  deletion_protection       = false

  boot_disk {
    auto_delete = true

    initialize_params {
      image = "debian-cloud/debian-12"
      size  = var.boot_disk_size_gb
      type  = "pd-balanced"
    }
  }

  network_interface {
    network = var.network_name

    # Assign an ephemeral external IPv4 address for controlled remote testing.
    access_config {}
  }

  # Use OS Login instead of embedding a local SSH key path or public key in Terraform.
  # The operator still needs the appropriate OS Login IAM role on this project/VM.
  metadata = {
    enable-oslogin = "TRUE"
  }

  labels = {
    application = "iot-telemetry-poc"
    managed_by  = "terraform"
    environment = "lab"
  }
}
