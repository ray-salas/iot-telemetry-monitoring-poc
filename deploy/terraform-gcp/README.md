# Google Cloud VM deployment with Terraform

This example provisions **one Debian 12 Compute Engine VM** in the existing `default` VPC network and creates narrowly scoped ingress firewall rules for the IoT Telemetry Monitoring PoC Docker Compose stack.

It does not install Docker, deploy Compose, create a new VPC, or configure application credentials. Those steps are covered by the deployment guide. Keeping provisioning and application deployment separate makes the infrastructure easier to review and reproduce.

## What it creates

- One Compute Engine VM (`e2-medium` by default) with a 30 GB balanced persistent boot disk.
- One ephemeral external IPv4 address.
- One network tag: `iot-telemetry-poc`.
- An IPv4 ingress allowlist: TCP 22, 80 and 443 **only from `admin_source_cidr`**; optional MQTT from a separate `mqtt_source_cidr`; all other IPv4 ingress is denied for the tagged VM. Port 81 is bound to VM loopback by Compose and is reached through an SSH tunnel, not an external firewall rule.
- MQTT ingress is closed by default. If `mqtt_source_cidr` is supplied, the configured MQTT port is allowed only from that single IPv4 address; other IPv4 sources are explicitly denied.
- OS Login enabled on the VM; no local SSH-key path or private key is stored in Terraform.

## Why the firewall uses an allowlist plus a deny-all rule

The Google Cloud `default` VPC is pre-populated with ingress rules. These include broad rules for SSH, RDP, ICMP, and internal VPC traffic. A narrow SSH allow rule alone would not remove the pre-existing broad SSH rule.

This example creates explicit allow rules at priority `800` for the operator's `/32` and (optionally) the ESP32's separate `/32`. A tag-scoped deny rule for all other IPv4 ingress follows at priority `900`. In Google Cloud VPC firewall rules, a lower numeric priority has higher precedence. All rules target only the `iot-telemetry-poc` network tag, so they do not change access to other VMs in the default VPC.

This is an IPv4 allowlist. If IPv6 ingress is later enabled for the VM, add and test equivalent IPv6 controls. Also review organization/folder hierarchical firewall policies and any network firewall policies before applying; policies at a higher evaluation scope can affect the result.

## Port mapping

| TCP port | Purpose | Source |
|---|---|---|
| 22 | SSH / OS Login | `admin_source_cidr` only |
| 80 | Nginx Proxy Manager HTTP entry point | `admin_source_cidr` only |
| 443 | Nginx Proxy Manager HTTPS entry point | `admin_source_cidr` only |
| 81 | Nginx Proxy Manager administration UI | Not exposed externally; Compose binds to `127.0.0.1`; use an SSH tunnel |
| 1883 | Current plain MQTT listener | Closed unless `mqtt_source_cidr` is set |
| 8883 | MQTT over TLS, if configured in the application | Closed unless configured and `mqtt_port` is changed |

InfluxDB (8086), Grafana (3000), and Telegraf are not opened as GCP ingress ports in this example. The supplied Compose configuration does not publish those ports to the VM host; they communicate over the Docker network. If access to Grafana is required, route it through a properly configured reverse proxy or bind it to VM loopback and use a temporary SSH tunnel. Do not expose InfluxDB directly to the internet.

**MQTT warning:** the original lab configuration uses anonymous MQTT on TCP 1883. Do not expose that configuration broadly. For internet-based ESP32 testing, first configure broker authentication, topic ACLs and TLS (normally TCP 8883), then set `mqtt_source_cidr` to the ESP32 network's stable public egress IP. The ESP32's public egress IP may differ from the workstation's IP. If both devices use the same router, they may share the same public IPv4 address, but verify this rather than assuming it.

## Prerequisites

- A Google Cloud project with billing enabled.
- The Compute Engine API enabled.
- The existing VPC network named `default` (this example does not create it).
- Permissions to create Compute Engine instances and VPC firewall rules.
- WSL 2 with Ubuntu on Windows, or another supported Linux/macOS terminal.
- Terraform CLI and Google Cloud CLI (`gcloud`).
- An account with OS Login access to the project/VM. The project administrator must grant the required OS Login IAM role; `roles/compute.osLogin` permits login and `roles/compute.osAdminLogin` grants administrative login when sudo access is required.

## Windows setup using WSL 2

In an elevated PowerShell terminal:

```powershell
wsl --install -d Ubuntu
```

Restart Windows if prompted, open Ubuntu, and complete the initial Linux user setup. Install Terraform and Google Cloud CLI inside Ubuntu using their official installation instructions:

- [Install WSL](https://learn.microsoft.com/windows/wsl/install)
- [Install Terraform](https://developer.hashicorp.com/terraform/install)
- [Install Google Cloud CLI](https://cloud.google.com/sdk/docs/install)

Run Terraform and `gcloud` from the WSL Ubuntu terminal, not from a mixture of Windows and Linux paths.

## Authentication and project setup

Authenticate with Application Default Credentials (ADC), which Google recommends for Terraform local development:

```bash
gcloud init
gcloud auth application-default login
```

Enable the Compute Engine API (the account must have permission to enable services):

```bash
gcloud services enable compute.googleapis.com --project YOUR_GCP_PROJECT_ID
```

Confirm that the default VPC exists:

```bash
gcloud compute networks describe default --project YOUR_GCP_PROJECT_ID
```

## Configure and deploy

From this directory:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and replace **only** the project ID and the public testing IP placeholders. Keep the `/32` suffix. Set `mqtt_source_cidr` only if the ESP32 has a known, stable public egress IP and the MQTT listener has been hardened.

Then run:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Review the plan carefully before applying. Terraform creates billable cloud resources.

Get the IP address and SSH command:

```bash
terraform output
```

## Access the Nginx Proxy Manager administration UI

The Compose configuration maps port 81 to `127.0.0.1:81` on the VM. It is intentionally not exposed through the Google Cloud firewall. Create an SSH tunnel:

```bash
gcloud compute ssh iot-telemetry-poc --zone YOUR_ZONE --project YOUR_GCP_PROJECT_ID -- -L 8181:127.0.0.1:81
```

Then open `http://127.0.0.1:8181` on the workstation. Keep the SSH session open while using the UI.

## Application ports and source IPs

`admin_source_cidr` is the public IPv4 address of the operator's browser/workstation, not its private LAN address (for example, not `192.168.x.x`). It must be entered as a single-host CIDR, such as `203.0.113.10/32`.

`mqtt_source_cidr` is separate because the ESP32 may publish from a different internet connection. Leave it `null` until the device's public egress IP is known and the broker is secured. If the testing workstation and ESP32 share the same NAT gateway, the same `/32` may be used for both.

The firewall source IP must be updated if the operator's public IP changes. Re-run `terraform apply` after editing the variable. The `default` VPC's internal access is also blocked to this tagged VM by the deny-all rule; Docker service-to-service communication uses the local Docker bridge and does not rely on VPC ingress.

## Destroy test resources

When the lab is no longer needed:

```bash
terraform destroy
```

Check the plan before confirming. This removes the VM and Terraform-managed firewall rules. Back up any InfluxDB or Grafana data you need before destroying the VM.

## Terraform module layout

This directory is a Terraform **root module**. For this single-VM example, separate child modules for one VM and a few firewall rules would add indirection without meaningful reuse. If the project later grows to multiple environments, reusable VM profiles, or additional networks, extract those resources into child modules and call them from this root module.

## Limitations

- This is a lab deployment guide, not a production landing zone.
- It uses the existing default VPC by request; custom VPCs are generally more flexible for production.
- The VM receives an ephemeral external IP, which can change after stop/start or replacement.
- Docker and Docker Compose are installed separately; Terraform provisions only the VM and firewall rules.
- MQTT over plaintext 1883 is included only for controlled legacy testing. Prefer TLS on 8883 with authentication and ACLs.
- The HTTP/HTTPS endpoints are restricted to the testing IP by default. This is suitable for a private test, not a public demo for arbitrary visitors.
- Review Google Cloud pricing for the selected machine type, disk, external IPv4 address, network egress and storage before applying.
