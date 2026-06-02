output "host" {
  value       = google_redis_instance.cache.host
  description = "Private IP address of the Redis primary node"
  sensitive   = true
}

output "port" {
  value       = google_redis_instance.cache.port
  description = "Port for Redis connections (default 6379)"
}
