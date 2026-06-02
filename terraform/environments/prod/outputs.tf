output "gke_cluster_endpoint" {
  value       = module.orderflow_compute.cluster_endpoint
  description = "The internal IP endpoint for the GKE Autopilot control plane"
  sensitive   = true
}

output "database_private_ip" {
  value       = module.orderflow_database.private_ip_address
  description = "The private network IP of the Cloud SQL instance"
  sensitive   = true
}

output "kafka_bootstrap_servers" {
  value       = module.orderflow_event_bus.bootstrap_endpoints
  description = "The internal connection strings for the Managed Kafka brokers"
  sensitive   = true
}

output "redis_host" {
  value       = module.orderflow_cache.host
  description = "Private IP of the Memorystore Redis primary node"
  sensitive   = true
}

output "secret_ids" {
  value       = module.orderflow_secrets.secret_ids
  description = "Map of Secret Manager secret IDs for OrderFlow prod"
}
