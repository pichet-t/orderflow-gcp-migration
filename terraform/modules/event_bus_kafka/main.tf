# ==============================================================================
# Module: event_bus_kafka
# Provisions a Google Cloud Managed Service for Apache Kafka cluster.
# ADR 03: Managed Kafka chosen for zero code changes and drop-in Kafka 3.x
#         protocol compatibility, preserving the 12-month migration timeline.
# ==============================================================================

variable "cluster_name" { type = string }
variable "region"       { type = string }
variable "vpc_network"  { type = string }

resource "google_managed_kafka_cluster" "kafka" {
  cluster_id = var.cluster_name
  location   = var.region

  capacity {
    memory_bytes = 3221225472   # 3 GiB — minimum viable for dev/rc; scale up for prod
    vcpu_count   = 3

    vpc_configs {
      subnet_id = var.vpc_network  # Brokers accessible only on private network via PSC
    }
  }

  # Google manages broker scaling, patching, partition rebalancing,
  # and zone distribution automatically. No StatefulSets to manage.
}

output "bootstrap_endpoints" {
  value       = "bootstrap.${var.cluster_name}.${var.region}.managedkafka.googleapis.com:9092"
  description = "Kafka bootstrap server endpoint (private, PSC-routed)"
}
