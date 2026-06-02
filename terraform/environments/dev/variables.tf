variable "project_id" {
  type        = string
  description = "The target GCP Project ID for OrderFlow Dev"
}

variable "shared_vpc_host_project_id" {
  type        = string
  description = "The Project ID hosting the central Shared VPC network"
}

variable "dev_subnet_name" {
  type        = string
  description = "The subnetwork allocated for Dev workloads inside the Shared VPC"
}

variable "region" {
  type        = string
  description = "The primary GCP region"
  default     = "asia-southeast1"
}
