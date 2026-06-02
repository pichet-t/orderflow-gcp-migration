variable "cluster_name" {
  type        = string
  description = "ID of the Managed Kafka cluster"
}

variable "region" {
  type        = string
  description = "GCP region — brokers are distributed across 3 zones automatically"
}

variable "vpc_network" {
  type        = string
  description = "Subnet self-link for Private Service Connect broker endpoints"
}
