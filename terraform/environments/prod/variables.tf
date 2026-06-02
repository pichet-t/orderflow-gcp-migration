variable "project_id" {
  type        = string
  description = "The target GCP Project ID for OrderFlow Production"
}

variable "shared_vpc_host_project_id" {
  type        = string
  description = "The Project ID hosting the central Shared VPC network (network-prod-project)"
}

variable "prod_subnet_name" {
  type        = string
  description = "The specific subnetwork allocated for Production workloads inside the Shared VPC"
}

variable "region" {
  type        = string
  description = "The primary GCP region for all Production deployments"
  default     = "asia-southeast1"
}
