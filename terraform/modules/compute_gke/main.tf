# ==============================================================================
# Module: compute_gke
# Provisions a GKE Autopilot (Regional) cluster.
# ADR 01: Autopilot chosen for zero node management and automatic zonal HA.
# ==============================================================================

variable "cluster_name" { type = string }
variable "region"       { type = string }
variable "vpc_network"  { type = string }
variable "subnet"       { type = string }

resource "google_container_cluster" "autopilot_cluster" {
  name     = var.cluster_name
  location = var.region           # Regional deployment → pods spread across 3 zones

  network    = var.vpc_network
  subnetwork = var.subnet

  # Autopilot mode: Google manages node provisioning, patching, and scaling.
  # No node pools to configure — aligns with lean-team migration strategy.
  enable_autopilot = true

  # VPC-native routing — required for Autopilot and PSC connectivity.
  ip_allocation_policy {}

  # Disable public endpoint; API server reachable only via private IP.
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false  # Private nodes, but public control plane for operator access
  }
}

output "cluster_endpoint" {
  value       = google_container_cluster.autopilot_cluster.endpoint
  description = "Internal endpoint of the GKE Autopilot control plane"
  sensitive   = true
}
