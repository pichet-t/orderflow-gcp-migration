output "bootstrap_endpoints" {
  value       = "bootstrap.${var.cluster_name}.${var.region}.managedkafka.googleapis.com:9092"
  description = "Kafka bootstrap server endpoint — private, PSC-routed, drop-in Kafka 3.x compatible"
}

output "cluster_id" {
  value       = google_managed_kafka_cluster.kafka.cluster_id
  description = "Unique ID of the Managed Kafka cluster"
}
