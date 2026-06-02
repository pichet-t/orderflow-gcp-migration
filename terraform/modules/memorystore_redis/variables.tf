variable "instance_name" {
  type        = string
  description = "Name of the Memorystore Redis instance"
}

variable "region" {
  type        = string
  description = "GCP region for the Redis instance"
}

variable "tier" {
  type        = string
  description = "BASIC (single zone, dev) or STANDARD_HA (primary + replica across zones, rc/prod)"
}

variable "memory_size_gb" {
  type        = number
  description = "Memory capacity in GB (e.g. 1 for dev, 4 for prod)"
}

variable "vpc_network" {
  type        = string
  description = "Self-link of the VPC network — instance gets a private IP only"
}

variable "redis_version" {
  type        = string
  description = "Redis engine version — REDIS_7_0 matches on-prem Redis 7 cluster"
  default     = "REDIS_7_0"
}
