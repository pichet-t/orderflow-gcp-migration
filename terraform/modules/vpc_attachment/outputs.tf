output "network_id" {
  value       = "projects/${var.host_project_id}/global/networks/shared-vpc"
  description = "Self-link of the Shared VPC network in the host project"
}

output "subnet_id" {
  value       = "projects/${var.host_project_id}/regions/asia-southeast1/subnetworks/${var.subnet_name}"
  description = "Self-link of the environment-specific subnet"
}
