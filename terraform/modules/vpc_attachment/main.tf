# ==============================================================================
# Module: vpc_attachment
# Links an application service project to the central Shared VPC host project.
# ==============================================================================

variable "host_project_id"    { type = string }
variable "service_project_id" { type = string }
variable "subnet_name"        { type = string }

# Attaches the application project as a Shared VPC service project.
# The host project retains ownership of the subnet; this project consumes it.
resource "google_compute_shared_vpc_service_project" "attach" {
  host_project    = var.host_project_id
  service_project = var.service_project_id
}

# Outputs expose the network and subnet self-links for downstream modules.
output "network_id" {
  value       = "projects/${var.host_project_id}/global/networks/shared-vpc"
  description = "Self-link of the Shared VPC network in the host project"
}

output "subnet_id" {
  value       = "projects/${var.host_project_id}/regions/asia-southeast1/subnetworks/${var.subnet_name}"
  description = "Self-link of the environment-specific subnet"
}
