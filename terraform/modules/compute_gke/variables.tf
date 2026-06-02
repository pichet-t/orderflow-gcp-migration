variable "cluster_name" {
  type        = string
  description = "Name of the GKE Autopilot cluster"
}

variable "region" {
  type        = string
  description = "GCP region for the cluster (Regional = automatic 3-zone distribution)"
}

variable "vpc_network" {
  type        = string
  description = "Self-link of the Shared VPC network"
}

variable "subnet" {
  type        = string
  description = "Self-link of the environment subnet within the Shared VPC"
}
