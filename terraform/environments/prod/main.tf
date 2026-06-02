# ==============================================================================
# OrderFlow — Production Environment
# Orchestrates all infrastructure modules for the Production project.
# ==============================================================================

provider "google" {
  project = var.project_id
  region  = var.region
}

# ------------------------------------------------------------------------------
# 1. Attach this project to the Central Shared VPC Hub
# ------------------------------------------------------------------------------
module "network_attachment" {
  source = "../../modules/vpc_attachment"

  host_project_id    = var.shared_vpc_host_project_id
  service_project_id = var.project_id
  subnet_name        = var.prod_subnet_name
}

# ------------------------------------------------------------------------------
# 2. Deploy the OrderFlow GKE Autopilot Cluster (Regional — zonal HA automatic)
# ------------------------------------------------------------------------------
module "orderflow_compute" {
  source = "../../modules/compute_gke"

  cluster_name = "orderflow-prod-cluster"
  region       = var.region
  vpc_network  = module.network_attachment.network_id
  subnet       = module.network_attachment.subnet_id
}

# ------------------------------------------------------------------------------
# 3. Deploy the Cloud SQL PostgreSQL Instance
#    Enterprise Plus tier + REGIONAL availability_type = multi-zone sync HA
# ------------------------------------------------------------------------------
module "orderflow_database" {
  source = "../../modules/database_postgres"

  instance_name     = "orderflow-prod-db"
  database_version  = "POSTGRES_14"
  region            = var.region
  tier              = "db-perf-optimized-N-2"  # Enterprise Plus tier
  availability_type = "REGIONAL"               # Enforces zonal redundancy
  vpc_network       = module.network_attachment.network_id
}

# ------------------------------------------------------------------------------
# 4. Deploy the Managed Service for Apache Kafka
# ------------------------------------------------------------------------------
module "orderflow_event_bus" {
  source = "../../modules/event_bus_kafka"

  cluster_name = "orderflow-prod-kafka"
  region       = var.region
  vpc_network  = module.network_attachment.network_id
}

# ------------------------------------------------------------------------------
# 5. Deploy Memorystore for Redis
#    STANDARD_HA places primary and replica in separate zones.
#    Replaces the on-prem 3-node Redis 7 cluster on VMs.
# ------------------------------------------------------------------------------
module "orderflow_cache" {
  source = "../../modules/memorystore_redis"

  instance_name  = "orderflow-prod-redis"
  region         = var.region
  tier           = "STANDARD_HA"  # Primary + replica across zones for Prod
  memory_size_gb = 4
  redis_version  = "REDIS_7_0"    # Matches on-prem Redis 7 cluster
  vpc_network    = module.network_attachment.network_id
}

# ------------------------------------------------------------------------------
# 6. Provision Secret Manager secrets
#    Shell secrets only — values populated out-of-band, never stored in state.
#    Replaces on-prem HashiCorp Vault for GCP-hosted workloads.
# ------------------------------------------------------------------------------
module "orderflow_secrets" {
  source = "../../modules/secret_manager"

  project_id  = var.project_id
  environment = "prod"
}
