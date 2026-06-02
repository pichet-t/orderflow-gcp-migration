# ==============================================================================
# OrderFlow — Dev Environment
# Same module pattern as prod; smaller instance sizes via tfvars.
# ==============================================================================

provider "google" {
  project = var.project_id
  region  = var.region
}

module "network_attachment" {
  source             = "../../modules/vpc_attachment"
  host_project_id    = var.shared_vpc_host_project_id
  service_project_id = var.project_id
  subnet_name        = var.dev_subnet_name
}

module "orderflow_compute" {
  source       = "../../modules/compute_gke"
  cluster_name = "orderflow-dev-cluster"
  region       = var.region
  vpc_network  = module.network_attachment.network_id
  subnet       = module.network_attachment.subnet_id
}

module "orderflow_database" {
  source            = "../../modules/database_postgres"
  instance_name     = "orderflow-dev-db"
  database_version  = "POSTGRES_14"
  region            = var.region
  tier              = "db-g1-small"   # Small tier sufficient for Dev
  availability_type = "ZONAL"         # Single-zone acceptable for non-prod
  vpc_network       = module.network_attachment.network_id
}

module "orderflow_event_bus" {
  source       = "../../modules/event_bus_kafka"
  cluster_name = "orderflow-dev-kafka"
  region       = var.region
  vpc_network  = module.network_attachment.network_id
}

module "orderflow_cache" {
  source = "../../modules/memorystore_redis"

  instance_name  = "orderflow-dev-redis"
  region         = var.region
  tier           = "BASIC"     # Single zone — cost-efficient for dev
  memory_size_gb = 1
  redis_version  = "REDIS_7_0"
  vpc_network    = module.network_attachment.network_id
}

module "orderflow_secrets" {
  source = "../../modules/secret_manager"

  project_id  = var.project_id
  environment = "dev"
}
