# ==============================================================================
# OrderFlow — RC (Release Candidate) Environment
# Mirrors Prod structure; medium instance sizes to validate performance patterns.
# ==============================================================================

provider "google" {
  project = var.project_id
  region  = var.region
}

module "network_attachment" {
  source             = "../../modules/vpc_attachment"
  host_project_id    = var.shared_vpc_host_project_id
  service_project_id = var.project_id
  subnet_name        = var.rc_subnet_name
}

module "orderflow_compute" {
  source       = "../../modules/compute_gke"
  cluster_name = "orderflow-rc-cluster"
  region       = var.region
  vpc_network  = module.network_attachment.network_id
  subnet       = module.network_attachment.subnet_id
}

module "orderflow_database" {
  source            = "../../modules/database_postgres"
  instance_name     = "orderflow-rc-db"
  database_version  = "POSTGRES_14"
  region            = var.region
  tier              = "db-custom-2-7680"  # Medium tier for RC load testing
  availability_type = "REGIONAL"          # Match Prod HA posture for RC validation
  vpc_network       = module.network_attachment.network_id
}

module "orderflow_event_bus" {
  source       = "../../modules/event_bus_kafka"
  cluster_name = "orderflow-rc-kafka"
  region       = var.region
  vpc_network  = module.network_attachment.network_id
}

module "orderflow_cache" {
  source = "../../modules/memorystore_redis"

  instance_name  = "orderflow-rc-redis"
  region         = var.region
  tier           = "STANDARD_HA"  # Match prod HA posture for RC validation
  memory_size_gb = 2
  redis_version  = "REDIS_7_0"
  vpc_network    = module.network_attachment.network_id
}

module "orderflow_secrets" {
  source = "../../modules/secret_manager"

  project_id  = var.project_id
  environment = "rc"
}
