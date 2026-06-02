output "gke_cluster_endpoint" {
  value     = module.orderflow_compute.cluster_endpoint
  sensitive = true
}

output "database_private_ip" {
  value     = module.orderflow_database.private_ip_address
  sensitive = true
}

output "redis_host" {
  value     = module.orderflow_cache.host
  sensitive = true
}

output "secret_ids" {
  value = module.orderflow_secrets.secret_ids
}
