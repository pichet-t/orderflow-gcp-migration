# ==============================================================================
# Module: memorystore_redis
# Provisions a Memorystore for Redis instance.
# Replaces the on-prem 3-node Redis 7 cluster on VMs.
# Regional tier with read replica mirrors the on-prem HA posture in Prod.
# Dev uses BASIC tier (single zone, cost-efficient).
# ==============================================================================

variable "instance_name"     { type = string }
variable "region"            { type = string }
variable "tier"              { type = string }  # "BASIC" (dev) or "STANDARD_HA" (rc/prod)
variable "memory_size_gb"    { type = number }  # e.g. 1 for dev, 4 for prod
variable "vpc_network"       { type = string }
variable "redis_version"     {
  type    = string
  default = "REDIS_7_0"  # Matches on-prem Redis 7 cluster
}

resource "google_redis_instance" "cache" {
  name           = var.instance_name
  tier           = var.tier
  memory_size_gb = var.memory_size_gb
  region         = var.region
  redis_version  = var.redis_version

  authorized_network = var.vpc_network  # Private IP only — no public endpoint

  # STANDARD_HA automatically places primary and replica in separate zones
  # BASIC is single-zone (acceptable for dev/non-prod)
}

output "host" {
  value       = google_redis_instance.cache.host
  description = "Private IP address of the Redis primary node"
  sensitive   = true
}

output "port" {
  value       = google_redis_instance.cache.port
  description = "Port for Redis connections (default 6379)"
}
