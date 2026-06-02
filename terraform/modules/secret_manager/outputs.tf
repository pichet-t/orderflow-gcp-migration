output "secret_ids" {
  value       = { for k, v in google_secret_manager_secret.secrets : k => v.secret_id }
  description = "Map of secret name to Secret Manager secret ID — use these IDs to grant workload IAM access"
}
