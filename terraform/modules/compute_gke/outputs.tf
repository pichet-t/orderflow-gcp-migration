output "cluster_endpoint" {
  value       = google_container_cluster.autopilot_cluster.endpoint
  description = "Internal IP endpoint of the GKE Autopilot control plane"
  sensitive   = true
}

output "cluster_name" {
  value       = google_container_cluster.autopilot_cluster.name
  description = "Name of the provisioned GKE cluster"
}
